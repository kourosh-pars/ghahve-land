import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronRight, MapPin, Phone, User } from "lucide-react";
import { createClient } from "@/lib/supabase/server";
import { faNum, jalaliDateTime, toman } from "@/lib/format";
import { ORDER_STATUS_COLOR, ORDER_STATUS_FA } from "@/lib/constants";
import { Badge } from "@/components/ui";
import type { OrderItem } from "@/lib/types";

export const metadata: Metadata = { title: "جزئیات سفارش" };

const STEPS = ["pending_payment", "paid", "processing", "shipped", "delivered"];

export default async function OrderDetailPage(
  props: PageProps<"/account/orders/[id]">,
) {
  const { id } = await props.params;
  const supabase = await createClient();
  const { data: order } = await supabase
    .from("orders")
    .select("*, order_items(*)")
    .eq("id", id)
    .maybeSingle();

  if (!order) notFound();

  const items = (order.order_items ?? []) as OrderItem[];
  const address = order.address as {
    full_name?: string;
    phone?: string;
    province?: string;
    city?: string;
    address?: string;
    postal_code?: string;
  };
  const stepIndex = STEPS.indexOf(order.status);

  return (
    <div className="mx-auto max-w-4xl px-4 py-10 sm:px-6">
      <Link
        href="/account?tab=orders"
        className="mb-6 inline-flex items-center gap-1 text-sm text-coffee-600 hover:text-coffee-900"
      >
        <ChevronRight className="h-4 w-4" />
        بازگشت به سفارش‌ها
      </Link>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-black text-coffee-950">
          سفارش{" "}
          <span dir="ltr" className="font-mono text-sm text-coffee-500">
            {order.id.slice(0, 8)}
          </span>
        </h1>
        <Badge className={ORDER_STATUS_COLOR[order.status]}>
          {ORDER_STATUS_FA[order.status] ?? order.status}
        </Badge>
      </div>
      <p className="mt-1 text-xs text-coffee-400">
        ثبت شده در {jalaliDateTime(order.created_at)}
      </p>

      {/* Progress */}
      <div className="mt-8 rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
        <div className="flex items-center">
          {STEPS.map((step, i) => (
            <div key={step} className="flex flex-1 items-center last:flex-none">
              <div className="flex flex-col items-center gap-2">
                <span
                  className={
                    i <= stepIndex
                      ? "grid h-8 w-8 place-items-center rounded-full bg-coffee-900 text-xs font-bold text-cream"
                      : "grid h-8 w-8 place-items-center rounded-full bg-coffee-100 text-xs font-bold text-coffee-400"
                  }
                >
                  {faNum(i + 1)}
                </span>
                <span
                  className={
                    i <= stepIndex
                      ? "text-[11px] font-bold text-coffee-900"
                      : "text-[11px] text-coffee-400"
                  }
                >
                  {ORDER_STATUS_FA[step]}
                </span>
              </div>
              {i < STEPS.length - 1 && (
                <div
                  className={`mx-2 mb-5 h-0.5 flex-1 rounded ${i < stepIndex ? "bg-coffee-900" : "bg-coffee-100"}`}
                />
              )}
            </div>
          ))}
        </div>
      </div>

      <div className="mt-6 grid gap-6 lg:grid-cols-[1fr_320px]">
        {/* Items */}
        <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
          <h2 className="mb-4 text-lg font-extrabold text-coffee-950">
            اقلام سفارش
          </h2>
          <div className="space-y-3">
            {items.map((item) => (
              <div
                key={item.id}
                className="flex items-center justify-between gap-3 rounded-2xl bg-cream-dark/50 p-3.5"
              >
                <div>
                  <p className="text-sm font-bold text-coffee-900">
                    {item.name}
                  </p>
                  <p className="mt-0.5 text-xs text-coffee-500">
                    {faNum(item.weight_g)} گرم × {faNum(item.qty)}
                  </p>
                </div>
                <span className="text-sm font-black text-coffee-900">
                  {toman(item.line_total)}
                </span>
              </div>
            ))}
          </div>
          <dl className="mt-5 space-y-2 border-t border-coffee-100 pt-4 text-sm">
            <div className="flex justify-between text-coffee-600">
              <dt>جمع کالاها</dt>
              <dd>{toman(order.total_amount)}</dd>
            </div>
            <div className="flex justify-between text-coffee-600">
              <dt>هزینه ارسال</dt>
              <dd>
                {order.shipping_fee === 0
                  ? "رایگان"
                  : toman(order.shipping_fee)}
              </dd>
            </div>
            <div className="flex justify-between text-base font-black text-coffee-950">
              <dt>قابل پرداخت</dt>
              <dd>{toman(order.payable_amount)}</dd>
            </div>
            {order.ref_id && (
              <div className="flex justify-between text-coffee-600">
                <dt>کد پیگیری</dt>
                <dd dir="ltr" className="font-mono">
                  {order.ref_id}
                </dd>
              </div>
            )}
          </dl>
        </div>

        {/* Address */}
        <aside className="h-fit rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
          <h2 className="mb-4 text-lg font-extrabold text-coffee-950">
            آدرس گیرنده
          </h2>
          <div className="space-y-3 text-sm text-coffee-700">
            <p className="flex items-center gap-2">
              <User className="h-4 w-4 text-gold-500" />{" "}
              {address.full_name ?? "—"}
            </p>
            <p className="flex items-center gap-2">
              <Phone className="h-4 w-4 text-gold-500" />{" "}
              <span dir="ltr">{address.phone ?? "—"}</span>
            </p>
            <p className="flex items-start gap-2 leading-6">
              <MapPin className="mt-1 h-4 w-4 shrink-0 text-gold-500" />
              {address.province}، {address.city} — {address.address}
            </p>
          </div>
        </aside>
      </div>
    </div>
  );
}
