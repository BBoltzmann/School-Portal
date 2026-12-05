import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { test } from "node:test";
import assert from "node:assert/strict";
import { JSDOM } from "jsdom";
import ts from "typescript";
import React from "react";
import { renderToStaticMarkup } from "react-dom/server";

const require = createRequire(import.meta.url);
function compile(path, load) {
  const source = readFileSync(new URL(`../src/${path}`, import.meta.url), "utf8");
  const js = ts.transpileModule(source, { compilerOptions: { jsx: ts.JsxEmit.ReactJSX, module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 } }).outputText;
  const compiled = { exports: {} };
  new Function("require", "module", "exports", js)(load, compiled, compiled.exports);
  return compiled.exports;
}
const link = { __esModule: true, default: ({ href, children, ...props }) => React.createElement("a", { href, ...props }, children) };
const picker = compile("components/teacher/student-picker.tsx", name => name === "next/link" ? link : require(name));
const view = compile("components/teacher/teacher-portal-view.tsx", name => {
  if (name === "next/link") return link;
  if (name === "next/navigation") return { useParams: () => ({ tenantSlug: "example" }) };
  if (name === "@/components/teacher/student-picker") return picker;
  if (name === "@/components/teacher/class-timetable") return { ClassTimetables: () => null, dayName: day => String(day) };
  if (name === "@/lib/timetable-pdf") return { downloadTimetablePdf() {}, printTimetable() {} };
  if (name === "@/components/ui/button") return { Button: ({ children }) => React.createElement("button", null, children) };
  return require(name);
});
const subject = (subjectId, subjectName, classGroupId, className, studentCount) => ({ subjectId, subjectName, subjectCode: subjectId.toUpperCase(), classGroupId, className, levelName: "Secondary", studentCount });
const data = {
  profile: { name: "Teacher" }, academic: { sessionName: "Session", termName: "Term" }, classes: [], timetable: [],
  subjects: [subject("math", "Mathematics", "c2", "JSS 2", 1), subject("dt", "Digital Technology", "c3", "JSS 3", 0), subject("math", "Mathematics", "c1", "JSS 1", 2), subject("dt", "Digital Technology", "c1", "JSS 1", 2)],
  students: [{ id: "s3", name: "Chidi", admissionNumber: "003", classGroupId: "c2", className: "JSS 2" }, { id: "s2", name: "Bola", admissionNumber: "002", classGroupId: "c1", className: "JSS 1" }, { id: "s1", name: "Ada", admissionNumber: "001", classGroupId: "c1", className: "JSS 1" }],
};
function render(section, value = data) {
  return new JSDOM(renderToStaticMarkup(React.createElement(view.TeacherPortalView, { data: value, section, tenantSlug: "school two" }))).window.document;
}

test("subjects have one heading per subject, sorted class cards, and the correct class roster and grade links", () => {
  const doc = render("subjects");
  const sections = [...doc.querySelectorAll('section[aria-label$=" classes"]')];
  assert.deepEqual(sections.map(section => section.querySelector("h3").textContent.trim().split(" ").slice(0, -1).join(" ")), ["Digital Technology", "Mathematics"]);
  const math = sections[1];
  assert.deepEqual([...math.querySelectorAll("h4")].map(x => x.textContent), ["JSS 1", "JSS 2"]);
  const cards = [...math.querySelectorAll("h4")].map(h => h.parentElement);
  assert.match(cards[0].textContent, /Ada/); assert.match(cards[0].textContent, /Bola/); assert.doesNotMatch(cards[0].textContent, /Chidi/);
  assert.match(cards[1].textContent, /Chidi/); assert.doesNotMatch(cards[1].textContent, /Ada/);
  assert.match(cards[0].querySelector("a").getAttribute("href"), /^\/app\/school%20two\/teacher\/assessments\?classGroupId=c1&subjectId=math$/);
  assert.match(sections[0].textContent, /No students currently enrolled in this class/);
});

test("student lists and picker group by class on both the dashboard and My Students", () => {
  for (const section of ["dashboard", "students"]) {
    const doc = render(section);
    const groups = [...doc.querySelectorAll('section[aria-label$=" students"]')];
    assert.deepEqual(groups.map(group => group.querySelector("h3").textContent.trim()), ["JSS 1 · 2 students", "JSS 2 · 1 student"]);
    assert.deepEqual([...groups[0].querySelectorAll("li")].map(li => li.textContent), ["Ada001Report Card", "Bola002Report Card"]);
    assert.match(groups[1].textContent, /Chidi/); assert.doesNotMatch(groups[1].textContent, /Ada/);
    assert.equal(groups[0].querySelector("a").getAttribute("href"), "/app/school%20two/teacher/students/s1/reports");
    assert.deepEqual([...doc.querySelectorAll("optgroup")].map(group => group.label), ["JSS 1", "JSS 2"]);
  }
});

test("empty states and same-named classes do not merge distinct IDs", () => {
  const empty = { ...data, subjects: [], students: [] };
  assert.match(render("subjects", empty).body.textContent, /No subject assignments yet/);
  assert.match(render("students", empty).body.textContent, /No students are currently assigned/);
  const sameName = [...data.students, { id: "s4", name: "Dee", admissionNumber: "004", classGroupId: "other", className: "JSS 1" }];
  assert.equal(picker.groupStudentsByClass(sameName).length, 3);
});
