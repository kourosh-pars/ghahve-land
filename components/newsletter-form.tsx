"use client";

import { Send } from "lucide-react";

export default function NewsletterForm() {
  return (
    <form
      className="mt-6 flex max-w-sm items-center gap-2 rounded-full border border-cream/15 bg-white/5 p-1.5 ps-5"
      onSubmit={(e) => e.preventDefault()}
    >
      <span className="flex-1 text-sm text-cream/40">عضویت در خبرنامه</span>
      <button
        className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-gold-500 text-coffee-950 transition hover:bg-gold-300"
        aria-label="عضویت"
      >
        <Send className="h-4 w-4" />
      </button>
    </form>
  );
}
