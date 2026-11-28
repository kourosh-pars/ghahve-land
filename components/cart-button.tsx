"use client";

import { Minus, Plus, ShoppingCart, Trash2, X } from "lucide-react";
import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { useCartStore } from "@/store/cart";
import { faGroup, faNum, toman } from "@/lib/format";
import { buttonClasses } from "@/components/ui";
import { cn } from "@/lib/utils";

/**
 * Cart icon + dropdown.
 * - Desktop (hover-capable): dropdown opens on hover.
 * - Mobile: tap (or long-press) toggles the dropdown instead of navigating.
 */
export default function CartButton() {
  const count = useCartStore((s) => s.count());
  const hydrated = useCartStore((s) => s.hydrated);
  const { lines, setQty, remove, total } = useCartStore();

  const [open, setOpen] = useState(false);
  const [isTouch, setIsTouch] = useState(false);
  const boxRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const markTouch = () => setIsTouch(true);
    window.addEventListener("touchstart", markTouch, { once: true });
    return () => window.removeEventListener("touchstart", markTouch);
  }, []);

  // close dropdown on outside click
  useEffect(() => {
    const onClick = (e: MouseEvent) => {
      if (boxRef.current && !boxRef.current.contains(e.target as Node)) {
        setOpen(false);
      }
    };
    document.addEventListener("click", onClick);
    return () => document.removeEventListener("click", onClick);
  }, []);

  const close = () => setOpen(false);

  const handleClick = (e: React.MouseEvent) => {
    if (isTouch) {
      e.preventDefault();
      setOpen((o) => !o);
    }
  };

  const handleHold = (e: React.MouseEvent) => {
    e.preventDefault();
    setOpen((o) => !o);
  };

  const subtotal = total();

  return (
    <div className="group relative" ref={boxRef}>
      <Link
        href="/cart"
        onClick={handleClick}
        onContextMenu={handleHold}
        className={buttonClasses("outline", "icon", "relative")}
        aria-label="سبد خرید"
      >
        <ShoppingCart className="h-5 w-5" />
        {hydrated && count > 0 && (
          <span className="absolute -top-1.5 -end-1.5 grid h-5 min-w-5 place-items-center rounded-full bg-red-600 px-1 text-[11px] font-bold text-white">
            {faNum(count)}
          </span>
        )}
      </Link>

      {/* Dropdown */}
      {hydrated && (
        <div
          className={cn(
            "absolute end-0 top-12 z-50 w-80 origin-top rounded-3xl border border-coffee-100 bg-white p-4 shadow-float transition-all duration-150",
            open
              ? "visible scale-100 opacity-100"
              : "invisible scale-95 opacity-0 group-hover:visible group-hover:scale-100 group-hover:opacity-100",
          )}
        >
          <div className="mb-3 flex items-center justify-between border-b border-coffee-100 pb-3">
            <span className="flex items-center gap-2 text-sm font-extrabold text-coffee-950">
              <ShoppingCart className="h-4.5 w-4.5 text-gold-500" />
              سبد خرید
              {count > 0 && (
                <span className="rounded-full bg-coffee-100 px-2 py-0.5 text-xs">
                  {faNum(count)} کالا
                </span>
              )}
            </span>
            <button
              onClick={close}
              className="grid h-7 w-7 place-items-center rounded-lg text-coffee-400 transition hover:bg-coffee-50"
              aria-label="بستن"
            >
              <X className="h-4 w-4" />
            </button>
          </div>

          {lines.length === 0 ? (
            <div className="py-8 text-center">
              <ShoppingCart className="mx-auto mb-3 h-10 w-10 text-coffee-200" />
              <p className="text-sm text-coffee-500">سبد خرید شما خالی است</p>
              <Link
                href="/products"
                onClick={close}
                className="mt-3 inline-block text-xs font-bold text-coffee-700 underline"
              >
                مشاهده محصولات
              </Link>
            </div>
          ) : (
            <>
              <div className="max-h-72 space-y-3 overflow-y-auto pe-1">
                {lines.map((line) => {
                  const price =
                    line.product.prices.find(
                      (p) => p.weight_g === line.weight_g,
                    )?.price ?? 0;
                  return (
                    <div
                      key={`${line.product.id}-${line.weight_g}`}
                      className="flex items-center gap-3"
                    >
                      <Link
                        href={`/products/${line.product.slug}`}
                        onClick={close}
                        className="relative h-14 w-14 shrink-0 overflow-hidden rounded-xl bg-cream-dark"
                      >
                        <Image
                          src={line.product.image ?? "/images/p1.svg"}
                          alt={line.product.name}
                          fill
                          sizes="56px"
                          className="object-cover"
                        />
                      </Link>
                      <div className="min-w-0 flex-1">
                        <Link
                          href={`/products/${line.product.slug}`}
                          onClick={close}
                          className="block truncate text-xs font-bold text-coffee-950 hover:text-coffee-700"
                        >
                          {line.product.name}
                        </Link>
                        <p className="mt-0.5 text-[11px] text-coffee-400">
                          {faNum(line.weight_g)} گرم
                        </p>
                        <div className="mt-1 flex items-center gap-2">
                          <div className="flex items-center gap-0.5 rounded-full border border-coffee-200 bg-cream p-0.5">
                            <button
                              onClick={() =>
                                setQty(
                                  line.product.id,
                                  line.weight_g,
                                  line.qty - 1,
                                )
                              }
                              className="grid h-6 w-6 place-items-center rounded-full text-coffee-700 hover:bg-coffee-100"
                              aria-label="کمتر"
                            >
                              <Minus className="h-3 w-3" />
                            </button>
                            <span className="w-6 text-center text-xs font-black">
                              {faNum(line.qty)}
                            </span>
                            <button
                              onClick={() =>
                                setQty(
                                  line.product.id,
                                  line.weight_g,
                                  line.qty + 1,
                                )
                              }
                              className="grid h-6 w-6 place-items-center rounded-full text-coffee-700 hover:bg-coffee-100"
                              aria-label="بیشتر"
                            >
                              <Plus className="h-3 w-3" />
                            </button>
                          </div>
                          <span className="text-xs font-black text-coffee-900">
                            {faGroup(price * line.qty)} ت
                          </span>
                        </div>
                      </div>
                      <button
                        onClick={() => remove(line.product.id, line.weight_g)}
                        className="grid h-8 w-8 shrink-0 place-items-center rounded-lg text-red-400 transition hover:bg-red-50 hover:text-red-600"
                        aria-label="حذف"
                      >
                        <Trash2 className="h-4 w-4" />
                      </button>
                    </div>
                  );
                })}
              </div>

              <div className="mt-3 flex items-center justify-between border-t border-coffee-100 pt-3 text-sm">
                <span className="text-coffee-500">جمع کل</span>
                <span className="font-black text-coffee-950">
                  {toman(subtotal)}
                </span>
              </div>
              <div className="mt-3 grid grid-cols-2 gap-2">
                <Link
                  href="/cart"
                  onClick={close}
                  className={buttonClasses("outline", "sm", "w-full")}
                >
                  مشاهده سبد
                </Link>
                <Link
                  href="/checkout"
                  onClick={close}
                  className={buttonClasses("primary", "sm", "w-full")}
                >
                  تسویه حساب
                </Link>
              </div>
            </>
          )}
        </div>
      )}
    </div>
  );
}
