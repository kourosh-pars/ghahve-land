"use client";

import {
  Check,
  Minus,
  Plus,
  ShieldCheck,
  ShoppingCart,
  Truck,
} from "lucide-react";
import { useState } from "react";
import { toast } from "sonner";
import type { Product } from "@/lib/types";
import { faGroup, faNum } from "@/lib/format";
import { Badge, Button, buttonClasses } from "@/components/ui";
import RatingStars from "@/components/rating-stars";
import { useCartStore } from "@/store/cart";
import { productImage } from "@/lib/product";
import { cn } from "@/lib/utils";
import Link from "next/link";

export default function BuyBox({ product }: { product: Product }) {
  const [weight, setWeight] = useState(product.prices[0]?.weight_g ?? 0);
  const [qty, setQty] = useState(1);
  const add = useCartStore((s) => s.add);

  const variant =
    product.prices.find((p) => p.weight_g === weight) ?? product.prices[0];
  const inStock = product.stock > 0;

  const handleAdd = () => {
    add(
      {
        product: {
          id: product.id,
          slug: product.slug,
          name: product.name,
          image: productImage(product),
          prices: product.prices,
        },
        weight_g: variant.weight_g,
      },
      qty,
    );
    toast.success("به سبد خرید اضافه شد", {
      description: `${product.name} — ${faNum(variant.weight_g)} گرم`,
    });
  };

  return (
    <div className="flex flex-col gap-6 rounded-[2rem] border border-coffee-100 bg-white p-6 shadow-card sm:p-8">
      <div>
        <div className="mb-2 flex flex-wrap items-center gap-2">
          {product.is_new && <Badge tone="green">جدید</Badge>}
          {product.is_bestseller && <Badge tone="gold">پرفروش</Badge>}
          <Badge>{product.categories?.name ?? "قهوه"}</Badge>
        </div>
        <h1 className="text-xl font-black leading-9 text-coffee-950 sm:text-2xl">
          {product.name}
        </h1>
        <div className="mt-2 flex flex-wrap items-center gap-3 text-sm text-coffee-500">
          <span>خاستگاه: {product.origin}</span>
          <span className="h-1 w-1 rounded-full bg-coffee-300" />
          <span>رُست: {product.roast}</span>
          {product.process && (
            <>
              <span className="h-1 w-1 rounded-full bg-coffee-300" />
              <span>فرآوری: {product.process}</span>
            </>
          )}
        </div>
        <div className="mt-3">
          <RatingStars rating={product.avg_rating} />
        </div>
      </div>

      {/* Weight variants */}
      {product.prices.length > 0 && (
        <div>
          <h3 className="mb-3 text-sm font-bold text-coffee-900">
            وزن بسته‌بندی
          </h3>
          <div className="flex flex-wrap gap-2">
            {product.prices.map((p) => (
              <button
                key={p.weight_g}
                onClick={() => setWeight(p.weight_g)}
                className={cn(
                  "rounded-2xl border-2 px-5 py-3 text-sm font-bold transition",
                  weight === p.weight_g
                    ? "border-coffee-900 bg-coffee-900 text-cream"
                    : "border-coffee-200 bg-white text-coffee-800 hover:border-coffee-400",
                )}
              >
                {faNum(p.weight_g)} گرم
              </button>
            ))}
          </div>
        </div>
      )}

      {/* Price + qty */}
      <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl bg-cream-dark/60 p-4">
        <div>
          <span className="block text-xs text-coffee-500">قیمت</span>
          <span className="text-2xl font-black text-coffee-950">
            {faGroup(variant.price)}
            <span className="ms-1.5 text-sm font-medium text-coffee-500">
              تومان
            </span>
          </span>
        </div>
        <div className="flex items-center gap-1 rounded-full border border-coffee-200 bg-white p-1">
          <button
            onClick={() => setQty((q) => Math.max(1, q - 1))}
            className="grid h-9 w-9 place-items-center rounded-full text-coffee-700 transition hover:bg-coffee-50"
            aria-label="کمتر"
          >
            <Minus className="h-4 w-4" />
          </button>
          <span className="w-10 text-center text-base font-black text-coffee-950">
            {faNum(qty)}
          </span>
          <button
            onClick={() => setQty((q) => Math.min(99, q + 1))}
            className="grid h-9 w-9 place-items-center rounded-full text-coffee-700 transition hover:bg-coffee-50"
            aria-label="بیشتر"
          >
            <Plus className="h-4 w-4" />
          </button>
        </div>
      </div>

      <Button
        size="lg"
        className="w-full"
        disabled={!inStock}
        onClick={handleAdd}
      >
        <ShoppingCart className="h-5 w-5" />
        {inStock ? "افزودن به سبد خرید" : "ناموجود"}
      </Button>

      {/* Flavor notes */}
      {product.flavor_notes?.length > 0 && (
        <div>
          <h3 className="mb-2.5 text-sm font-bold text-coffee-900">
            نت‌های طعمی
          </h3>
          <div className="flex flex-wrap gap-2">
            {product.flavor_notes.map((n) => (
              <span
                key={n}
                className="rounded-full bg-gold-100 px-3 py-1.5 text-xs font-medium text-coffee-800"
              >
                {n}
              </span>
            ))}
          </div>
        </div>
      )}

      {/* Tags */}
      {product.product_tags && product.product_tags.length > 0 && (
        <div>
          <h3 className="mb-2.5 text-sm font-bold text-coffee-900">برچسب‌ها</h3>
          <div className="flex flex-wrap gap-2">
            {product.product_tags
              .filter((pt) => pt.tags)
              .map((pt) => (
                <Link
                  key={pt.tags.id}
                  href={`/products?tag=${pt.tags.slug}`}
                  className="rounded-full border border-coffee-200 px-3 py-1.5 text-xs font-medium text-coffee-700 transition hover:border-coffee-500"
                >
                  {pt.tags.name}
                </Link>
              ))}
          </div>
        </div>
      )}

      <div className="grid grid-cols-2 gap-3 border-t border-coffee-100 pt-5 text-xs text-coffee-600">
        <span className="flex items-center gap-2">
          <Truck className="h-4.5 w-4.5 text-gold-500" /> ارسال سریع ۱ تا ۳ روزه
        </span>
        <span className="flex items-center gap-2">
          <ShieldCheck className="h-4.5 w-4.5 text-gold-500" /> پرداخت امن
          زرین‌پال
        </span>
        <span className="flex items-center gap-2">
          <Check className="h-4.5 w-4.5 text-gold-500" /> ضمانت تازگی و اصالت
        </span>
        <span className="flex items-center gap-2">
          <Check className="h-4.5 w-4.5 text-gold-500" /> موجودی:{" "}
          {faNum(product.stock)} بسته
        </span>
      </div>
    </div>
  );
}

export function buyButtonClasses() {
  return buttonClasses("primary");
}
