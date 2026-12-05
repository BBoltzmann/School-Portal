import { PortalSectionLanding } from "@/components/navigation/portal-section-landing";

export default async function ReportsPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  return <PortalSectionLanding title="Reports" tenantSlug={tenantSlug} description="Choose an available report workflow." destinations={[
    { title: "Student Report Cards", description: "Find a student, open their profile, and select Report Card.", path: "students" },
    { title: "Assessments and Gradebook", description: "Review assessments and export a subject gradebook.", path: "assessments" },
    { title: "Outstanding Fees", description: "Review outstanding student balances.", path: "fees-management/outstanding-fees" },
  ]} />;
}
