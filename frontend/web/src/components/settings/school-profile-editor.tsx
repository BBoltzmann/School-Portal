"use client";

import { useState, type ChangeEvent, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

export type SchoolProfile = {
  name: string; slug: string;
  websiteUrl: string | null; contactEmail: string | null; contactPhone: string | null; address: string | null;
  motto: string | null; mission: string | null; vision: string | null; shortAbout: string | null;
  logoDataUrl: string | null; iconDataUrl: string | null;
  primaryColor: string; secondaryColor: string; accentColor: string;
};

export function SchoolProfileEditor({ initialProfile }: { initialProfile: SchoolProfile }) {
  const [profile, setProfile] = useState(initialProfile);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const router = useRouter();
  function update(key: keyof SchoolProfile, value: string) { setProfile(current => ({ ...current, [key]: value })); }
  function upload(event: ChangeEvent<HTMLInputElement>, key: "logoDataUrl" | "iconDataUrl") {
    const file = event.target.files?.[0];
    if (!file) return;
    if (!["image/png", "image/jpeg", "image/webp"].includes(file.type) || file.size > 1_400_000) {
      setError("Choose a PNG, JPEG or WEBP image smaller than 1.4 MB.");
      event.target.value = "";
      return;
    }
    setError("");
    const reader = new FileReader();
    reader.onload = () => update(key, String(reader.result));
    reader.onerror = () => setError("The image could not be read.");
    reader.readAsDataURL(file);
  }
  async function save(event: FormEvent<HTMLFormElement>) {
    event.preventDefault(); setSaving(true); setMessage(""); setError("");
    try {
      const response = await fetch("/api/school-settings/profile", { method: "PUT", headers: { "Content-Type": "application/json" }, body: JSON.stringify(profile) });
      const data = await response.json().catch(() => ({}));
      if (!response.ok) { setError(typeof data.error === "string" ? data.error : "The profile could not be saved."); return; }
      setProfile(data as SchoolProfile); setMessage("School profile saved."); router.refresh();
    } catch { setError("The school service is unavailable. Please try again."); }
    finally { setSaving(false); }
  }
  const fields = [
    ["websiteUrl", "Website URL", "url", 500], ["contactEmail", "Contact email", "email", 320],
    ["contactPhone", "Contact phone", "tel", 80], ["address", "Address", "text", 1000], ["motto", "Motto", "text", 500],
  ] as const;
  const textareas = [["mission", "Mission"], ["vision", "Vision"], ["shortAbout", "About the school"]] as const;
  const colors = [["primaryColor", "Primary colour"], ["secondaryColor", "Secondary colour"], ["accentColor", "Accent colour"]] as const;
  return <form onSubmit={save} className="space-y-6">
    <div><h1 className="text-2xl font-bold tracking-tight">School profile</h1><p className="mt-1 text-sm text-muted-foreground">Update your school’s public identity and contact information. The school name and login code are managed by the platform administrator.</p></div>
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">School identity</h2><p className="mt-2 text-sm">{profile.name} <span className="text-muted-foreground">· {profile.slug}</span></p><div className="mt-5 grid gap-4 sm:grid-cols-2">
      {fields.map(([key, label, type, maxLength]) => <label key={key} className="space-y-2 text-sm font-medium">{label}<Input type={type} maxLength={maxLength} value={profile[key] ?? ""} onChange={event => update(key, event.target.value)} /></label>)}
      {textareas.map(([key, label]) => <label key={key} className="space-y-2 text-sm font-medium sm:col-span-2">{label}<textarea maxLength={4000} value={profile[key] ?? ""} onChange={event => update(key, event.target.value)} className="min-h-20 w-full rounded-md border bg-background p-3 text-sm" /></label>)}
    </div></section>
    <section className="rounded-xl border bg-card p-5"><h2 className="font-semibold">Branding</h2><p className="mt-1 text-sm text-muted-foreground">Colours and images appear in the school portal and login pages.</p><div className="mt-5 grid gap-4 sm:grid-cols-3">
      {colors.map(([key, label]) => <label key={key} className="space-y-2 text-sm font-medium">{label}<span className="flex gap-2"><input aria-label={`${label} picker`} type="color" value={profile[key]} onChange={event => update(key, event.target.value)} className="h-8 w-10" /><Input value={profile[key]} pattern="#[0-9a-fA-F]{6}" title="Use a six-digit hex colour, for example #F5D900" onChange={event => update(key, event.target.value)} /></span></label>)}
      {([ ["logoDataUrl", "School logo"], ["iconDataUrl", "School icon"] ] as const).map(([key, label]) => <div key={key} className="space-y-2 text-sm sm:col-span-1"><label className="block font-medium">{label}<input className="mt-2 block w-full text-xs" type="file" accept="image/png,image/jpeg,image/webp" onChange={event => upload(event, key)} /></label><p className="text-xs text-muted-foreground">{profile[key] ? "Image selected" : "No image selected"} · PNG, JPEG or WEBP, up to 1.4 MB</p>{profile[key] && <button type="button" onClick={() => update(key, "")} className="text-sm underline">Remove image</button>}</div>)}
    </div></section>
    {message && <p role="status" className="text-sm text-green-700">{message}</p>}{error && <p role="alert" className="text-sm text-red-700">{error}</p>}
    <Button type="submit" disabled={saving}>{saving ? "Saving…" : "Save school profile"}</Button>
  </form>;
}
