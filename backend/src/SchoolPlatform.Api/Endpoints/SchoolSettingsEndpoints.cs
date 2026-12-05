using Microsoft.EntityFrameworkCore;
using SchoolPlatform.Application.Common.Security;
using SchoolPlatform.Application.Platform;
using SchoolPlatform.Application.Students;
using SchoolPlatform.Domain.Audit;
using SchoolPlatform.Infrastructure.Persistence;

namespace SchoolPlatform.Api.Endpoints;

public static class SchoolSettingsEndpoints
{
    // Claims alone can outlive a revoked membership; also check the current DB role.
    private static async Task<bool> IsCurrentAdministrator(SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext user, CancellationToken ct)
    {
        if (!user.IsAuthenticated || !user.Roles.Contains("Administrator", StringComparer.OrdinalIgnoreCase)) return false;
        return await (from membership in db.TenantMemberships.AsNoTracking()
                      join assignment in db.MembershipRoles.AsNoTracking() on membership.Id equals assignment.MembershipId
                      join role in db.Roles.AsNoTracking() on assignment.RoleId equals role.Id
                      where membership.Id == user.MembershipId && membership.UserId == user.UserId && membership.TenantId == tenant.TenantId && membership.IsActive
                            && assignment.TenantId == tenant.TenantId && role.TenantId == tenant.TenantId && role.IsActive && role.Name == "Administrator"
                      select membership.Id).AnyAsync(ct);
    }

    public static void MapSchoolSettingsEndpoints(WebApplication app)
    {
        var group = app.MapGroup("/api/school-settings").RequireAuthorization();
        group.MapGet("/profile", async (SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext user, IPlatformAdminService profile, HttpContext http, CancellationToken ct) =>
        {
            if (!user.HasPermission("users.manage") || !user.HasPermission("roles.manage") || !await IsCurrentAdministrator(db, tenant, user, ct)) return Results.Forbid();
            http.Response.Headers.CacheControl = "private, no-store";
            return Results.Ok(await profile.GetBrandingAsync(tenant.TenantId, ct));
        });
        group.MapPut("/profile", async (UpdateTenantBrandingRequest request, SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext user, IPlatformAdminService profile, HttpContext http, CancellationToken ct) =>
        {
            if (!user.HasPermission("users.manage") || !user.HasPermission("roles.manage") || !await IsCurrentAdministrator(db, tenant, user, ct)) return Results.Forbid();
            if ((request.WebsiteUrl?.Length ?? 0) > 500 || (request.ContactEmail?.Length ?? 0) > 320 || (request.ContactPhone?.Length ?? 0) > 80 || (request.Address?.Length ?? 0) > 1000 || (request.Motto?.Length ?? 0) > 500 || (request.Mission?.Length ?? 0) > 4000 || (request.Vision?.Length ?? 0) > 4000 || (request.ShortAbout?.Length ?? 0) > 4000)
                return Results.BadRequest(new { error = "One or more fields exceed their maximum length." });
            await using var transaction = await db.Database.BeginTransactionAsync(ct);
            try
            {
                var updated = await profile.UpdateBrandingAsync(tenant.TenantId, request, ct);
                db.AuditLogs.Add(new AuditLog(tenant.TenantId, user.UserId, "school.profile.updated", "TenantProfile", tenant.TenantId));
                await db.SaveChangesAsync(ct);
                await transaction.CommitAsync(ct);
                http.Response.Headers.CacheControl = "private, no-store";
                return Results.Ok(updated);
            }
            catch (InvalidOperationException ex)
            {
                await transaction.RollbackAsync(ct);
                return Results.BadRequest(new { error = ex.Message });
            }
        });
        group.MapGet("/exports/student-roster", async (SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext user, IStudentService students, HttpContext http, CancellationToken ct) =>
        {
            if (!user.HasPermission("students.read") || !user.HasPermission("users.manage") || !user.HasPermission("roles.manage") || !await IsCurrentAdministrator(db, tenant, user, ct)) return Results.Forbid();
            var roster = await students.GetStudentsAsync(ct);
            db.AuditLogs.Add(new AuditLog(tenant.TenantId, user.UserId, "school.student_roster.exported", "Tenant", tenant.TenantId));
            await db.SaveChangesAsync(ct);
            http.Response.Headers.CacheControl = "private, no-store, max-age=0";
            http.Response.Headers["Content-Disposition"] = "attachment; filename=\"student-roster.json\"";
            http.Response.Headers["X-Content-Type-Options"] = "nosniff";
            // Only current directory data: not a complete database backup or restore format.
            return Results.Ok(new { format = "school-platform-student-roster-v1", exportedAtUtc = DateTime.UtcNow, school = tenant.TenantSlug, students = roster });
        });
    }
}
