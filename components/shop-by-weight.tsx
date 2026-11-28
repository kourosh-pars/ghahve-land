import Link from "next/link";
import { ArrowLeft, Coffee, Package } from "lucide-react";
import { faNum } from "@/lib/format";
import { SectionHeader } from "@/components/ui";

const OPTIONS = [
  {
    weight: 250,
    title: "بسته ۲۵۰ گرمی",
    hint: "برای تست و مصرف خانگی",
    icon: Package,
  },
  {
    weight: 500,
    title: "بسته ۵۰۰ گرمی",
    hint: "محبوب‌ترین وزن خرید",
    icon: Coffee,
  },
  {
    weight: 1000,
    title: "بسته ۱ کیلوگرمی",
    hint: "به‌صرفه‌ترین انتخاب",
    icon: Package,
  },
];

export default function ShopByWeight({
  counts,
}: {
  counts: Record<number, number>;
}) {
  const options = OPTIONS.filter((o) => (counts[o.weight] ?? 0) > 0);
  if (!options.length) return null;

  return (
    <section className="mx-auto max-w-7xl px-4 py-14 sm:px-6">
      <SectionHeader
        title="خرید بر اساس وزن"
        subtitle="هر بسته همان‌قدر که لازم دارید — بدون پرداخت اضافه"
      />
      <div className="grid gap-4 sm:grid-cols-3">
        {options.map((o, i) => (
          <Link
            key={o.weight}
            href={`/products?weight=${o.weight}`}
            data-reveal="up"
            className="group relative overflow-hidden rounded-3xl border border-coffee-100 bg-linear-to-br from-coffee-900 to-coffee-950 p-5 text-cream shadow-card transition hover:-translate-y-1 hover:shadow-float"
          >
            <span className="absolute -end-6 -top-6 h-24 w-24 rounded-full bg-gold-500/10 transition group-hover:bg-gold-500/20" />
            <div className="flex items-start justify-between">
              <span className="grid h-11 w-11 place-items-center rounded-2xl bg-white/10 text-gold-300">
                <o.icon className="h-5.5 w-5.5" />
              </span>
              <span className="text-[11px] font-medium text-cream/60">
                {faNum(counts[o.weight] ?? 0)} محصول
              </span>
            </div>
            <p className="mt-5 text-2xl font-black leading-tight">
              {o.weight === 1000 ? "۱ کیلوگرم" : `${faNum(o.weight)} گرم`}
            </p>
            <p className="mt-1 text-xs text-cream/65">{o.hint}</p>
            <span className="mt-4 inline-flex items-center gap-1.5 text-xs font-bold text-gold-300">
              مشاهده محصولات
              <ArrowLeft className="h-3.5 w-3.5 transition group-hover:-translate-x-0.5" />
            </span>
            <span className="pointer-events-none absolute inset-x-5 bottom-0 h-px bg-linear-to-l from-transparent via-gold-500/40 to-transparent" />
            <span className="sr-only">{o.title}</span>
            {i === 1 && (
              <span className="absolute end-4 top-1/2 -translate-y-1/2 rotate-[-12deg] rounded-full bg-gold-500 px-2.5 py-1 text-[10px] font-black text-coffee-950">
                پیشنهاد ما
              </span>
            )}
          </Link>
        ))}
      </div>
    </section>
  );
}
