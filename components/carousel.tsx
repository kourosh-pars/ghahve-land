"use client";

import useEmblaCarousel from "embla-carousel-react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import type { ReactNode } from "react";
import { cn } from "@/lib/utils";

interface CarouselProps {
  children: ReactNode;
  className?: string;
}

/**
 * RTL-aware Embla carousel. Container has dir="rtl", so Embla's
 * scroll direction follows Persian reading order automatically.
 * Loop is enabled, so the arrows always work.
 */
export default function Carousel({ children, className }: CarouselProps) {
  const [emblaRef, emblaApi] = useEmblaCarousel({
    align: "start",
    direction: "rtl",
    loop: true,
    dragFree: true,
  });

  return (
    <div className={cn("relative", className)}>
      <div className="overflow-hidden" ref={emblaRef}>
        <div className="-ms-3 flex">{children}</div>
      </div>
      <CarouselButton direction="prev" onClick={() => emblaApi?.scrollPrev()} />
      <CarouselButton direction="next" onClick={() => emblaApi?.scrollNext()} />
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
        "min-w-0 shrink-0 basis-[75%] ps-3 sm:basis-[45%] md:basis-[33.333%] lg:basis-[25%]",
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
        "absolute top-1/2 z-10 hidden h-11 w-11 -translate-y-1/2 place-items-center rounded-full border border-coffee-100 bg-white/95 text-coffee-800 shadow-card backdrop-blur transition hover:bg-coffee-50 disabled:opacity-30 md:grid",
        direction === "next" ? "-start-5" : "-end-5",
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
