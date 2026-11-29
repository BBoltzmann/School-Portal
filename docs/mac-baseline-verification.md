# Mac baseline verification (not yet run by the agent)

These are proposed commands, not a report of successful backend verification. **The first unverified application step is `dotnet restore backend/SchoolPlatform.sln`**, after installing the prerequisites. Stop at the first failing command and retain its output. Use only a disposable local database and fictional data. The Development API exposes an unauthenticated bootstrap endpoint; bind it to loopback and never deploy it publicly.

## Prerequisites and database

Install .NET SDK 10, Node 24 (`frontend/web/.nvmrc`), Docker Desktop with Compose, Git, curl and Python 3. Verify `dotnet --list-sdks`, `node --version`, `docker version` and that `https://api.nuget.org/v3/index.json` is reachable from your Mac. Run the following from the root of the checkout of the delivered GitHub branch. Make sure port 5433 and the container name below are unused. This creates a **new disposable container**; do not point these commands at another database.

```sh
docker run -d --rm --name school-baseline-postgres \
  -e POSTGRES_DB=schoolplatform \
  -e POSTGRES_USER=schoolplatform \
  -e POSTGRES_PASSWORD=schoolplatform_dev_password \
  -p 127.0.0.1:5433:5432 postgres:17
# Wait for readiness; repeat this command if it reports not ready.
docker exec school-baseline-postgres pg_isready -U schoolplatform -d schoolplatform

# First unverified application step:
dotnet restore backend/SchoolPlatform.sln
dotnet build backend/SchoolPlatform.sln --no-restore
dotnet test backend/tests/SchoolPlatform.UnitTests/SchoolPlatform.UnitTests.csproj --no-restore
# First run SQLite tests without either Postgres test variable:
env -u SCHOOL_AUTH_TEST_POSTGRES_CONNECTION -u SCHOOL_AUTH_TEST_POSTGRES_SOCKET \
  dotnet test backend/tests/SchoolPlatform.IntegrationTests/SchoolPlatform.IntegrationTests.csproj --no-restore
# The following test fixtures create and drop randomly named databases on this
# local Postgres instance; they require a user with CREATEDB privilege.
env -u SCHOOL_AUTH_TEST_POSTGRES_SOCKET \
  SCHOOL_AUTH_TEST_POSTGRES_CONNECTION='Host=127.0.0.1;Port=5433;Database=postgres;Username=schoolplatform;Password=schoolplatform_dev_password' \
  dotnet test backend/tests/SchoolPlatform.IntegrationTests/SchoolPlatform.IntegrationTests.csproj \
  --no-restore --filter 'FullyQualifiedName~PostgresTimetableTests|FullyQualifiedName~PostgresRecoveryTests'
```

The first integration run may report PostgreSQL-only tests skipped; they are not covered until the second run actually executes them. Keep the container exclusively for this test. The tests create and drop their own databases; never aim them at a real server.

Install the EF tool and apply migrations to the disposable application database. The tool path must not already contain a conflicting installation:

```sh
mkdir -p /tmp/school-baseline-tools
dotnet tool install --tool-path /tmp/school-baseline-tools dotnet-ef --version 10.0.11
export SCHOOL_PLATFORM_DESIGN_CONNECTION='Host=127.0.0.1;Port=5433;Database=schoolplatform;Username=schoolplatform;Password=schoolplatform_dev_password'
/tmp/school-baseline-tools/dotnet-ef database update \
  --project backend/src/SchoolPlatform.Infrastructure \
  --startup-project backend/src/SchoolPlatform.Api
```

## Start both applications

From the repository root in terminal A:

```sh
export ASPNETCORE_ENVIRONMENT=Development
export ConnectionStrings__DefaultConnection='Host=127.0.0.1;Port=5433;Database=schoolplatform;Username=schoolplatform;Password=schoolplatform_dev_password'
export Jwt__Key='local-only-example-signing-key-at-least-32-characters'
export TEACHER_INVITE_BASE_URL='http://localhost:3000/'
dotnet run --project backend/src/SchoolPlatform.Api --no-launch-profile --urls http://127.0.0.1:5221
```

