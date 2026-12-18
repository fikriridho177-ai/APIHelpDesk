using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Gis;

[AttributeUsage(AttributeTargets.Class)]
public sealed class GisHelpDeskWriteAttribute : ActionFilterAttribute
{
    internal static bool IsTarget(AppDbContext db) =>
        db.Database.IsNpgsql() && db.Database.GetDbConnection().Database == "helpdeskasd";

    public override void OnActionExecuting(ActionExecutingContext context)
    {
        var method = context.HttpContext.Request.Method;
        if (HttpMethods.IsGet(method) || HttpMethods.IsHead(method) || HttpMethods.IsOptions(method)) return;

        var db = context.HttpContext.RequestServices.GetRequiredService<AppDbContext>();
        if (db.Database.IsRelational() && !IsTarget(db))
            context.Result = new ObjectResult(new { message = "Perubahan GIS hanya diizinkan pada PostgreSQL helpdeskasd." })
            {
                StatusCode = StatusCodes.Status503ServiceUnavailable,
            };
    }
}
