import { authenticatedBackendFetch } from "@/lib/api/authenticated-backend";

export async function GET() {
  try {
    const upstream = await authenticatedBackendFetch("/api/school-settings/exports/student-roster");
    if (!upstream) return Response.json({ error: "Sign in to export the student roster." }, { status: 401 });
    if (!upstream.ok) return Response.json({ error: "Unable to export the student roster." }, { status: upstream.status, headers: { "Cache-Control": "private, no-store" } });
    return new Response(upstream.body, { status: 200, headers: { "Content-Type": "application/json; charset=utf-8", "Content-Disposition": 'attachment; filename="student-roster.json"', "Cache-Control": "private, no-store, max-age=0", "X-Content-Type-Options": "nosniff" } });
  } catch { return Response.json({ error: "School service unavailable." }, { status: 503 }); }
}
