using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using SchoolPlatform.Application.Authentication;
using SchoolPlatform.Application.Platform;
using SchoolPlatform.Domain.Academics;
using SchoolPlatform.Domain.Staff;
using SchoolPlatform.Infrastructure.Persistence;

namespace SchoolPlatform.IntegrationTests;

public sealed class TeacherAssessmentSetupTests
{
    [Fact]
    public async Task CustomOfferingDoesNotHideCurrentAssignmentOrGrantAnotherTeacherAccess()
    {
        using var factory = new AuthenticationFactory();
        using var client = await factory.InitializeAsync(seed: false);
        Guid assignedStaffId, otherStaffId, classId, mathId, termId;
        using (var scope = factory.Services.CreateScope())
        {
            var bootstrap = scope.ServiceProvider.GetRequiredService<ISchoolBootstrapService>();
            await bootstrap.BootstrapAsync(new BootstrapSchoolRequest("Example School", "example-school", "Main", "admin@example.test", "Alex", "Admin", "Local-admin-password-123"));
            var db = scope.ServiceProvider.GetRequiredService<SchoolPlatformDbContext>();
            var tenantId = await db.Tenants.Select(x => x.Id).SingleAsync();
            var campusId = await db.Campuses.Select(x => x.Id).SingleAsync();
            var session = new AcademicSession(tenantId, "Example session", new DateOnly(2025, 1, 1), new DateOnly(2030, 12, 31), true);
            var term = new AcademicTerm(tenantId, session.Id, "Term 1", new DateOnly(2025, 1, 1), new DateOnly(2030, 12, 31), 1);
            var level = new AcademicLevel(tenantId, "Junior", "Secondary", 1);
            var classroom = new ClassGroup(tenantId, campusId, level.Id, "JSS 1");
            classroom.SetSubjectOfferingMode(true); // no active custom Mathematics offering
            var math = new Subject(tenantId, "Mathematics", "MATH", "Core");
            var assigned = new StaffMember(tenantId, "T001", "Ada", null, "Teacher", "Female", null, "teacher@example.test", "08000000000", null, new DateOnly(2025, 1, 1), "Teacher", null, "Full-Time", true);
            var other = new StaffMember(tenantId, "T002", "Bola", null, "Teacher", "Female", null, "other@example.test", "08000000001", null, new DateOnly(2025, 1, 1), "Teacher", null, "Full-Time", true);
            db.AddRange(session, term, level, classroom, math, assigned, other);
            db.TeachingAssignments.Add(new TeachingAssignment(tenantId, assigned.Id, session.Id, classroom.Id, math.Id));
            await db.SaveChangesAsync();
            assignedStaffId = assigned.Id; otherStaffId = other.Id; classId = classroom.Id; mathId = math.Id; termId = term.Id;
        }

        var admin = await LoginAsync(client, "admin@example.test", "Local-admin-password-123");
        await ActivateTeacherAsync(client, admin, assignedStaffId, "teacher@example.test");
        await ActivateTeacherAsync(client, admin, otherStaffId, "other@example.test");
        var teacher = await LoginAsync(client, "teacher@example.test", "Local-teacher-password-123");
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", teacher);
        using var setup = JsonDocument.Parse(await client.GetStringAsync("/api/assessments/setup"));
        Assert.Contains(setup.RootElement.GetProperty("classes").EnumerateArray(), item => item.GetProperty("id").GetGuid() == classId);
        Assert.Contains(setup.RootElement.GetProperty("assignments").EnumerateArray(), item => item.GetProperty("classGroupId").GetGuid() == classId && item.GetProperty("subjectId").GetGuid() == mathId);
        Assert.Equal(HttpStatusCode.OK, (await client.GetAsync($"/api/assessments?academicTermId={termId}&classGroupId={classId}&subjectId={mathId}")).StatusCode);

        var otherTeacher = await LoginAsync(client, "other@example.test", "Local-teacher-password-123");
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", otherTeacher);
        using var otherSetup = JsonDocument.Parse(await client.GetStringAsync("/api/assessments/setup"));
        Assert.DoesNotContain(otherSetup.RootElement.GetProperty("classes").EnumerateArray(), item => item.GetProperty("id").GetGuid() == classId);
        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync($"/api/assessments?academicTermId={termId}&classGroupId={classId}&subjectId={mathId}")).StatusCode);
    }

    private static async Task<string> LoginAsync(HttpClient client, string email, string password)
    {
        client.DefaultRequestHeaders.Authorization = null;
        var response = await client.PostAsJsonAsync("/api/auth/login", new LoginRequest(email, password, "example-school"));
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<LoginResult>())!.AccessToken;
    }

    private static async Task ActivateTeacherAsync(HttpClient client, string admin, Guid staffId, string email)
    {
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", admin);
        var invitationResponse = await client.PostAsJsonAsync($"/api/staff/{staffId}/teacher-invite", new { });
        invitationResponse.EnsureSuccessStatusCode();
        using var invite = JsonDocument.Parse(await invitationResponse.Content.ReadAsStringAsync());
        var url = new Uri(invite.RootElement.GetProperty("inviteUrl").GetString()!);
        var token = Uri.UnescapeDataString(url.Query["?token=".Length..]);
        client.DefaultRequestHeaders.Authorization = null;
        var activation = await client.PostAsJsonAsync("/api/auth/teacher-invite/activate", new { token, email, password = "Local-teacher-password-123" });
        activation.EnsureSuccessStatusCode();
    }
}
