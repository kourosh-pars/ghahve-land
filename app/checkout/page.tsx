import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import CheckoutForm from "@/components/checkout-form";

export const metadata: Metadata = {
  title: "تسویه حساب",
};

export default async function CheckoutPage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) redirect("/login?next=/checkout");

  return (
    <div className="mx-auto max-w-6xl px-4 py-10 sm:px-6">
      <h1 className="mb-2 text-2xl font-black text-coffee-950 sm:text-3xl">
        تسویه حساب
      </h1>
      <p className="mb-8 text-sm text-coffee-500">
        اطلاعات ارسال را تکمیل کنید تا به درگاه پرداخت منتقل شوید.
      </p>
      <CheckoutForm />
    </div>
  );
}
