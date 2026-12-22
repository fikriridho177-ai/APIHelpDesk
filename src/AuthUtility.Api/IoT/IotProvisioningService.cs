using System.Security.Cryptography;
using AuthUtility.Application.DTOs.IoT;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.IoT;

public enum IotClaimFailureKind
{
    InvalidRequest,
    InvalidCode,
    Expired,
    HardwareMismatch,
    DeviceDisabled
}

public sealed record IotClaimCreateResult(string ClaimCode, DateTimeOffset ExpiresAt);

public sealed record IotClaimRedeemResult(
    bool Success,
    IotDeviceAgent? Device = null,
    string? DeviceKey = null,
    IotClaimFailureKind? Failure = null,
    string? Message = null)
{
    public static IotClaimRedeemResult Ok(IotDeviceAgent device, string deviceKey) =>
        new(true, device, deviceKey);

    public static IotClaimRedeemResult Fail(IotClaimFailureKind failure, string message) =>
        new(false, Failure: failure, Message: message);
}

public sealed class IotProvisioningService(
    AppDbContext db,
    IIotDeviceCredentialService credentials)
{
    private const int SaltBytes = 16;
    private const int SecretBytes = 24;
    private const int HashBytes = 32;
    private const int Iterations = 120_000;
    private static readonly TimeSpan ClaimLifetime = TimeSpan.FromMinutes(30);

    public async Task<IotClaimCreateResult> CreateClaimAsync(
        IotDeviceAgent device,
        string? createdBy,
        CancellationToken cancellationToken = default)
    {
        var now = DateTimeOffset.UtcNow;
        var active = await db.IotProvisioningClaims
            .Where(x => x.DeviceAgentId == device.Id && x.UsedAt == null && x.RevokedAt == null)
            .ToListAsync(cancellationToken);
        foreach (var existing in active)
            existing.RevokedAt = now;

        var prefix = Convert.ToHexString(RandomNumberGenerator.GetBytes(6)).ToLowerInvariant();
        var secret = Convert.ToBase64String(RandomNumberGenerator.GetBytes(SecretBytes))
            .Replace("+", "-", StringComparison.Ordinal)
            .Replace("/", "_", StringComparison.Ordinal)
            .TrimEnd('=');
        var salt = RandomNumberGenerator.GetBytes(SaltBytes);
        var expiresAt = now.Add(ClaimLifetime);

        db.IotProvisioningClaims.Add(new IotProvisioningClaim
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            CodePrefix = prefix,
            Salt = salt,
            CodeHash = DeriveHash(secret, salt),
            CreatedBy = Clean(createdBy, 128),
            CreatedAt = now,
            ExpiresAt = expiresAt
        });
        await db.SaveChangesAsync(cancellationToken);
        return new IotClaimCreateResult($"clm_{prefix}_{secret}", expiresAt);
    }

    public async Task<IotClaimRedeemResult> RedeemAsync(
        IotDeviceClaimRequest request,
        CancellationToken cancellationToken = default)
    {
        if (!TryParse(request.ClaimCode, out var prefix, out var secret))
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.InvalidCode, "Kode klaim tidak valid.");

        var chipId = Clean(request.ChipId, 64);
        var macAddress = Clean(request.MacAddress, 64);
        if (chipId is null && macAddress is null)
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.InvalidRequest, "chipId atau macAddress wajib diisi.");

        var claim = await db.IotProvisioningClaims
            .Include(x => x.DeviceAgent)
            .SingleOrDefaultAsync(x => x.CodePrefix == prefix, cancellationToken);
        if (claim is null
            || claim.UsedAt is not null
            || claim.RevokedAt is not null)
        {
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.InvalidCode, "Kode klaim tidak valid atau sudah dipakai.");
        }

        var now = DateTimeOffset.UtcNow;
        if (claim.ExpiresAt <= now)
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.Expired, "Kode klaim sudah kedaluwarsa. Buat kode baru dari portal.");

        var computed = DeriveHash(secret, claim.Salt);
        if (!CryptographicOperations.FixedTimeEquals(computed, claim.CodeHash))
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.InvalidCode, "Kode klaim tidak valid.");

        var device = claim.DeviceAgent;
        if (device is null || !device.IsActive || device.Status == IotDeviceStatus.Disabled)
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.DeviceDisabled, "Perangkat sedang nonaktif. Aktifkan kembali sebelum klaim.");

        var boundChip = Clean(device.ChipId, 64);
        var boundMac = Clean(device.MacAddress, 64);
        if ((boundChip is not null && !string.Equals(boundChip, chipId, StringComparison.OrdinalIgnoreCase))
            || (boundMac is not null && !string.Equals(boundMac, macAddress, StringComparison.OrdinalIgnoreCase)))
        {
            return IotClaimRedeemResult.Fail(IotClaimFailureKind.HardwareMismatch, "Hardware perangkat tidak cocok dengan yang terdaftar.");
        }

        if (boundChip is null && chipId is not null)
            device.ChipId = chipId;
        if (boundMac is null && macAddress is not null)
            device.MacAddress = macAddress;
        device.UpdatedAt = now;

        claim.UsedAt = now;
        foreach (var oldCredential in await db.IotDeviceCredentials
                     .Where(x => x.DeviceAgentId == device.Id && x.RevokedAt == null)
                     .ToListAsync(cancellationToken))
        {
            oldCredential.RevokedAt = now;
        }

        var material = credentials.Create();
        db.IotDeviceCredentials.Add(new IotDeviceCredential
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            KeyPrefix = material.Prefix,
            Salt = material.Salt,
            KeyHash = material.Hash,
            CreatedAt = now
        });
        db.IotActivityEvents.Add(new IotActivityEvent
        {
            DeviceAgentId = device.Id,
            EventType = "device",
            Message = $"Perangkat {device.Name} berhasil diklaim dan credential baru diterbitkan.",
            OccurredAt = now
        });

        await db.SaveChangesAsync(cancellationToken);
        return IotClaimRedeemResult.Ok(device, material.PlaintextKey);
    }

    private static bool TryParse(string? claimCode, out string prefix, out string secret)
    {
        prefix = "";
        secret = "";
        if (string.IsNullOrWhiteSpace(claimCode))
            return false;

        var parts = claimCode.Trim().Split('_', 3, StringSplitOptions.None);
        if (parts.Length != 3
            || !string.Equals(parts[0], "clm", StringComparison.Ordinal)
            || string.IsNullOrWhiteSpace(parts[1])
            || string.IsNullOrWhiteSpace(parts[2]))
        {
            return false;
        }

        prefix = parts[1];
        secret = parts[2];
        return true;
    }

    private static byte[] DeriveHash(string secret, byte[] salt) =>
        Rfc2898DeriveBytes.Pbkdf2(
            secret,
            salt,
            Iterations,
            HashAlgorithmName.SHA256,
            HashBytes);

    private static string? Clean(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;
        var trimmed = value.Trim();
        return trimmed.Length > maxLength ? trimmed[..maxLength] : trimmed;
    }
}
