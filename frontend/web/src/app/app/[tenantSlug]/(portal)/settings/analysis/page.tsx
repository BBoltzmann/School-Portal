import Link from "next/link";
import { getDashboard } from "@/lib/api/dashboard";
import { getSessionContext } from "@/lib/auth/session";

export default async function SchoolAnalysisPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  const [data, session] = await Promise.all([getDashboard().catch(() => null), getSessionContext()]);
  if (!data || !session || session.tenantSlug !== tenantSlug) return <div><h1 className="text-2xl font-bold">School analysis</h1><p role="alert" className="mt-2 text-sm text-muted-foreground">Analysis is unavailable. Check your access and try again.</p></div>;
  const metrics: Array<[string, string | number, string]> = [
    ["Students", data.metrics.totalStudents, "All student directory records, including inactive."],
    ["Staff", data.metrics.totalStaff, "All staff directory records, including inactive."],
    ["Pending applications", data.metrics.pendingApplications, "Submitted or under review."],
  ];
  if (session.permissions.includes("finance.read")) {
    const amount = new Intl.NumberFormat("en-NG", { style: "currency", currency: data.metrics.feesCollected.currency || "NGN", maximumFractionDigits: 2 }).format(data.metrics.feesCollected.amount);
    metrics.push(["Fees collected", amount, "All-time non-reversed payments."]);
  }
  return <div className="space-y-6"><div><h1 className="text-2xl font-bold tracking-tight">School analysis</h1><p className="mt-1 text-sm text-muted-foreground">A snapshot from the school dashboard, not a predictive analysis.</p></div><section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Academic context</h2><p className="mt-2 text-sm text-muted-foreground">Session: {data.academic.currentSession?.name ?? "Not configured"} · Current term: {data.academic.currentTerm?.name ?? "No current term"}</p></section><div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">{metrics.map(([label, value, note]) => <section className="rounded-xl border bg-card p-5" key={label}><h2 className="text-sm text-muted-foreground">{label}</h2><p className="mt-2 text-2xl font-bold">{value}</p><p className="mt-2 text-xs text-muted-foreground">{note}</p></section>)}</div><Link href={`/app/${encodeURIComponent(tenantSlug)}/dashboard`} className="text-sm font-medium underline">Open dashboard</Link></div>;
}
