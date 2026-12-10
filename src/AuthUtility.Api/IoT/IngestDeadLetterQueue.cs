using System.Text.Json;
using System.Threading.Channels;

namespace AuthUtility.Api.IoT;

public sealed record DeadLetterEntry(
    DateTime ReceivedAtUtc,
    string Source,
    string? LoggerCode,
    string? Topic,
    string Payload,
    string Error);

public sealed class IngestDeadLetterQueue(
    ILogger<IngestDeadLetterQueue> logger)
{
    private const int MaxFileSizeBytes = 10 * 1024 * 1024;
    private const int MaxEntries = 50_000;
    private const string DefaultDirectory = "App_Data/dead-letter";
    private const string FileName = "dead-letter-ingest.jsonl";

    private readonly Channel<DeadLetterEntry> _channel =
        Channel.CreateBounded<DeadLetterEntry>(new BoundedChannelOptions(1000)
        {
            FullMode = BoundedChannelFullMode.DropOldest,
            SingleReader = true,
            SingleWriter = false,
        });

    private string _directory = DefaultDirectory;
    private Task? _writerTask;
    private CancellationTokenSource? _cts;
    private long _totalWritten;
    private long _totalDropped;

    public long TotalWritten => Interlocked.Read(ref _totalWritten);
    public long TotalDropped => Interlocked.Read(ref _totalDropped);

    public void Configure(string basePath)
    {
        _directory = Path.Combine(basePath, DefaultDirectory);
        Directory.CreateDirectory(_directory);
    }

    public void Start()
    {
        if (_writerTask is not null) return;
        _cts = new CancellationTokenSource();
        Directory.CreateDirectory(_directory);
        _writerTask = Task.Run(() => ProcessQueueAsync(_cts.Token));
    }

    public void Stop()
    {
        _cts?.Cancel();
        _channel.Writer.TryComplete();
    }

    public void Enqueue(string source, string? loggerCode, string? topic, string payload, string error)
    {
        var entry = new DeadLetterEntry(DateTime.UtcNow, source, loggerCode, topic, payload, Truncate(error, 500));

        if (!_channel.Writer.TryWrite(entry))
        {
            Interlocked.Increment(ref _totalDropped);
            logger.LogWarning("Dead-letter queue penuh; entri dibuang (source={Source}, logger={LoggerCode}).",
                source, loggerCode);
        }
    }

    public async Task<IReadOnlyList<DeadLetterEntry>> PeekAsync(int maxEntries = 100, CancellationToken ct = default)
    {
        var path = GetFilePath();
        if (!File.Exists(path))
            return Array.Empty<DeadLetterEntry>();

        var entries = new List<DeadLetterEntry>();
        await using var stream = File.OpenRead(path);
        using var reader = new StreamReader(stream);

        string? line;
        while ((line = await reader.ReadLineAsync(ct)) is not null && entries.Count < maxEntries)
        {
            if (string.IsNullOrWhiteSpace(line)) continue;
            try
            {
                var entry = JsonSerializer.Deserialize<DeadLetterEntry>(line);
                if (entry is not null)
                    entries.Add(entry);
            }
            catch
            {
                // skip malformed lines
            }
        }

        return entries;
    }

    public async Task<int> ReplayAsync(
        Func<DeadLetterEntry, CancellationToken, Task<bool>> replayHandler,
        int maxEntries = 1000,
        CancellationToken ct = default)
    {
        var path = GetFilePath();
        if (!File.Exists(path))
            return 0;

        var replayPath = path + ".replaying";
        File.Move(path, replayPath, overwrite: true);

        var replayed = 0;
        var failed = 0;
        var failedLines = new List<string>();

        await using var stream = File.OpenRead(replayPath);
        using var reader = new StreamReader(stream);

        string? line;
        while ((line = await reader.ReadLineAsync(ct)) is not null)
        {
            if (string.IsNullOrWhiteSpace(line)) continue;

            try
            {
                var entry = JsonSerializer.Deserialize<DeadLetterEntry>(line);
                if (entry is null) continue;

                if (replayed >= maxEntries) break;

                var success = await replayHandler(entry, ct);
                if (success)
                {
                    replayed++;
                }
                else
                {
                    failed++;
                    failedLines.Add(line);
                }
            }
            catch
            {
                failed++;
                failedLines.Add(line);
            }
        }

        if (failedLines.Count > 0)
        {
            await File.WriteAllLinesAsync(path, failedLines, ct);
        }

        try { File.Delete(replayPath); }
        catch { /* best effort */ }

        logger.LogInformation("Replay dead-letter: {Replayed} berhasil, {Failed} gagal.", replayed, failed);
        return replayed;
    }

    public async Task<long> GetPendingCountAsync(CancellationToken ct = default)
    {
        var path = GetFilePath();
        if (!File.Exists(path)) return 0;

        var count = 0L;
        await using var stream = File.OpenRead(path);
        using var reader = new StreamReader(stream);

        while (await reader.ReadLineAsync(ct) is not null)
            count++;

        return count;
    }

    private async Task ProcessQueueAsync(CancellationToken ct)
    {
        var writer = new StreamWriter(GetFilePath(), append: true) { AutoFlush = true };

        try
        {
            await foreach (var entry in _channel.Reader.ReadAllAsync(ct))
            {
                try
                {
                    var json = JsonSerializer.Serialize(entry);
                    await writer.WriteLineAsync(json);
                    Interlocked.Increment(ref _totalWritten);

                    var fileInfo = new FileInfo(GetFilePath());
                    if (fileInfo.Length > MaxFileSizeBytes)
                    {
                        RotateFile();
                        writer = new StreamWriter(GetFilePath(), append: true) { AutoFlush = true };
                    }
                }
                catch (Exception ex)
                {
                    logger.LogWarning(ex, "Gagal menulis dead-letter entry.");
                }
            }
        }
        catch (OperationCanceledException) { }
        finally
        {
            await writer.DisposeAsync();
        }
    }

    private string GetFilePath() => Path.Combine(_directory, FileName);

    private void RotateFile()
    {
        var path = GetFilePath();
        var backupPath = path + ".1";
        try
        {
            if (File.Exists(backupPath))
                File.Delete(backupPath);
            File.Move(path, backupPath);
            logger.LogInformation("Dead-letter queue di-rotate: {Path}", path);
        }
        catch (Exception ex)
        {
            logger.LogWarning(ex, "Gagal rotate dead-letter queue.");
        }
    }

    private static string Truncate(string value, int maxLength)
        => value.Length <= maxLength ? value : value[..maxLength];
}
