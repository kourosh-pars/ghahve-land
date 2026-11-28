"use client";

import { create } from "zustand";
import { persist } from "zustand/middleware";
import type { PriceVariant } from "@/lib/types";

export interface CartLine {
  product: {
    id: string;
    slug: string;
    name: string;
    image: string | null;
    prices: PriceVariant[];
  };
  weight_g: number;
  qty: number;
}

interface CartState {
  lines: CartLine[];
  hydrated: boolean;
  setHydrated: (v: boolean) => void;
  add: (line: Omit<CartLine, "qty">, qty?: number) => void;
  remove: (productId: string, weight_g: number) => void;
  setQty: (productId: string, weight_g: number, qty: number) => void;
  clear: () => void;
  total: () => number;
  count: () => number;
}

export const useCartStore = create<CartState>()(
  persist(
    (set, get) => ({
      lines: [],
      hydrated: false,
      setHydrated: (v) => set({ hydrated: v }),
      add: (line, qty = 1) =>
        set((state) => {
          const idx = state.lines.findIndex(
            (l) =>
              l.product.id === line.product.id && l.weight_g === line.weight_g,
          );
          if (idx >= 0) {
            const lines = [...state.lines];
            lines[idx] = { ...lines[idx], qty: lines[idx].qty + qty };
            return { lines };
          }
          return { lines: [...state.lines, { ...line, qty }] };
        }),
      remove: (productId, weight_g) =>
        set((state) => ({
          lines: state.lines.filter(
            (l) => !(l.product.id === productId && l.weight_g === weight_g),
          ),
        })),
      setQty: (productId, weight_g, qty) =>
        set((state) => ({
          lines: state.lines
            .map((l) =>
              l.product.id === productId && l.weight_g === weight_g
                ? { ...l, qty: Math.max(1, Math.min(99, qty)) }
                : l,
            )
            .filter((l) => l.qty > 0),
        })),
      clear: () => set({ lines: [] }),
      total: () =>
        get().lines.reduce((sum, l) => {
          const variant = l.product.prices.find(
            (p) => p.weight_g === l.weight_g,
          );
          return sum + (variant?.price ?? 0) * l.qty;
        }, 0),
      count: () => get().lines.reduce((sum, l) => sum + l.qty, 0),
    }),
    {
      name: "ghahveland-cart",
      onRehydrateStorage: () => (state) => {
        state?.setHydrated(true);
      },
    },
  ),
);
