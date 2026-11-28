import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import { createClient } from "@/lib/supabase/server";
import AccountTabs from "@/components/account-tabs";
import { getOrders } from "@/lib/data";
import type { Profile } from "@/lib/types";

export const metadata: Metadata = { title: "حساب کاربری" };

export default async function AccountPage() {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) redirect("/login?next=/account");

  const [{ data: profile }, orders] = await Promise.all([
    supabase.from("profiles").select("*").eq("id", user.id).maybeSingle(),
    getOrders(user.id),
  ]);

  return (
    <div className="mx-auto max-w-4xl px-4 py-10 sm:px-6">
      <h1 className="mb-1 text-2xl font-black text-coffee-950 sm:text-3xl">
        حساب کاربری
      </h1>
      <p className="mb-8 text-sm text-coffee-500">
        سلام {profile?.full_name ?? "دوست عزیز"} 👋 خوش آمدید.
      </p>
      <Suspense>
        <AccountTabs
          profile={(profile as Profile) ?? null}
          orders={orders}
          defaultTab="profile"
        />
      </Suspense>
    </div>
  );
}
