"use client";

import { ShoppingCart } from "lucide-react";
import Link from "next/link";
import { useCartStore } from "@/store/cart";
import { faNum } from "@/lib/format";
import { buttonClasses } from "@/components/ui";

export default function CartButton() {
  const count = useCartStore((s) => s.count());
  const hydrated = useCartStore((s) => s.hydrated);

  return (
    <Link
      href="/cart"
      className={buttonClasses("outline", "icon", "relative")}
      aria-label="سبد خرید"
    >
      <ShoppingCart className="h-5 w-5" />
      {hydrated && count > 0 && (
        <span className="absolute -top-1.5 -end-1.5 grid h-5 min-w-5 place-items-center rounded-full bg-red-600 px-1 text-[11px] font-bold text-white">
          {faNum(count)}
        </span>
      )}
    </Link>
  );
}
