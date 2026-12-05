import { redirect } from "next/navigation";

import { SchoolSubjectsCatalogue } from "@/components/academics/school-subjects-catalogue";
import { getAcademicSetup } from "@/lib/api/academics";
import { getTeachingAssignmentSetup } from "@/lib/api/teaching-assignments";
import { getSessionContext } from "@/lib/auth/session";
import { hasAdministratorRole, schoolHomeForRoles } from "@/lib/portal-routes";

type Props = { params: Promise<{ tenantSlug: string }> };

export default async function SchoolSubjectsPage({ params }: Props) {
  const { tenantSlug } = await params;
  const session = await getSessionContext();
  if (!session || session.tenantSlug !== tenantSlug || !hasAdministratorRole(session.roles)) {
    redirect(session && session.tenantSlug === tenantSlug
      ? schoolHomeForRoles(tenantSlug, session.roles) ?? `/schools/${encodeURIComponent(tenantSlug)}`
      : `/schools/${encodeURIComponent(tenantSlug)}`);
  }

  // The backend enforces the relevant academic and staff permissions as well.
  const [academics, assignmentSetup] = await Promise.all([
    getAcademicSetup(),
    getTeachingAssignmentSetup(),
  ]);

  return <SchoolSubjectsCatalogue tenantSlug={tenantSlug} subjects={academics.subjects} setup={assignmentSetup} />;
}