From the repository root in terminal B:

```sh
cd frontend/web
npm ci
npm run build
npx tsc --noEmit
npm test
npm run lint # currently fails; see BASELINE-HANDOFF.md
SCHOOL_PLATFORM_API_URL=http://127.0.0.1:5221 npm run dev
```

The frontend listens on localhost:3000. The backend runs on your Mac at 127.0.0.1:5221; no hosted ASP.NET Core service or preview has been provisioned.

## Create a fictional school and teacher

With both processes running, use a third terminal. The following API requests are **unverified** and should be run once against the empty database above. They use the Development-only bootstrap and the application's normal teacher invitation implementation. The example passwords are public and strictly local. The shell variables contain a short-lived local token; do not share them.

```sh
curl --fail-with-body -sS http://127.0.0.1:5221/api/platform/bootstrap-school \
  -H 'Content-Type: application/json' \
  -d '{"schoolName":"Example School","slug":"example-school","campusName":"Main","adminEmail":"admin@example.test","adminFirstName":"Alex","adminLastName":"Admin","adminPassword":"Local-admin-password-123"}'

ADMIN_TOKEN=$(curl --fail-with-body -sS http://127.0.0.1:5221/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@example.test","password":"Local-admin-password-123","tenantSlug":"example-school"}' \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["accessToken"])')
test -n "$ADMIN_TOKEN" || { echo 'Administrator login failed'; return 1 2>/dev/null || exit 1; }

STAFF_ID=$(curl --fail-with-body -sS http://127.0.0.1:5221/api/staff \
  -H "Authorization: Bearer $ADMIN_TOKEN" -H 'Content-Type: application/json' \
  -d '{"staffNumber":"T001","firstName":"Ada","lastName":"Teacher","gender":"Female","email":"teacher@example.test","phone":"08000000000","employmentDate":"2025-01-01","jobTitle":"Teacher","employmentType":"Full-Time","isTeachingStaff":true}' \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')
test -n "$STAFF_ID" || { echo 'Staff creation failed'; return 1 2>/dev/null || exit 1; }

INVITE_URL=$(curl --fail-with-body -sS -X POST "http://127.0.0.1:5221/api/staff/$STAFF_ID/teacher-invite" \
  -H "Authorization: Bearer $ADMIN_TOKEN" -H 'Content-Type: application/json' -d '{}' \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["inviteUrl"])')
test -n "$INVITE_URL" || { echo 'Invitation creation failed'; return 1 2>/dev/null || exit 1; }
# Open this local, single-use URL. Activate teacher@example.test with
# Local-teacher-password-123. Do not share the invitation URL.
open "$INVITE_URL"
unset ADMIN_TOKEN STAFF_ID INVITE_URL
```

Then open `http://localhost:3000/schools/example-school/staff/login`, sign in as `teacher@example.test` with `Local-teacher-password-123`, and confirm the teacher dashboard loads. Open these links in that signed-in browser and record the resulting page and any error rather than just the HTTP response:

- `http://localhost:3000/app/example-school/dashboard`
- `http://localhost:3000/app/example-school/teacher/students`
- `http://localhost:3000/app/example-school/teacher/assessments`
- `http://localhost:3000/app/example-school/teacher/timetable`

The new teacher has no class assignments. For meaningful populated-page checks, sign in as the fictional administrator, create a current session and term, class, subject and student, assign the teacher to that class and subject, and generate/publish a timetable through the existing screens. Do not change the five deferred staff-portal behaviors while testing.

To discard the local database after testing, first stop both app processes, then run `docker stop school-baseline-postgres`. Because the container uses `--rm` and no named volume, this permanently discards its data. Only run that command for the disposable container created above.
