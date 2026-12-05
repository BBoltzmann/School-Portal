import { PortalSectionLanding } from "@/components/navigation/portal-section-landing";

export default async function FinancePage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  return <PortalSectionLanding title="Finance" tenantSlug={tenantSlug} description="Access the school's available fee and payment workflows." destinations={[
    { title: "Fees Management", description: "View the fees overview and manage the current term.", path: "fees-management" },
    { title: "Student Accounts", description: "Review student charges, balances, and payment history.", path: "fees-management/student-accounts" },
    { title: "Record Payment", description: "Record a payment against a student account.", path: "fees-management/record-payment" },
    { title: "Outstanding Fees", description: "Review unpaid student balances.", path: "fees-management/outstanding-fees" },
    { title: "Fee Structures", description: "Configure fee structures and student assignments.", path: "fees-management/fee-structures" },
    { title: "Discounts", description: "Manage available fee discounts.", path: "fees-management/discounts" },
  ]} />;
}
