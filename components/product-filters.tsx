"use client";

import { SlidersHorizontal, X } from "lucide-react";
import { useRouter } from "next/navigation";
import { useState } from "react";
import type { BrandSummary, Category, Tag } from "@/lib/types";
import { ROAST_OPTIONS, SORT_OPTIONS } from "@/lib/constants";
import { faNum } from "@/lib/format";
import { qs } from "@/lib/qs";
import { cn } from "@/lib/utils";
import { Button, Input, Select } from "@/components/ui";

export default function ProductFilters({
  categories,
  brands,
  tags,
  active,
}: {
  categories: Category[];
  brands: BrandSummary[];
  tags: Tag[];
  active: {
    q?: string;
    category?: string;
    tag?: string;
    brand?: string;
    roast?: string;
    weight?: number;
    minPrice?: number;
    maxPrice?: number;
    sort?: string;
  };
}) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [min, setMin] = useState(active.minPrice?.toString() ?? "");
  const [max, setMax] = useState(active.maxPrice?.toString() ?? "");

  const apply = (patch: Record<string, string | undefined>) => {
    const next: Record<string, string | undefined> = {
      q: active.q || undefined,
      category: active.category,
      tag: active.tag,
      brand: active.brand,
      roast: active.roast,
      weight: active.weight?.toString(),
      minPrice: active.minPrice?.toString(),
      maxPrice: active.maxPrice?.toString(),
      sort: active.sort ?? "newest",
      ...patch,
    };
    // new filters reset the page
    if (!("sort" in patch)) next.page = undefined;
    router.push(`/products${qs(next)}`);
  };

  const clearAll = () => {
    setMin("");
    setMax("");
    router.push("/products");
  };

  const panel = (
    <div className="space-y-7">
      {/* Categories */}
      <FilterGroup title="دسته‌بندی">
        <button
          onClick={() => apply({ category: undefined })}
          className={cn(
            "flex w-full items-center justify-between rounded-xl px-3 py-2 text-sm transition",
            !active.category
              ? "bg-coffee-900 font-bold text-cream"
              : "text-coffee-700 hover:bg-coffee-50",
          )}
        >
          همه محصولات
        </button>
        {categories.map((c) => (
          <button
            key={c.id}
            onClick={() => apply({ category: c.slug })}
            className={cn(
              "flex w-full items-center justify-between rounded-xl px-3 py-2 text-sm transition",
              active.category === c.slug
                ? "bg-coffee-900 font-bold text-cream"
                : "text-coffee-700 hover:bg-coffee-50",
            )}
          >
            <span className="flex items-center gap-2">
              <span>{c.icon}</span>
              {c.name}
            </span>
          </button>
        ))}
      </FilterGroup>

      {/* Roast */}
      <FilterGroup title="درجه رُست">
        {ROAST_OPTIONS.map((r) => (
          <button
            key={r}
            onClick={() => apply({ roast: active.roast === r ? undefined : r })}
            className={cn(
              "flex w-full items-center justify-between rounded-xl px-3 py-2 text-sm transition",
              active.roast === r
                ? "bg-coffee-900 font-bold text-cream"
                : "text-coffee-700 hover:bg-coffee-50",
            )}
          >
            {r}
            <span
              className={cn(
                "h-3.5 w-3.5 rounded-full border-2",
                r === "روشن" && "bg-amber-200",
                r === "متوسط" && "bg-orange-300",
                r === "تیره" && "bg-stone-800",
                "border-coffee-200",
              )}
            />
          </button>
        ))}
      </FilterGroup>

      {/* Tags */}
      {tags.length > 0 && (
        <FilterGroup title="برچسب‌ها">
          <div className="flex flex-wrap gap-1.5">
            {tags.map((t) => (
              <button
                key={t.id}
                onClick={() =>
                  apply({ tag: active.tag === t.slug ? undefined : t.slug })
                }
                className={cn(
                  "rounded-full border px-3 py-1.5 text-xs font-medium transition",
                  active.tag === t.slug
                    ? "border-coffee-900 bg-coffee-900 text-cream"
                    : "border-coffee-200 bg-white text-coffee-600 hover:border-coffee-400",
                )}
              >
                {t.name}
              </button>
            ))}
          </div>
        </FilterGroup>
      )}

      {/* Pack weight */}
      <FilterGroup title="وزن بسته">
        <div className="flex flex-wrap gap-1.5">
          {[250, 500, 1000].map((w) => (
            <button
              key={w}
              onClick={() =>
                apply({
                  weight: active.weight === w ? undefined : String(w),
                })
              }
              className={cn(
                "rounded-full border px-3 py-1.5 text-xs font-medium transition",
                active.weight === w
                  ? "border-coffee-900 bg-coffee-900 text-cream"
                  : "border-coffee-200 bg-white text-coffee-600 hover:border-coffee-400",
              )}
            >
              {w === 1000 ? "۱ کیلوگرم" : `${faNum(w)} گرم`}
            </button>
          ))}
        </div>
      </FilterGroup>

      {/* Brands */}
      {brands.length > 0 && (
        <FilterGroup title="برند">
          <div className="flex flex-wrap gap-1.5">
            {[...brands]
              .filter((b) => b.count > 0)
              .sort((a, b) => b.count - a.count || a.sort - b.sort)
              .slice(0, 10)
              .map((b) => (
                <button
                  key={b.slug}
                  onClick={() =>
                    apply({
                      brand: active.brand === b.slug ? undefined : b.slug,
                    })
                  }
                  className={cn(
                    "rounded-full border px-3 py-1.5 text-xs font-medium transition",
                    active.brand === b.slug
                      ? "border-coffee-900 bg-coffee-900 text-cream"
                      : "border-coffee-200 bg-white text-coffee-600 hover:border-coffee-400",
                  )}
                >
                  {b.name}
                </button>
              ))}
          </div>
        </FilterGroup>
      )}

      {/* Price range */}
      <FilterGroup title="محدوده قیمت (تومان)">
        <div className="flex items-center gap-2">
          <Input
            type="number"
            inputMode="numeric"
            placeholder="از"
            value={min}
            onChange={(e) => setMin(e.target.value)}
            className="text-center"
            dir="ltr"
          />
          <span className="text-coffee-400">—</span>
          <Input
            type="number"
            inputMode="numeric"
            placeholder="تا"
            value={max}
            onChange={(e) => setMax(e.target.value)}
            className="text-center"
            dir="ltr"
          />
        </div>
        <Button
          size="sm"
          variant="outline"
          className="mt-2 w-full"
          onClick={() =>
            apply({
              minPrice: min || undefined,
              maxPrice: max || undefined,
            })
          }
        >
          اعمال قیمت
        </Button>
      </FilterGroup>

      <Button
        size="sm"
        variant="ghost"
        className="w-full text-red-600"
        onClick={clearAll}
      >
        <X className="h-4 w-4" />
        حذف همه فیلترها
      </Button>
    </div>
  );

  return (
    <>
      {/* Mobile toggle */}
      <div className="lg:hidden">
        <Button
          variant="outline"
          className="w-full"
          onClick={() => setOpen((o) => !o)}
        >
          <SlidersHorizontal className="h-4.5 w-4.5" />
          فیلترها
        </Button>
        {open && (
          <div className="mt-3 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card">
            {panel}
          </div>
        )}
      </div>

      {/* Desktop sidebar */}
      <aside className="hidden lg:block">
        <div className="sticky top-24 rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
          <h3 className="mb-5 flex items-center gap-2 text-base font-extrabold text-coffee-950">
            <SlidersHorizontal className="h-4.5 w-4.5 text-gold-500" />
            فیلترها
          </h3>
          {panel}
        </div>
      </aside>
    </>
  );
}

function FilterGroup({
  title,
  children,
}: {
  title: string;
  children: React.ReactNode;
}) {
  return (
    <div>
      <h4 className="mb-2.5 text-xs font-bold uppercase tracking-wide text-coffee-400">
        {title}
      </h4>
      <div className="space-y-1">{children}</div>
    </div>
  );
}

export function SortSelect({ value }: { value: string }) {
  const router = useRouter();
  return (
    <Select
      value={value}
      onChange={(e) => {
        const u = new URLSearchParams(window.location.search);
        u.set("sort", e.target.value);
        router.push(`/products?${u.toString()}`);
      }}
      className="w-auto min-w-44"
    >
      {SORT_OPTIONS.map((o) => (
        <option key={o.value} value={o.value}>
          {o.label}
        </option>
      ))}
    </Select>
  );
}
