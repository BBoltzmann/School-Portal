CREATE TABLE IF NOT EXISTS "__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL,
    CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId")
);

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831103556_InitialPlatformFoundation') THEN
    CREATE TABLE tenants (
        "Id" uuid NOT NULL,
        "Name" character varying(200) NOT NULL,
        "Slug" character varying(100) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_tenants" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831103556_InitialPlatformFoundation') THEN
    CREATE TABLE campuses (
        "Id" uuid NOT NULL,
        "Name" character varying(200) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_campuses" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_campuses_tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES tenants ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831103556_InitialPlatformFoundation') THEN
    CREATE UNIQUE INDEX "IX_campuses_TenantId_Name" ON campuses ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831103556_InitialPlatformFoundation') THEN
    CREATE UNIQUE INDEX "IX_tenants_Slug" ON tenants ("Slug");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831103556_InitialPlatformFoundation') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831103556_InitialPlatformFoundation', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE audit_logs (
        "Id" uuid NOT NULL,
        "UserId" uuid,
        "Action" character varying(150) NOT NULL,
        "EntityType" character varying(150) NOT NULL,
        "EntityId" uuid,
        "OldValuesJson" jsonb,
        "NewValuesJson" jsonb,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_audit_logs" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE permissions (
        "Id" uuid NOT NULL,
        "Code" character varying(150) NOT NULL,
        "Description" character varying(500),
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_permissions" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE roles (
        "Id" uuid NOT NULL,
        "Name" character varying(100) NOT NULL,
        "Description" character varying(500),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_roles" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_roles_tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES tenants ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE users (
        "Id" uuid NOT NULL,
        "Email" character varying(320) NOT NULL,
        "FirstName" character varying(100) NOT NULL,
        "LastName" character varying(100) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_users" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE role_permissions (
        "Id" uuid NOT NULL,
        "RoleId" uuid NOT NULL,
        "PermissionId" uuid NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_role_permissions" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_role_permissions_permissions_PermissionId" FOREIGN KEY ("PermissionId") REFERENCES permissions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_role_permissions_roles_RoleId" FOREIGN KEY ("RoleId") REFERENCES roles ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE tenant_memberships (
        "Id" uuid NOT NULL,
        "UserId" uuid NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_tenant_memberships" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_tenant_memberships_tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES tenants ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_tenant_memberships_users_UserId" FOREIGN KEY ("UserId") REFERENCES users ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE TABLE membership_roles (
        "Id" uuid NOT NULL,
        "MembershipId" uuid NOT NULL,
        "RoleId" uuid NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_membership_roles" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_membership_roles_roles_RoleId" FOREIGN KEY ("RoleId") REFERENCES roles ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_membership_roles_tenant_memberships_MembershipId" FOREIGN KEY ("MembershipId") REFERENCES tenant_memberships ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_audit_logs_TenantId_CreatedAtUtc" ON audit_logs ("TenantId", "CreatedAtUtc");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_audit_logs_TenantId_EntityType_EntityId" ON audit_logs ("TenantId", "EntityType", "EntityId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_membership_roles_MembershipId" ON membership_roles ("MembershipId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_membership_roles_RoleId" ON membership_roles ("RoleId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE UNIQUE INDEX "IX_membership_roles_TenantId_MembershipId_RoleId" ON membership_roles ("TenantId", "MembershipId", "RoleId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE UNIQUE INDEX "IX_permissions_Code" ON permissions ("Code");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_role_permissions_PermissionId" ON role_permissions ("PermissionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_role_permissions_RoleId" ON role_permissions ("RoleId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE UNIQUE INDEX "IX_role_permissions_TenantId_RoleId_PermissionId" ON role_permissions ("TenantId", "RoleId", "PermissionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE UNIQUE INDEX "IX_roles_TenantId_Name" ON roles ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE UNIQUE INDEX "IX_tenant_memberships_TenantId_UserId" ON tenant_memberships ("TenantId", "UserId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE INDEX "IX_tenant_memberships_UserId" ON tenant_memberships ("UserId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    CREATE UNIQUE INDEX "IX_users_Email" ON users ("Email");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831105852_AddIdentityAndAuthorizationFoundation') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831105852_AddIdentityAndAuthorizationFoundation', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831120843_AddUserAuthenticationFields') THEN
    ALTER TABLE users ADD "PasswordHash" character varying(500);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831120843_AddUserAuthenticationFields') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831120843_AddUserAuthenticationFields', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE TABLE academic_levels (
        "Id" uuid NOT NULL,
        "Name" character varying(100) NOT NULL,
        "Category" character varying(100) NOT NULL,
        "SortOrder" integer NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_academic_levels" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE TABLE academic_sessions (
        "Id" uuid NOT NULL,
        "Name" character varying(50) NOT NULL,
        "StartDate" date NOT NULL,
        "EndDate" date NOT NULL,
        "IsCurrent" boolean NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_academic_sessions" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE TABLE subjects (
        "Id" uuid NOT NULL,
        "Name" character varying(150) NOT NULL,
        "Code" character varying(50) NOT NULL,
        "Category" character varying(100) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_subjects" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE TABLE class_groups (
        "Id" uuid NOT NULL,
        "CampusId" uuid NOT NULL,
        "AcademicLevelId" uuid NOT NULL,
        "Name" character varying(100) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_class_groups" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_class_groups_academic_levels_AcademicLevelId" FOREIGN KEY ("AcademicLevelId") REFERENCES academic_levels ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_class_groups_campuses_CampusId" FOREIGN KEY ("CampusId") REFERENCES campuses ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE TABLE academic_terms (
        "Id" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "Name" character varying(50) NOT NULL,
        "StartDate" date NOT NULL,
        "EndDate" date NOT NULL,
        "SortOrder" integer NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_academic_terms" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_academic_terms_academic_sessions_AcademicSessionId" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE UNIQUE INDEX "IX_academic_levels_TenantId_Name" ON academic_levels ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE UNIQUE INDEX "IX_academic_sessions_TenantId_Name" ON academic_sessions ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE INDEX "IX_academic_terms_AcademicSessionId" ON academic_terms ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE UNIQUE INDEX "IX_academic_terms_TenantId_AcademicSessionId_Name" ON academic_terms ("TenantId", "AcademicSessionId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE INDEX "IX_class_groups_AcademicLevelId" ON class_groups ("AcademicLevelId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE INDEX "IX_class_groups_CampusId" ON class_groups ("CampusId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE UNIQUE INDEX "IX_class_groups_TenantId_CampusId_Name" ON class_groups ("TenantId", "CampusId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE UNIQUE INDEX "IX_subjects_TenantId_Code" ON subjects ("TenantId", "Code");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    CREATE UNIQUE INDEX "IX_subjects_TenantId_Name" ON subjects ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831164358_AddAcademicCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831164358_AddAcademicCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE TABLE students (
        "Id" uuid NOT NULL,
        "AdmissionNumber" character varying(50) NOT NULL,
        "FirstName" character varying(100) NOT NULL,
        "MiddleName" character varying(100),
        "LastName" character varying(100) NOT NULL,
        "DateOfBirth" date NOT NULL,
        "Gender" character varying(30) NOT NULL,
        "AdmissionDate" date NOT NULL,
        "Email" character varying(200),
        "Phone" character varying(50),
        "Status" character varying(50) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_students" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE TABLE student_enrollments (
        "Id" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicLevelId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "EnrollmentDate" date NOT NULL,
        "IsCurrent" boolean NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_student_enrollments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_student_enrollments_academic_levels_AcademicLevelId" FOREIGN KEY ("AcademicLevelId") REFERENCES academic_levels ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_enrollments_academic_sessions_AcademicSessionId" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_enrollments_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_enrollments_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE INDEX "IX_student_enrollments_AcademicLevelId" ON student_enrollments ("AcademicLevelId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE INDEX "IX_student_enrollments_AcademicSessionId" ON student_enrollments ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE INDEX "IX_student_enrollments_ClassGroupId" ON student_enrollments ("ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE INDEX "IX_student_enrollments_StudentId" ON student_enrollments ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE INDEX "IX_student_enrollments_TenantId_AcademicSessionId_ClassGroupId" ON student_enrollments ("TenantId", "AcademicSessionId", "ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE UNIQUE INDEX "IX_student_enrollments_TenantId_StudentId_AcademicSessionId" ON student_enrollments ("TenantId", "StudentId", "AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE UNIQUE INDEX "IX_students_TenantId_AdmissionNumber" ON students ("TenantId", "AdmissionNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    CREATE INDEX "IX_students_TenantId_LastName_FirstName" ON students ("TenantId", "LastName", "FirstName");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831191126_AddStudentCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831191126_AddStudentCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE TABLE guardians (
        "Id" uuid NOT NULL,
        "FirstName" character varying(100) NOT NULL,
        "MiddleName" character varying(100),
        "LastName" character varying(100) NOT NULL,
        "Email" character varying(200),
        "Phone" character varying(50) NOT NULL,
        "AlternatePhone" character varying(50),
        "Occupation" character varying(150),
        "Address" character varying(500),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_guardians" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE TABLE student_guardians (
        "Id" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "GuardianId" uuid NOT NULL,
        "Relationship" character varying(50) NOT NULL,
        "IsPrimaryContact" boolean NOT NULL,
        "IsEmergencyContact" boolean NOT NULL,
        "CanPickUpStudent" boolean NOT NULL,
        "LivesWithStudent" boolean NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_student_guardians" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_student_guardians_guardians_GuardianId" FOREIGN KEY ("GuardianId") REFERENCES guardians ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_guardians_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE INDEX "IX_guardians_TenantId_Email" ON guardians ("TenantId", "Email");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE INDEX "IX_guardians_TenantId_Phone" ON guardians ("TenantId", "Phone");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE INDEX "IX_student_guardians_GuardianId" ON student_guardians ("GuardianId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE INDEX "IX_student_guardians_StudentId" ON student_guardians ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE UNIQUE INDEX "IX_student_guardians_TenantId_StudentId_GuardianId" ON student_guardians ("TenantId", "StudentId", "GuardianId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    CREATE INDEX "IX_student_guardians_TenantId_StudentId_IsPrimaryContact" ON student_guardians ("TenantId", "StudentId", "IsPrimaryContact");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831193756_AddStudentGuardians') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831193756_AddStudentGuardians', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE TABLE admission_applications (
        "Id" uuid NOT NULL,
        "ApplicationNumber" character varying(50) NOT NULL,
        "FirstName" character varying(100) NOT NULL,
        "MiddleName" character varying(100),
        "LastName" character varying(100) NOT NULL,
        "DateOfBirth" date NOT NULL,
        "Gender" character varying(30) NOT NULL,
        "Email" character varying(200),
        "Phone" character varying(50),
        "AcademicSessionId" uuid NOT NULL,
        "AcademicLevelId" uuid NOT NULL,
        "Status" character varying(50) NOT NULL,
        "SubmittedAtUtc" timestamp with time zone NOT NULL,
        "ReviewedAtUtc" timestamp with time zone,
        "DecisionAtUtc" timestamp with time zone,
        "DecisionNote" character varying(1000),
        "ApprovedStudentId" uuid,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_admission_applications" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_admission_applications_academic_levels_AcademicLevelId" FOREIGN KEY ("AcademicLevelId") REFERENCES academic_levels ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_admission_applications_academic_sessions_AcademicSessionId" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_admission_applications_students_ApprovedStudentId" FOREIGN KEY ("ApprovedStudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE INDEX "IX_admission_applications_AcademicLevelId" ON admission_applications ("AcademicLevelId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE INDEX "IX_admission_applications_AcademicSessionId" ON admission_applications ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE INDEX "IX_admission_applications_ApprovedStudentId" ON admission_applications ("ApprovedStudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE INDEX "IX_admission_applications_TenantId_AcademicSessionId_AcademicL~" ON admission_applications ("TenantId", "AcademicSessionId", "AcademicLevelId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE UNIQUE INDEX "IX_admission_applications_TenantId_ApplicationNumber" ON admission_applications ("TenantId", "ApplicationNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    CREATE INDEX "IX_admission_applications_TenantId_Status" ON admission_applications ("TenantId", "Status");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831212034_AddAdmissionsCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831212034_AddAdmissionsCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "GuardianHomeAddress" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "GuardianName" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "GuardianOccupation" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "GuardianOfficeAddress" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "GuardianPhone" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "PresentClass" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "PreviousSchoolName" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    ALTER TABLE admission_applications ADD "Religion" text;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831213855_ExpandAdmissionApplication') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831213855_ExpandAdmissionApplication', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831214855_AddAdmissionDocuments') THEN
    CREATE TABLE admission_documents (
        "Id" uuid NOT NULL,
        "AdmissionApplicationId" uuid NOT NULL,
        "DocumentType" character varying(100) NOT NULL,
        "OriginalFileName" character varying(255) NOT NULL,
        "StoredFileName" character varying(255) NOT NULL,
        "ContentType" character varying(150) NOT NULL,
        "FileSize" bigint NOT NULL,
        "StoragePath" character varying(1000) NOT NULL,
        "UploadedAtUtc" timestamp with time zone NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_admission_documents" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_admission_documents_admission_applications_AdmissionApplica~" FOREIGN KEY ("AdmissionApplicationId") REFERENCES admission_applications ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831214855_AddAdmissionDocuments') THEN
    CREATE INDEX "IX_admission_documents_AdmissionApplicationId" ON admission_documents ("AdmissionApplicationId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831214855_AddAdmissionDocuments') THEN
    CREATE INDEX "IX_admission_documents_TenantId_AdmissionApplicationId_Documen~" ON admission_documents ("TenantId", "AdmissionApplicationId", "DocumentType");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831214855_AddAdmissionDocuments') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831214855_AddAdmissionDocuments', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831215818_AddStaffCore') THEN
    CREATE TABLE staff_members (
        "Id" uuid NOT NULL,
        "StaffNumber" character varying(50) NOT NULL,
        "FirstName" character varying(100) NOT NULL,
        "MiddleName" character varying(100),
        "LastName" character varying(100) NOT NULL,
        "Gender" character varying(30) NOT NULL,
        "DateOfBirth" date,
        "Email" character varying(200),
        "Phone" character varying(50) NOT NULL,
        "Address" character varying(500),
        "EmploymentDate" date NOT NULL,
        "JobTitle" character varying(150) NOT NULL,
        "Department" character varying(150),
        "EmploymentType" character varying(50) NOT NULL,
        "IsTeachingStaff" boolean NOT NULL,
        "Status" character varying(50) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_staff_members" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831215818_AddStaffCore') THEN
    CREATE INDEX "IX_staff_members_TenantId_Department" ON staff_members ("TenantId", "Department");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831215818_AddStaffCore') THEN
    CREATE INDEX "IX_staff_members_TenantId_IsTeachingStaff_IsActive" ON staff_members ("TenantId", "IsTeachingStaff", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831215818_AddStaffCore') THEN
    CREATE UNIQUE INDEX "IX_staff_members_TenantId_StaffNumber" ON staff_members ("TenantId", "StaffNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831215818_AddStaffCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831215818_AddStaffCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831220916_AddStaffAvailability') THEN
    CREATE TABLE staff_availability (
        "Id" uuid NOT NULL,
        "StaffMemberId" uuid NOT NULL,
        "DayOfWeek" integer NOT NULL,
        "StartTime" time NOT NULL,
        "EndTime" time NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_staff_availability" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_staff_availability_staff_members_StaffMemberId" FOREIGN KEY ("StaffMemberId") REFERENCES staff_members ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831220916_AddStaffAvailability') THEN
    CREATE INDEX "IX_staff_availability_StaffMemberId" ON staff_availability ("StaffMemberId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831220916_AddStaffAvailability') THEN
    CREATE INDEX "IX_staff_availability_TenantId_IsActive" ON staff_availability ("TenantId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831220916_AddStaffAvailability') THEN
    CREATE UNIQUE INDEX "IX_staff_availability_TenantId_StaffMemberId_DayOfWeek" ON staff_availability ("TenantId", "StaffMemberId", "DayOfWeek");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831220916_AddStaffAvailability') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831220916_AddStaffAvailability', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE TABLE teaching_assignments (
        "Id" uuid NOT NULL,
        "StaffMemberId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "SubjectId" uuid NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_teaching_assignments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_teaching_assignments_academic_sessions_AcademicSessionId" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_teaching_assignments_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_teaching_assignments_staff_members_StaffMemberId" FOREIGN KEY ("StaffMemberId") REFERENCES staff_members ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_teaching_assignments_subjects_SubjectId" FOREIGN KEY ("SubjectId") REFERENCES subjects ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE INDEX "IX_teaching_assignments_AcademicSessionId" ON teaching_assignments ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE INDEX "IX_teaching_assignments_ClassGroupId" ON teaching_assignments ("ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE INDEX "IX_teaching_assignments_StaffMemberId" ON teaching_assignments ("StaffMemberId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE INDEX "IX_teaching_assignments_SubjectId" ON teaching_assignments ("SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE INDEX "IX_teaching_assignments_TenantId_AcademicSessionId_ClassGroupI~" ON teaching_assignments ("TenantId", "AcademicSessionId", "ClassGroupId", "SubjectId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE UNIQUE INDEX "IX_teaching_assignments_TenantId_StaffMemberId_AcademicSession~" ON teaching_assignments ("TenantId", "StaffMemberId", "AcademicSessionId", "ClassGroupId", "SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    CREATE INDEX "IX_teaching_assignments_TenantId_StaffMemberId_IsActive" ON teaching_assignments ("TenantId", "StaffMemberId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831221709_AddTeachingAssignments') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831221709_AddTeachingAssignments', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE TABLE class_subject_requirements (
        "Id" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "SubjectId" uuid NOT NULL,
        "PeriodsPerWeek" integer NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_class_subject_requirements" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_class_subject_requirements_academic_sessions_AcademicSessio~" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_class_subject_requirements_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_class_subject_requirements_subjects_SubjectId" FOREIGN KEY ("SubjectId") REFERENCES subjects ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE TABLE timetable_settings (
        "Id" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "PeriodDurationMinutes" integer NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_timetable_settings" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_timetable_settings_academic_sessions_AcademicSessionId" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE TABLE timetable_days (
        "Id" uuid NOT NULL,
        "TimetableSettingsId" uuid NOT NULL,
        "DayOfWeek" integer NOT NULL,
        "StartTime" time NOT NULL,
        "EndTime" time NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_timetable_days" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_timetable_days_timetable_settings_TimetableSettingsId" FOREIGN KEY ("TimetableSettingsId") REFERENCES timetable_settings ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE TABLE timetable_non_teaching_blocks (
        "Id" uuid NOT NULL,
        "TimetableDayId" uuid NOT NULL,
        "Name" character varying(100) NOT NULL,
        "StartTime" time NOT NULL,
        "EndTime" time NOT NULL,
        "SortOrder" integer NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_timetable_non_teaching_blocks" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_timetable_non_teaching_blocks_timetable_days_TimetableDayId" FOREIGN KEY ("TimetableDayId") REFERENCES timetable_days ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_class_subject_requirements_AcademicSessionId" ON class_subject_requirements ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_class_subject_requirements_ClassGroupId" ON class_subject_requirements ("ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_class_subject_requirements_SubjectId" ON class_subject_requirements ("SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE UNIQUE INDEX "IX_class_subject_requirements_TenantId_AcademicSessionId_Clas~1" ON class_subject_requirements ("TenantId", "AcademicSessionId", "ClassGroupId", "SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_class_subject_requirements_TenantId_AcademicSessionId_Class~" ON class_subject_requirements ("TenantId", "AcademicSessionId", "ClassGroupId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE UNIQUE INDEX "IX_timetable_days_TenantId_TimetableSettingsId_DayOfWeek" ON timetable_days ("TenantId", "TimetableSettingsId", "DayOfWeek");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_timetable_days_TimetableSettingsId" ON timetable_days ("TimetableSettingsId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_timetable_non_teaching_blocks_TenantId_TimetableDayId_IsAct~" ON timetable_non_teaching_blocks ("TenantId", "TimetableDayId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_timetable_non_teaching_blocks_TimetableDayId" ON timetable_non_teaching_blocks ("TimetableDayId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE INDEX "IX_timetable_settings_AcademicSessionId" ON timetable_settings ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    CREATE UNIQUE INDEX "IX_timetable_settings_TenantId_AcademicSessionId" ON timetable_settings ("TenantId", "AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260831223039_AddTimetablePlanningCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260831223039_AddTimetablePlanningCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE TABLE generated_timetables (
        "Id" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid NOT NULL,
        "GeneratedAtUtc" timestamp with time zone NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_generated_timetables" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE TABLE generated_timetable_entries (
        "Id" uuid NOT NULL,
        "GeneratedTimetableId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "SubjectId" uuid NOT NULL,
        "StaffMemberId" uuid NOT NULL,
        "DayOfWeek" integer NOT NULL,
        "PeriodNumber" integer NOT NULL,
        "StartTime" time NOT NULL,
        "EndTime" time NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_generated_timetable_entries" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_generated_timetable_entries_generated_timetables_GeneratedT~" FOREIGN KEY ("GeneratedTimetableId") REFERENCES generated_timetables ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE INDEX "IX_generated_timetable_entries_GeneratedTimetableId" ON generated_timetable_entries ("GeneratedTimetableId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE UNIQUE INDEX "IX_generated_timetable_entries_TenantId_GeneratedTimetableId_C~" ON generated_timetable_entries ("TenantId", "GeneratedTimetableId", "ClassGroupId", "DayOfWeek", "PeriodNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE UNIQUE INDEX "IX_generated_timetable_entries_TenantId_GeneratedTimetableId_S~" ON generated_timetable_entries ("TenantId", "GeneratedTimetableId", "StaffMemberId", "DayOfWeek", "PeriodNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE INDEX "IX_generated_timetables_TenantId_AcademicSessionId" ON generated_timetables ("TenantId", "AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    CREATE UNIQUE INDEX "IX_generated_timetables_TenantId_AcademicTermId" ON generated_timetables ("TenantId", "AcademicTermId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904174157_AddGeneratedTimetables') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260904174157_AddGeneratedTimetables', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE TABLE academic_assessments (
        "Id" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "SubjectId" uuid NOT NULL,
        "Type" character varying(50) NOT NULL,
        "Title" character varying(200) NOT NULL,
        "MaximumScore" numeric(10,2) NOT NULL,
        "WeightPercentage" numeric(6,2) NOT NULL,
        "SortOrder" integer NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_academic_assessments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_academic_assessments_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_academic_assessments_subjects_SubjectId" FOREIGN KEY ("SubjectId") REFERENCES subjects ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE TABLE academic_assessment_scores (
        "Id" uuid NOT NULL,
        "AcademicAssessmentId" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "RawScore" numeric(10,2) NOT NULL,
        "UpdatedAtUtc" timestamp with time zone NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_academic_assessment_scores" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_academic_assessment_scores_academic_assessments_AcademicAss~" FOREIGN KEY ("AcademicAssessmentId") REFERENCES academic_assessments ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE INDEX "IX_academic_assessment_scores_AcademicAssessmentId" ON academic_assessment_scores ("AcademicAssessmentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE UNIQUE INDEX "IX_academic_assessment_scores_TenantId_AcademicAssessmentId_St~" ON academic_assessment_scores ("TenantId", "AcademicAssessmentId", "StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE INDEX "IX_academic_assessments_ClassGroupId" ON academic_assessments ("ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE INDEX "IX_academic_assessments_SubjectId" ON academic_assessments ("SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    CREATE INDEX "IX_academic_assessments_TenantId_AcademicTermId_ClassGroupId_S~" ON academic_assessments ("TenantId", "AcademicTermId", "ClassGroupId", "SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904180647_AddAcademicAssessments') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260904180647_AddAcademicAssessments', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_categories (
        "Id" uuid NOT NULL,
        "Name" character varying(150) NOT NULL,
        "Description" character varying(500),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_categories" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_lists (
        "Id" uuid NOT NULL,
        "Name" character varying(200) NOT NULL,
        "ListType" character varying(100) NOT NULL,
        "AudienceType" character varying(50) NOT NULL,
        "AudienceId" uuid,
        "AcademicSessionId" uuid,
        "AcademicTermId" uuid,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_lists" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_locations (
        "Id" uuid NOT NULL,
        "Name" character varying(150) NOT NULL,
        "Code" character varying(50),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_locations" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_items (
        "Id" uuid NOT NULL,
        "CategoryId" uuid NOT NULL,
        "Name" character varying(200) NOT NULL,
        "Unit" character varying(50) NOT NULL,
        "Description" character varying(500),
        "TrackVariants" boolean NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_items" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_inventory_items_inventory_categories_CategoryId" FOREIGN KEY ("CategoryId") REFERENCES inventory_categories ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_item_variants (
        "Id" uuid NOT NULL,
        "InventoryItemId" uuid NOT NULL,
        "Name" character varying(150) NOT NULL,
        "Sku" character varying(100),
        "ReorderLevel" numeric(18,3) NOT NULL,
        "CostPrice" numeric(18,2),
        "SellingPrice" numeric(18,2),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_item_variants" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_inventory_item_variants_inventory_items_InventoryItemId" FOREIGN KEY ("InventoryItemId") REFERENCES inventory_items ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_list_items (
        "Id" uuid NOT NULL,
        "InventoryListId" uuid NOT NULL,
        "InventoryItemVariantId" uuid NOT NULL,
        "QuantityPerRecipient" numeric(18,3) NOT NULL,
        "IsRequired" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_list_items" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_inventory_list_items_inventory_item_variants_InventoryItemV~" FOREIGN KEY ("InventoryItemVariantId") REFERENCES inventory_item_variants ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_inventory_list_items_inventory_lists_InventoryListId" FOREIGN KEY ("InventoryListId") REFERENCES inventory_lists ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_stock_balances (
        "Id" uuid NOT NULL,
        "InventoryItemVariantId" uuid NOT NULL,
        "InventoryLocationId" uuid NOT NULL,
        "Quantity" numeric(18,3) NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_stock_balances" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_inventory_stock_balances_inventory_item_variants_InventoryI~" FOREIGN KEY ("InventoryItemVariantId") REFERENCES inventory_item_variants ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_inventory_stock_balances_inventory_locations_InventoryLocat~" FOREIGN KEY ("InventoryLocationId") REFERENCES inventory_locations ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE TABLE inventory_transactions (
        "Id" uuid NOT NULL,
        "InventoryItemVariantId" uuid NOT NULL,
        "Type" character varying(50) NOT NULL,
        "Quantity" numeric(18,3) NOT NULL,
        "FromLocationId" uuid,
        "ToLocationId" uuid,
        "RecipientType" character varying(50),
        "RecipientId" uuid,
        "RecipientName" character varying(250),
        "UnitPrice" numeric(18,2),
        "InventoryListId" uuid,
        "InventoryListItemId" uuid,
        "Notes" character varying(500),
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_inventory_transactions" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_inventory_transactions_inventory_item_variants_InventoryIte~" FOREIGN KEY ("InventoryItemVariantId") REFERENCES inventory_item_variants ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE UNIQUE INDEX "IX_inventory_categories_TenantId_Name" ON inventory_categories ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_item_variants_InventoryItemId" ON inventory_item_variants ("InventoryItemId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE UNIQUE INDEX "IX_inventory_item_variants_TenantId_Sku" ON inventory_item_variants ("TenantId", "Sku");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_items_CategoryId" ON inventory_items ("CategoryId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_list_items_InventoryItemVariantId" ON inventory_list_items ("InventoryItemVariantId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_list_items_InventoryListId" ON inventory_list_items ("InventoryListId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE UNIQUE INDEX "IX_inventory_list_items_TenantId_InventoryListId_InventoryItem~" ON inventory_list_items ("TenantId", "InventoryListId", "InventoryItemVariantId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE UNIQUE INDEX "IX_inventory_locations_TenantId_Name" ON inventory_locations ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_stock_balances_InventoryItemVariantId" ON inventory_stock_balances ("InventoryItemVariantId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_stock_balances_InventoryLocationId" ON inventory_stock_balances ("InventoryLocationId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE UNIQUE INDEX "IX_inventory_stock_balances_TenantId_InventoryItemVariantId_In~" ON inventory_stock_balances ("TenantId", "InventoryItemVariantId", "InventoryLocationId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_transactions_InventoryItemVariantId" ON inventory_transactions ("InventoryItemVariantId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    CREATE INDEX "IX_inventory_transactions_TenantId_CreatedAtUtc" ON inventory_transactions ("TenantId", "CreatedAtUtc");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260904183716_ExpandInventoryCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260904183716_ExpandInventoryCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE TABLE fee_items (
        "Id" uuid NOT NULL,
        "Name" character varying(150) NOT NULL,
        "Code" character varying(50),
        "Description" character varying(500),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_fee_items" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE TABLE fee_payments (
        "Id" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid NOT NULL,
        "Amount" numeric(18,2) NOT NULL,
        "PaymentMethod" character varying(50) NOT NULL,
        "ReceiptNumber" character varying(100) NOT NULL,
        "Reference" character varying(150),
        "Notes" character varying(500),
        "IsReversed" boolean NOT NULL,
        "ReversedAtUtc" timestamp with time zone,
        "ReversalReason" character varying(500),
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_fee_payments" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE TABLE fee_structures (
        "Id" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid NOT NULL,
        "Name" character varying(200) NOT NULL,
        "AudienceType" character varying(50) NOT NULL,
        "AudienceId" uuid,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_fee_structures" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE TABLE student_fee_charges (
        "Id" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid NOT NULL,
        "FeeItemId" uuid NOT NULL,
        "FeeStructureId" uuid,
        "FeeStructureLineId" uuid,
        "Description" character varying(250) NOT NULL,
        "Amount" numeric(18,2) NOT NULL,
        "AmountPaid" numeric(18,2) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_student_fee_charges" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_student_fee_charges_fee_items_FeeItemId" FOREIGN KEY ("FeeItemId") REFERENCES fee_items ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_fee_charges_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE TABLE fee_structure_lines (
        "Id" uuid NOT NULL,
        "FeeStructureId" uuid NOT NULL,
        "FeeItemId" uuid NOT NULL,
        "Amount" numeric(18,2) NOT NULL,
        "IsRequired" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_fee_structure_lines" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_fee_structure_lines_fee_items_FeeItemId" FOREIGN KEY ("FeeItemId") REFERENCES fee_items ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_fee_structure_lines_fee_structures_FeeStructureId" FOREIGN KEY ("FeeStructureId") REFERENCES fee_structures ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE TABLE fee_payment_allocations (
        "Id" uuid NOT NULL,
        "FeePaymentId" uuid NOT NULL,
        "StudentFeeChargeId" uuid NOT NULL,
        "Amount" numeric(18,2) NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_fee_payment_allocations" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_fee_payment_allocations_fee_payments_FeePaymentId" FOREIGN KEY ("FeePaymentId") REFERENCES fee_payments ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_fee_payment_allocations_student_fee_charges_StudentFeeCharg~" FOREIGN KEY ("StudentFeeChargeId") REFERENCES student_fee_charges ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE UNIQUE INDEX "IX_fee_items_TenantId_Name" ON fee_items ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_fee_payment_allocations_FeePaymentId" ON fee_payment_allocations ("FeePaymentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_fee_payment_allocations_StudentFeeChargeId" ON fee_payment_allocations ("StudentFeeChargeId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE UNIQUE INDEX "IX_fee_payment_allocations_TenantId_FeePaymentId_StudentFeeCha~" ON fee_payment_allocations ("TenantId", "FeePaymentId", "StudentFeeChargeId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE UNIQUE INDEX "IX_fee_payments_TenantId_ReceiptNumber" ON fee_payments ("TenantId", "ReceiptNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_fee_structure_lines_FeeItemId" ON fee_structure_lines ("FeeItemId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_fee_structure_lines_FeeStructureId" ON fee_structure_lines ("FeeStructureId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE UNIQUE INDEX "IX_fee_structure_lines_TenantId_FeeStructureId_FeeItemId" ON fee_structure_lines ("TenantId", "FeeStructureId", "FeeItemId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_fee_structures_TenantId_AcademicTermId_Name" ON fee_structures ("TenantId", "AcademicTermId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_student_fee_charges_FeeItemId" ON student_fee_charges ("FeeItemId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_student_fee_charges_StudentId" ON student_fee_charges ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE INDEX "IX_student_fee_charges_TenantId_StudentId_AcademicTermId" ON student_fee_charges ("TenantId", "StudentId", "AcademicTermId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    CREATE UNIQUE INDEX "IX_student_fee_charges_TenantId_StudentId_AcademicTermId_FeeSt~" ON student_fee_charges ("TenantId", "StudentId", "AcademicTermId", "FeeStructureLineId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260907093519_AddFeesManagementCore') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260907093519_AddFeesManagementCore', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    ALTER TABLE users ADD "SecurityStamp" character varying(64);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    CREATE TABLE password_recovery_jobs (
        "Id" uuid NOT NULL,
        "Email" character varying(320) NOT NULL,
        "TenantSlug" character varying(100) NOT NULL,
        "NextAttemptAtUtc" timestamp with time zone NOT NULL,
        "Attempts" integer NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_password_recovery_jobs" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    CREATE TABLE password_reset_tokens (
        "Id" uuid NOT NULL,
        "UserId" uuid NOT NULL,
        "TenantId" uuid NOT NULL,
        "TokenHash" character varying(64) NOT NULL,
        "ExpiresAtUtc" timestamp with time zone NOT NULL,
        "UsedAtUtc" timestamp with time zone,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_password_reset_tokens" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_password_reset_tokens_tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES tenants ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_password_reset_tokens_users_UserId" FOREIGN KEY ("UserId") REFERENCES users ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    CREATE INDEX "IX_password_recovery_jobs_NextAttemptAtUtc" ON password_recovery_jobs ("NextAttemptAtUtc");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    CREATE INDEX "IX_password_reset_tokens_TenantId" ON password_reset_tokens ("TenantId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    CREATE UNIQUE INDEX "IX_password_reset_tokens_TokenHash" ON password_reset_tokens ("TokenHash");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    CREATE INDEX "IX_password_reset_tokens_UserId_UsedAtUtc" ON password_reset_tokens ("UserId", "UsedAtUtc");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260909194530_AddPasswordRecovery') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260909194530_AddPasswordRecovery', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915121414_AddClassSubjectOffering') THEN
    ALTER TABLE class_groups ADD "UsesCustomSubjectOffering" boolean NOT NULL DEFAULT FALSE;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915121414_AddClassSubjectOffering') THEN
    CREATE TABLE class_subjects (
        "Id" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "SubjectId" uuid NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_class_subjects" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_class_subjects_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_class_subjects_subjects_SubjectId" FOREIGN KEY ("SubjectId") REFERENCES subjects ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915121414_AddClassSubjectOffering') THEN
    CREATE UNIQUE INDEX "IX_class_subjects_ClassGroupId_SubjectId" ON class_subjects ("ClassGroupId", "SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915121414_AddClassSubjectOffering') THEN
    CREATE INDEX "IX_class_subjects_SubjectId" ON class_subjects ("SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915121414_AddClassSubjectOffering') THEN
    CREATE INDEX "IX_class_subjects_TenantId_ClassGroupId" ON class_subjects ("TenantId", "ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915121414_AddClassSubjectOffering') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260915121414_AddClassSubjectOffering', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915180553_AddStaffUserLink') THEN
    ALTER TABLE staff_members ADD "UserId" uuid;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915180553_AddStaffUserLink') THEN
    CREATE UNIQUE INDEX "IX_staff_members_TenantId_UserId" ON staff_members ("TenantId", "UserId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915180553_AddStaffUserLink') THEN
    CREATE INDEX "IX_staff_members_UserId" ON staff_members ("UserId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915180553_AddStaffUserLink') THEN
    ALTER TABLE staff_members ADD CONSTRAINT "FK_staff_members_users_UserId" FOREIGN KEY ("UserId") REFERENCES users ("Id") ON DELETE RESTRICT;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915180553_AddStaffUserLink') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260915180553_AddStaffUserLink', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915182241_AddTeacherPortalInvitations') THEN
    CREATE TABLE teacher_portal_invitations (
        "Id" uuid NOT NULL,
        "TenantId" uuid NOT NULL,
        "StaffMemberId" uuid NOT NULL,
        "TokenHash" character varying(64) NOT NULL,
        "ExpiresAtUtc" timestamp with time zone NOT NULL,
        "UsedAtUtc" timestamp with time zone,
        "RevokedAtUtc" timestamp with time zone,
        "CreatedByUserId" uuid NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_teacher_portal_invitations" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915182241_AddTeacherPortalInvitations') THEN
    CREATE INDEX "IX_teacher_portal_invitations_TenantId_StaffMemberId_UsedAtUtc~" ON teacher_portal_invitations ("TenantId", "StaffMemberId", "UsedAtUtc", "RevokedAtUtc");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915182241_AddTeacherPortalInvitations') THEN
    CREATE UNIQUE INDEX "IX_teacher_portal_invitations_TokenHash" ON teacher_portal_invitations ("TokenHash");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260915182241_AddTeacherPortalInvitations') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260915182241_AddTeacherPortalInvitations', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE TABLE parallel_subject_groups (
        "Id" uuid NOT NULL,
        "TenantId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "DisplayName" character varying(200),
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_parallel_subject_groups" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_parallel_subject_groups_academic_sessions_AcademicSessionId" FOREIGN KEY ("AcademicSessionId") REFERENCES academic_sessions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_parallel_subject_groups_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE TABLE parallel_subject_group_members (
        "Id" uuid NOT NULL,
        "TenantId" uuid NOT NULL,
        "ParallelSubjectGroupId" uuid NOT NULL,
        "ClassSubjectId" uuid NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_parallel_subject_group_members" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_parallel_subject_group_members_class_subjects_ClassSubjectId" FOREIGN KEY ("ClassSubjectId") REFERENCES class_subjects ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_parallel_subject_group_members_parallel_subject_groups_Para~" FOREIGN KEY ("ParallelSubjectGroupId") REFERENCES parallel_subject_groups ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE INDEX "IX_parallel_subject_groups_AcademicSessionId" ON parallel_subject_groups ("AcademicSessionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE INDEX "IX_parallel_subject_groups_ClassGroupId" ON parallel_subject_groups ("ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE INDEX "IX_parallel_subject_groups_TenantId_AcademicSessionId_ClassGro~" ON parallel_subject_groups ("TenantId", "AcademicSessionId", "ClassGroupId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE INDEX "IX_parallel_subject_group_members_ParallelSubjectGroupId" ON parallel_subject_group_members ("ParallelSubjectGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE INDEX "IX_parallel_subject_group_members_ClassSubjectId" ON parallel_subject_group_members ("ClassSubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE UNIQUE INDEX "IX_parallel_subject_group_members_TenantId_ParallelSubjectGrou~" ON parallel_subject_group_members ("TenantId", "ParallelSubjectGroupId", "ClassSubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    CREATE INDEX "IX_parallel_subject_group_members_TenantId_ClassSubjectId" ON parallel_subject_group_members ("TenantId", "ClassSubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921120000_AddParallelSubjectGroupFoundation') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260921120000_AddParallelSubjectGroupFoundation', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    CREATE INDEX "IX_generated_timetable_entries_ClassGroupId" ON generated_timetable_entries ("ClassGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    CREATE INDEX "IX_generated_timetable_entries_SubjectId" ON generated_timetable_entries ("SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    ALTER TABLE generated_timetable_entries ADD CONSTRAINT "FK_generated_timetable_entries_class_groups_ClassGroupId" FOREIGN KEY ("ClassGroupId") REFERENCES class_groups ("Id") ON DELETE RESTRICT;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    ALTER TABLE generated_timetable_entries ADD CONSTRAINT "FK_generated_timetable_entries_subjects_SubjectId" FOREIGN KEY ("SubjectId") REFERENCES subjects ("Id") ON DELETE RESTRICT;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    ALTER TABLE generated_timetable_entries ADD "ParallelSubjectGroupId" uuid;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    ALTER TABLE generated_timetable_entries ADD "ParallelOccurrenceId" uuid;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    DROP INDEX "IX_generated_timetable_entries_TenantId_GeneratedTimetableId_C~";
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    CREATE UNIQUE INDEX "IX_generated_timetable_entries_parallel_ordinary_slot" ON generated_timetable_entries ("TenantId", "GeneratedTimetableId", "ClassGroupId", "DayOfWeek", "PeriodNumber") WHERE "ParallelOccurrenceId" IS NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    CREATE UNIQUE INDEX "IX_generated_timetable_entries_parallel_occurrence_slot" ON generated_timetable_entries ("TenantId", "GeneratedTimetableId", "ClassGroupId", "DayOfWeek", "PeriodNumber", "ParallelOccurrenceId", "SubjectId") WHERE "ParallelOccurrenceId" IS NOT NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    CREATE INDEX "IX_generated_timetable_entries_ParallelSubjectGroupId" ON generated_timetable_entries ("ParallelSubjectGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    ALTER TABLE generated_timetable_entries ADD CONSTRAINT "CK_timetable_entry_parallel_pair" CHECK (("ParallelSubjectGroupId" IS NULL) = ("ParallelOccurrenceId" IS NULL));
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    ALTER TABLE generated_timetable_entries ADD CONSTRAINT "FK_generated_timetable_entries_parallel_subject_groups_Paralle~" FOREIGN KEY ("ParallelSubjectGroupId") REFERENCES parallel_subject_groups ("Id") ON DELETE RESTRICT;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260921150000_AddParallelTimetableOccurrence') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260921150000_AddParallelTimetableOccurrence', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    ALTER TABLE generated_timetables ADD "VersionNumber" integer NOT NULL DEFAULT 1;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    ALTER TABLE generated_timetables ADD "IsActive" boolean NOT NULL DEFAULT TRUE;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    ALTER TABLE generated_timetables ADD "ActivatedAtUtc" timestamp with time zone;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    ALTER TABLE generated_timetables ADD "SupersededAtUtc" timestamp with time zone;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    UPDATE generated_timetables SET "ActivatedAtUtc" = "GeneratedAtUtc" WHERE "ActivatedAtUtc" IS NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    DROP INDEX "IX_generated_timetables_TenantId_AcademicTermId";
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    CREATE UNIQUE INDEX "IX_generated_timetables_active_scope" ON generated_timetables ("TenantId", "AcademicSessionId", "AcademicTermId") WHERE "IsActive" = true;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    CREATE UNIQUE INDEX "IX_generated_timetables_version_scope" ON generated_timetables ("TenantId", "AcademicSessionId", "AcademicTermId", "VersionNumber");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260922100000_AddTimetableVersions') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260922100000_AddTimetableVersions', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    CREATE TABLE fee_structure_student_assignments (
        "Id" uuid NOT NULL,
        "FeeStructureId" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "AssignedAtUtc" timestamp with time zone NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_fee_structure_student_assignments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_fee_structure_student_assignments_fee_structures_FeeStructu~" FOREIGN KEY ("FeeStructureId") REFERENCES fee_structures ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_fee_structure_student_assignments_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    CREATE INDEX "IX_fee_structure_student_assignments_FeeStructureId" ON fee_structure_student_assignments ("FeeStructureId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    CREATE INDEX "IX_fee_structure_student_assignments_StudentId" ON fee_structure_student_assignments ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    CREATE INDEX "IX_fee_structure_student_assignments_TenantId_FeeStructureId" ON fee_structure_student_assignments ("TenantId", "FeeStructureId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    CREATE UNIQUE INDEX "IX_fee_structure_student_assignments_TenantId_FeeStructureId_S~" ON fee_structure_student_assignments ("TenantId", "FeeStructureId", "StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    CREATE INDEX "IX_fee_structure_student_assignments_TenantId_StudentId" ON fee_structure_student_assignments ("TenantId", "StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924124545_AddFeeStructureStudentAssignments') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260924124545_AddFeeStructureStudentAssignments', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924173234_AddClassSubjectActiveState') THEN
    ALTER TABLE class_subjects ADD "IsActive" boolean NOT NULL DEFAULT TRUE;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924173234_AddClassSubjectActiveState') THEN
    CREATE INDEX "IX_class_subjects_TenantId_ClassGroupId_IsActive" ON class_subjects ("TenantId", "ClassGroupId", "IsActive");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260924173234_AddClassSubjectActiveState') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260924173234_AddClassSubjectActiveState', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261004184725_AddPlatformRoleAssignments') THEN
    CREATE TABLE platform_role_assignments (
        "Id" uuid NOT NULL,
        "UserId" uuid NOT NULL,
        "Role" character varying(100) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_platform_role_assignments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_platform_role_assignments_users_UserId" FOREIGN KEY ("UserId") REFERENCES users ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261004184725_AddPlatformRoleAssignments') THEN
    CREATE UNIQUE INDEX "IX_platform_role_assignments_UserId_Role" ON platform_role_assignments ("UserId", "Role");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261004184725_AddPlatformRoleAssignments') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261004184725_AddPlatformRoleAssignments', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261004202940_AddTenantProfiles') THEN
    CREATE TABLE tenant_profiles (
        "Id" uuid NOT NULL,
        "TenantId" uuid NOT NULL,
        "WebsiteUrl" character varying(500),
        "ContactEmail" character varying(320),
        "ContactPhone" character varying(80),
        "Address" character varying(1000),
        "Motto" character varying(500),
        "Mission" character varying(4000),
        "Vision" character varying(4000),
        "ShortAbout" character varying(4000),
        "LogoDataUrl" text,
        "IconDataUrl" text,
        "PrimaryColor" character varying(20) NOT NULL,
        "SecondaryColor" character varying(20) NOT NULL,
        "AccentColor" character varying(20) NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_tenant_profiles" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_tenant_profiles_tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES tenants ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261004202940_AddTenantProfiles') THEN
    CREATE UNIQUE INDEX "IX_tenant_profiles_TenantId" ON tenant_profiles ("TenantId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261004202940_AddTenantProfiles') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261004202940_AddTenantProfiles', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE TABLE carry_forward_runs (
        "Id" uuid NOT NULL,
        "SourceSessionId" uuid NOT NULL,
        "SourceTermId" uuid,
        "TargetSessionId" uuid NOT NULL,
        "TargetTermId" uuid,
        "IdempotencyKey" character varying(200) NOT NULL,
        "Status" integer NOT NULL,
        "CreatedByUserId" uuid,
        "CompletedAtUtc" timestamp with time zone,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_carry_forward_runs" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE TABLE discount_definitions (
        "Id" uuid NOT NULL,
        "Name" character varying(150) NOT NULL,
        "Description" character varying(500),
        "CalculationType" integer NOT NULL,
        "DefaultAmount" numeric(18,2) NOT NULL,
        "IsActive" boolean NOT NULL,
        "CreatedByUserId" uuid,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_discount_definitions" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE TABLE student_fee_adjustments (
        "Id" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid,
        "Type" integer NOT NULL,
        "Amount" numeric(18,2) NOT NULL,
        "Description" character varying(250) NOT NULL,
        "Reason" character varying(500),
        "CreatedByUserId" uuid,
        "ReversedByUserId" uuid,
        "ReversedAtUtc" timestamp with time zone,
        "ReversalReason" character varying(500),
        "Status" integer NOT NULL,
        "CarryForwardEntryId" uuid,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_student_fee_adjustments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_student_fee_adjustments_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE TABLE carry_forward_entries (
        "Id" uuid NOT NULL,
        "CarryForwardRunId" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "SourceSessionId" uuid NOT NULL,
        "SourceTermId" uuid,
        "TargetSessionId" uuid NOT NULL,
        "TargetTermId" uuid,
        "IsDebit" boolean NOT NULL,
        "Amount" numeric(18,2) NOT NULL,
        "SourceAdjustmentId" uuid,
        "TargetAdjustmentId" uuid,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_carry_forward_entries" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_carry_forward_entries_carry_forward_runs_CarryForwardRunId" FOREIGN KEY ("CarryForwardRunId") REFERENCES carry_forward_runs ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_carry_forward_entries_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE TABLE discount_applications (
        "Id" uuid NOT NULL,
        "DiscountDefinitionId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid,
        "AudienceType" integer NOT NULL,
        "AcademicLevelId" uuid,
        "ClassGroupId" uuid,
        "AmountOverride" numeric(18,2),
        "IdempotencyKey" character varying(200),
        "Status" integer NOT NULL,
        "CreatedByUserId" uuid,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_discount_applications" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_discount_applications_discount_definitions_DiscountDefiniti~" FOREIGN KEY ("DiscountDefinitionId") REFERENCES discount_definitions ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE TABLE student_discount_assignments (
        "Id" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "DiscountDefinitionId" uuid NOT NULL,
        "DiscountApplicationId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "AcademicTermId" uuid,
        "AppliedAmount" numeric(18,2) NOT NULL,
        "Status" integer NOT NULL,
        "CreatedByUserId" uuid,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        "TenantId" uuid NOT NULL,
        CONSTRAINT "PK_student_discount_assignments" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_student_discount_assignments_discount_applications_Discount~" FOREIGN KEY ("DiscountApplicationId") REFERENCES discount_applications ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_discount_assignments_discount_definitions_DiscountD~" FOREIGN KEY ("DiscountDefinitionId") REFERENCES discount_definitions ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_student_discount_assignments_students_StudentId" FOREIGN KEY ("StudentId") REFERENCES students ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_carry_forward_entries_CarryForwardRunId" ON carry_forward_entries ("CarryForwardRunId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_carry_forward_entries_StudentId" ON carry_forward_entries ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE UNIQUE INDEX "IX_carry_forward_entries_TenantId_CarryForwardRunId_StudentId" ON carry_forward_entries ("TenantId", "CarryForwardRunId", "StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_carry_forward_entries_TenantId_StudentId_SourceSessionId_So~" ON carry_forward_entries ("TenantId", "StudentId", "SourceSessionId", "SourceTermId", "TargetSessionId", "TargetTermId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE UNIQUE INDEX "IX_carry_forward_runs_TenantId_IdempotencyKey" ON carry_forward_runs ("TenantId", "IdempotencyKey");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_discount_applications_DiscountDefinitionId" ON discount_applications ("DiscountDefinitionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_discount_applications_TenantId_DiscountDefinitionId_Academi~" ON discount_applications ("TenantId", "DiscountDefinitionId", "AcademicSessionId", "AcademicTermId", "Status");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE UNIQUE INDEX "IX_discount_applications_TenantId_IdempotencyKey" ON discount_applications ("TenantId", "IdempotencyKey");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE UNIQUE INDEX "IX_discount_definitions_TenantId_Name" ON discount_definitions ("TenantId", "Name");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_student_discount_assignments_DiscountApplicationId" ON student_discount_assignments ("DiscountApplicationId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_student_discount_assignments_DiscountDefinitionId" ON student_discount_assignments ("DiscountDefinitionId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_student_discount_assignments_StudentId" ON student_discount_assignments ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE UNIQUE INDEX "IX_student_discount_assignments_TenantId_DiscountApplicationId~" ON student_discount_assignments ("TenantId", "DiscountApplicationId", "StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_student_discount_assignments_TenantId_StudentId_AcademicSes~" ON student_discount_assignments ("TenantId", "StudentId", "AcademicSessionId", "AcademicTermId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_student_fee_adjustments_StudentId" ON student_fee_adjustments ("StudentId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    CREATE INDEX "IX_student_fee_adjustments_TenantId_StudentId_AcademicSessionI~" ON student_fee_adjustments ("TenantId", "StudentId", "AcademicSessionId", "AcademicTermId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261005114119_AddSharedFinanceEnhancements') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261005114119_AddSharedFinanceEnhancements', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "FirstHalfWeight" numeric(5,2) NOT NULL DEFAULT 20.0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "SecondHalfWeight" numeric(5,2) NOT NULL DEFAULT 20.0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "FinalExamWeight" numeric(5,2) NOT NULL DEFAULT 60.0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "FirstHalfDueDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "MidtermBreakStartDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "ResumeDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "MidtermReportDueDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "SecondHalfDueDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "FinalExamDueDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    ALTER TABLE academic_terms ADD "FinalReportDueDate" date;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030080000_AddTermAssessmentSchedule') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261030080000_AddTermAssessmentSchedule', '10.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    ALTER TABLE academic_assessment_scores ADD "IsVoided" boolean NOT NULL DEFAULT FALSE;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    ALTER TABLE academic_assessment_scores ADD "VoidedAtUtc" timestamp with time zone;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    ALTER TABLE academic_assessment_scores ADD "VoidedByUserId" uuid;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    ALTER TABLE academic_assessment_scores ADD "VoidReason" character varying(500);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    CREATE TABLE student_parallel_subject_choices (
        "Id" uuid NOT NULL,
        "TenantId" uuid NOT NULL,
        "StudentId" uuid NOT NULL,
        "AcademicSessionId" uuid NOT NULL,
        "ClassGroupId" uuid NOT NULL,
        "ParallelSubjectGroupId" uuid NOT NULL,
        "SubjectId" uuid NOT NULL,
        "CreatedAtUtc" timestamp with time zone NOT NULL,
        "UpdatedAtUtc" timestamp with time zone,
        CONSTRAINT "PK_student_parallel_subject_choices" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    CREATE UNIQUE INDEX "UX_student_parallel_choice_student_group" ON student_parallel_subject_choices ("TenantId", "StudentId", "AcademicSessionId", "ClassGroupId", "ParallelSubjectGroupId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    CREATE INDEX "IX_student_parallel_choice_class_subject" ON student_parallel_subject_choices ("TenantId", "AcademicSessionId", "ClassGroupId", "SubjectId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20261030120000_AddStudentReportCorrections') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20261030120000_AddStudentReportCorrections', '10.0.11');
    END IF;
END $EF$;
COMMIT;

