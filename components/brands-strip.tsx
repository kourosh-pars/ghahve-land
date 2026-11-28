import Link from "next/link";
import { Store } from "lucide-react";
import { faNum } from "@/lib/format";
import { SectionHeader } from "@/components/ui";
import type { BrandSummary } from "@/lib/types";

/** Brands are shown as monogram tiles — no third-party logo assets needed. */
export default function BrandsStrip({ brands }: { brands: BrandSummary[] }) {
  const list = brands.slice(0, 10);
  if (!list.length) return null;

  return (
    <section className="mx-auto max-w-7xl px-4 py-4 sm:px-6">
      <SectionHeader
        title={
          <span className="flex items-center gap-2">
            <Store className="h-7 w-7 text-gold-500" />
            برندهای محبوب
          </span>
        }
        subtitle="از برندهای تخصصی قهوه و تجهیزات تا میکس‌های خانگی قهوه‌لند"
      />
      <div className="no-scrollbar -mx-4 flex snap-x snap-proximity gap-3 overflow-x-auto px-4 pb-2 sm:mx-0 sm:grid sm:grid-cols-3 sm:gap-4 sm:overflow-visible sm:px-0 lg:grid-cols-5">
        {list.map((b, i) => (
          <Link
            key={b.brand_slug}
            href={`/products?brand=${encodeURIComponent(b.brand_slug)}`}
            className="group flex w-40 shrink-0 snap-start flex-col items-center gap-3 rounded-3xl border border-coffee-100 bg-white p-5 text-center shadow-card transition hover:-translate-y-1 hover:border-gold-300 hover:shadow-float sm:w-auto"
          >
            <span
              className={`grid h-16 w-16 place-items-center rounded-2xl text-xl font-black ${
                i % 3 === 0
                  ? "bg-coffee-950 text-gold-300"
                  : i % 3 === 1
                    ? "bg-gold-100 text-coffee-900"
                    : "bg-cream-dark text-coffee-800"
              }`}
            >
              {b.brand.slice(0, 2)}
            </span>
            <span className="min-w-0">
              <span className="block truncate text-sm font-extrabold text-coffee-950">
                {b.brand}
              </span>
              <span className="mt-0.5 block text-[11px] text-coffee-500">
                {faNum(b.count)} محصول
              </span>
            </span>
          </Link>
        ))}
      </div>
    </section>
  );
}
