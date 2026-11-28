"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

/**
 * Progressive scroll reveal.
 *
 * Elements marked with `data-reveal` (optionally `data-reveal="left|right|zoom"`)
 * fade/slide in when they enter the viewport and fade back out when they leave,
 * which keeps long pages feeling alive while scrolling in both directions.
 *
 * Nothing is hidden unless JS runs (the `reveal-ready` class is added here), and
 * everything stays static for visitors who prefer reduced motion.
 */
export default function ScrollReveal() {
  const pathname = usePathname();

  useEffect(() => {
    const root = document.documentElement;
    root.classList.add("reveal-ready");

    const reduceMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)",
    ).matches;
    if (reduceMotion) {
      root.classList.add("reveal-off");
      return () => root.classList.remove("reveal-off");
    }

    const targets = Array.from(
      document.querySelectorAll<HTMLElement>("[data-reveal]"),
    );

    // stagger siblings so grids reveal one after another
    const counters = new Map<Element, number>();
    for (const el of targets) {
      const parent = el.parentElement;
      if (!parent) continue;
      const index = counters.get(parent) ?? 0;
      el.style.setProperty(
        "--reveal-delay",
        `${Math.min(index, 6) * 70}ms`,
      );
      counters.set(parent, index + 1);
    }

    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          entry.target.classList.toggle("reveal-in", entry.isIntersecting);
        }
      },
      { threshold: 0.12, rootMargin: "0px 0px -6% 0px" },
    );

    targets.forEach((el) => observer.observe(el));
    return () => observer.disconnect();
  }, [pathname]);

  return null;
}
