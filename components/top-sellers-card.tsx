import Image from "next/image";
import Link from "next/link";
import { Flame } from "lucide-react";
import { faGroup } from "@/lib/format";
import type { Product } from "@/lib/types";
import { productImage } from "@/lib/product";
import { cn } from "@/lib/utils";

const ITEM_H = 112; // px — keep in sync with h-28 (7rem)

/**
 * Auto-sliding card showing top sellers (vertical CSS marquee, pauses on hover).
 */
export default function TopSellersCard({ products }: { products: Product[] }) {
  const items = products.slice(0, 6);

  return (
    <div className="flex h-[420px] flex-col overflow-hidden rounded-[2rem] border border-gold-500/20 bg-cream shadow-float sm:h-[440px] lg:h-auto">
      <div className="flex items-center justify-between border-b border-coffee-100 bg-white/60 px-6 py-4">
        <div className="flex items-center gap-2">
          <span className="grid h-9 w-9 place-items-center rounded-xl bg-gold-100 text-gold-500">
            <Flame className="h-5 w-5" />
          </span>
          <div>
            <h2 className="text-base font-extrabold text-coffee-950">
              پرفروش‌ترین‌ها
            </h2>
            <p className="text-[11px] text-coffee-500">
              محبوب‌ترین دانه‌های این هفته
            </p>
          </div>
        </div>
        <Link
          href="/products?sort=rating"
          className="text-xs font-medium text-coffee-600 hover:text-coffee-900"
        >
          همه
        </Link>
      </div>

      {items.length === 0 ? (
        <div className="grid flex-1 place-items-center px-6 text-sm text-coffee-400">
          به‌زودی...
        </div>
      ) : (
        <div className="group relative flex-1 overflow-hidden">
          <div
            className="top-sellers-track absolute inset-x-0 top-0 group-hover:[animation-play-state:paused] group-active:[animation-play-state:paused]"
            style={
              {
                "--ts-shift": `${items.length * ITEM_H}px`,
                animationDuration: `${Math.max(12, items.length * 3)}s`,
              } as React.CSSProperties
            }
          >
            {[...items, ...items].map((p, i) => (
              <Link
                key={`${p.id}-${i}`}
                href={`/products/${p.slug}`}
                className="flex h-28 items-center gap-3 border-b border-coffee-100/70 px-6 transition hover:bg-white/70"
              >
                <span className="relative h-16 w-16 shrink-0 overflow-hidden rounded-2xl bg-coffee-100">
                  <Image
                    src={productImage(p)}
                    alt={p.name}
                    fill
                    sizes="64px"
                    className="object-cover"
                  />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block truncate text-sm font-bold text-coffee-950">
                    {p.name}
                  </span>
                  <span className="mt-0.5 block text-xs text-coffee-500">
                    {p.roast}
                  </span>
                </span>
                <span className="shrink-0 text-left text-sm font-black text-coffee-900">
                  {faGroup(p.prices[0]?.price ?? 0)}
                  <span className="ms-1 text-[10px] font-normal text-coffee-400">
                    تومان
                  </span>
                </span>
              </Link>
            ))}
          </div>
        </div>
      )}

      <div
        className={cn(
          "flex items-center justify-center gap-1.5 border-t border-coffee-100 bg-white/60 py-3 text-[11px] text-coffee-400",
        )}
      >
        <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-gold-500" />
        اسلاید خودکار پرفروش‌ها · برای توقف لمس کنید
      </div>
    </div>
  );
}
