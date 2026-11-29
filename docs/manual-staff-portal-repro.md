# Staff portal: local reproduction and repair guide

**Runtime status:** the examples below are derived from the recovered source and the changes in this branch, but were **not verified against a running .NET API or PostgreSQL** in the agent sandbox. No real school records were accessed. The JavaScript tests described below have been run with fictional data; the gradebook roster test mocks API responses and does not verify database authorization. The C# integration test has been written but could not be run here. Verify the browser steps on an isolated Mac setup before relying on them.

The recovered baseline is `7793d551fbdac6c552804894591acc56cac5ad4e`. The original imported commits are unavailable. `BASELINE-HANDOFF.md` is historical: its old local commit IDs no longer identify this branch's commits. This guide describes the newly recovered baseline and subsequent changes.

## Preparation: isolated machine and fictional data

Follow `docs/mac-baseline-verification.md` to install dependencies, start the disposable loopback PostgreSQL container, apply migrations, start the API and frontend, bootstrap `example-school`, and activate `teacher@example.test` with its **local-only example password**. No production database or SMTP credentials are needed. With Git, create a disposable LOCAL branch from the corrected commit you checked out, never the source repository or a shared branch:

```sh
git switch -c local/staff-portal-repro
cd frontend/web && npm ci && cd ../..
```

In the fictional school, sign in as the administrator (`admin@example.test`). In Academics create a current session and term covering today's date, a Junior level, classes **JSS 1** and **JSS 2**, and subject **Mathematics**. Create active current-session Mathematics teaching assignments for Ada (`teacher@example.test`) to both classes via Staff → Ada → Teaching Assignments → Add Assignment. Create fictional students **Ada One** in JSS 1 and **Bola Two** in JSS 2 via Students → Add Student. In Assessments create a Mathematics score sheet for each class; this is needed for the current gradebook panel to display a roster. For the timetable check, configure school days, availability and class-subject requirements and use Timetable → Generate Timetable; verify that Ada has at least two lessons in JSS 1 and one in JSS 2. These fixture setup and browser steps are unverified here.

Activate a second fictional teacher `other@example.test` with no assignment to JSS 1 using the same invitation workflow as in the Mac guide. Do not give that account an administrator role. Sign out and use `/schools/example-school/staff/login` for the teacher checks. Run each experiment separately, restore the edit after the test, and never commit intentionally broken edits. You can inspect the fix commits with the exact `git show` commands below. The commits after a feature sometimes add more tests.

## 1. Consolidate dashboard Classes / Subjects

- **Fix:** `038b39dd186faf97a5a1ce07d2bccd5647ca3083`; inspect: `git show 038b39dd186faf97a5a1ce07d2bccd5647ca3083`.
- **File/function:** `frontend/web/src/components/teacher/teacher-portal-view.tsx`, `TeacherPortalView`.
- **Data:** Ada's two class/subject assignments above.
- **Clicks:** log in as Ada and open Dashboard. Before, **My Classes** and **My Subjects** were two sections. After, one **Classes / Subjects** section lists each class with `You teach` subjects. The separate My Subjects navigation remains available.
- **Recreate manually:** in `TeacherPortalView`, change `{section === "dashboard" ? "Classes / Subjects" : "My Classes"}` to `My Classes`. Change `section === "subjects" && <section` to `(section === "dashboard" || section === "subjects") && <section`.
- **Restore manually:** reverse those two literal edits. Do not restore the whole file from the old commit: later corrections also edit it.
- **Focused check:** `cd frontend/web && node --test tests/teacher-dashboard-sections.mjs`. The test fails with the broken edit and passes after restoration. This is a source-level check, not an authenticated browser test.

## 2. Open the exact class and subject gradebook

