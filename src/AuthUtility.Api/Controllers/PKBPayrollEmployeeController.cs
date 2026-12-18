using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Data;

namespace AuthUtility.Api.Controllers;

[ApiController]
[Route("api/utility/pkb-payroll/employees")]
[Authorize]
public class PKBPayrollEmployeeController(
    PKBPayrollDbContext pkbDb,
    IPermissionService permissionService,
    ILogger<PKBPayrollEmployeeController> logger
) : ControllerBase
{
    private const string MenuCode = "MASTER_USER";

    [HttpGet]
    public async Task<IActionResult> Get()
    {
        if (!await permissionService.HasPermissionAsync(User, MenuCode, MenuPermission.Read)) return Forbid();

        var connection = pkbDb.Database.GetDbConnection();

        try
        {
            if (connection.State != ConnectionState.Open)
            {
                await connection.OpenAsync();
            }
            // SELECT
            //         RegNo,
            //         NAMA,
            //         NIK,
            //         CompanyID,
            //         DeptID
            //     FROM vwMstKaryawanPkbJkt
            //     WHERE TGLKELUAR IS NULL
            //     ORDER BY NAMA, RegNo

            // Kolom wajib selalu ada; kolom atribut opsional dipakai hanya bila tersedia di view,
            // supaya endpoint tidak gagal kalau vwMstKaryawanPkbJkt belum punya kolom tersebut.
            var optionalColumns = new[] { "JabatanName", "Bagian", "Departemen" };
            var available = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            await using (var probe = connection.CreateCommand())
            {
                probe.CommandText = @"
                    SELECT column_name FROM information_schema.columns
                    WHERE table_name = 'vwMstKaryawanPkbJkt'
                      AND column_name IN ('JabatanName','Bagian','Departemen')";
                await using var probeReader = await probe.ExecuteReaderAsync();
                while (await probeReader.ReadAsync()) available.Add(probeReader.GetString(0));
            }

            var columns = new List<string> { "RegNo", "NAMA", "NIK", "CompanyID", "DeptID" };
            columns.AddRange(optionalColumns.Where(available.Contains));

            await using var command = connection.CreateCommand();
            command.CommandText =
                $"SELECT {string.Join(", ", columns)} FROM vwMstKaryawanPkbJkt ORDER BY NAMA, RegNo";

            await using var reader = await command.ExecuteReaderAsync();
            var result = new List<object>();

            string? Optional(string column) =>
                available.Contains(column) && reader[column] != DBNull.Value
                    ? reader[column].ToString()!.Trim()
                    : null;

            while (await reader.ReadAsync())
            {
                result.Add(new
                {
                    regNo = reader["RegNo"] == DBNull.Value
                        ? (long?)null
                        : Convert.ToInt64(reader["RegNo"]),

                    name = reader["NAMA"] == DBNull.Value
                        ? string.Empty
                        : reader["NAMA"].ToString()!.Trim(),

                    nik = reader["NIK"] == DBNull.Value
                        ? string.Empty
                        : reader["NIK"].ToString()!.Trim(),

                    companyId = reader["CompanyID"] == DBNull.Value
                        ? (int?)null
                        : Convert.ToInt32(reader["CompanyID"]),

                    deptId = reader["DeptID"] == DBNull.Value
                        ? string.Empty
                        : reader["DeptID"].ToString()!.Trim(),

                    jabatanName = Optional("JabatanName"),
                    bagian = Optional("Bagian"),
                    departemen = Optional("Departemen")
                });
            }

            return Ok(result);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal mengambil data karyawan PKBPayroll.");
            return StatusCode(
                StatusCodes.Status500InternalServerError,
                new
                {
                    message = "Gagal mengambil data karyawan PKBPayroll."
                }
            );
        }
        finally
        {
            if (connection.State == ConnectionState.Open)
            {
                await connection.CloseAsync();
            }
        }
    }
}
