import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { test } from "node:test";
import assert from "node:assert/strict";
import { JSDOM } from "jsdom";
import ts from "typescript";
import React, { act } from "react";

const require = createRequire(import.meta.url);
const source = readFileSync(new URL("../src/components/timetable/timetable-mvp-panel.tsx", import.meta.url), "utf8");
const js = ts.transpileModule(source, { compilerOptions: { jsx: ts.JsxEmit.ReactJSX, module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 } }).outputText;
const compiled = { exports: {} };
const load = name => {
  if (name === "@/components/ui/button") return { Button: props => { const p = { ...props }; delete p.variant; delete p.size; return React.createElement("button", p); } };
  if (name === "@/lib/timetable-pdf") return { downloadTimetablePdf() {}, printTimetable() {} };
  return require(name);
};
new Function("require", "module", "exports", js)(load, compiled, compiled.exports);
const { TimetableMvpPanel, timetableClassOptions, timetableLines, periodColumns } = compiled.exports;
const schoolClasses = [{ id: "c1", name: "JSS 1", academicLevelName: "Junior" }, { id: "c2", name: "JSS 2", academicLevelName: "Junior" }, { id: "c3", name: "JSS 3", academicLevelName: "Junior" }, { id: "c4", name: "SS 1", academicLevelName: "Senior" }];
const entry = { id: "entry", classGroupId: "c1", classGroupName: "JSS 1", academicLevelName: "Junior", subjectId: "m", subjectName: "Math", staffMemberId: "t", staffName: "Teacher", dayOfWeek: "Monday", periodNumber: 1, startTime: "08:00:00", endTime: "09:00:00" };
const timetable = { id: "tt", generatedAtUtc: "2026-01-01T00:00:00Z", versionNumber: 1, entryCount: 1, entries: [entry] };
const settings = { periodDurationMinutes: 60, days: [{ id: "d", dayOfWeek: "Monday", startTime: "08:00:00", endTime: "09:00:00", nonTeachingBlocks: [] }] };
const readiness = { academicSessionName: "2026/27", readyClasses: 1, totalClasses: 4, coveredRequirementCount: 1, requirementCount: 1, weeklyCapacity: 5, canGenerate: false, issues: [{ code: "CLASS_REQUIREMENTS_MISSING", message: "JSS 3 needs requirements" }] };

test("all active classes appear alongside scheduled inactive classes without duplicating IDs", () => {
  const old = { ...entry, classGroupId: "old", classGroupName: "Former class" };
  const result = timetableClassOptions(schoolClasses, [entry, entry, old]);
  assert.deepEqual(new Set(result.map(x => x.id)), new Set(["c1", "c2", "c3", "c4", "old"]));
  assert.match(result.find(x => x.id === "old").name, /not in active classes/);
  assert.equal(timetableClassOptions(schoolClasses, []).length, 4);
  const lines = timetableLines(timetable, settings, "2026/27", "First", "master", undefined, undefined, "School", result);
  assert.ok(lines.includes("Classes with no lessons scheduled:"));
  assert.ok(lines.includes("Junior — JSS 3"));
  assert.ok(!lines.includes("Junior — JSS 1"));
});

test("master columns follow teaching segments around breaks and preserve saved times after settings change", () => {
  const config = { periodDurationMinutes: 60, days: [{ dayOfWeek: "Monday", startTime: "08:00:00", endTime: "12:30:00", nonTeachingBlocks: [{ id: "break", name: "Break", startTime: "09:30:00", endTime: "10:00:00" }] }] };
  const columns = periodColumns(config, "Monday", [{ ...entry, startTime: "10:00:00", endTime: "11:00:00", periodNumber: 2 }, { ...entry, startTime: "13:00:00", endTime: "14:00:00" }]);
  assert.deepEqual(columns.map(column => [column.start, column.end, column.blockName ?? column.label]), [["08:00", "09:00", "P1 · 08:00–09:00"], ["09:30", "10:00", "Break"], ["10:00", "11:00", "P2 · 10:00–11:00"], ["11:00", "12:00", "P3 · 11:00–12:00"], ["13:00", "14:00", "Saved · 13:00–14:00"]]);
  assert.equal(periodColumns(null, "Monday", [entry]).length, 1);
});

test("admin selector and master view include unscheduled classes without presenting a false timetable", async () => {
  const dom = new JSDOM("<!doctype html><div id='root'></div>", { url: "http://localhost" });
  globalThis.window = dom.window; globalThis.document = dom.window.document; globalThis.IS_REACT_ACT_ENVIRONMENT = true;
  const { createRoot } = await import("react-dom/client");
  const requests = [];
  globalThis.fetch = async url => { requests.push(url); return url.endsWith("/history") ? { ok: true, json: async () => [] } : { ok: true, json: async () => timetable }; };
  const root = createRoot(document.getElementById("root"));
  await act(async () => root.render(React.createElement(TimetableMvpPanel, { readiness, terms: [{ id: "term", name: "First" }], settings, schoolClasses, schoolName: "School" })));
  const select = [...document.querySelectorAll("select")].find(item => [...item.options].some(option => option.value === "c3"));
  assert.ok(select);
  assert.deepEqual([...select.options].map(option => option.value), ["c1", "c2", "c3", "c4"]);
  await act(async () => { select.value = "c3"; select.dispatchEvent(new window.Event("change", { bubbles: true })); });
  assert.match(document.querySelector('[role="status"]').textContent, /No lessons have been scheduled for this class/);
  assert.equal([...document.querySelectorAll("button")].some(button => button.textContent.includes("Download Class PDF")), false);
  const generateClass = [...document.querySelectorAll("button")].find(button => button.textContent.includes("Generate / Regenerate This Class"));
  assert.equal(generateClass.disabled, true);
  assert.equal(requests.length, 2);
  await act(async () => [...document.querySelectorAll("button")].find(button => button.textContent === "Master").click());
  const row = [...document.querySelectorAll("tr")].find(item => item.textContent.includes("JSS 3"));
  assert.match(row.textContent, /No lessons scheduled/);
  assert.equal(requests.length, 2);
  await act(async () => root.unmount()); dom.window.close();
});

test("the timetable page passes the school's class list to the viewer", () => {
  const page = readFileSync(new URL("../src/app/app/[tenantSlug]/(portal)/timetable/page.tsx", import.meta.url), "utf8");
  assert.match(page, /schoolClasses=\{setup.classes\}/);
});