- **Fix:** `c053ea7156f18d9d65d1e6f31a347ce11b2b5fbf`; inspect: `git show c053ea7156f18d9d65d1e6f31a347ce11b2b5fbf`. Roster test: `git show f708229a4d8b4698ceac3a23f8260cfc619e1a92`.
- **Files/functions:** `frontend/web/src/components/teacher/teacher-portal-view.tsx` (`TeacherPortalView`), `frontend/web/src/app/app/[tenantSlug]/(portal)/teacher/[section]/page.tsx` (`TeacherSectionPage`), `frontend/web/src/lib/teacher-assessment-selection.ts` (`resolveTeacherAssessmentSelection`), and `frontend/web/src/components/assessments/assessment-workspace.tsx` (`AssessmentWorkspace`, `loadWorkspace`). The page validates the exact pair against authenticated setup; the API still enforces access.
- **Data:** Ada assigned Mathematics in both classes, Ada One and Bola Two in their respective classes, a score sheet in each class.
- **Clicks:** My Subjects → **Open grade editor** on Mathematics/JSS 1, then return and do the same for Mathematics/JSS 2. Before there was no link; after, the class and subject selectors and roster must match the clicked card. An unassigned or malformed pair displays an unavailable message rather than opening a different roster.
- **Recreate manually:** remove this exact `<Link ...>Open grade editor</Link>` element from the My Subjects card in `TeacherPortalView` (the one containing `new URLSearchParams({ classGroupId: item.classGroupId, subjectId: item.subjectId })`). The old card had no link.
- **Restore manually:** put the exact removed element back immediately after the card's class/level/student-count `<div>`; copy it from `git show c053ea7156f18d9d65d1e6f31a347ce11b2b5fbf -- frontend/web/src/components/teacher/teacher-portal-view.tsx`. Do not modify the assignment validation or API permissions.
- **Focused check:** `cd frontend/web && node --test tests/teacher-grade-selection.mjs tests/teacher-gradebook-roster.mjs`. The wiring test fails without the link; after restoration all tests pass. The roster test renders the real workspace with mocked fictional API responses for both classes; it is not an end-to-end API test.

## 3. Group student options by class

- **Fix:** `0fcb181eee28b07e0a4206d0dd70c57367e8f183`; inspect: `git show 0fcb181eee28b07e0a4206d0dd70c57367e8f183`.
- **Files/functions:** `frontend/web/src/components/teacher/student-picker.tsx` (`StudentPicker`, `groupStudentsByClass`) and `frontend/web/src/components/teacher/teacher-portal-view.tsx` (`TeacherPortalView`).
- **Data:** Ada One in JSS 1 and Bola Two in JSS 2; Ada teaches both classes.
- **Clicks:** Dashboard → My Students → Find a student, then My Students in navigation → Find a student. Before, the recovered source had a flat student list and **no picker** in either place; it did not have two ungrouped dropdowns. After, each location uses the same picker, with an `optgroup` for each class, and the existing report-card list remains. Select a student and open their report card.
- **Recreate manually:** remove `<StudentPicker students={data.students} tenantSlug={resolvedTenantSlug} />` from the My Students section in `TeacherPortalView`. This reproduces the recovered flat-list behavior in both places.
- **Restore manually:** reinsert exactly that element immediately after `<h2 className="font-semibold">My Students</h2>`; keep the existing import and shared component.
- **Focused check:** `cd frontend/web && node --test tests/teacher-student-picker.mjs`. The integration assertion fails when the picker is removed and passes after restoration; the other test checks grouped HTML with fictional students.

## 4. JSS 1 missing from My Assessments

