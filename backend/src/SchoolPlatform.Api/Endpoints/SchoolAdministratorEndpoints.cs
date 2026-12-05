using System.Data;
using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using SchoolPlatform.Application.Authentication;
using SchoolPlatform.Application.Common.Security;
using SchoolPlatform.Domain.Audit;
using SchoolPlatform.Domain.Identity;
using SchoolPlatform.Infrastructure.Persistence;

namespace SchoolPlatform.Api.Endpoints;

public static class SchoolAdministratorEndpoints
{
    private static bool CanManage(ICurrentUserContext user) =>
        user.Roles.Contains("Administrator", StringComparer.OrdinalIgnoreCase) &&
        user.HasPermission("users.manage") && user.HasPermission("roles.manage");

    public static void MapSchoolAdministratorEndpoints(WebApplication app)
    {
        var group = app.MapGroup("/api/school-administrators").RequireAuthorization();
        group.MapGet("/", async (SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext current, CancellationToken ct) =>
        {
            if (!CanManage(current)) return Results.Forbid();
            var result = await (from membership in db.TenantMemberships.AsNoTracking()
                join memberRole in db.MembershipRoles.AsNoTracking() on membership.Id equals memberRole.MembershipId
                join role in db.Roles.AsNoTracking() on memberRole.RoleId equals role.Id
                join user in db.Users.AsNoTracking() on membership.UserId equals user.Id
                where membership.TenantId == tenant.TenantId && membership.IsActive && memberRole.TenantId == tenant.TenantId && role.TenantId == tenant.TenantId && role.IsActive && role.Name == "Administrator" && user.IsActive
                orderby user.FirstName, user.LastName
                select new { user.Id, user.FirstName, user.LastName, user.Email, IsActivated = user.PasswordHash != null }).ToListAsync(ct);
            return Results.Ok(result);
        });

        group.MapPost("/", async (CreateSchoolAdministratorRequest request, SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext current, IConfiguration configuration, TimeProvider clock, HttpContext http, CancellationToken ct) =>
        {
            if (!CanManage(current)) return Results.Forbid();
            if (!AuthInput.EmailIsValid(request.Email) || string.IsNullOrWhiteSpace(request.FirstName) || string.IsNullOrWhiteSpace(request.LastName) || request.FirstName.Trim().Length > 100 || request.LastName.Trim().Length > 100)
                return Results.BadRequest(new { error = "Enter a valid email address, first name and last name." });
            if (!TryBaseUrl(configuration, out var baseUrl)) return Results.BadRequest(new { error = "Administrator invitation URL is not configured. Contact the deployment operator." });
            var email = request.Email.Trim().ToLowerInvariant();
            var tenantId = tenant.TenantId;
            await using var transaction = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
            try
            {
                // Never attach a global account by email: it could belong to another school.
                if (await db.Users.AnyAsync(x => x.Email == email, ct)) return Results.Conflict(new { error = "An account already uses this email. For an existing staff login, use Grant administrator access instead." });
                var role = await db.Roles.SingleOrDefaultAsync(x => x.TenantId == tenantId && x.Name == "Administrator" && x.IsActive, ct);
                if (role is null) return Results.BadRequest(new { error = "This school's administrator role is unavailable." });
                var user = new User(email, request.FirstName, request.LastName);
                var membership = new TenantMembership(tenantId, user.Id);
                var (raw, expires) = NewToken(clock);
                db.Users.Add(user);
                db.TenantMemberships.Add(membership);
                db.MembershipRoles.Add(new MembershipRole(tenantId, membership.Id, role.Id));
                db.PasswordResetTokens.Add(new PasswordResetToken(user.Id, tenantId, Hash(raw), expires));
                db.AuditLogs.Add(new AuditLog(tenantId, current.UserId, "administrator.invitation.created", nameof(User), user.Id));
                await db.SaveChangesAsync(ct);
                await transaction.CommitAsync(ct);
                http.Response.Headers.CacheControl = "no-store";
                return Results.Ok(new { user.Id, inviteUrl = InviteUrl(baseUrl!, raw), expiresAtUtc = expires });
            }
            catch (DbUpdateException)
            {
                await transaction.RollbackAsync(ct);
                return Results.Conflict(new { error = "The administrator could not be created because the account conflicts with existing data." });
            }
        });

        group.MapPost("/staff/{staffId:guid}/grant", async (Guid staffId, SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext current, CancellationToken ct) =>
        {
            if (!CanManage(current)) return Results.Forbid();
            var tenantId = tenant.TenantId;
            var target = await (from staff in db.StaffMembers
                join membership in db.TenantMemberships on staff.UserId equals (Guid?)membership.UserId
                join user in db.Users on membership.UserId equals user.Id
                where staff.Id == staffId && staff.TenantId == tenantId && staff.IsActive && membership.TenantId == tenantId && membership.IsActive && user.IsActive && user.PasswordHash != null
                select new { membership.Id, user.Email }).SingleOrDefaultAsync(ct);
            if (target is null) return Results.BadRequest(new { error = "This active staff member needs an activated school login first." });
            var role = await db.Roles.SingleOrDefaultAsync(x => x.TenantId == tenantId && x.Name == "Administrator" && x.IsActive, ct);
            if (role is null) return Results.BadRequest(new { error = "This school's administrator role is unavailable." });
            if (await db.MembershipRoles.AnyAsync(x => x.TenantId == tenantId && x.MembershipId == target.Id && x.RoleId == role.Id, ct)) return Results.Conflict(new { error = "This staff member is already an administrator." });
            db.MembershipRoles.Add(new MembershipRole(tenantId, target.Id, role.Id));
            db.AuditLogs.Add(new AuditLog(tenantId, current.UserId, "administrator.access.granted", nameof(TenantMembership), target.Id));
            try { await db.SaveChangesAsync(ct); }
            catch (DbUpdateException) { return Results.Conflict(new { error = "Administrator access could not be granted because the membership changed." }); }
            return Results.Ok(new { granted = true, target.Email });
        });

        group.MapPost("/{userId:guid}/reissue", async (Guid userId, SchoolPlatformDbContext db, ITenantContext tenant, ICurrentUserContext current, IConfiguration configuration, TimeProvider clock, HttpContext http, CancellationToken ct) =>
        {
            if (!CanManage(current)) return Results.Forbid();
            if (!TryBaseUrl(configuration, out var baseUrl)) return Results.BadRequest(new { error = "Administrator invitation URL is not configured. Contact the deployment operator." });
            var tenantId = tenant.TenantId;
            await using var transaction = await db.Database.BeginTransactionAsync(IsolationLevel.Serializable, ct);
            var eligible = await (from membership in db.TenantMemberships
                join memberRole in db.MembershipRoles on membership.Id equals memberRole.MembershipId
                join role in db.Roles on memberRole.RoleId equals role.Id
                join user in db.Users on membership.UserId equals user.Id
                where membership.TenantId == tenantId && membership.IsActive && membership.UserId == userId && user.IsActive && user.PasswordHash == null && memberRole.TenantId == tenantId && role.TenantId == tenantId && role.Name == "Administrator" && role.IsActive
                select user.Id).AnyAsync(ct);
            if (!eligible) return Results.BadRequest(new { error = "Only an unactivated administrator in this school can receive a new invitation." });
            var now = clock.GetUtcNow().UtcDateTime;
            await db.PasswordResetTokens.Where(x => x.UserId == userId && x.TenantId == tenantId && x.UsedAtUtc == null).ExecuteUpdateAsync(s => s.SetProperty(x => x.UsedAtUtc, now), ct);
            var (raw, expires) = NewToken(clock);
            db.PasswordResetTokens.Add(new PasswordResetToken(userId, tenantId, Hash(raw), expires));
            db.AuditLogs.Add(new AuditLog(tenantId, current.UserId, "administrator.invitation.reissued", nameof(User), userId));
            await db.SaveChangesAsync(ct);
            await transaction.CommitAsync(ct);
            http.Response.Headers.CacheControl = "no-store";
            return Results.Ok(new { inviteUrl = InviteUrl(baseUrl!, raw), expiresAtUtc = expires });
        });
    }

    private static bool TryBaseUrl(IConfiguration configuration, out Uri? url) =>
        Uri.TryCreate(configuration["PASSWORD_RESET_BASE_URL"], UriKind.Absolute, out url) &&
        (url.Scheme == Uri.UriSchemeHttps || (url.Scheme == Uri.UriSchemeHttp && url.IsLoopback));
    private static (string Raw, DateTime Expires) NewToken(TimeProvider clock) =>
        (Convert.ToHexString(RandomNumberGenerator.GetBytes(32)), clock.GetUtcNow().UtcDateTime.AddHours(24));
    private static string Hash(string token) => Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));
    private static string InviteUrl(Uri url, string token) => new Uri(url, $"/account/setup?token={Uri.EscapeDataString(token)}").AbsoluteUri;
}

public sealed record CreateSchoolAdministratorRequest(string Email, string FirstName, string LastName);
