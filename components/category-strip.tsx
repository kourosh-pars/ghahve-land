import Link from "next/link";
import type { Category } from "@/lib/types";

export default function CategoryStrip({
  categories,
}: {
  categories: Category[];
}) {
  if (!categories.length) return null;
  return (
    <section className="mx-auto max-w-7xl px-4 pt-4 sm:px-6">
      <div className="no-scrollbar flex gap-3 overflow-x-auto pb-2">
        {categories.map((c) => (
          <Link
            key={c.id}
            href={`/products?category=${c.slug}`}
            data-reveal="up"
            className="flex shrink-0 items-center gap-2.5 rounded-2xl border border-coffee-100 bg-white px-5 py-3.5 shadow-card transition hover:-translate-y-0.5 hover:border-coffee-300 hover:shadow-float"
          >
            <span className="grid h-10 w-10 place-items-center rounded-xl bg-coffee-50 text-xl">
              {c.icon}
            </span>
            <span className="text-sm font-bold text-coffee-900">{c.name}</span>
          </Link>
        ))}
      </div>
    </section>
  );
}
