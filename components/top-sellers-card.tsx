"use client";

import Image from "next/image";
import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { Flame } from "lucide-react";
import { faGroup } from "@/lib/format";
import type { Product } from "@/lib/types";
import { productImage } from "@/lib/product";

const ITEM_H = 112; // px — keep in sync with h-28 (7rem)
const ADVANCE_MS = 3000;

/**
 * Top sellers card: a real vertically scrollable list (mouse wheel, touch,
 * keyboard) that also auto-advances until the user interacts with it.
 */
export default function TopSellersCard({ products }: { products: Product[] }) {
  const items = products.slice(0, 6);
  const trackRef = useRef<HTMLDivElement | null>(null);
  const [paused, setPaused] = useState(false);
  const resumeTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const autoScrolling = useRef(false);

  // auto-advance unless the visitor is interacting with the card
  useEffect(() => {
    const el = trackRef.current;
    if (!el || items.length < 2 || paused) return;
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;

    const id = setInterval(() => {
      const atEnd = el.scrollTop + el.clientHeight >= el.scrollHeight - 4;
      autoScrolling.current = true;
      el.scrollTo({
        top: atEnd ? 0 : el.scrollTop + ITEM_H,
        behavior: "smooth",
      });
      setTimeout(() => {
        autoScrolling.current = false;
      }, 700);
    }, ADVANCE_MS);

    return () => clearInterval(id);
  }, [paused, items.length]);

  const pauseFor = (ms: number) => {
    setPaused(true);
    if (resumeTimer.current) clearTimeout(resumeTimer.current);
    resumeTimer.current = setTimeout(() => setPaused(false), ms);
  };

  // Mouse wheel scrolls this list, but is handed back to the page as soon as
  // either end is reached, so site navigation never gets trapped.
  useEffect(() => {
    const el = trackRef.current;
    if (!el) return;

    const onWheel = (e: WheelEvent) => {
      if (e.ctrlKey) return;
      if (Math.abs(e.deltaY) <= Math.abs(e.deltaX)) return;
      const max = el.scrollHeight - el.clientHeight;
      if (max <= 0) return;

      const forward = e.deltaY > 0;
      const canScroll = forward ? el.scrollTop < max - 1 : el.scrollTop > 1;
      e.preventDefault();
      if (!canScroll) {
        // edge reached → continue the gesture on the page itself
        window.scrollBy(0, e.deltaY);
        return;
      }

      el.scrollTop += e.deltaY;
      setPaused(true);
      if (resumeTimer.current) clearTimeout(resumeTimer.current);
      resumeTimer.current = setTimeout(() => setPaused(false), 4000);
    };

    el.addEventListener("wheel", onWheel, { passive: false });
    return () => el.removeEventListener("wheel", onWheel);
  }, []);

  // manually scrolling pauses the auto-advance for a few seconds
  const handleScroll = () => {
    if (autoScrolling.current) return; // ignore our own smooth scrolling
    pauseFor(4000);
  };

  return (
    <div className="flex h-[440px] flex-col overflow-hidden rounded-[2rem] border border-gold-500/20 bg-cream shadow-float sm:h-[440px] lg:h-[520px]">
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
        <div
          ref={trackRef}
          role="region"
          aria-label="پرفروش‌ترین‌ها"
          tabIndex={0}
          onMouseEnter={() => setPaused(true)}
          onMouseLeave={() => setPaused(false)}
          onFocus={() => setPaused(true)}
          onBlur={() => setPaused(false)}
          onTouchStart={() => setPaused(true)}
          onTouchEnd={() => pauseFor(3000)}
          onScroll={handleScroll}
          className="no-scrollbar min-h-0 flex-1 snap-y snap-proximity overflow-y-auto overscroll-y-auto focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-gold-500/40"
        >
          {items.map((p) => (
            <Link
              key={p.id}
              href={`/products/${p.slug}`}
              className="flex h-28 snap-start items-center gap-3 border-b border-coffee-100/70 px-6 transition hover:bg-white/70"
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
      )}

      <div className="flex items-center justify-center gap-1.5 border-t border-coffee-100 bg-white/60 py-3 text-[11px] text-coffee-400">
        <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-gold-500" />
        اسکرول کنید یا اسکرول خودکار را با لمس متوقف کنید
      </div>
    </div>
  );
}
