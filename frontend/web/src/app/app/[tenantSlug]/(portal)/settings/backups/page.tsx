import { redirect } from "next/navigation";
import { getSessionContext } from "@/lib/auth/session";

export default async function SchoolBackupsPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  const session = await getSessionContext();
  if (!session || session.tenantSlug !== tenantSlug || !session.roles.includes("Administrator") || !session.permissions.includes("users.manage") || !session.permissions.includes("roles.manage")) redirect(`/app/${encodeURIComponent(tenantSlug)}/dashboard`);
  return <div className="space-y-6"><div><h1 className="text-2xl font-bold tracking-tight">Backups and exports</h1><p className="mt-1 text-sm text-muted-foreground">Protect school data with a tested backup and careful handling of exports.</p></div>
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Supabase managed backups</h2><p className="mt-2 text-sm text-muted-foreground">Backup availability, schedule, retention, cost and restore capability depend on the Supabase project and plan. They are not verified by this page. A project owner should review backups in the Supabase dashboard and periodically test restoration to an isolated environment. Database backups may not include stored files.</p><a href="https://supabase.com/dashboard" target="_blank" rel="noopener noreferrer" className="mt-4 inline-flex text-sm font-medium underline">Open Supabase dashboard</a></section>
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Student roster export</h2><p className="mt-2 text-sm text-muted-foreground">Download this school’s student directory and current enrolment details as JSON. This file contains personal information; store it securely and restrict access.</p><p className="mt-2 text-sm text-muted-foreground">This is a partial data export, not a database backup or a restore file. It excludes other school data, history, documents, credentials and configuration.</p>{session.permissions.includes("students.read") ? <a href="/api/school-settings/exports/student-roster" className="mt-4 inline-flex rounded-md border px-4 py-2 text-sm font-medium hover:bg-muted">Download student roster</a> : <p className="mt-4 text-sm text-muted-foreground">Student-read permission is required to export the roster.</p>}</section>
  </div>;
}
