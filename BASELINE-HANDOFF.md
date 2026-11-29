# Development-copy handoff — incomplete

This is not yet a fully verified application. Do not deploy it or connect it to a production database. The source was `BBoltzmann/school-platform`, default branch `master`, commit `84854ebf7509cb91cfa738246441c9b16b767e92`. The destination's original README was preserved.

## Import and safety

The recovered baseline commit `7793d551fbdac6c552804894591acc56cac5ad4e` contains the source application and tests without its checked-in macOS `.dotnet` SDK or its SDK-specific `dotnet10` wrapper. The SDK is a generated toolchain, not application code; use an independently installed .NET 10 SDK. Real email addresses and the production backend URL found in source documentation, tests and the recovery form were replaced by fictional values. Original school branding and the reserved tenant slug remain part of the application behavior. No database backup or school-record files were found by the file-type review, but the scan is not a guarantee that all sensitive information has been found. Review before publishing. Historical source documentation describes deployment and is not an instruction to deploy this copy.

No deployment workflow was imported. The separate destination Vercel project is linked to School-Portal with Production Branch main and Git deployment creation disabled. GitHub denied access to destination webhook metadata, so other external push-triggered deployments could not be ruled out. No connected Vercel or Supabase resources were changed, and no existing database was accessed.

## Repair

- `frontend/web/src/app/layout.tsx`, `frontend/web/package.json`, `frontend/web/package-lock.json`: the source build downloaded Geist from Google Fonts, which this sandbox cannot reach. The pinned `geist` package supplies the same font families locally. `npm ci` and `npm run build` passed in a clean local checkout after the change; `npm test` passed 92/92. This is a build repair, not a staff-portal change.

## Lint and guardian-field follow-up

The original lint run found 24 errors and 10 warnings. Two errors identified a real issue in `frontend/web/src/components/students/add-guardian-dialog.tsx`: defining `RelationshipFields` as a component inside the parent creates a new component type on every render, remounting the inputs and losing focus. The fields are now rendered by a plain render helper, with the same state and markup. `frontend/web/tests/guardian-field-stability.mjs` uses jsdom and React DOM to check identity and focus in both create/link modes; it fails against the original pattern and passes with the repair. The test mocks dialog/navigation wrappers; it does not verify the backend. `frontend/web/package.json` and `package-lock.json` add jsdom for this test.

Six unescaped-apostrophe errors were corrected without changing the displayed text in `admissions/admission-documents-card.tsx`, `reports/student-report-preview.tsx`, `staff/create-staff-dialog.tsx`, `staff/edit-staff-dialog.tsx`, `students/change-student-placement-dialog.tsx`, and `students/edit-student-dialog.tsx` under `frontend/web/src/components/`.

The remaining 16 lint errors are `react-hooks/set-state-in-effect` in academics/class-actions, academics/create-class-dialog, academics/level-actions, academics/subject-actions, assessments/assessment-workspace, fees/fees-overview, reports/parent-midterm-report, reports/student-report-preview, students/change-student-placement-dialog (two), students/create-student-dialog (two), students/edit-student-dialog, and timetable/timetable-mvp-panel (three). These include reset-on-open, selection synchronization and loading transitions; changing their timing or removing them without authenticated workflow tests risks changing business behavior, particularly in assessments. They remain release blockers, not suppressed warnings. The 10 warnings are nine `@next/next/no-img-element` and one `@next/next/no-location-assign-relative-destination`.

Before the workspace recovery, a clean clone of the then-available continuation bundle at historical commit `8bd10e08e0133e3f1a39ed84c5df8e524b473035` passed `npm ci`, `npm run build`, `npx tsc --noEmit`, and `npm test` (93 passed, none skipped). `npm run lint` failed with the 16 errors and 10 warnings listed above. These are frontend checks, not an authenticated smoke test.

No full-stack preview was created. `dotnet restore backend/SchoolPlatform.sln` is the first unverified backend application step: the sandbox returns `dotnet: command not found`; direct access to NuGet also fails. See [Mac verification commands](docs/mac-baseline-verification.md) for isolated PostgreSQL, restore/build/test/migration/startup, fictional teacher creation, and browser checks. Neither Supabase nor Vercel resources were changed.

