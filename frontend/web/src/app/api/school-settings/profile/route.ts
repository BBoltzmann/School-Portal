import { authenticatedBackendFetch } from "@/lib/api/authenticated-backend";

async function forward(request: Request, method: "GET" | "PUT") {
  if (method === "PUT" && request.headers.get("origin") !== new URL(request.url).origin) return Response.json({ error: "Invalid request origin." }, { status: 403 });
  try {
    const body = method === "PUT" ? await request.text() : undefined;
    const upstream = await authenticatedBackendFetch("/api/school-settings/profile", { method, ...(body !== undefined ? { headers: { "Content-Type": "application/json" }, body } : {}) });
    if (!upstream) return Response.json({ error: "Sign in to manage the school profile." }, { status: 401 });
    return new Response(await upstream.text(), { status: upstream.status, headers: { "Content-Type": "application/json", "Cache-Control": "private, no-store" } });
  } catch { return Response.json({ error: "School settings service unavailable." }, { status: 503 }); }
}
export const GET = (request: Request) => forward(request, "GET");
export const PUT = (request: Request) => forward(request, "PUT");
