import type { Metadata } from "next";
import CartPageClient from "@/components/cart-page";

export const metadata: Metadata = {
  title: "سبد خرید",
};

export default function CartPage() {
  return <CartPageClient />;
}
