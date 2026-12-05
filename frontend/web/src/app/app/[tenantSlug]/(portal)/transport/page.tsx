import { PortalSectionLanding } from "@/components/navigation/portal-section-landing";

export default async function TransportPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  return <PortalSectionLanding title="Transport" tenantSlug={tenantSlug} description="School transport management." unavailable="Transport routes, vehicles, and assignments are not implemented in this portal yet." destinations={[
    { title: "Dashboard", description: "Return to the school dashboard.", path: "dashboard" },
  ]} />;
}
