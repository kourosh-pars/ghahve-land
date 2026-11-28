"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import type { ReactNode } from "react";
import { cn } from "@/lib/utils";

interface CarouselProps {
  children: ReactNode;
  className?: string;
  label?: string;
}

/**
 * RTL-aware, native-scroll carousel.
 *
 * - Touch: horizontal swipe works out of the box, vertical swipes still
 *   scroll the page (the browser decides the axis).
 * - Mouse: the vertical wheel scrolls the track horizontally while hovering,
 *   and is released back to the page as soon as either end is reached.
 */
export default function Carousel({
  children,
  className,
  label,
}: CarouselProps) {
  const trackRef = useRef<HTMLDivElement | null>(null);
  const [atStart, setAtStart] = useState(true);
  const [atEnd, setAtEnd] = useState(false);

  const sync = useCallback(() => {
    const el = trackRef.current;
    if (!el) return;
    const rtl = getComputedStyle(el).direction === "rtl";
    const progress = rtl ? -el.scrollLeft : el.scrollLeft;
    const max = el.scrollWidth - el.clientWidth;
    setAtStart(progress <= 2);
    setAtEnd(progress >= max - 2);
  }, []);

  useEffect(() => {
    const el = trackRef.current;
    if (!el) return;

    sync();
    el.addEventListener("scroll", sync, { passive: true });
    window.addEventListener("resize", sync);

    const onWheel = (e: WheelEvent) => {
      if (e.ctrlKey) return; // pinch zoom, never hijack
      if (el.scrollWidth <= el.clientWidth + 1) return; // nothing to scroll
      const absX = Math.abs(e.deltaX);
      const absY = Math.abs(e.deltaY);
      if (absY <= absX) return; // horizontal gesture → native handling

      const rtl = getComputedStyle(el).direction === "rtl";
      const progress = rtl ? -el.scrollLeft : el.scrollLeft;
      const max = el.scrollWidth - el.clientWidth;
      const forward = e.deltaY > 0;
      const canScroll = forward ? progress < max - 1 : progress > 1;
      if (!canScroll) return; // edge reached → page scroll takes over

      e.preventDefault();
      el.scrollLeft += e.deltaY * (rtl ? -1 : 1);
    };
    el.addEventListener("wheel", onWheel, { passive: false });

    return () => {
      el.removeEventListener("scroll", sync);
      window.removeEventListener("resize", sync);
      el.removeEventListener("wheel", onWheel);
    };
  }, [sync]);

  const scrollByPage = (direction: 1 | -1) => {
    const el = trackRef.current;
    if (!el) return;
    const rtl = getComputedStyle(el).direction === "rtl";
    const step = Math.max(el.clientWidth * 0.8, 240);
    el.scrollBy({
      left: (rtl ? -1 : 1) * direction * step,
      behavior: "smooth",
    });
  };

  return (
    <div className={cn("relative", className)}>
      <div
        ref={trackRef}
        role="region"
        aria-label={label ?? "اسلایدر محصولات"}
        tabIndex={0}
        onKeyDown={(e) => {
          if (e.key === "ArrowLeft") {
            e.preventDefault();
            scrollByPage(-1);
          } else if (e.key === "ArrowRight") {
            e.preventDefault();
            scrollByPage(1);
          }
        }}
        className="no-scrollbar flex snap-x snap-proximity overflow-x-auto overscroll-x-contain py-1 focus-visible:outline-none"
      >
        {children}
      </div>
      <CarouselButton
        direction="prev"
        disabled={atStart}
        onClick={() => scrollByPage(-1)}
      />
      <CarouselButton
        direction="next"
        disabled={atEnd}
        onClick={() => scrollByPage(1)}
      />
    </div>
  );
}

export function CarouselSlide({
  children,
  className,
}: {
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      className={cn(
        "min-w-0 shrink-0 basis-[75%] snap-start pe-3 sm:basis-[45%] md:basis-[33.333%] lg:basis-[25%]",
        className,
      )}
    >
      {children}
    </div>
  );
}

export function CarouselButton({
  direction,
  onClick,
  disabled,
  className,
}: {
  direction: "prev" | "next";
  onClick: () => void;
  disabled?: boolean;
  className?: string;
}) {
  return (
    <button
      onClick={onClick}
      disabled={disabled}
      aria-label={direction === "next" ? "بعدی" : "قبلی"}
      className={cn(
        "absolute top-1/2 z-10 hidden h-11 w-11 -translate-y-1/2 place-items-center rounded-full border border-coffee-100 bg-white/95 text-coffee-800 shadow-card backdrop-blur transition hover:bg-coffee-50 disabled:cursor-default disabled:opacity-25 disabled:hover:bg-white/95 md:grid",
        direction === "next" ? "-inset-s-5" : "-inset-e-5",
        className,
      )}
    >
      {direction === "next" ? (
        <ChevronRight className="h-5 w-5" />
      ) : (
        <ChevronLeft className="h-5 w-5" />
      )}
    </button>
  );
}
