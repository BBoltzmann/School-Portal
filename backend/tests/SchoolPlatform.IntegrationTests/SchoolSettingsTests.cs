using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using SchoolPlatform.Application.Authentication;
using SchoolPlatform.Application.Platform;
using SchoolPlatform.Domain.Identity;
using SchoolPlatform.Domain.Students;
using SchoolPlatform.Infrastructure.Persistence;

namespace SchoolPlatform.IntegrationTests;

public sealed class SchoolSettingsTests
{
    [Fact]
    public async Task ProfileAndRosterAreAdminOnlyTenantScopedAndAudited()
    {
        using var factory = new AuthenticationFactory();
        var client = await factory.InitializeAsync();
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.GetAsync("/api/school-settings/profile")).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.GetAsync("/api/school-settings/exports/student-roster")).StatusCode);
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<SchoolPlatformDbContext>();
        var school = await db.Tenants.SingleAsync(x => x.Slug == "antioch-college");
        var other = await scope.ServiceProvider.GetRequiredService<ISchoolBootstrapService>().BootstrapAsync(new BootstrapSchoolRequest("Other School", "other-school", "Campus", "other@example.test", "Other", "Admin", "Other-password-123"));
        db.Students.Add(new Student(school.Id, "LOCAL-001", "Local", null, "Student", new DateOnly(2013, 1, 1), "Female", new DateOnly(2026, 9, 1), null, null));
        db.Students.Add(new Student(other.TenantId, "OTHER-001", "Foreign", null, "Student", new DateOnly(2013, 1, 1), "Male", new DateOnly(2026, 9, 1), null, null));
        var teacher = new User("teacher@example.test", "Example", "Teacher");
        teacher.SetPasswordHash(scope.ServiceProvider.GetRequiredService<IPasswordHasher<User>>().HashPassword(teacher, "Teacher-password-123"));
        var membership = new TenantMembership(school.Id, teacher.Id);
        var role = new Role(school.Id, "Teacher");
        db.Users.Add(teacher); db.TenantMemberships.Add(membership); db.Roles.Add(role); db.MembershipRoles.Add(new MembershipRole(school.Id, membership.Id, role.Id));
        await db.SaveChangesAsync();

        await SignIn(client, "teacher@example.test", "Teacher-password-123", "antioch-college");
        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync("/api/school-settings/profile")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await client.PutAsJsonAsync("/api/school-settings/profile", new { motto = "Unauthorized" })).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync("/api/school-settings/exports/student-roster")).StatusCode);

        await SignIn(client, AuthenticationFactory.AdminEmail, AuthenticationFactory.OldPassword, "antioch-college");
        var update = await client.PutAsJsonAsync("/api/school-settings/profile", new { tenantId = other.TenantId, websiteUrl = "https://example.test", contactEmail = "office@example.test", motto = "Learning together", primaryColor = "#AABBCC", secondaryColor = "#101010", accentColor = "#FFFFFF" });
        Assert.Equal(HttpStatusCode.OK, update.StatusCode);
        var saved = await update.Content.ReadFromJsonAsync<JsonElement>();
        Assert.Equal("Learning together", saved.GetProperty("motto").GetString());
        Assert.Equal(school.Id.ToString(), saved.GetProperty("tenantId").GetString());
        Assert.Equal(HttpStatusCode.BadRequest, (await client.PutAsJsonAsync("/api/school-settings/profile", new { websiteUrl = "javascript:alert(1)" })).StatusCode);
        var exported = await client.GetAsync("/api/school-settings/exports/student-roster");
        Assert.Equal(HttpStatusCode.OK, exported.StatusCode);
        Assert.Contains("no-store", exported.Headers.CacheControl!.ToString());
        var body = await exported.Content.ReadAsStringAsync();
        Assert.Contains("LOCAL-001", body);
        Assert.DoesNotContain("OTHER-001", body);
        Assert.DoesNotContain("password", body, StringComparison.OrdinalIgnoreCase);

        await SignIn(client, "other@example.test", "Other-password-123", "other-school");
        var otherProfile = await (await client.GetAsync("/api/school-settings/profile")).Content.ReadFromJsonAsync<JsonElement>();
        Assert.NotEqual("Learning together", otherProfile.GetProperty("motto").GetString());
        db.ChangeTracker.Clear();
        Assert.True(await db.AuditLogs.AnyAsync(x => x.TenantId == school.Id && x.Action == "school.profile.updated"));
        Assert.True(await db.AuditLogs.AnyAsync(x => x.TenantId == school.Id && x.Action == "school.student_roster.exported"));

        // A still-valid token must not bypass a subsequently revoked administrator role.
        await SignIn(client, AuthenticationFactory.AdminEmail, AuthenticationFactory.OldPassword, "antioch-college");
        var assignment = await (from membershipRow in db.TenantMemberships
                                join account in db.Users on membershipRow.UserId equals account.Id
                                join roleAssignment in db.MembershipRoles on membershipRow.Id equals roleAssignment.MembershipId
                                join assignedRole in db.Roles on roleAssignment.RoleId equals assignedRole.Id
                                where membershipRow.TenantId == school.Id && account.Email == AuthenticationFactory.AdminEmail && assignedRole.Name == "Administrator"
                                select roleAssignment).SingleAsync();
        db.MembershipRoles.Remove(assignment);
        await db.SaveChangesAsync();
        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync("/api/school-settings/profile")).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync("/api/school-settings/exports/student-roster")).StatusCode);
    }

    private static async Task SignIn(HttpClient client, string email, string password, string slug)
    {
        client.DefaultRequestHeaders.Authorization = null;
        var response = await client.PostAsJsonAsync("/api/auth/login", new LoginRequest(email, password, slug));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var session = await response.Content.ReadFromJsonAsync<LoginResult>();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", session!.AccessToken);
    }
}
