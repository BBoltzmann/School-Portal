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
new Function("require", "module", "exports", js)(name => name === "@/components/ui/button" ? { Button: props => { const p = { ...props }; delete p.variant; delete p.size; return React.createElement("button", p); } } : name === "@/lib/timetable-pdf" ? { downloadTimetablePdf() {}, printTimetable() {} } : require(name), compiled, compiled.exports);

test("failed term load never displays a previous schedule or allows regeneration", async () => {
  const dom = new JSDOM("<!doctype html><div id='root'></div>", { url: "http://localhost" });
  globalThis.window = dom.window; globalThis.document = dom.window.document; globalThis.IS_REACT_ACT_ENVIRONMENT = true;
  const { createRoot } = await import("react-dom/client");
  const timetable = { versionNumber: 1, entryCount: 1, generatedAtUtc: "2026-01-01T00:00:00Z", entries: [{ id: "e", classGroupId: "c", classGroupName: "JSS 1", academicLevelName: "Junior", staffMemberId: "t", staffName: "Teacher", subjectName: "Math", dayOfWeek: "Monday", periodNumber: 1, startTime: "08:00", endTime: "09:00" }] };
  globalThis.fetch = async url => url.includes("/history") ? { ok: true, json: async () => [] } : url.includes("/first") ? { ok: true, json: async () => timetable } : { status: 500, ok: false, json: async () => ({ error: "Server unavailable" }) };
  const readiness = { academicSessionName: "Session", readyClasses: 1, totalClasses: 1, coveredRequirementCount: 1, requirementCount: 1, weeklyCapacity: 5, canGenerate: true, issues: [] };
  const root = createRoot(document.getElementById("root"));
  await act(async () => root.render(React.createElement(compiled.exports.TimetableMvpPanel, { readiness, terms: [{ id: "first", name: "First" }, { id: "second", name: "Second" }], settings: null, schoolClasses: [{ id: "c", name: "JSS 1", academicLevelName: "Junior" }], schoolName: "School" })));
  assert.match(document.body.textContent, /Math/);
  const term = [...document.querySelectorAll("select")].find(item => [...item.options].some(option => option.value === "second"));
  await act(async () => { term.value = "second"; term.dispatchEvent(new window.Event("change", { bubbles: true })); });
  assert.match(document.body.textContent, /The timetable could not be loaded/);
  assert.doesNotMatch(document.body.textContent, /No timetable generated/);
  assert.doesNotMatch(document.body.textContent, /Math/);
  assert.equal([...document.querySelectorAll("button")].find(button => button.textContent.includes("Generate Timetable")).disabled, true);
  await act(async () => root.unmount()); dom.window.close();
});
