import type { Product } from "@/lib/types";

/** First product image with a graceful fallback. Shared by server & client components. */
export function productImage(product: Pick<Product, "images">): string {
  return product.images?.[0] ?? "/images/p1.svg";
}
