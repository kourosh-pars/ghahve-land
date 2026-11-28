"use client";

import { toast } from "sonner";
import Image from "next/image";
import Link from "next/link";
import { ShoppingCart } from "lucide-react";
import type { Product } from "@/lib/types";
import { faGroup } from "@/lib/format";
import { productImage } from "@/lib/product";
import { Badge } from "@/components/ui";
import RatingStars from "@/components/rating-stars";
import { useCartStore } from "@/store/cart";

export default function ProductCard({ product }: { product: Product }) {
  const add = useCartStore((s) => s.add);
  const min = product.prices.reduce((m, v) => Math.min(m, v.price), Infinity);

  const handleAdd = () => {
    const variant = product.prices[0];
    if (!variant) return;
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
      1,
    );
    toast.success("به سبد خرید اضافه شد", {
      description: product.name,
    });
  };

  return (
    <article
      data-reveal="up"
      className="group flex h-full flex-col overflow-hidden rounded-3xl border border-coffee-100 bg-white shadow-card transition-all duration-300 hover:-translate-y-1 hover:border-gold-300 hover:shadow-float"
    >
      <Link
        href={`/products/${product.slug}`}
        className="relative block aspect-[4/3] overflow-hidden bg-cream-dark"
      >
        <Image
          src={productImage(product)}
          alt={product.name}
          fill
          sizes="(max-width: 640px) 50vw, (max-width: 1024px) 33vw, 25vw"
          className="object-cover transition-transform duration-500 group-hover:scale-105"
        />
        <div className="absolute top-3 start-3 flex gap-1.5">
          {product.is_new && <Badge tone="green">جدید</Badge>}
          {product.is_bestseller && <Badge tone="gold">پرفروش</Badge>}
        </div>
      </Link>

      <div className="flex flex-1 flex-col gap-2 p-4">
        <div className="flex items-center justify-between text-xs text-coffee-500">
          <span>{product.categories?.name ?? "قهوه"}</span>
          <Badge className="!px-2 !py-0.5">{product.roast}</Badge>
        </div>
        <Link
          href={`/products/${product.slug}`}
          className="line-clamp-2 text-sm font-bold leading-6 text-coffee-950 transition hover:text-coffee-700"
        >
          {product.name}
        </Link>
        <p className="text-xs text-coffee-500">{product.origin}</p>
        {product.product_tags && product.product_tags.length > 0 && (
          <div className="flex flex-wrap gap-1">
            {product.product_tags
              .filter((pt) => pt.tags)
              .slice(0, 2)
              .map((pt) => (
                <Link
                  key={pt.tags.id}
                  href={`/products?tag=${pt.tags.slug}`}
                  className="rounded-full bg-cream-dark px-2 py-0.5 text-[10px] text-coffee-600 transition hover:bg-coffee-100"
                >
                  {pt.tags.name}
                </Link>
              ))}
          </div>
        )}
        <RatingStars rating={product.avg_rating} />
        <div className="mt-auto flex items-center justify-between pt-2">
          <div className="flex flex-col">
            <span className="text-[11px] text-coffee-400">از</span>
            <span className="text-sm font-black text-coffee-900">
              {faGroup(min)}{" "}
              <span className="text-[11px] font-normal">تومان</span>
            </span>
          </div>
          <button
            onClick={handleAdd}
            disabled={product.stock <= 0}
            className="grid h-10 w-10 place-items-center rounded-xl bg-coffee-900 text-cream shadow-card transition hover:bg-coffee-700 active:scale-95 disabled:opacity-40"
            aria-label="افزودن به سبد خرید"
          >
            <ShoppingCart className="h-4.5 w-4.5" />
          </button>
        </div>
      </div>
    </article>
  );
}