- **Fix:** `0443148f8cc58333fae8332b4d232e11f0829dbd`; inspect: `git show 0443148f8cc58333fae8332b4d232e11f0829dbd`.
- **Files/functions:** `backend/src/SchoolPlatform.Api/Endpoints/AssessmentSetupEndpoints.cs`, `MapAssessmentSetupEndpoints` (`teacherAssignments`, `visiblePairs`); `backend/src/SchoolPlatform.Infrastructure/Assessments/AssessmentService.cs`, `EnsureAssessmentAccessAsync`; regression: `backend/tests/SchoolPlatform.IntegrationTests/TeacherAssessmentSetupTests.cs`, `CustomOfferingDoesNotHideCurrentAssignmentOrGrantAnotherTeacherAccess`.
- **Evidence and limit:** assessment access already checks an active assignment for the current teacher/session/class/subject. The old setup additionally excluded a teacher's assignment if the class used custom offerings without that active subject; thus an otherwise authorized assignment could disappear from the UI. The fix aligns teacher setup with that existing service-side assignment check. Administrator offerings remain unchanged. This is a concrete *possible* cause, not a confirmed diagnosis of your real JSS 1 records: those records were not inspected.
- **Fictional data:** the integration test makes JSS 1 use custom offerings with no Mathematics offering while Ada has an active current-session JSS 1/Mathematics assignment; Bola has no assignment. For a UI reproduction, configure the same data in the isolated school. Do not infer that a historical, inactive, different-session, or another teacher's assignment is eligible.
- **Clicks:** Ada → My Assessments → Class. In this fixture the old setup omits JSS 1; the corrected setup includes it. Sign in as Bola: JSS 1 must not appear, and a direct assessment request for that pair must return 403. These runtime outcomes still need confirmation on the Mac.
- **Recreate manually:** in `teacherAssignments`, immediately after `assignment.ClassGroup.AcademicLevel.IsActive &&`, reinsert the deleted `(!assignment.ClassGroup.UsesCustomSubjectOffering || database.ClassSubjects.Any(... offering.TenantId == tenantId && offering.ClassGroupId == assignment.ClassGroupId && offering.SubjectId == assignment.SubjectId && offering.IsActive)) &&` predicate exactly as shown by `git show 0443148f8cc58333fae8332b4d232e11f0829dbd -- backend/src/SchoolPlatform.Api/Endpoints/AssessmentSetupEndpoints.cs` (copy its deleted lines). In `visiblePairs`, after `: teacherAssignments`, also reinsert the deleted `.Where(pair => offeredPairs.Any(offered => offered.ClassGroupId == pair.ClassGroupId && offered.SubjectId == pair.SubjectId))`.
- **Restore manually:** remove exactly those two reinserted clauses, leaving the teacher/session/active predicates and `EnsureAssessmentAccessAsync` untouched. The administrator branch `? offeredPairs` remains intact.
- **Focused checks:** `cd frontend/web && node --test tests/teacher-assessment-eligibility.mjs` fails with the old predicates and passes without them. From repository root, with .NET installed, run `dotnet test backend/tests/SchoolPlatform.IntegrationTests/SchoolPlatform.IntegrationTests.csproj --filter FullyQualifiedName~TeacherAssessmentSetupTests`: expected one passing test after the fix; it has not been run in this sandbox. The integration fixture specifically checks both eligible and ineligible teachers.

## 5. One timetable table per class

- **Fix:** `70a7261a5f420911eda7b7de2c655dddb587612b`; inspect: `git show 70a7261a5f420911eda7b7de2c655dddb587612b`. Wiring test: `git show 20e0cf3573740073bdb4e432fd876522e79d5a6e`.
- **Files/functions:** `frontend/web/src/components/teacher/class-timetable.tsx` (`ClassTimetables`, `groupLessonsByClass`, `dayName`), `frontend/web/src/components/teacher/teacher-portal-view.tsx` (`TeacherPortalView`), and `frontend/web/src/types/teacher.ts`.
- **Data:** Ada has generated timetable entries for both JSS 1 and JSS 2, including multiple periods and days.
- **Clicks:** Ada → My Timetable. Before, a single flat list mixed classes. After, each class has its own table ordered by day, period and time; every source entry, including identical entries, appears once. Print and PDF still receive the original complete timetable entries.
- **Recreate manually:** replace `<ClassTimetables lessons={data.timetable} />` inside `TeacherPortalView` with the old flat-list `<div ...>{data.timetable.map(...)}</div>` removed in `git show 70a7261a5f420911eda7b7de2c655dddb587612b -- frontend/web/src/components/teacher/teacher-portal-view.tsx`. Copy the deleted element only; keep the surrounding empty-state conditional.
- **Restore manually:** replace that copied flat-list element with exactly `<ClassTimetables lessons={data.timetable} />`. Keep the `ClassTimetables` import.
- **Focused check:** `cd frontend/web && node --test tests/teacher-class-timetable.mjs`. The view wiring assertion fails with the flat list and passes after restoration; the separate rendering test checks two tables, chronological periods, and the full count including duplicate fictional lessons.
