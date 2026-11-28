"use client";

import { useEffect, useRef } from "react";
import { useCartStore } from "@/store/cart";

/** Clears the local cart once, after a successful payment. */
export default function CartClear() {
  const cleared = useRef(false);
  useEffect(() => {
    if (cleared.current) return;
    cleared.current = true;
    useCartStore.getState().clear();
  }, []);
  return null;
}
