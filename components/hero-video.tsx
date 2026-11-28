"use client";

import { useEffect, useRef } from "react";
import { cn } from "@/lib/utils";

/**
 * Hero background video. React does not always serialise the `muted`
 * attribute during SSR (which blocks autoplay), so we enforce it in an effect
 * and fall back to the poster image for reduced-motion / data-saver users.
 */
export default function HeroVideo({ className }: { className?: string }) {
  const ref = useRef<HTMLVideoElement | null>(null);

  useEffect(() => {
    const video = ref.current;
    if (!video) return;

    const reduceMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)",
    ).matches;
    const saveData = (
      navigator as Navigator & { connection?: { saveData?: boolean } }
    ).connection?.saveData;

    if (reduceMotion || saveData) return; // keep the poster frame

    video.muted = true;
    void video.play().catch(() => {
      /* autoplay blocked — poster stays visible */
    });
  }, []);

  return (
    <video
      ref={ref}
      className={cn("h-full w-full object-cover", className)}
      autoPlay
      muted
      loop
      playsInline
      preload="metadata"
      poster="/images/hero.svg"
      aria-hidden="true"
      tabIndex={-1}
    >
      <source src="/video/80134-572367417_medium.mp4" type="video/mp4" />
    </video>
  );
}
