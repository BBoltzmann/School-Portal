import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { test } from "node:test";
import assert from "node:assert/strict";
import { JSDOM } from "jsdom";
import ts from "typescript";
import React, { act } from "react";

const require = createRequire(import.meta.url);
function compile(path, load) {
  const source = readFileSync(new URL(`../src/${path}`, import.meta.url), "utf8");
  const js = ts.transpileModule(source, { compilerOptions: { jsx: ts.JsxEmit.ReactJSX, module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 } }).outputText;
  const compiled = { exports: {} };
  new Function("require", "module", "exports", js)(load, compiled, compiled.exports);
  return compiled.exports;
}

test("administrator UI loads accounts and grants access only after confirmation", async () => {
  const dom = new JSDOM("<!doctype html><div id='root'></div>", { url: "https://school.test" });
  globalThis.window = dom.window; globalThis.document = dom.window.document; globalThis.IS_REACT_ACT_ENVIRONMENT = true;
  const { createRoot } = await import("react-dom/client");
  const mod = compile("components/staff/school-administrators.tsx", name => {
    if (name === "@/components/ui/button") return { Button: props => { const p = { ...props }; delete p.variant; return React.createElement("button", p); } };
    if (name === "@/components/ui/input") return { Input: props => React.createElement("input", props) };
    return require(name);
  });
  const calls = [];
  globalThis.fetch = async (url, options = {}) => {
    calls.push({ url, method: options.method ?? "GET" });
    return { ok: true, json: async () => options.method === "POST" ? { granted: true } : [{ id: "a", firstName: "School", lastName: "Admin", email: "admin@example.test", isActivated: true }] };
  };
  const root = createRoot(document.getElementById("root"));
  await act(async () => root.render(React.createElement(mod.SchoolAdministrators, { staff: [{ id: "c", firstName: "A", lastName: "Teacher", email: "a@example.test" }] })));
  assert.match(document.body.textContent, /School Admin/);
  const select = document.querySelector("select");
  await act(async () => { select.value = "c"; select.dispatchEvent(new window.Event("change", { bubbles: true })); });
  window.confirm = () => false;
  const grant = [...document.querySelectorAll("button")].find(button => button.textContent === "Grant administrator access");
  await act(async () => grant.click());
  assert.equal(calls.filter(call => call.method === "POST").length, 0);
  window.confirm = () => true;
  await act(async () => grant.click());
  assert.equal(calls.filter(call => call.method === "POST")[0].url, "/api/school-administrators/c/grant");
  assert.match(document.body.textContent, /sign out and sign in again/);
  await act(async () => root.unmount()); dom.window.close();
});

test("administrator routes reject cross-origin mutations and invalid IDs before forwarding", async () => {
  let forwarded = 0;
  const load = name => name === "@/lib/api/authenticated-backend" ? { authenticatedBackendFetch: async () => { forwarded++; return new Response(JSON.stringify({ ok: true }), { headers: { "Content-Type": "application/json" } }); } } : require(name);
  const main = compile("app/api/school-administrators/route.ts", load);
  const action = compile("app/api/school-administrators/[id]/[action]/route.ts", load);
  const cross = new Request("https://school.test/api/school-administrators", { method: "POST", headers: { origin: "https://evil.test" }, body: "{}" });
  assert.equal((await main.POST(cross)).status, 403);
  const invalid = new Request("https://school.test/api/school-administrators/a/grant", { method: "POST", headers: { origin: "https://school.test" } });
  assert.equal((await action.POST(invalid, { params: Promise.resolve({ id: "a", action: "grant" }) })).status, 400);
  assert.equal(forwarded, 0);
});

test("page and backend require school admin and management permissions", () => {
  const page = readFileSync(new URL("../src/app/app/[tenantSlug]/(portal)/administrators/page.tsx", import.meta.url), "utf8");
  const backend = readFileSync(new URL("../../../backend/src/SchoolPlatform.Api/Endpoints/SchoolAdministratorEndpoints.cs", import.meta.url), "utf8");
  assert.match(page, /session\.tenantSlug !== tenantSlug/);
  assert.match(page, /users\.manage/); assert.match(page, /roles\.manage/);
  assert.match(backend, /membership\.TenantId == tenantId/);
  assert.match(backend, /staff\.TenantId == tenantId/);
  assert.match(backend, /Never attach a global account by email/);
  assert.match(backend, /RandomNumberGenerator\.GetBytes\(32\)/);
  assert.match(backend, /CacheControl = "no-store"/);
});
