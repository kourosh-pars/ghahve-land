"use client";

import { createClient } from "@/lib/supabase/client";
import { useCartStore } from "@/store/cart";

/** Merge the guest (localStorage) cart into the user's DB cart after login/signup. */
export async function mergeLocalCart() {
  try {
    const supabase = createClient();
    const {
      data: { user },
    } = await supabase.auth.getUser();
    const lines = useCartStore.getState().lines;
    if (!user || lines.length === 0) return;

    const { error } = await supabase.from("cart_items").upsert(
      lines.map((l) => ({
        user_id: user.id,
        product_id: l.product.id,
        weight_g: l.weight_g,
        qty: l.qty,
      })),
      { onConflict: "user_id,product_id,weight_g" }
    );
    if (!error) useCartStore.getState().clear();
  } catch {
    // best-effort; never block login
  }
}

/** Map common Supabase auth error codes to Persian messages. */
export function faAuthError(message: string): string {
  const m = message.toLowerCase();
  if (m.includes("invalid login credentials")) return "ایمیل یا رمز عبور اشتباه است";
  if (m.includes("email not confirmed")) return "ایمیل شما هنوز تأیید نشده است؛ لینک فعال‌سازی را بررسی کنید";
  if (m.includes("user already registered")) return "این ایمیل قبلاً ثبت شده است؛ وارد شوید";
  if (m.includes("password should be at least")) return "رمز عبور باید حداقل ۸ کاراکتر باشد";
  if (m.includes("rate limit")) return "تعداد تلاش‌ها زیاد است؛ کمی بعد دوباره امتحان کنید";
  if (m.includes("for security purposes")) return "به دلایل امنیتی بعد از چند دقیقه دوباره تلاش کنید";
  if (m.includes("fetch")) return "اتصال به سرور برقرار نشد";
  return message || "خطایی رخ داد";
}
