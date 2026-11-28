"use client";

import { useEffect } from "react";
import { DEVELOPER } from "@/lib/constants";

const SHOWN_KEY = "__ghahvelandDevConsole";

/**
 * Prints the developer credits in the browser console (once per page load).
 */
export default function DevConsole() {
  useEffect(() => {
    if (typeof window === "undefined") return;
    const store = window as unknown as Record<string, boolean>;
    if (store[SHOWN_KEY]) return;
    store[SHOWN_KEY] = true;

    const banner =
      "background:linear-gradient(90deg,#2a1608 0%,#5a3a1e 55%,#8a5a2b 100%);color:#f6e7c1;font-size:15px;font-weight:800;padding:10px 16px 2px;border-radius:10px 10px 0 0;";
    const bannerSub =
      "background:#2a1608;color:#d4a24a;font-size:11px;letter-spacing:.5px;padding:0 16px 10px;border-radius:0 0 10px 10px;";
    const label = "color:#8a5a2b;font-weight:700;";
    const value = "color:#2a1608;font-weight:800;";
    const link = "color:#0a7ea4;font-weight:700;text-decoration:underline;";
    const muted = "color:#8a5a2b;font-size:11px;font-style:italic;";

    console.log(
      "%c☕ قهوه‌لند%c\nNext.js 16 · React Server Components · Supabase · Tailwind CSS",
      banner,
      bannerSub,
    );

    console.log(
      `%c${DEVELOPER.role}: %c${DEVELOPER.name} (${DEVELOPER.nameFa})\n%c📦 Organization: %c${DEVELOPER.organization}`,
      label,
      value,
      label,
      value,
    );

    console.log(
      `%c🌐 Website: %c${DEVELOPER.website}\n%c💼 LinkedIn: %c${DEVELOPER.linkedin}\n%c🐙 GitHub: %c${DEVELOPER.github}`,
      label,
      link,
      label,
      link,
      label,
      link,
    );

    console.log(
      "%cدنبال باگ می‌گردی؟ خوش آمدی ☕ اگر همکاری یا پیشنهاد کاری داری، از لینک‌های بالا پیام بده.",
      muted,
    );
  }, []);

  return null;
}
