import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { test } from "node:test";
import assert from "node:assert/strict";
import { JSDOM } from "jsdom";
import ts from "typescript";
import React, { act } from "react";

const require = createRequire(import.meta.url);
const source = readFileSync(new URL("../src/components/academics/school-subjects-catalogue.tsx", import.meta.url), "utf8");
const js = ts.transpileModule(source, { compilerOptions: { jsx: ts.JsxEmit.ReactJSX, module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 } }).outputText;
const compiled = { exports: {} };
let refreshes = 0;
const wrap = tag => {
  function Wrapper({ children, ...props }) { return React.createElement(tag, props, children); }
  Wrapper.displayName = `Mock${tag}`;
  return Wrapper;
};
const load = name => {
  if (name === "next/link") return { __esModule: true, default: wrap("a") };
  if (name === "next/navigation") return { useRouter: () => ({ refresh: () => { refreshes++; } }) };
  if (name === "@/components/academics/create-subject-dialog") return { CreateSubjectDialog: () => null };
  if (name === "@/components/academics/subject-actions") return { SubjectActions: () => null };
  if (name === "@/components/ui/button") return { Button: props => { const buttonProps = { ...props }; delete buttonProps.variant; delete buttonProps.size; return React.createElement("button", buttonProps); } };
  if (name === "@/components/ui/dialog") return { Dialog: ({ open, children }) => open ? React.createElement("div", { role: "dialog" }, children) : null, DialogContent: wrap("div"), DialogDescription: wrap("p"), DialogHeader: wrap("div"), DialogTitle: wrap("h2") };
  return require(name);
};
new Function("require", "module", "exports", js)(load, compiled, compiled.exports);
const { SchoolSubjectsCatalogue, eligibleClasses } = compiled.exports;
const subjects = [
  { id: "math", name: "Mathematics", code: "MTH", category: "Core", isActive: true },
  { id: "dt", name: "Digital Technology", code: "DT", category: "Core", isActive: true },
  { id: "old", name: "Old Subject", code: "OLD", category: "Elective", isActive: false },
];
const setup = {
  currentSession: { id: "session", name: "2026/27" },
  teachingStaff: [{ id: "teacher", name: "Ada Teacher", staffNumber: "T01" }],
  subjects: subjects.filter(s => s.isActive),
  classes: [
    { id: "default", name: "JSS 1", academicLevelName: "Junior", usesCustomSubjectOffering: false, offeredSubjectIds: [] },
    { id: "custom-yes", name: "JSS 2", academicLevelName: "Junior", usesCustomSubjectOffering: true, offeredSubjectIds: ["dt"] },
    { id: "custom-no", name: "JSS 3", academicLevelName: "Junior", usesCustomSubjectOffering: true, offeredSubjectIds: ["math"] },
  ],
};

test("class eligibility respects custom offerings and default mode", () => {
  assert.deepEqual(eligibleClasses(setup, "dt").map(x => x.id), ["default", "custom-yes"]);
  assert.deepEqual(eligibleClasses(setup, "math").map(x => x.id), ["default", "custom-no"]);
});

test("catalogue lists full school subjects and assigns only the selected subject, teacher, class and session", async () => {
  const dom = new JSDOM("<!doctype html><div id='root'></div>", { url: "http://localhost" });
  globalThis.window = dom.window;
  globalThis.document = dom.window.document;
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;
  const { createRoot } = await import("react-dom/client");
  const root = createRoot(document.getElementById("root"));
  const requests = [];
  globalThis.fetch = async (url, options) => { requests.push({ url, ...options }); return requests.length === 1 ? { ok: false, json: async () => ({ error: "Assignment already exists." }) } : { ok: true, json: async () => ({}) }; };
  await act(async () => root.render(React.createElement(SchoolSubjectsCatalogue, { tenantSlug: "school", subjects, setup })));
  assert.match(document.body.textContent, /Showing 3 of 3 subjects/);
  assert.match(document.body.textContent, /Old Subject/);
  assert.equal(document.querySelector('[aria-label="Assign Old Subject to teacher"]').disabled, true);
  const filters = document.querySelectorAll('section[aria-label="School subject catalogue"] select');
  await act(async () => { filters[0].value = "Elective"; filters[0].dispatchEvent(new window.Event("change", { bubbles: true })); });
  assert.match(document.body.textContent, /Showing 1 of 3 subjects/);
  assert.equal(document.querySelector('[aria-label="Assign Digital Technology to teacher"]'), null);
  await act(async () => { filters[0].value = "all"; filters[0].dispatchEvent(new window.Event("change", { bubbles: true })); });
  await act(async () => document.querySelector('[aria-label="Assign Digital Technology to teacher"]').click());
  const dialog = document.querySelector('[role="dialog"]');
  assert.match(dialog.textContent, /Assign Digital Technology/);
  const selects = dialog.querySelectorAll("select");
  assert.deepEqual([...selects[1].options].map(x => x.value), ["", "default", "custom-yes"]);
  assert.equal(requests.length, 0);
  await act(async () => { selects[0].value = "teacher"; selects[0].dispatchEvent(new window.Event("change", { bubbles: true })); selects[1].value = "custom-yes"; selects[1].dispatchEvent(new window.Event("change", { bubbles: true })); });
  await act(async () => dialog.querySelector("form").dispatchEvent(new window.Event("submit", { bubbles: true, cancelable: true })));
  assert.equal(requests.length, 1);
  assert.equal(requests[0].url, "/api/teaching-assignments");
  assert.deepEqual(JSON.parse(requests[0].body), { staffMemberId: "teacher", academicSessionId: "session", classGroupId: "custom-yes", subjectId: "dt" });
  assert.match(dialog.querySelector('[role="alert"]').textContent, /Assignment already exists/);
  assert.equal(document.querySelector('[role="status"]'), null);
  await act(async () => dialog.querySelector("form").dispatchEvent(new window.Event("submit", { bubbles: true, cancelable: true })));
  assert.equal(requests.length, 2);
  assert.match(document.querySelector('[role="status"]').textContent, /Digital Technology assigned to Ada Teacher for JSS 2/);
  assert.equal(refreshes, 1);
  await act(async () => root.unmount());
  dom.window.close();
});

test("school catalogue is admin navigation and the route checks role and tenant", () => {
  const read = path => readFileSync(new URL(`../src/${path}`, import.meta.url), "utf8");
  assert.match(read("components/navigation/admin-navigation.ts"), /title: "School Subjects"/);
  assert.match(read("components/navigation/teacher-navigation.ts"), /title: "My Subjects"/);
  assert.doesNotMatch(read("components/navigation/teacher-navigation.ts"), /School Subjects/);
  const page = read("app/app/[tenantSlug]/(portal)/school-subjects/page.tsx");
  assert.match(page, /session\.tenantSlug !== tenantSlug/);
  assert.match(page, /!hasAdministratorRole\(session\.roles\)/);
  assert.match(page, /getAcademicSetup\(\)/);
  assert.match(page, /getTeachingAssignmentSetup\(\)/);
  assert.match(read("app/api/teaching-assignments/route.ts"), /authenticatedBackendFetch/);
});
