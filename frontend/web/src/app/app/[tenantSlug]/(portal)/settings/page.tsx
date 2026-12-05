import { PortalSectionLanding } from "@/components/navigation/portal-section-landing";

export default async function SettingsPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  return <PortalSectionLanding title="Settings" tenantSlug={tenantSlug} description="Open the available school configuration and access controls." destinations={[
    { title: "School Profile", description: "Update school contact details, identity, and branding.", path: "settings/profile" },
    { title: "School Analysis", description: "View a snapshot of students, staff, admissions, and fees.", path: "settings/analysis" },
    { title: "Backups and Exports", description: "Review backup guidance and export the student roster.", path: "settings/backups" },
    { title: "Academics", description: "Manage sessions, terms, levels, classes, and subjects.", path: "academics" },
    { title: "School Subjects", description: "Manage the school subject catalogue and teaching assignments.", path: "school-subjects" },
    { title: "Timetable", description: "Review timetable settings, requirements, and schedules.", path: "timetable" },
    { title: "Administrators", description: "Manage administrator access for the school.", path: "administrators" },
    { title: "Staff", description: "Manage staff profiles and teacher access.", path: "staff" },
  ]} />;
}
