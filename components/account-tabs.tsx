"use client";

import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { Package, PackageOpen, UserRound } from "lucide-react";
import type { Order, Profile } from "@/lib/types";
import { faNum, jalaliDate, toman } from "@/lib/format";
import { ORDER_STATUS_COLOR, ORDER_STATUS_FA } from "@/lib/constants";
import { Badge, EmptyState } from "@/components/ui";
import ProfileForm from "@/components/profile-form";
import { cn } from "@/lib/utils";

export default function AccountTabs({
  profile,
  orders,
  defaultTab,
}: {
  profile: Profile | null;
  orders: Order[];
  defaultTab: string;
}) {
  const router = useRouter();
  const searchParams = useSearchParams();
  const tab = searchParams.get("tab") ?? defaultTab;
  const reset = searchParams.get("reset") === "true";

  const setTab = (t: string) =>
    router.push(`/account?tab=${t}`, { scroll: false });

  return (
    <div>
      <div className="mb-8 flex flex-wrap items-center gap-3">
        <TabButton active={tab === "profile"} onClick={() => setTab("profile")}>
          <UserRound className="h-4.5 w-4.5" />
          اطلاعات حساب
        </TabButton>
        <TabButton active={tab === "orders"} onClick={() => setTab("orders")}>
          <Package className="h-4.5 w-4.5" />
          سفارش‌های من
          {orders.length > 0 && (
            <span className="rounded-full bg-coffee-200 px-2 text-xs font-bold text-coffee-800">
              {faNum(orders.length)}
            </span>
          )}
        </TabButton>
      </div>

      {reset && (
        <div className="mb-6 rounded-2xl border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-700">
          ورود با لینک بازیابی انجام شد. برای تعیین رمز جدید، فیلد «رمز عبور
          جدید» را پر کنید.
        </div>
      )}

      {tab === "orders" ? (
        orders.length === 0 ? (
          <EmptyState
            icon={<PackageOpen className="h-12 w-12" />}
            title="هنوز سفارشی ثبت نکرده‌اید"
            description="از بین دانه‌های تازه ما انتخاب کنید و اولین سفارش خود را ثبت کنید."
            action={
              <Link
                href="/products"
                className="text-sm font-bold text-coffee-700 underline"
              >
                مشاهده محصولات
              </Link>
            }
          />
        ) : (
          <div className="space-y-4">
            {orders.map((order) => (
              <Link
                key={order.id}
                href={`/account/orders/${order.id}`}
                className="block rounded-3xl border border-coffee-100 bg-white p-5 shadow-card transition hover:border-coffee-300 hover:shadow-float"
              >
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <p className="text-sm font-bold text-coffee-950">
                      سفارش{" "}
                      <span
                        dir="ltr"
                        className="font-mono text-xs text-coffee-500"
                      >
                        {order.id.slice(0, 8)}
                      </span>
                    </p>
                    <p className="mt-1 text-xs text-coffee-500">
                      {jalaliDate(order.created_at)}
                    </p>
                  </div>
                  <Badge className={cn(ORDER_STATUS_COLOR[order.status])}>
                    {ORDER_STATUS_FA[order.status] ?? order.status}
                  </Badge>
                </div>
                <div className="mt-4 flex items-center justify-between border-t border-coffee-100 pt-3 text-sm">
                  <span className="text-coffee-500">مبلغ قابل پرداخت</span>
                  <span className="font-black text-coffee-900">
                    {toman(order.payable_amount)}
                  </span>
                </div>
              </Link>
            ))}
          </div>
        )
      ) : (
        <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card sm:p-8">
          <h2 className="mb-6 text-lg font-extrabold text-coffee-950">
            اطلاعات حساب
          </h2>
          <ProfileForm profile={profile} />
        </div>
      )}
    </div>
  );
}

function TabButton({
  active,
  onClick,
  children,
}: {
  active: boolean;
  onClick: () => void;
  children: React.ReactNode;
}) {
  return (
    <button
      onClick={onClick}
      className={cn(
        "inline-flex items-center gap-2 rounded-2xl border px-5 py-2.5 text-sm font-bold transition",
        active
          ? "border-coffee-900 bg-coffee-900 text-cream"
          : "border-coffee-200 bg-white text-coffee-700 hover:bg-coffee-50",
      )}
    >
      {children}
    </button>
  );
}
