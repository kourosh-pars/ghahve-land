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
      "background:#f2e9db;color:#2f1f15;font-size:15px;font-weight:800;padding:10px 16px 2px;border-radius:10px 10px 0 0;border-left:4px solid #d9a05b;";
    const bannerSub =
      "background:#f2e9db;color:#a06f42;font-size:11px;letter-spacing:.4px;padding:0 16px 10px;border-radius:0 0 10px 10px;border-left:4px solid #d9a05b;";
    const label = "color:#855938;font-weight:700;";
    const value = "color:#2f1f15;font-weight:800;";
    const link = "color:#a06f42;font-weight:700;text-decoration:underline;";
    const muted = "color:#b1834f;font-size:11px;font-style:italic;";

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
