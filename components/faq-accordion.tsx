"use client";

import { useState } from "react";
import { ChevronDown } from "lucide-react";
import { cn } from "@/lib/utils";

export default function FaqAccordion({
  items,
}: {
  items: { q: string; a: string }[];
}) {
  const [open, setOpen] = useState<number | null>(0);

  return (
    <div className="space-y-3">
      {items.map((item, i) => (
        <div
          key={i}
          data-reveal="up"
          className="overflow-hidden rounded-2xl border border-coffee-100 bg-white shadow-card transition hover:border-gold-300"
        >
          <button
            onClick={() => setOpen(open === i ? null : i)}
            className="flex w-full items-center justify-between gap-4 p-5 text-start"
          >
            <span className="text-sm font-bold text-coffee-950">{item.q}</span>
            <ChevronDown
              className={cn(
                "h-5 w-5 shrink-0 text-coffee-400 transition-transform",
                open === i && "rotate-180 text-gold-500",
              )}
            />
          </button>
          {open === i && (
            <div className="animate-fade-in border-t border-coffee-100 p-5 text-sm leading-7 text-coffee-600">
              {item.a}
            </div>
          )}
        </div>
      ))}
    </div>
  );
}
