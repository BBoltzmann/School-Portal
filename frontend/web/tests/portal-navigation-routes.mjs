import { test } from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const src = fileURLToPath(new URL("../src", import.meta.url));
const portal = path.join(src, "app/app/[tenantSlug]/(portal)");
const read = (...parts) => fs.readFileSync(path.join(src, ...parts), "utf8");
const pageExists = (relative) => fs.existsSync(path.join(portal, relative, "page.tsx"));
const entries = (source, key) => [...source.matchAll(new RegExp(`${key}: "([^"]+)"`, "g"))].map(match => match[1]);

test("every administrator and teacher sidebar destination has a page", () => {
  const admin = entries(read("components/navigation/admin-navigation.ts"), "href");
  const teacher = entries(read("components/navigation/teacher-navigation.ts"), "href");
  assert.ok(admin.length > 10 && teacher.length > 4, "navigation entries must be discovered");
  for (const href of admin) assert.ok(pageExists(href), `missing administrator page: ${href}`);
  const teacherPage = read("app/app/[tenantSlug]/(portal)/teacher/[section]/page.tsx");
  const teacherView = read("components/teacher/teacher-portal-view.tsx");
  for (const href of teacher) {
    if (pageExists(href)) continue;
    assert.match(href, /^teacher\/[a-z]+$/);
    assert.ok(pageExists("teacher/[section]"));
    const section = href.slice("teacher/".length);
    assert.ok(teacherPage.includes(`section === "${section}"`) || teacherView.includes(`section === "${section}"`), `unsupported teacher section: ${section}`);
  }
});

test("landing pages link only to existing tenant pages", () => {
  for (const section of ["finance", "reports", "settings", "communication", "transport"]) {
    const page = read(`app/app/[tenantSlug]/(portal)/${section}/page.tsx`);
    assert.match(page, /PortalSectionLanding/);
    const destinations = entries(page, "path");
    assert.ok(destinations.length > 0, `${section} should offer a working destination`);
    for (const destination of destinations) assert.ok(pageExists(destination), `${section} links to missing page: ${destination}`);
  }
  const component = read("components/navigation/portal-section-landing.tsx");
  assert.match(component, /encodeURIComponent\(tenantSlug\)/);
  assert.match(component, /Not available yet/);
});

test("unimplemented areas are honest about feature availability", () => {
  assert.match(read("app/app/[tenantSlug]/(portal)/communication/page.tsx"), /not implemented/);
  assert.match(read("app/app/[tenantSlug]/(portal)/transport/page.tsx"), /not implemented/);
});
