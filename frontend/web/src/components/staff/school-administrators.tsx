"use client";

import { useCallback, useEffect, useState } from "react";
import type { StaffMember } from "@/types/staff";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

type Administrator = { id: string; firstName: string; lastName: string; email: string; isActivated: boolean };
type Invitation = { inviteUrl: string; expiresAtUtc: string };

export function SchoolAdministrators({ staff }: { staff: StaffMember[] }) {
  const [admins, setAdmins] = useState<Administrator[] | null>(null);
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");
  const [link, setLink] = useState<Invitation | null>(null);
  const [busy, setBusy] = useState(false);
  const [firstName, setFirstName] = useState("");
  const [lastName, setLastName] = useState("");
  const [email, setEmail] = useState("");
  const [staffId, setStaffId] = useState("");
  const load = useCallback(async () => {
    const response = await fetch("/api/school-administrators", { cache: "no-store" });
    if (!response.ok) throw new Error("Unable to load administrators.");
    setAdmins(await response.json());
  }, []);
  // Fetch the authoritative list when this client view mounts.
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(() => { void load().catch(() => setError("Unable to load administrators.")); }, [load]);
  async function request(path: string, data?: unknown) {
    setBusy(true); setError(""); setMessage(""); setLink(null);
    try {
      const response = await fetch(path, { method: "POST", ...(data ? { headers: { "Content-Type": "application/json" }, body: JSON.stringify(data) } : {}) });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error ?? "Unable to complete this request.");
      if (result.inviteUrl) setLink(result);
      else setMessage("Administrator access granted. The staff member should sign out and sign in again.");
      await load();
      return true;
    } catch (reason) { setError(reason instanceof Error ? reason.message : "Unable to complete this request."); return false; }
    finally { setBusy(false); }
  }
  async function create(event: React.FormEvent) {
    event.preventDefault();
    if (!window.confirm("Invite this person as a full school administrator? They will have school-wide access.")) return;
    if (await request("/api/school-administrators", { firstName, lastName, email })) { setFirstName(""); setLastName(""); setEmail(""); }
  }
  async function grant() {
    if (!staffId || !window.confirm("Grant this staff member full school administrator access?")) return;
    await request(`/api/school-administrators/${staffId}/grant`);
  }
  return <div className="space-y-6">
    <div><h1 className="text-3xl font-bold">Administrators</h1><p className="mt-1 text-sm text-muted-foreground">Administrators have full school-wide access. Create staff records separately under Staff.</p></div>
    {error && <p role="alert" className="rounded-lg border border-red-200 bg-red-50 p-4 text-sm text-red-800">{error}</p>}
    {message && <p role="status" className="rounded-lg border p-4 text-sm">{message}</p>}
    {link && <section className="rounded-lg border border-amber-300 bg-amber-50 p-4"><h2 className="font-semibold">Share this private invitation securely</h2><p className="mt-1 text-sm">Expires {new Date(link.expiresAtUtc).toLocaleString()}. The link is displayed only now; it is not emailed automatically. If lost, issue another below.</p><input readOnly aria-label="Administrator invitation link" value={link.inviteUrl} className="mt-3 w-full rounded border bg-white p-2 text-sm" onFocus={event => event.currentTarget.select()} /></section>}
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Invite a new administrator</h2><p className="mt-1 text-sm text-muted-foreground">For a new email address. The recipient sets their own password.</p><form onSubmit={create} className="mt-4 grid gap-3 sm:grid-cols-3"><label className="text-sm">First name<Input value={firstName} maxLength={100} required onChange={e => setFirstName(e.target.value)} /></label><label className="text-sm">Last name<Input value={lastName} maxLength={100} required onChange={e => setLastName(e.target.value)} /></label><label className="text-sm">Email<Input type="email" value={email} maxLength={320} required onChange={e => setEmail(e.target.value)} /></label><Button disabled={busy} type="submit">Create invitation</Button></form></section>
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Grant access to existing staff</h2><p className="mt-1 text-sm text-muted-foreground">The staff member must already have an active school login. Their existing teacher access is retained.</p><div className="mt-4 flex flex-wrap gap-3"><select aria-label="Staff member" value={staffId} onChange={e => setStaffId(e.target.value)} className="h-10 min-w-64 rounded-md border bg-background px-3 text-sm"><option value="">Select staff member</option>{staff.map(item => <option key={item.id} value={item.id}>{item.firstName} {item.lastName} · {item.email ?? item.staffNumber}</option>)}</select><Button type="button" variant="outline" onClick={() => void grant()} disabled={busy || !staffId}>Grant administrator access</Button></div></section>
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Current administrators</h2>{admins === null ? <p className="mt-3 text-sm text-muted-foreground">Loading…</p> : <ul className="mt-3 divide-y">{admins.map(admin => <li key={admin.id} className="flex flex-wrap items-center justify-between gap-3 py-3"><div><p className="font-medium">{admin.firstName} {admin.lastName}</p><p className="text-sm text-muted-foreground">{admin.email} · {admin.isActivated ? "Active" : "Awaiting setup"}</p></div>{!admin.isActivated && <Button type="button" variant="outline" disabled={busy} onClick={() => { if (window.confirm("Replace this administrator's previous setup link?")) void request(`/api/school-administrators/${admin.id}/reissue`); }}>Issue new link</Button>}</li>)}</ul>}</section>
  </div>;
}
