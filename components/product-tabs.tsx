"use client";

import { useState } from "react";
import Link from "next/link";
import {
  BadgeCheck,
  Bean,
  Flame,
  Globe2,
  ListChecks,
  Package,
  FileText,
  RotateCcw,
  Store,
  Tag,
  Truck,
} from "lucide-react";
import { RichText } from "@/lib/richtext";
import { cn } from "@/lib/utils";
import { faGroup, faNum } from "@/lib/format";
import type { Product } from "@/lib/types";

type TabKey = "description" | "specs" | "shipping";

const TABS: { key: TabKey; label: string; icon: typeof FileText }[] = [
  { key: "description", label: "توضیحات و ویژگی‌ها", icon: FileText },
  { key: "specs", label: "مشخصات کامل", icon: ListChecks },
  { key: "shipping", label: "ارسال و مرجوعی", icon: Truck },
];

const weightLabel = (w: number) =>
  w >= 1000 ? `${faNum(w / 1000)} کیلوگرم` : `${faNum(w)} گرم`;

export default function ProductTabs({ product }: { product: Product }) {
  const [tab, setTab] = useState<TabKey>("description");
  const tags = (product.product_tags ?? [])
    .map((pt) => pt.tags)
    .filter(Boolean);

  const specs: { label: string; value: string; icon: typeof Bean }[] = [
    { label: "برند", value: product.brand, icon: Store },
    { label: "دسته‌بندی", value: product.categories?.name ?? "—", icon: Tag },
    { label: "خاستگاه دانه", value: product.origin || "—", icon: Globe2 },
    { label: "درجه رُست", value: product.roast, icon: Flame },
    {
      label: "روش فرآوری",
      value: product.process || "—",
      icon: Bean,
    },
    {
      label: "وزن‌های موجود",
      value: product.prices.map((p) => weightLabel(p.weight_g)).join(" · "),
      icon: Package,
    },
    {
      label: "نت‌های طعمی",
      value: product.flavor_notes.length
        ? product.flavor_notes.join("، ")
        : "—",
      icon: BadgeCheck,
    },
    { label: "کد محصول", value: product.slug, icon: ListChecks },
  ];

  return (
    <section
      data-reveal="up"
      className="mt-10 overflow-hidden rounded-[2rem] border border-coffee-100 bg-white shadow-card"
    >
      <div
        role="tablist"
        aria-label="اطلاعات محصول"
        className="no-scrollbar flex gap-1 overflow-x-auto border-b border-coffee-100 bg-cream/60 px-2 pt-2 sm:px-4"
      >
        {TABS.map((t) => {
          const active = tab === t.key;
          return (
            <button
              key={t.key}
              role="tab"
              aria-selected={active}
              onClick={() => setTab(t.key)}
              className={cn(
                "relative flex shrink-0 items-center gap-2 rounded-t-2xl px-4 py-3 text-sm font-bold transition",
                active
                  ? "bg-white text-coffee-950 shadow-[0_-2px_0_0_var(--color-gold-500)_inset]"
                  : "text-coffee-500 hover:text-coffee-800",
              )}
            >
              <t.icon
                className={cn(
                  "h-4.5 w-4.5",
                  active ? "text-gold-500" : "text-coffee-400",
                )}
              />
              {t.label}
            </button>
          );
        })}
      </div>

      <div className="p-6 sm:p-8">
        {tab === "description" && (
          <div className="grid gap-8 lg:grid-cols-[1.6fr_1fr]">
            <div>
              {product.flavor_notes.length > 0 && (
                <div className="mb-5 flex flex-wrap items-center gap-2">
                  <span className="text-xs font-bold text-coffee-500">
                    نت‌های طعمی:
                  </span>
                  {product.flavor_notes.slice(0, 6).map((note) => (
                    <span
                      key={note}
                      className="rounded-full border border-gold-500/40 bg-gold-100/60 px-3 py-1 text-[11px] font-medium text-coffee-800"
                    >
                      {note}
                    </span>
                  ))}
                </div>
              )}
              <RichText text={product.description} />
            </div>

            <aside className="space-y-3 rounded-3xl border border-coffee-100 bg-cream/50 p-5">
              <h3 className="text-sm font-extrabold text-coffee-950">
                ویژگی‌های کلیدی
              </h3>
              <ul className="space-y-3">
                {[
                  {
                    icon: Store,
                    text: (
                      <>
                        برند{" "}
                        <Link
                          href={`/products?brand=${product.brand_slug}`}
                          className="font-bold text-coffee-900 underline decoration-gold-400 decoration-2 underline-offset-4"
                        >
                          {product.brand}
                        </Link>
                      </>
                    ),
                  },
                  {
                    icon: Globe2,
                    text: `خاستگاه: ${product.origin || "ترکیبی"}`,
                  },
                  {
                    icon: Flame,
                    text: `رُست ${product.roast}، مناسب برای ${product.roast === "تیره" ? "اسپرسو و قهوه ترک" : "دمی و موکاپات"}`,
                  },
                  {
                    icon: Package,
                    text: `بسته‌بندی: ${product.prices.map((p) => weightLabel(p.weight_g)).join(" / ")}`,
                  },
                ].map((item, i) => (
                  <li
                    key={i}
                    className="flex items-start gap-2.5 text-xs leading-6 text-coffee-700"
                  >
                    <span className="mt-0.5 grid h-7 w-7 shrink-0 place-items-center rounded-xl bg-white text-gold-500 shadow-sm">
                      <item.icon className="h-4 w-4" />
                    </span>
                    <span>{item.text}</span>
                  </li>
                ))}
              </ul>

              {tags.length > 0 && (
                <div className="border-t border-coffee-100 pt-3">
                  <p className="mb-2 text-xs font-bold text-coffee-500">
                    برچسب‌ها
                  </p>
                  <div className="flex flex-wrap gap-1.5">
                    {tags.map((t) => (
                      <Link
                        key={t.id}
                        href={`/products?tag=${t.slug}`}
                        className="rounded-full bg-white px-2.5 py-1 text-[11px] text-coffee-600 shadow-sm transition hover:text-coffee-900"
                      >
                        {t.name}
                      </Link>
                    ))}
                  </div>
                </div>
              )}

              <div className="rounded-2xl bg-coffee-950 p-4 text-cream">
                <p className="text-[11px] text-cream/60">قیمت پایه</p>
                <p className="mt-1 text-lg font-black text-gold-300">
                  {faGroup(product.prices[0]?.price ?? 0)}
                  <span className="ms-1 text-[11px] font-normal text-cream/60">
                    تومان
                  </span>
                </p>
                <p className="mt-2 flex items-center gap-1.5 text-[11px] text-cream/70">
                  <BadgeCheck className="h-3.5 w-3.5 text-gold-300" />
                  رُست تازه و بسته‌بندی یک‌طرفه
                </p>
              </div>
            </aside>
          </div>
        )}

        {tab === "specs" && (
          <div className="overflow-x-auto rounded-3xl border border-coffee-100">
            <table className="w-full border-collapse text-sm">
              <tbody>
                {specs.map((s, i) => (
                  <tr
                    key={s.label}
                    className={cn(
                      "border-b border-coffee-50 last:border-0",
                      i % 2 === 0 ? "bg-cream/40" : "bg-white",
                    )}
                  >
                    <th className="w-44 px-5 py-3.5 text-start">
                      <span className="flex items-center gap-2 text-xs font-bold text-coffee-600">
                        <s.icon className="h-4 w-4 text-gold-500" />
                        {s.label}
                      </span>
                    </th>
                    <td className="px-5 py-3.5 text-coffee-900">{s.value}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {tab === "shipping" && (
          <div className="grid gap-5 sm:grid-cols-2">
            <div className="rounded-3xl border border-coffee-100 bg-cream/40 p-5">
              <h3 className="mb-3 flex items-center gap-2 text-sm font-extrabold text-coffee-950">
                <Truck className="h-4.5 w-4.5 text-gold-500" />
                ارسال سفارش
              </h3>
              <ul className="space-y-2 text-xs leading-6 text-coffee-700">
                <li>• ارسال به سراسر ایران با پست پیشتاز و تیپاکس.</li>
                <li>• تهران: تحویل ۲۴ ساعته؛ سایر شهرها: ۲ تا ۳ روز کاری.</li>
                <li>• سفارش‌های بالای ۱٬۰۰۰٬۰۰۰ تومان ارسال رایگان دارند.</li>
              </ul>
            </div>
            <div className="rounded-3xl border border-coffee-100 bg-cream/40 p-5">
              <h3 className="mb-3 flex items-center gap-2 text-sm font-extrabold text-coffee-950">
                <RotateCcw className="h-4.5 w-4.5 text-gold-500" />
                ضمانت و مرجوعی
              </h3>
              <ul className="space-y-2 text-xs leading-6 text-coffee-700">
                <li>• ضمانت تازگی: رُست حداکثر ۷ روز پیش از ارسال.</li>
                <li>
                  • در صورت مغایرت یا آسیب بسته، تا ۴۸ ساعت پس از تحویل مرجوع
                  کنید.
                </li>
                <li>• بازگشت وجه به کیف پول یا حساب بانکی، حداکثر ۷۲ ساعته.</li>
              </ul>
            </div>
          </div>
        )}
      </div>
    </section>
  );
}
