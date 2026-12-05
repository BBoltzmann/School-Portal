import Link from "next/link";
import { ArrowRight } from "lucide-react";

type Destination = {
  title: string;
  description: string;
  path: string;
};

type PortalSectionLandingProps = {
  title: string;
  description: string;
  tenantSlug: string;
  destinations?: Destination[];
  unavailable?: string;
};

/** Navigation only: the destination pages and API still enforce their permissions. */
export function PortalSectionLanding({ title, description, tenantSlug, destinations = [], unavailable }: PortalSectionLandingProps) {
  const base = `/app/${encodeURIComponent(tenantSlug)}`;
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight">{title}</h1>
        <p className="mt-1 text-sm text-muted-foreground">{description}</p>
      </div>
      {unavailable && (
        <section className="rounded-xl border bg-card p-6" aria-labelledby="availability-heading">
          <h2 id="availability-heading" className="font-semibold">Not available yet</h2>
          <p className="mt-2 text-sm text-muted-foreground">{unavailable}</p>
        </section>
      )}
      {destinations.length > 0 && (
        <nav aria-label={`${title} options`} className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {destinations.map((destination) => (
            <Link key={destination.path} href={`${base}/${destination.path}`} className="group flex min-h-32 flex-col rounded-xl border bg-card p-5 transition-colors hover:bg-muted/50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-tenant-primary">
              <span className="flex items-center justify-between gap-3 font-semibold">{destination.title}<ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0 text-muted-foreground group-hover:text-foreground" /></span>
              <span className="mt-2 text-sm text-muted-foreground">{destination.description}</span>
            </Link>
          ))}
        </nav>
      )}
    </div>
  );
}
