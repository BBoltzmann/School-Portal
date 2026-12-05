import { PortalSectionLanding } from "@/components/navigation/portal-section-landing";

export default async function CommunicationPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  return <PortalSectionLanding title="Communication" tenantSlug={tenantSlug} description="School communication tools." unavailable="Messaging and announcements are not implemented in this portal yet. No messages have been sent from this page." destinations={[
    { title: "Dashboard", description: "Return to the school dashboard.", path: "dashboard" },
  ]} />;
}