## Earlier observed checks (historical, unreachable commits)

The earlier local Git objects and bundle are no longer available; these historical IDs cannot be checked out from the current branch. From an earlier clean local clone of `64f292a0f1fb4ea4b2d6d83419753cc7e1ee35d5`, using Node 22.22.3 and npm 10.9.8:

- `cd frontend/web && npm ci --no-audit --no-fund`: passed.
- `npm run build`: passed.
- `npx tsc --noEmit`: passed.
- `npm test`: 92 passed, none skipped. Many of these are source-level regression tests, not end-to-end browser tests.
- `npm run lint`: failed in the imported code: 24 errors and 10 warnings. The errors include React effect/state rules, component creation during render, and unescaped text. No rules were disabled.
- `npm run start -- --hostname 0.0.0.0 --port 3000`: started; `/login` returned 200. The school-specific staff login returned 404 with the API unavailable, and protected teacher routes redirected to login. This is not a sign-in or authenticated navigation test.

The sandbox has no .NET SDK, Docker, PostgreSQL client or server, and cannot reach `api.nuget.org`. Therefore .NET restore/build/tests, migrations, isolated database setup, backend startup, sign-in, staff dashboard, Students, My Assessment and My Timetable were **not verified**. No fictional staff account or records were created. The source has PostgreSQL-dependent tests which require an isolated local PostgreSQL instance; do not treat skipped tests as passing.

## Proposed local setup (not verified here)

Prerequisites: Node 24 as specified in `frontend/web/.nvmrc` (Node 22 worked for the checks above), .NET SDK 10, Docker Compose with PostgreSQL 17, and access to npm and NuGet. `appsettings.Development.json` and `docker-compose.yml` provide local-only database defaults. The API requires `Jwt__Key`; do not reuse a real signing key. The frontend's `SCHOOL_PLATFORM_API_URL` is server-only and must point to the local backend origin, without `/api`.

From the repository root, on a machine with those prerequisites:

```sh
docker compose up -d postgres
dotnet tool install --tool-path /tmp/school-tools dotnet-ef --version 10.0.11
/tmp/school-tools/dotnet-ef database update \
  --project backend/src/SchoolPlatform.Infrastructure \
  --startup-project backend/src/SchoolPlatform.Api
cd frontend/web && npm ci
```

The source's `dotnet-tools.json` is at the root rather than the standard `.config` location, so the example explicitly installs the tool instead of assuming tool-manifest discovery. The design-time context defaults to the local Compose database; `SCHOOL_PLATFORM_DESIGN_CONNECTION` overrides it. Check the destination before running migrations.

In another shell from the repository root, start the backend in Development, restricted to the local machine. The Development-only bootstrap endpoint is unauthenticated, so do not expose it to a public interface:

```sh
export ASPNETCORE_ENVIRONMENT=Development
export Jwt__Key='local-only-example-signing-key-at-least-32-characters'
dotnet run --project backend/src/SchoolPlatform.Api --no-launch-profile --urls http://127.0.0.1:5221
```

Then in a separate shell:

```sh
cd frontend/web
SCHOOL_PLATFORM_API_URL=http://127.0.0.1:5221 npm run dev
```

The Development-only `POST /api/platform/bootstrap-school` endpoint accepts `schoolName`, `slug`, `campusName`, `adminEmail`, `adminFirstName`, `adminLastName`, and `adminPassword` and creates an administrator, not a staff account. Use fictional values and a local-only password meeting `PasswordPolicy`. Creating a teacher, active academic session and term, assignments, students and timetable is still necessary before the requested staff smoke tests can be performed. Email recovery and optional signup have further configuration in `docs/`; leave them disabled unless needed locally.

## Staff corrections and current frontend checks

All five requested changes are implemented after the recovered baseline; see [the reproduction and repair guide](docs/manual-staff-portal-repro.md) for commit IDs, fictional fixtures, and important runtime limitations. The old historical Git IDs mentioned above are not reachable in the current repository. On the corrected code, `npm test` passed 103/103, `npm run build` and `npx tsc --noEmit` passed; `npm run lint` still failed with 16 errors and 10 warnings. Backend restore and all authenticated workflows remain unverified. No full-stack preview is available.
