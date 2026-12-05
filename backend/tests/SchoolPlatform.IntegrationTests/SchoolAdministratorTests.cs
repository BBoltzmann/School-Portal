using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using SchoolPlatform.Application.Authentication;
using SchoolPlatform.Application.Platform;
using SchoolPlatform.Domain.Identity;
using SchoolPlatform.Domain.Staff;
using SchoolPlatform.Infrastructure.Persistence;

namespace SchoolPlatform.IntegrationTests;

public sealed class SchoolAdministratorTests
{
    [Fact]
    public async Task InvitationIsTenantScopedReissuedAndSingleUse()
    {
        using var factory = new AuthenticationFactory();
        var client = await factory.InitializeAsync();
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.PostAsJsonAsync("/api/school-administrators/", new { email = "new@example.test", firstName = "New", lastName = "Admin" })).StatusCode);
        await SignIn(client, AuthenticationFactory.AdminEmail, AuthenticationFactory.OldPassword, "antioch-college");
        var created = await client.PostAsJsonAsync("/api/school-administrators/", new { email = "new@example.test", firstName = "New", lastName = "Admin" });
        Assert.Equal(HttpStatusCode.OK, created.StatusCode);
        Assert.Contains("no-store", created.Headers.CacheControl!.ToString());
        var invitation = await created.Content.ReadFromJsonAsync<Invitation>();
        Assert.Equal(HttpStatusCode.Conflict, (await client.PostAsJsonAsync("/api/school-administrators/", new { email = "new@example.test", firstName = "Duplicate", lastName = "Admin" })).StatusCode);
        var reissued = await client.PostAsync($"/api/school-administrators/{invitation!.Id}/reissue", null);
        Assert.Equal(HttpStatusCode.OK, reissued.StatusCode);
        var replacement = await reissued.Content.ReadFromJsonAsync<Invitation>();
        var oldToken = Token(invitation.InviteUrl);
        var token = Token(replacement!.InviteUrl);
        Assert.NotEqual(oldToken, token);
        client.DefaultRequestHeaders.Authorization = null;
        Assert.Equal(HttpStatusCode.BadRequest, (await client.PostAsJsonAsync("/api/auth/setup", new { token = oldToken, newPassword = "New-admin-password-123" })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await client.PostAsJsonAsync("/api/auth/setup", new { token, newPassword = "New-admin-password-123" })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await client.PostAsJsonAsync("/api/auth/setup", new { token, newPassword = "New-admin-password-123" })).StatusCode);
        await SignIn(client, "new@example.test", "New-admin-password-123", "antioch-college");
        Assert.Equal(HttpStatusCode.OK, (await client.GetAsync("/api/school-administrators/")).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await client.PostAsync($"/api/school-administrators/{invitation.Id}/reissue", null)).StatusCode);
    }

    [Fact]
    public async Task GrantRequiresActiveStaffLoginInSameSchoolAndCannotBeRepeated()
    {
        using var factory = new AuthenticationFactory();
        var client = await factory.InitializeAsync();
        using var scope = factory.Services.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<SchoolPlatformDbContext>();
        var tenant = await db.Tenants.SingleAsync(x => x.Slug == "antioch-college");
        var user = new User("teacher@example.test", "A", "Teacher");
        user.SetPasswordHash(scope.ServiceProvider.GetRequiredService<IPasswordHasher<User>>().HashPassword(user, "Teacher-password-123"));
        var membership = new TenantMembership(tenant.Id, user.Id);
        var teacherRole = new Role(tenant.Id, "Teacher");
        var staff = new StaffMember(tenant.Id, "T/123", "A", null, "Teacher", "Female", null, "teacher@example.test", "08000000000", null, new DateOnly(2026, 1, 1), "Teacher", null, "Full-time", true);
        staff.LinkUser(user.Id);
        db.Users.Add(user); db.TenantMemberships.Add(membership); db.Roles.Add(teacherRole); db.MembershipRoles.Add(new MembershipRole(tenant.Id, membership.Id, teacherRole.Id)); db.StaffMembers.Add(staff);
        var other = await scope.ServiceProvider.GetRequiredService<ISchoolBootstrapService>().BootstrapAsync(new BootstrapSchoolRequest("Other School", "other-school", "Campus", "other@example.test", "Other", "Admin", "Other-password-123"));
        var foreign = new StaffMember(other.TenantId, "T/999", "Foreign", null, "Teacher", "Female", null, "other@example.test", "08000000001", null, new DateOnly(2026, 1, 1), "Teacher", null, "Full-time", true);
        foreign.LinkUser(other.UserId); db.StaffMembers.Add(foreign); await db.SaveChangesAsync();

        await SignIn(client, "teacher@example.test", "Teacher-password-123", "antioch-college");
        Assert.Equal(HttpStatusCode.Forbidden, (await client.PostAsync($"/api/school-administrators/staff/{staff.Id}/grant", null)).StatusCode);
        await SignIn(client, AuthenticationFactory.AdminEmail, AuthenticationFactory.OldPassword, "antioch-college");
        Assert.Equal(HttpStatusCode.BadRequest, (await client.PostAsync($"/api/school-administrators/staff/{foreign.Id}/grant", null)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await client.PostAsync($"/api/school-administrators/staff/{staff.Id}/grant", null)).StatusCode);
        Assert.Equal(HttpStatusCode.Conflict, (await client.PostAsync($"/api/school-administrators/staff/{staff.Id}/grant", null)).StatusCode);
        await SignIn(client, "teacher@example.test", "Teacher-password-123", "antioch-college");
        Assert.Equal(HttpStatusCode.OK, (await client.GetAsync("/api/school-administrators/")).StatusCode);
    }

    private static async Task SignIn(HttpClient client, string email, string password, string slug)
    {
        client.DefaultRequestHeaders.Authorization = null;
        var response = await client.PostAsJsonAsync("/api/auth/login", new LoginRequest(email, password, slug));
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var session = await response.Content.ReadFromJsonAsync<LoginResult>();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", session!.AccessToken);
    }
    private static string Token(string url) => Uri.UnescapeDataString(new Uri(url).Query["?token=".Length..]);
    private sealed record Invitation(Guid Id, string InviteUrl, DateTime ExpiresAtUtc);
}
