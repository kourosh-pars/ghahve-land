"use client";

import { Search } from "lucide-react";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { cn } from "@/lib/utils";

export default function SearchBox({
  className,
  onDone,
}: {
  className?: string;
  onDone?: () => void;
}) {
  const router = useRouter();
  const [value, setValue] = useState("");

  return (
    <form
      className={cn("relative", className)}
      onSubmit={(e) => {
        e.preventDefault();
        const q = value.trim();
        router.push(q ? `/products?q=${encodeURIComponent(q)}` : "/products");
        setValue("");
        onDone?.();
      }}
    >
      <Search className="absolute top-1/2 -translate-y-1/2 start-3.5 h-4.5 w-4.5 text-coffee-400 pointer-events-none" />
      <input
        value={value}
        onChange={(e) => setValue(e.target.value)}
        placeholder="جستجوی قهوه... (مثلاً اتیوپی)"
        className="h-11 w-full rounded-full border border-coffee-200 bg-cream-dark/60 pe-4 ps-10 text-sm text-coffee-950 placeholder:text-coffee-400 transition focus:border-coffee-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-coffee-500/20"
      />
    </form>
  );
}
