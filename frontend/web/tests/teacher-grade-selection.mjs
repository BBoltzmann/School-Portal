import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { test } from "node:test";
import assert from "node:assert/strict";
import ts from "typescript";
const source = readFileSync(new URL("../src/lib/teacher-assessment-selection.ts", import.meta.url), "utf8");
const js = ts.transpileModule(source, { compilerOptions: { module: ts.ModuleKind.CommonJS } }).outputText;
const compiled = { exports: {} };
new Function("require", "module", "exports", js)(createRequire(import.meta.url), compiled, compiled.exports);
const resolve = compiled.exports.resolveTeacherAssessmentSelection;
const setup = { classes: [{ id: "jss1" }, { id: "jss2" }], subjects: [{ id: "math" }] };
const allowed = [{ classGroupId: "jss1", subjectId: "math" }, { classGroupId: "jss2", subjectId: "math" }];
test("Mathematics selects the exact JSS 1 or JSS 2 class-subject pair", () => {
  for (const pair of allowed) assert.deepEqual(resolve(pair, allowed, setup), { kind: "selected", pair });
});
test("unassigned, incomplete and repeated query parameters never select a fallback roster", () => {
  assert.equal(resolve({ classGroupId: "jss3", subjectId: "math" }, allowed, setup).kind, "invalid");
  assert.equal(resolve({ classGroupId: "jss1" }, allowed, setup).kind, "invalid");
  assert.equal(resolve({ classGroupId: ["jss1", "jss2"], subjectId: "math" }, allowed, setup).kind, "invalid");
  assert.equal(resolve({}, allowed, setup).kind, "default");
});
