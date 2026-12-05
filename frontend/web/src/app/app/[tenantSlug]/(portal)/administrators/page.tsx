import { redirect } from "next/navigation";
import { SchoolAdministrators } from "@/components/staff/school-administrators";
import { getSessionContext } from "@/lib/auth/session";
import { getStaff } from "@/lib/api/staff";

export default async function AdministratorsPage({ params }: { params: Promise<{ tenantSlug: string }> }) {
  const { tenantSlug } = await params;
  const session = await getSessionContext();
  if (!session || session.tenantSlug !== tenantSlug || !session.roles.some(role => role.toLowerCase() === "administrator") || !session.permissions.includes("users.manage") || !session.permissions.includes("roles.manage")) {
    redirect(`/app/${encodeURIComponent(tenantSlug)}/dashboard`);
  }
  const staff = await getStaff();
  return <SchoolAdministrators staff={staff.filter(item => item.isActive && item.userId)} />;
}
