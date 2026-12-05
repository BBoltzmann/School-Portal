import { NextResponse } from "next/server";
import { authenticatedBackendFetch } from "@/lib/api/authenticated-backend";

export async function POST(request: Request, { params }: { params: Promise<{ id: string; action: string }> }) {
  if (request.headers.get("origin") !== new URL(request.url).origin) return NextResponse.json({ error: "Invalid request origin." }, { status: 403 });
  const { id, action } = await params;
  if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id) || !["grant", "reissue"].includes(action)) return NextResponse.json({ error: "Invalid request." }, { status: 400 });
  const path = action === "grant" ? `/api/school-administrators/staff/${id}/grant` : `/api/school-administrators/${id}/reissue`;
  try {
    const response = await authenticatedBackendFetch(path, { method: "POST" });
    if (!response) return NextResponse.json({ error: "Not authenticated." }, { status: 401 });
    return NextResponse.json(await response.json().catch(() => ({ error: "Unexpected server response." })), { status: response.status, headers: { "Cache-Control": "no-store" } });
  } catch { return NextResponse.json({ error: "The school service is unavailable." }, { status: 502 }); }
}
