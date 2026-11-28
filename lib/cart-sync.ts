"use client";

import { createClient } from "@/lib/supabase/client";
import { useCartStore, type CartLine } from "@/store/cart";

/**
 * After login/signup:
 *  1) merge the guest (localStorage) cart into the user's DB cart,
 *  2) replace the local cart with the DB cart (single source of truth).
 */
export async function syncCartAfterLogin() {
  try {
    const supabase = createClient();
    const {
      data: { user },
    } = await supabase.auth.getUser();
    if (!user) return;

    const local = useCartStore.getState().lines;
    if (local.length > 0) {
      await supabase.from("cart_items").upsert(
        local.map((l) => ({
          user_id: user.id,
          product_id: l.product.id,
          weight_g: l.weight_g,
          qty: l.qty,
        })),
        { onConflict: "user_id,product_id,weight_g" },
      );
    }

    const { data } = await supabase
      .from("cart_items")
      .select(
        "product_id, weight_g, qty, products(id, slug, name, images, prices)",
      )
      .eq("user_id", user.id);

    const rows = data as
      | {
          product_id: string;
          weight_g: number;
          qty: number;
          products: {
            id: string;
            slug: string;
            name: string;
            images: string[];
            prices: { weight_g: number; price: number }[];
          };
        }[]
      | null;

    if (rows) {
      const lines: CartLine[] = rows.map((r) => ({
        product: {
          id: r.product_id,
          slug: r.products.slug,
          name: r.products.name,
          image: r.products.images?.[0] ?? "/images/p1.svg",
          prices: r.products.prices,
        },
        weight_g: r.weight_g,
        qty: r.qty,
      }));
      useCartStore.setState({ lines });
    }
  } catch {
    // best-effort; never block login
  }
}

/** Map common Supabase auth error codes to Persian messages. */
export function faAuthError(message: string): string {
  const m = message.toLowerCase();
  if (m.includes("invalid login credentials"))
    return "ایمیل یا رمز عبور اشتباه است";
  if (m.includes("email not confirmed"))
    return "ایمیل شما هنوز تأیید نشده است؛ لینک فعال‌سازی را بررسی کنید";
  if (m.includes("user already registered"))
    return "این ایمیل قبلاً ثبت شده است؛ وارد شوید";
  if (m.includes("password should be at least"))
    return "رمز عبور باید حداقل ۸ کاراکتر باشد";
  if (m.includes("rate limit"))
    return "تعداد تلاش‌ها زیاد است؛ کمی بعد دوباره امتحان کنید";
  if (m.includes("for security purposes"))
    return "به دلایل امنیتی بعد از چند دقیقه دوباره تلاش کنید";
  if (m.includes("fetch")) return "اتصال به سرور برقرار نشد";
  return message || "خطایی رخ داد";
}
