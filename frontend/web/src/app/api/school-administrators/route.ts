import { NextResponse } from "next/server";
import { authenticatedBackendFetch } from "@/lib/api/authenticated-backend";

async function forward(method: "GET" | "POST", request: Request) {
  if (method === "POST" && request.headers.get("origin") !== new URL(request.url).origin) return NextResponse.json({ error: "Invalid request origin." }, { status: 403 });
  let body: string | undefined;
  if (method === "POST") {
    try { body = JSON.stringify(await request.json()); } catch { return NextResponse.json({ error: "Invalid request." }, { status: 400 }); }
  }
  try {
    const response = await authenticatedBackendFetch("/api/school-administrators/", { method, ...(body ? { headers: { "Content-Type": "application/json" }, body } : {}) });
    if (!response) return NextResponse.json({ error: "Not authenticated." }, { status: 401 });
    const result = await response.json().catch(() => ({ error: "Unexpected server response." }));
    return NextResponse.json(result, { status: response.status, headers: { "Cache-Control": "no-store" } });
  } catch { return NextResponse.json({ error: "The school service is unavailable." }, { status: 502 }); }
}
export const GET = (request: Request) => forward("GET", request);
export const POST = (request: Request) => forward("POST", request);
