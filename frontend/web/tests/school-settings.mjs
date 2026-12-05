import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";
import ts from "typescript";

const root = new URL("../src/", import.meta.url);
const read = name => fs.readFileSync(new URL(name, root), "utf8");
function loadRoute(file, backend) {
  const compiled = ts.transpileModule(read(file), { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 } }).outputText;
  const exports = {};
  vm.runInNewContext(compiled, { exports, Response, Request, URL, require: id => id === "@/lib/api/authenticated-backend" ? { authenticatedBackendFetch: backend } : assert.fail(`Unexpected import ${id}`) });
  return exports;
}

test("profile proxy rejects cross-origin changes and preserves upstream authorization", async () => {
  let calls = 0;
  const route = loadRoute("app/api/school-settings/profile/route.ts", async () => { calls++; return Response.json({ error: "Forbidden" }, { status: 403 }); });
  let response = await route.PUT(new Request("https://school.test/api/school-settings/profile", { method: "PUT", headers: { origin: "https://evil.test" }, body: "{}" }));
  assert.equal(response.status, 403); assert.equal(calls, 0);
  response = await route.PUT(new Request("https://school.test/api/school-settings/profile", { method: "PUT", headers: { origin: "https://school.test" }, body: "{}" }));
  assert.equal(response.status, 403); assert.equal(calls, 1); assert.match(response.headers.get("cache-control"), /no-store/);
});

test("roster export forwards auth denial and serves private attachment only on success", async () => {
  const unauth = loadRoute("app/api/school-settings/exports/student-roster/route.ts", async () => null);
  assert.equal((await unauth.GET()).status, 401);
  const denied = loadRoute("app/api/school-settings/exports/student-roster/route.ts", async () => new Response("", { status: 403 }));
  assert.equal((await denied.GET()).status, 403);
  const ok = loadRoute("app/api/school-settings/exports/student-roster/route.ts", async path => { assert.equal(path, "/api/school-settings/exports/student-roster"); return Response.json({ students: [] }); });
  const response = await ok.GET();
  assert.equal(response.status, 200); assert.match(response.headers.get("content-disposition"), /attachment/); assert.match(response.headers.get("cache-control"), /no-store/);
});

test("settings communicate export scope and do not claim verified backups", () => {
  const backup = read("app/app/[tenantSlug]/(portal)/settings/backups/page.tsx");
  assert.match(backup, /Free does not include automatic daily database backups/);
  assert.match(backup, /manual database dumps/);
  assert.match(backup, /not verified by this page/);
  assert.match(backup, /partial data export, not a database backup/);
  assert.match(backup, /personal information/);
  const analysis = read("app/app/[tenantSlug]/(portal)/settings/analysis/page.tsx");
  assert.match(analysis, /getDashboard/); assert.match(analysis, /finance.read/);
  const backend = fs.readFileSync(new URL("../../../backend/src/SchoolPlatform.Api/Endpoints/SchoolSettingsEndpoints.cs", import.meta.url), "utf8");
  assert.match(backend, /membership.TenantId == tenant.TenantId/);
  assert.match(backend, /membership.IsActive/);
  assert.match(backend, /school.profile.updated/);
  assert.match(backend, /school.student_roster.exported/);
});
