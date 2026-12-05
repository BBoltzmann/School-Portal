import { redirect } from "next/navigation";
import { SchoolProfileEditor, type SchoolProfile } from "@/components/settings/school-profile-editor";
import { authenticatedBackendFetch } from "@/lib/api/authenticated-backend";
import { getSessionContext } from "@/lib/auth/session";

export default async function SchoolProfilePage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  const session = await getSessionContext();
  if (!session || session.tenantSlug !== tenantSlug || !session.roles.includes("Administrator") || !session.permissions.includes("users.manage") || !session.permissions.includes("roles.manage")) redirect(`/app/${encodeURIComponent(tenantSlug)}/dashboard`);
  const profile = await authenticatedBackendFetch("/api/school-settings/profile")
    .then(async response => response?.ok ? await response.json() as SchoolProfile : null)
    .catch(() => null);
  if (!profile) return <p role="alert">The school profile could not be loaded. Check your access and try again.</p>;
  return <SchoolProfileEditor initialProfile={profile} />;
}
