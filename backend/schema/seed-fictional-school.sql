-- Fictional demo school seed: "Lumen Heights Academy" (slug: lumen-heights).
-- Idempotent: every insert is ON CONFLICT ("Id") DO NOTHING, scoped to fixed
-- UUIDs, so the script can run repeatedly without creating duplicates.
-- Password hashes are ASP.NET Identity V3 (PBKDF2-HMAC-SHA256, 100k iterations)
-- matching PasswordHasher<User> as registered in Program.cs.
-- The plaintext counterpart lives only in .local-secrets/staff-credentials.txt
-- (git-ignored) and can be rotated with POST /api/platform/set-initial-password
-- or the password-reset flow.

-- ---------------------------------------------------------------------------
-- Tenant, campus, academic structure
-- ---------------------------------------------------------------------------
INSERT INTO tenants ("Id", "Name", "Slug", "IsActive", "CreatedAtUtc", "UpdatedAtUtc")
VALUES ('a1000000-0000-4000-8000-000000000001', 'Lumen Heights Academy', 'lumen-heights', TRUE, now(), now())
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO campuses ("Id", "Name", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000002', 'Main Campus', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO academic_levels ("Id", "Name", "Category", "SortOrder", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000003', 'Junior Secondary', 'Basic Education', 1, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO academic_sessions ("Id", "Name", "StartDate", "EndDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000004', '2026/2027', DATE '2026-09-01', DATE '2027-07-31', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO academic_terms ("Id", "AcademicSessionId", "Name", "StartDate", "EndDate", "SortOrder", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000005', 'a1000000-0000-4000-8000-000000000004', 'First Term', DATE '2026-09-01', DATE '2026-12-18', 1, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO academic_terms ("Id", "AcademicSessionId", "Name", "StartDate", "EndDate", "SortOrder", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000006', 'a1000000-0000-4000-8000-000000000004', 'Second Term', DATE '2027-01-05', DATE '2027-04-02', 2, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO subjects ("Id", "Name", "Code", "Category", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000007', 'Mathematics', 'MTH', 'Core', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO subjects ("Id", "Name", "Code", "Category", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000008', 'English Language', 'ENG', 'Core', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO subjects ("Id", "Name", "Code", "Category", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000009', 'Basic Science', 'SCI', 'Core', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

-- JSS 1 is flagged as a custom-subject-offering class but its class_subjects
-- row lists only Mathematics. Teacher Amara also holds a JSS 1 English
-- assignment that the custom offering does NOT list: this is the fictional
-- assignment/custom-offering mismatch case. The fixed assessment setup shows
-- teachers all of their current assignments (teacherAssignments.Distinct()),
-- so JSS 1 English still appears for Amara; the previous intersecting code
-- would have hidden it.
INSERT INTO class_groups ("Id", "CampusId", "AcademicLevelId", "Name", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "UsesCustomSubjectOffering")
VALUES ('a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000003', 'JSS 1', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_groups ("Id", "CampusId", "AcademicLevelId", "Name", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "UsesCustomSubjectOffering")
VALUES ('a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000002', 'a1000000-0000-4000-8000-000000000003', 'JSS 2', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001', FALSE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subjects ("Id", "ClassGroupId", "SubjectId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "IsActive")
VALUES ('a1000000-0000-4000-8000-000000000020', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', now(), now(), 'a1000000-0000-4000-8000-000000000001', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subjects ("Id", "ClassGroupId", "SubjectId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "IsActive")
VALUES ('a1000000-0000-4000-8000-000000000021', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', now(), now(), 'a1000000-0000-4000-8000-000000000001', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subjects ("Id", "ClassGroupId", "SubjectId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "IsActive")
VALUES ('a1000000-0000-4000-8000-000000000022', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000008', now(), now(), 'a1000000-0000-4000-8000-000000000001', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subjects ("Id", "ClassGroupId", "SubjectId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "IsActive")
VALUES ('a1000000-0000-4000-8000-000000000023', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000009', now(), now(), 'a1000000-0000-4000-8000-000000000001', TRUE)
ON CONFLICT ("Id") DO NOTHING;

-- Weekly period requirements mirror the seeded timetable exactly (no missing
-- or surplus lessons for the readiness view).
INSERT INTO class_subject_requirements ("Id", "AcademicSessionId", "ClassGroupId", "SubjectId", "PeriodsPerWeek", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000030', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 5, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subject_requirements ("Id", "AcademicSessionId", "ClassGroupId", "SubjectId", "PeriodsPerWeek", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000031', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000008', 2, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subject_requirements ("Id", "AcademicSessionId", "ClassGroupId", "SubjectId", "PeriodsPerWeek", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000032', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 5, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subject_requirements ("Id", "AcademicSessionId", "ClassGroupId", "SubjectId", "PeriodsPerWeek", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000033', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000008', 3, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO class_subject_requirements ("Id", "AcademicSessionId", "ClassGroupId", "SubjectId", "PeriodsPerWeek", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000034', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000009', 2, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

-- ---------------------------------------------------------------------------
-- Users, roles, permissions (mirrors SchoolBootstrapService + link-user flow)
-- ---------------------------------------------------------------------------
INSERT INTO users ("Id", "Email", "FirstName", "LastName", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "PasswordHash", "SecurityStamp")
VALUES ('a1000000-0000-4000-8000-000000000040', 'adaeze.nwosu@lumenheights.example', 'Adaeze', 'Nwosu', TRUE, now(), now(), 'AQABhqAAAAAQAAAAIKGhoaGhoaGhoaGhoaGhoaE3P7oCg95BA/vPvgzqW28CS7yf4qvVtWmGx7fAdZoBbA==', 'seed-stamp-admin')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO users ("Id", "Email", "FirstName", "LastName", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "PasswordHash", "SecurityStamp")
VALUES ('a1000000-0000-4000-8000-000000000041', 'amara.okonkwo@lumenheights.example', 'Amara', 'Okonkwo', TRUE, now(), now(), 'AQABhqAAAAAQAAAAILKysrKysrKysrKysrKysrJKyrG2/lBpYzdFKjyjjTwBEM+KouXiMydremMd2FbIDA==', 'seed-stamp-amara')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO users ("Id", "Email", "FirstName", "LastName", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "PasswordHash", "SecurityStamp")
VALUES ('a1000000-0000-4000-8000-000000000042', 'daniel.osei@lumenheights.example', 'Daniel', 'Osei', TRUE, now(), now(), 'AQABhqAAAAAQAAAAIMPDw8PDw8PDw8PDw8PDw8PnQYo2HO7dlHxMZTnZhhCQqnaePRnrRDJyzgDZewCpwQ==', 'seed-stamp-daniel')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO tenant_memberships ("Id", "UserId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000050', 'a1000000-0000-4000-8000-000000000040', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO tenant_memberships ("Id", "UserId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000051', 'a1000000-0000-4000-8000-000000000041', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO tenant_memberships ("Id", "UserId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000052', 'a1000000-0000-4000-8000-000000000042', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO roles ("Id", "Name", "Description", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000060', 'Administrator', 'Full school administrator', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO roles ("Id", "Name", "Description", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000061', 'Teacher', 'Teaching staff portal access', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO membership_roles ("Id", "MembershipId", "RoleId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000070', 'a1000000-0000-4000-8000-000000000050', 'a1000000-0000-4000-8000-000000000060', now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO membership_roles ("Id", "MembershipId", "RoleId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000071', 'a1000000-0000-4000-8000-000000000051', 'a1000000-0000-4000-8000-000000000061', now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO membership_roles ("Id", "MembershipId", "RoleId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000072', 'a1000000-0000-4000-8000-000000000052', 'a1000000-0000-4000-8000-000000000061', now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000101', 'students.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000102', 'students.create', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000103', 'students.update', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000104', 'staff.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000105', 'staff.create', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000106', 'staff.update', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000107', 'admissions.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000108', 'admissions.review', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000109', 'admissions.approve', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000110', 'academics.configure', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000111', 'academics.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000112', 'finance.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000113', 'finance.configure', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000114', 'finance.record_payment', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000115', 'inventory.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000116', 'inventory.receive', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000117', 'inventory.issue', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000118', 'inventory.adjust', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000119', 'communications.broadcast', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000120', 'users.manage', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000121', 'roles.manage', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000122', 'teacher.profile.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000123', 'teacher.classes.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000124', 'teacher.students.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000125', 'teacher.subjects.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO permissions ("Id", "Code", "Description", "CreatedAtUtc", "UpdatedAtUtc") VALUES ('a1000000-0000-4000-8000-000000000126', 'teacher.timetable.read', NULL, now(), now()) ON CONFLICT ("Id") DO NOTHING;

INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000201', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000101', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000202', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000102', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000203', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000103', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000204', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000104', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000205', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000105', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000206', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000106', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000207', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000107', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000208', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000108', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000209', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000109', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000210', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000110', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000211', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000111', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000212', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000112', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000213', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000113', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000214', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000114', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000215', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000115', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000216', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000116', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000217', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000117', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000218', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000118', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000219', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000119', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000220', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000120', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000221', 'a1000000-0000-4000-8000-000000000060', 'a1000000-0000-4000-8000-000000000121', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000222', 'a1000000-0000-4000-8000-000000000061', 'a1000000-0000-4000-8000-000000000122', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000223', 'a1000000-0000-4000-8000-000000000061', 'a1000000-0000-4000-8000-000000000123', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000224', 'a1000000-0000-4000-8000-000000000061', 'a1000000-0000-4000-8000-000000000124', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000225', 'a1000000-0000-4000-8000-000000000061', 'a1000000-0000-4000-8000-000000000125', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;
INSERT INTO role_permissions ("Id", "RoleId", "PermissionId", "CreatedAtUtc", "UpdatedAtUtc", "TenantId") VALUES ('a1000000-0000-4000-8000-000000000226', 'a1000000-0000-4000-8000-000000000061', 'a1000000-0000-4000-8000-000000000126', now(), now(), 'a1000000-0000-4000-8000-000000000001') ON CONFLICT ("Id") DO NOTHING;

-- ---------------------------------------------------------------------------
-- Staff (teacher accounts linked to users, as the link-user flow creates)
-- ---------------------------------------------------------------------------
INSERT INTO staff_members ("Id", "StaffNumber", "FirstName", "MiddleName", "LastName", "Gender", "DateOfBirth", "Email", "Phone", "Address", "EmploymentDate", "JobTitle", "Department", "EmploymentType", "IsTeachingStaff", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "UserId")
VALUES ('a1000000-0000-4000-8000-000000000080', 'TCH-1001', 'Amara', NULL, 'Okonkwo', 'Female', DATE '1990-04-12', 'amara.okonkwo@lumenheights.example', '+2348010000001', NULL, DATE '2026-09-01', 'Mathematics Teacher', 'Mathematics', 'Full-time', TRUE, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000041')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO staff_members ("Id", "StaffNumber", "FirstName", "MiddleName", "LastName", "Gender", "DateOfBirth", "Email", "Phone", "Address", "EmploymentDate", "JobTitle", "Department", "EmploymentType", "IsTeachingStaff", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "UserId")
VALUES ('a1000000-0000-4000-8000-000000000081', 'TCH-1002', 'Daniel', NULL, 'Osei', 'Male', DATE '1988-11-03', 'daniel.osei@lumenheights.example', '+2348010000002', NULL, DATE '2026-09-01', 'English Teacher', 'Languages', 'Full-time', TRUE, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001', 'a1000000-0000-4000-8000-000000000042')
ON CONFLICT ("Id") DO NOTHING;

-- ---------------------------------------------------------------------------
-- Teaching assignments (current session):
--   Amara (eligible for BOTH classes): JSS 1 Mathematics, JSS 1 English,
--     JSS 2 Mathematics.
--   Daniel (eligible for JSS 2 ONLY):   JSS 2 English, JSS 2 Science.
-- The JSS 1 English row is the assignment/custom-offering mismatch: JSS 1's
-- custom offering lists Mathematics only.
-- ---------------------------------------------------------------------------
INSERT INTO teaching_assignments ("Id", "StaffMemberId", "AcademicSessionId", "ClassGroupId", "SubjectId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000b0', 'a1000000-0000-4000-8000-000000000080', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO teaching_assignments ("Id", "StaffMemberId", "AcademicSessionId", "ClassGroupId", "SubjectId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000b1', 'a1000000-0000-4000-8000-000000000080', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO teaching_assignments ("Id", "StaffMemberId", "AcademicSessionId", "ClassGroupId", "SubjectId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000b2', 'a1000000-0000-4000-8000-000000000081', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000008', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO teaching_assignments ("Id", "StaffMemberId", "AcademicSessionId", "ClassGroupId", "SubjectId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000b3', 'a1000000-0000-4000-8000-000000000081', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000009', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO teaching_assignments ("Id", "StaffMemberId", "AcademicSessionId", "ClassGroupId", "SubjectId", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000b4', 'a1000000-0000-4000-8000-000000000080', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000008', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

-- ---------------------------------------------------------------------------
-- Students: two DISTINCT rosters (JSS 1 vs JSS 2)
-- ---------------------------------------------------------------------------
INSERT INTO students ("Id", "AdmissionNumber", "FirstName", "MiddleName", "LastName", "DateOfBirth", "Gender", "AdmissionDate", "Email", "Phone", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000090', 'LHA-2026-001', 'Ada', NULL, 'Obi', DATE '2014-05-12', 'Female', DATE '2026-09-01', NULL, NULL, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO students ("Id", "AdmissionNumber", "FirstName", "MiddleName", "LastName", "DateOfBirth", "Gender", "AdmissionDate", "Email", "Phone", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000091', 'LHA-2026-002', 'Chidi', NULL, 'Bello', DATE '2014-03-08', 'Male', DATE '2026-09-01', NULL, NULL, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO students ("Id", "AdmissionNumber", "FirstName", "MiddleName", "LastName", "DateOfBirth", "Gender", "AdmissionDate", "Email", "Phone", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000092', 'LHA-2026-003', 'Zainab', NULL, 'Yusuf', DATE '2014-09-21', 'Female', DATE '2026-09-01', NULL, NULL, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO students ("Id", "AdmissionNumber", "FirstName", "MiddleName", "LastName", "DateOfBirth", "Gender", "AdmissionDate", "Email", "Phone", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000093', 'LHA-2026-004', 'Bola', NULL, 'Adeyemi', DATE '2013-01-17', 'Female', DATE '2026-09-01', NULL, NULL, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO students ("Id", "AdmissionNumber", "FirstName", "MiddleName", "LastName", "DateOfBirth", "Gender", "AdmissionDate", "Email", "Phone", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000094', 'LHA-2026-005', 'Kofi', NULL, 'Mensah', DATE '2013-06-30', 'Male', DATE '2026-09-01', NULL, NULL, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO students ("Id", "AdmissionNumber", "FirstName", "MiddleName", "LastName", "DateOfBirth", "Gender", "AdmissionDate", "Email", "Phone", "Status", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-000000000095', 'LHA-2026-006', 'Emeka', NULL, 'Chukwu', DATE '2013-11-02', 'Male', DATE '2026-09-01', NULL, NULL, 'Active', TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO student_enrollments ("Id", "StudentId", "AcademicSessionId", "AcademicLevelId", "ClassGroupId", "EnrollmentDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000a0', 'a1000000-0000-4000-8000-000000000090', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000010', DATE '2026-09-01', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO student_enrollments ("Id", "StudentId", "AcademicSessionId", "AcademicLevelId", "ClassGroupId", "EnrollmentDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000a1', 'a1000000-0000-4000-8000-000000000091', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000010', DATE '2026-09-01', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO student_enrollments ("Id", "StudentId", "AcademicSessionId", "AcademicLevelId", "ClassGroupId", "EnrollmentDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000a2', 'a1000000-0000-4000-8000-000000000092', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000010', DATE '2026-09-01', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO student_enrollments ("Id", "StudentId", "AcademicSessionId", "AcademicLevelId", "ClassGroupId", "EnrollmentDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000a3', 'a1000000-0000-4000-8000-000000000093', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000011', DATE '2026-09-01', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO student_enrollments ("Id", "StudentId", "AcademicSessionId", "AcademicLevelId", "ClassGroupId", "EnrollmentDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000a4', 'a1000000-0000-4000-8000-000000000094', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000011', DATE '2026-09-01', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO student_enrollments ("Id", "StudentId", "AcademicSessionId", "AcademicLevelId", "ClassGroupId", "EnrollmentDate", "IsCurrent", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000a5', 'a1000000-0000-4000-8000-000000000095', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000003', 'a1000000-0000-4000-8000-000000000011', DATE '2026-09-01', TRUE, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

-- ---------------------------------------------------------------------------
-- Active timetable (version 1) for First Term; DayOfWeek 1=Monday..5=Friday.
-- No staff member is double-booked; every (class, day, period) is unique.
-- ---------------------------------------------------------------------------
INSERT INTO generated_timetables ("Id", "AcademicSessionId", "AcademicTermId", "GeneratedAtUtc", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "VersionNumber", "IsActive", "ActivatedAtUtc", "SupersededAtUtc")
VALUES ('a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000005', now(), now(), now(), 'a1000000-0000-4000-8000-000000000001', 1, TRUE, now(), NULL)
ON CONFLICT ("Id") DO NOTHING;

-- JSS 1 Mathematics (Amara): Mon-Fri period 1
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d0', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 1, 1, TIME '08:00:00', TIME '08:40:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d1', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 2, 1, TIME '08:00:00', TIME '08:40:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d2', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 3, 1, TIME '08:00:00', TIME '08:40:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d3', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 4, 1, TIME '08:00:00', TIME '08:40:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d4', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 5, 1, TIME '08:00:00', TIME '08:40:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
-- JSS 1 English (Amara, the mismatched assignment): Mon + Thu period 4
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d5', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000080', 1, 4, TIME '10:30:00', TIME '11:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d6', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000080', 4, 4, TIME '10:30:00', TIME '11:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
-- JSS 2 Mathematics (Amara): Mon-Fri period 2
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d7', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 1, 2, TIME '08:45:00', TIME '09:25:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d8', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 2, 2, TIME '08:45:00', TIME '09:25:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000d9', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 3, 2, TIME '08:45:00', TIME '09:25:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000da', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 4, 2, TIME '08:45:00', TIME '09:25:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000db', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 'a1000000-0000-4000-8000-000000000080', 5, 2, TIME '08:45:00', TIME '09:25:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
-- JSS 2 English (Daniel): Mon/Wed/Fri period 3
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000dc', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000081', 1, 3, TIME '09:30:00', TIME '10:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000dd', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000081', 3, 3, TIME '09:30:00', TIME '10:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000de', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000008', 'a1000000-0000-4000-8000-000000000081', 5, 3, TIME '09:30:00', TIME '10:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
-- JSS 2 Basic Science (Daniel): Tue + Thu period 4
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000df', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000009', 'a1000000-0000-4000-8000-000000000081', 2, 4, TIME '10:30:00', TIME '11:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;
INSERT INTO generated_timetable_entries ("Id", "GeneratedTimetableId", "ClassGroupId", "SubjectId", "StaffMemberId", "DayOfWeek", "PeriodNumber", "StartTime", "EndTime", "CreatedAtUtc", "UpdatedAtUtc", "TenantId", "ParallelSubjectGroupId", "ParallelOccurrenceId") VALUES ('a1000000-0000-4000-8000-0000000000e0', 'a1000000-0000-4000-8000-0000000000c0', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000009', 'a1000000-0000-4000-8000-000000000081', 4, 4, TIME '10:30:00', TIME '11:10:00', now(), now(), 'a1000000-0000-4000-8000-000000000001', NULL, NULL) ON CONFLICT ("Id") DO NOTHING;

-- ---------------------------------------------------------------------------
-- Assessment setup for the grade editor (one Mathematics quiz per class)
-- ---------------------------------------------------------------------------
INSERT INTO academic_assessments ("Id", "AcademicSessionId", "AcademicTermId", "ClassGroupId", "SubjectId", "Type", "Title", "MaximumScore", "WeightPercentage", "SortOrder", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000f0', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000005', 'a1000000-0000-4000-8000-000000000010', 'a1000000-0000-4000-8000-000000000007', 'Test', 'First Term Mathematics Quiz', 20.00, 10.00, 1, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO academic_assessments ("Id", "AcademicSessionId", "AcademicTermId", "ClassGroupId", "SubjectId", "Type", "Title", "MaximumScore", "WeightPercentage", "SortOrder", "IsActive", "CreatedAtUtc", "UpdatedAtUtc", "TenantId")
VALUES ('a1000000-0000-4000-8000-0000000000f1', 'a1000000-0000-4000-8000-000000000004', 'a1000000-0000-4000-8000-000000000005', 'a1000000-0000-4000-8000-000000000011', 'a1000000-0000-4000-8000-000000000007', 'Test', 'First Term Mathematics Quiz', 20.00, 10.00, 1, TRUE, now(), now(), 'a1000000-0000-4000-8000-000000000001')
ON CONFLICT ("Id") DO NOTHING;
