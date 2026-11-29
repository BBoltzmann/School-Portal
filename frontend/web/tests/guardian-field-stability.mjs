import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import { createRequire } from "node:module";
import { JSDOM } from "jsdom";
import ts from "typescript";
import React, { act } from "react";

// Exercise the actual dialog's React state and DOM reconciliation. Mock only
// the surrounding dialog/navigation primitives; the relationship inputs are real.
test("guardian relationship fields retain focus and DOM identity on updates in both modes", async () => {
  const dom = new JSDOM("<!doctype html><html><body><div id='root'></div></body></html>", {
    url: "http://localhost/",
  });
  const prior = { window: globalThis.window, document: globalThis.document, navigator: globalThis.navigator };
  globalThis.window = dom.window;
  globalThis.document = dom.window.document;
  Object.defineProperty(globalThis, "navigator", { configurable: true, value: dom.window.navigator });
  globalThis.IS_REACT_ACT_ENVIRONMENT = true;

  const require = createRequire(import.meta.url);
  const { createRoot } = require("react-dom/client");
  const source = fs.readFileSync(new URL("../src/components/students/add-guardian-dialog.tsx", import.meta.url), "utf8");
  const compiled = ts.transpileModule(source, { compilerOptions: {
    jsx: ts.JsxEmit.ReactJSX, module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020,
  } }).outputText;
  const box = ({ children }) => React.createElement("div", null, children);
  const ui = {
    Dialog: box, DialogContent: box, DialogDescription: box, DialogHeader: box, DialogTitle: box,
    DialogTrigger: ({ render }) => render,
    Button: ({ children, type = "button", onClick, disabled }) => React.createElement("button", { type, onClick, disabled }, children),
    Input: (props) => React.createElement("input", props),
  };
  const localRequire = (name) => {
    if (name === "next/navigation") return { useRouter: () => ({ refresh() {} }) };
    if (name === "lucide-react") return new Proxy({}, { get: () => () => null });
    if (name.startsWith("@/components/ui/")) return ui;
    return require(name);
  };
  const compiledModule = { exports: {} };
  new Function("require", "module", "exports", compiled)(localRequire, compiledModule, compiledModule.exports);
  const root = createRoot(document.getElementById("root"));

  try {
    await act(async () => root.render(React.createElement(compiledModule.exports.AddGuardianDialog, { studentId: "fictional-student" })));
    for (const mode of ["Create New", "Link Existing"]) {
      const modeButton = [...document.querySelectorAll("button")].find((button) => button.textContent.trim() === mode);
      assert.ok(modeButton, `${mode} tab exists`);
      await act(async () => modeButton.click());
      const select = document.querySelector("select");
      assert.ok(select);
      select.focus();
      const nextRelationship = select.value === "Father" ? "Mother" : "Father";
      await act(async () => {
        select.value = nextRelationship;
        select.dispatchEvent(new dom.window.Event("change", { bubbles: true }));
      });
      assert.equal(select.value, nextRelationship);
      assert.ok(document.querySelector("select") === select, "selection does not remount the field");
      assert.ok(document.activeElement === select, "selection retains focus");
      const checkbox = document.querySelector('input[type="checkbox"]');
      await act(async () => checkbox.click());
      assert.ok(document.querySelector("select") === select, "checkbox updates do not remount the field");
      assert.ok(document.activeElement === select);
    }
  } finally {
    await act(async () => root.unmount());
    dom.window.close();
    globalThis.window = prior.window;
    globalThis.document = prior.document;
    Object.defineProperty(globalThis, "navigator", { configurable: true, value: prior.navigator });
    delete globalThis.IS_REACT_ACT_ENVIRONMENT;
  }
});
