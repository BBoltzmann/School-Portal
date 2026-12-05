"use client";

import Link from "next/link";
import { useMemo, useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import { BookOpen, LoaderCircle, UserPlus } from "lucide-react";

import { CreateSubjectDialog } from "@/components/academics/create-subject-dialog";
import { SubjectActions } from "@/components/academics/subject-actions";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import type { Subject } from "@/types/academics";
import type { TeachingAssignmentSetup } from "@/types/teaching-assignments";

type Props = { tenantSlug: string; subjects: Subject[]; setup: TeachingAssignmentSetup };

/** A class with a custom offering only accepts subjects explicitly offered by that class. */
export function eligibleClasses(setup: TeachingAssignmentSetup, subjectId: string) {
  return setup.classes.filter(item => !item.usesCustomSubjectOffering || item.offeredSubjectIds.includes(subjectId));
}

export function SchoolSubjectsCatalogue({ tenantSlug, subjects, setup }: Props) {
  const router = useRouter();
  const [search, setSearch] = useState("");
  const [category, setCategory] = useState("all");
  const [status, setStatus] = useState("all");
  const [selected, setSelected] = useState<Subject | null>(null);
  const [teacherId, setTeacherId] = useState("");
  const [classId, setClassId] = useState("");
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const categories = useMemo(() => [...new Set(subjects.map(subject => subject.category))].sort(), [subjects]);
  const filtered = useMemo(() => {
    const query = search.trim().toLocaleLowerCase();
    return subjects.filter(subject =>
      (!query || `${subject.name} ${subject.code}`.toLocaleLowerCase().includes(query)) &&
      (category === "all" || subject.category === category) &&
      (status === "all" || subject.isActive === (status === "active"))
    ).sort((a, b) => a.name.localeCompare(b.name));
  }, [subjects, search, category, status]);
  const classes = selected ? eligibleClasses(setup, selected.id) : [];
  const base = `/app/${encodeURIComponent(tenantSlug)}`;

  function openAssignment(subject: Subject) {
    setSelected(subject);
    setTeacherId("");
    setClassId("");
    setError(null);
    setNotice(null);
  }

  async function assign(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!selected || !selected.isActive || !setup.currentSession ||
        !setup.subjects.some(subject => subject.id === selected.id) ||
        !setup.teachingStaff.some(teacher => teacher.id === teacherId) ||
        !classes.some(item => item.id === classId)) {
      setError("Choose an active subject, an available teacher and an eligible class for the current session.");
      return;
    }
    setSaving(true);
    setError(null);
    try {
      const response = await fetch("/api/teaching-assignments", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ staffMemberId: teacherId, academicSessionId: setup.currentSession.id, classGroupId: classId, subjectId: selected.id }),
      });
      const result = await response.json().catch(() => ({}));
      if (!response.ok) {
        setError(typeof result.error === "string" ? result.error : "Unable to create the teaching assignment.");
        return;
      }
      const teacher = setup.teachingStaff.find(item => item.id === teacherId);
      const classGroup = classes.find(item => item.id === classId);
      setNotice(`${selected.name} assigned to ${teacher?.name} for ${classGroup?.name} in ${setup.currentSession.name}.`);
      setSelected(null);
      router.refresh();
    } catch {
      setError("Unable to connect to the server. Please try again.");
    } finally {
      setSaving(false);
    }
  }

  return <div className="space-y-6">
    <div className="flex flex-wrap items-start justify-between gap-4">
      <div>
        <h1 className="text-3xl font-bold tracking-tight">School Subjects</h1>
        <p className="mt-1 max-w-3xl text-sm text-muted-foreground">The full school catalogue, separate from a teacher’s My Subjects. Assign an active subject to a teacher and class for the current session.</p>
      </div>
      <CreateSubjectDialog />
    </div>
    <div className="rounded-lg border bg-muted/30 p-4 text-sm text-muted-foreground">
      Subjects in this catalogue are not automatically offered to every class or assigned to every teacher. For classes with custom offerings, first select the subject under <Link className="font-medium text-foreground underline" href={`${base}/academics`}>Academic Setup</Link>. Add a new teacher in <Link className="font-medium text-foreground underline" href={`${base}/staff`}>Staff</Link> before assigning them.
    </div>
    {notice && <p role="status" className="rounded-lg border border-green-200 bg-green-50 p-3 text-sm text-green-800">{notice}</p>}
    <section className="overflow-hidden rounded-xl border bg-card shadow-sm" aria-label="School subject catalogue">
      <div className="flex flex-wrap items-end gap-3 border-b p-5">
        <label className="min-w-48 flex-1 text-sm font-medium">Search subjects
          <input value={search} onChange={event => setSearch(event.target.value)} placeholder="Name or code" className="mt-1 block h-10 w-full rounded-md border bg-background px-3 font-normal" />
        </label>
        <label className="text-sm font-medium">Category
          <select value={category} onChange={event => setCategory(event.target.value)} className="mt-1 block h-10 rounded-md border bg-background px-3 font-normal"><option value="all">All categories</option>{categories.map(item => <option key={item} value={item}>{item}</option>)}</select>
        </label>
        <label className="text-sm font-medium">Status
          <select value={status} onChange={event => setStatus(event.target.value)} className="mt-1 block h-10 rounded-md border bg-background px-3 font-normal"><option value="all">All statuses</option><option value="active">Active</option><option value="inactive">Inactive</option></select>
        </label>
      </div>
      <p className="px-5 pt-4 text-sm text-muted-foreground">Showing {filtered.length} of {subjects.length} subjects</p>
      {filtered.length ? <div className="overflow-x-auto"><table className="w-full text-left text-sm">
        <thead className="border-b text-xs text-muted-foreground"><tr><th className="px-5 py-3">Subject</th><th className="px-3 py-3">Code</th><th className="px-3 py-3">Category</th><th className="px-3 py-3">Status</th><th className="px-3 py-3"><span className="sr-only">Actions</span></th></tr></thead>
        <tbody>{filtered.map(subject => <tr key={subject.id} className="border-b last:border-b-0">
          <td className="px-5 py-3 font-medium">{subject.name}</td><td className="px-3 py-3 font-mono text-xs">{subject.code}</td><td className="px-3 py-3">{subject.category}</td>
          <td className="px-3 py-3">{subject.isActive ? "Active" : "Inactive"}</td>
          <td className="px-3 py-3"><div className="flex items-center justify-end gap-2"><Button type="button" variant="outline" size="sm" disabled={!subject.isActive} onClick={() => openAssignment(subject)} aria-label={`Assign ${subject.name} to teacher`}><UserPlus className="h-4 w-4" /> Assign</Button><SubjectActions subject={subject} /></div></td>
        </tr>)}</tbody>
      </table></div> : <div className="p-10 text-center text-sm text-muted-foreground"><BookOpen className="mx-auto mb-3 h-8 w-8" />No subjects match your filters.</div>}
    </section>
    <Dialog open={selected !== null} onOpenChange={open => { if (!open && !saving) setSelected(null); }}>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader><DialogTitle>Assign {selected?.name}</DialogTitle><DialogDescription>Choose a teacher and eligible class for the current academic session. This creates one teaching assignment.</DialogDescription></DialogHeader>
        {!setup.currentSession ? <p className="rounded-md border border-amber-200 bg-amber-50 p-3 text-sm text-amber-800">Set a current academic session in Academic Setup before assigning subjects.</p> : <form onSubmit={assign} className="space-y-4">
          <p className="text-sm">Session: <strong>{setup.currentSession.name}</strong></p>
          <label className="block text-sm font-medium">Teacher<select required value={teacherId} onChange={event => setTeacherId(event.target.value)} className="mt-1 block h-10 w-full rounded-md border bg-background px-3 font-normal"><option value="">Select a teacher</option>{setup.teachingStaff.map(teacher => <option key={teacher.id} value={teacher.id}>{teacher.name} · {teacher.staffNumber}</option>)}</select></label>
          {!setup.teachingStaff.length && <p className="text-sm text-muted-foreground">No active teaching staff found. Add a teacher in Staff first.</p>}
          <label className="block text-sm font-medium">Class<select required value={classId} onChange={event => setClassId(event.target.value)} className="mt-1 block h-10 w-full rounded-md border bg-background px-3 font-normal"><option value="">Select a class</option>{classes.map(item => <option key={item.id} value={item.id}>{item.academicLevelName} — {item.name}</option>)}</select></label>
          <p className="text-xs text-muted-foreground">Only eligible classes appear. If a class uses custom offerings, add this subject to that class in Academic Setup first.</p>
          {!classes.length && <p className="text-sm text-muted-foreground">No eligible classes available for this subject.</p>}
          {error && <p role="alert" className="rounded-md border border-red-200 bg-red-50 p-3 text-sm text-red-700">{error}</p>}
          <div className="flex justify-end gap-2 border-t pt-4"><Button type="button" variant="outline" disabled={saving} onClick={() => setSelected(null)}>Cancel</Button><Button type="submit" disabled={saving || !teacherId || !classId}>{saving && <LoaderCircle className="h-4 w-4 animate-spin" />}Assign subject</Button></div>
        </form>}
      </DialogContent>
    </Dialog>
  </div>;
}
