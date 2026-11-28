"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import Image from "next/image";
import { Loader2 } from "lucide-react";
import type { Product } from "@/lib/types";
import { cn } from "@/lib/utils";

/**
 * Quick management of storefront flags:
 *  - پرفروش (is_bestseller) → appears in the hero top-sellers slider
 *  - جدید (is_new) → appears in the new-products carousel
 */
export default function AdminBestsellers({
  products,
}: {
  products: Product[];
}) {
  const router = useRouter();
  const [busyId, setBusyId] = useState<string | null>(null);

  const toggle = async (
    product: Product,
    field: "is_bestseller" | "is_new",
  ) => {
    setBusyId(product.id);
    const res = await fetch("/api/admin/products", {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: product.id, [field]: !product[field] }),
    });
    const json = await res.json();
    setBusyId(null);
    if (!res.ok) {
      toast.error(json.error ?? "به‌روزرسانی ناموفق بود");
      return;
    }
    toast.success("وضعیت محصول تغییر کرد");
    router.refresh();
  };

  return (
    <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
      <h2 className="mb-1 text-lg font-extrabold text-coffee-950">
        مدیریت پرفروش‌ها و جدیدها
      </h2>
      <p className="mb-5 text-xs text-coffee-400">
        محصولات «پرفروش» در اسلایدر صفحه اصلی و «جدید» در کاروسل تازه‌رسیده‌ها
        نمایش داده می‌شوند.
      </p>
      <div className="space-y-2">
        {products.map((p) => (
          <div
            key={p.id}
            className="flex flex-wrap items-center gap-3 rounded-2xl border border-coffee-100 p-3"
          >
            <span className="relative h-11 w-11 shrink-0 overflow-hidden rounded-xl bg-cream-dark">
              <Image
                src={p.images?.[0] ?? "/images/p1.svg"}
                alt=""
                fill
                sizes="44px"
                className="object-cover"
              />
            </span>
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-bold text-coffee-950">
                {p.name}
              </p>
              <p className="text-[11px] text-coffee-400">
                {p.categories?.name ?? "بدون دسته"} · موجودی {p.stock}
              </p>
            </div>
            {busyId === p.id ? (
              <Loader2 className="h-5 w-5 animate-spin text-coffee-400" />
            ) : (
              <>
                <Toggle
                  label="پرفروش"
                  active={p.is_bestseller}
                  onClick={() => toggle(p, "is_bestseller")}
                />
                <Toggle
                  label="جدید"
                  active={p.is_new}
                  onClick={() => toggle(p, "is_new")}
                />
              </>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}

function Toggle({
  label,
  active,
  onClick,
}: {
  label: string;
  active: boolean;
  onClick: () => void;
}) {
  return (
    <button
      onClick={onClick}
      className={cn(
        "flex items-center gap-2 rounded-full border px-3 py-1.5 text-xs font-bold transition",
        active
          ? "border-gold-500 bg-gold-100 text-coffee-900"
          : "border-coffee-200 bg-white text-coffee-500 hover:border-coffee-400",
      )}
    >
      <span
        className={cn(
          "relative h-4 w-7 rounded-full transition-colors",
          active ? "bg-gold-500" : "bg-coffee-200",
        )}
      >
        <span
          className={cn(
            "absolute top-0.5 h-3 w-3 rounded-full bg-white shadow transition-all",
            active ? "start-3.5" : "start-0.5",
          )}
        />
      </span>
      {label}
    </button>
  );
}
