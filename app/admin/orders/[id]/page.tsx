import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import {
  ChevronRight,
  CreditCard,
  Mail,
  MapPin,
  Package,
  Phone,
  Receipt,
  ShieldCheck,
  Truck,
  User,
} from "lucide-react";
import { getOrderAdmin } from "@/lib/data";
import { getAdminClient } from "@/lib/supabase/admin";
import { Badge } from "@/components/ui";
import { ORDER_STATUS_COLOR, ORDER_STATUS_FA } from "@/lib/constants";
import { faNum, jalaliDate, jalaliDateTime, toman } from "@/lib/format";
import OrderTimeline from "@/components/order-timeline";
import OrderStatusControl from "@/components/admin/order-status-control";

export const metadata: Metadata = { title: "جزئیات سفارش" };

export default async function AdminOrderDetailPage(
  props: PageProps<"/admin/orders/[id]">,
) {
  const { id } = await props.params;
  const order = await getOrderAdmin(id);
  if (!order) notFound();

  const address = order.address;
  const buyer = order.buyer;
  const items = order.order_items ?? [];

  // product thumbnails for the item list
  const admin = getAdminClient();
  let productMap: Record<string, { image?: string; slug?: string }> = {};
  if (admin && items.length) {
    const { data } = await admin
      .from("products")
      .select("id, slug, images")
      .in(
        "id",
        items.map((i) => i.product_id),
      );
    productMap = Object.fromEntries(
      (data ?? []).map((p) => [
        p.id as string,
        { image: (p.images as string[] | null)?.[0], slug: p.slug as string },
      ]),
    );
  }

  const totalItems = items.reduce((sum, i) => sum + i.qty, 0);

  return (
    <div className="space-y-6">
      <Link
        href="/admin/orders"
        className="inline-flex items-center gap-1 text-sm text-coffee-600 hover:text-coffee-900"
      >
        <ChevronRight className="h-4 w-4" />
        بازگشت به سفارش‌ها
      </Link>

      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card">
        <div>
          <h2 className="flex flex-wrap items-center gap-2 text-lg font-extrabold text-coffee-950">
            سفارش
            <span dir="ltr" className="font-mono text-sm text-coffee-500">
              {order.id.slice(0, 8)}
            </span>
            <Badge className={ORDER_STATUS_COLOR[order.status]}>
              {ORDER_STATUS_FA[order.status] ?? order.status}
            </Badge>
          </h2>
          <p className="mt-1 text-xs text-coffee-500">
            ثبت شده در {jalaliDateTime(order.created_at)} ·{" "}
            {faNum(totalItems)} قلم کالا
          </p>
        </div>
        <div className="text-end">
          <p className="text-[11px] text-coffee-400">مبلغ قابل پرداخت</p>
          <p className="text-xl font-black text-coffee-950">
            {toman(order.payable_amount)}
          </p>
        </div>
      </div>

      <div className="grid gap-6 lg:grid-cols-[1fr_360px]">
        {/* Items + payment */}
        <div className="space-y-6">
          <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
            <h3 className="mb-4 flex items-center gap-2 text-sm font-extrabold text-coffee-950">
              <Package className="h-4.5 w-4.5 text-gold-500" />
              اقلام سفارش
            </h3>
            <div className="space-y-3">
              {items.map((item) => {
                const product = productMap[item.product_id];
                return (
                  <div
                    key={item.id}
                    className="flex items-center gap-3 rounded-2xl bg-cream-dark/40 p-3"
                  >
                    <span className="relative h-14 w-14 shrink-0 overflow-hidden rounded-xl bg-coffee-100">
                      {product?.image && (
                        <Image
                          src={product.image}
                          alt={item.name}
                          fill
                          sizes="56px"
                          className="object-cover"
                        />
                      )}
                    </span>
                    <div className="min-w-0 flex-1">
                      {product?.slug ? (
                        <Link
                          href={`/products/${product.slug}`}
                          className="line-clamp-1 text-sm font-bold text-coffee-900 hover:text-coffee-700"
                        >
                          {item.name}
                        </Link>
                      ) : (
                        <p className="line-clamp-1 text-sm font-bold text-coffee-900">
                          {item.name}
                        </p>
                      )}
                      <p className="mt-0.5 text-[11px] text-coffee-500">
                        {faNum(item.weight_g)} گرم × {faNum(item.qty)} ·{" "}
                        {toman(item.unit_price)} به‌ازای هر عدد
                      </p>
                    </div>
                    <span className="shrink-0 text-sm font-black text-coffee-900">
                      {toman(item.line_total)}
                    </span>
                  </div>
                );
              })}
            </div>

            <dl className="mt-5 space-y-2 border-t border-coffee-100 pt-4 text-sm">
              <div className="flex justify-between text-coffee-600">
                <dt>جمع کالاها</dt>
                <dd>{toman(order.total_amount)}</dd>
              </div>
              <div className="flex justify-between text-coffee-600">
                <dt className="flex items-center gap-1.5">
                  <Truck className="h-3.5 w-3.5 text-gold-500" />
                  هزینه ارسال
                </dt>
                <dd>
                  {order.shipping_fee === 0
                    ? "رایگان"
                    : toman(order.shipping_fee)}
                </dd>
              </div>
              <div className="flex justify-between border-t border-coffee-100 pt-2 text-base font-black text-coffee-950">
                <dt>مبلغ کل</dt>
                <dd>{toman(order.payable_amount)}</dd>
              </div>
            </dl>
          </div>

          <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
            <h3 className="mb-4 flex items-center gap-2 text-sm font-extrabold text-coffee-950">
              <CreditCard className="h-4.5 w-4.5 text-gold-500" />
              اطلاعات پرداخت
            </h3>
            <dl className="grid gap-3 text-xs sm:grid-cols-2">
              <Row
                label="وضعیت پرداخت"
                value={ORDER_STATUS_FA[order.status] ?? order.status}
              />
              <Row
                label="کد پیگیری (RefID)"
                value={order.ref_id ?? "—"}
                mono
              />
              <Row
                label="شناسه تراکنش (Authority)"
                value={order.authority ?? "—"}
                mono
              />
              <Row label="درگاه پرداخت" value="زرین‌پال" />
            </dl>
            <p className="mt-4 flex items-start gap-1.5 rounded-2xl bg-cream-dark/50 px-3 py-2 text-[11px] leading-5 text-coffee-500">
              <Receipt className="mt-0.5 h-3.5 w-3.5 shrink-0 text-gold-500" />
              مبالغ این سفارش در زمان پرداخت از قیمت‌های پایگاه داده محاسبه شده
              و قابل تغییر نیستند.
            </p>
          </div>
        </div>

        {/* Buyer, address, steps */}
        <div className="space-y-6">
          <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
            <h3 className="mb-4 flex items-center gap-2 text-sm font-extrabold text-coffee-950">
              <User className="h-4.5 w-4.5 text-gold-500" />
              خریدار
            </h3>
            <div className="flex items-center gap-3">
              <span className="grid h-11 w-11 place-items-center rounded-2xl bg-coffee-900 text-sm font-black text-cream">
                {(buyer?.full_name ?? address?.full_name ?? "؟").slice(0, 2)}
              </span>
              <div className="min-w-0">
                <p className="truncate text-sm font-bold text-coffee-950">
                  {buyer?.full_name ?? address?.full_name ?? "—"}
                </p>
                {buyer?.is_admin && (
                  <span className="mt-1 inline-flex items-center gap-1 rounded-full bg-gold-100 px-2 py-0.5 text-[10px] font-bold text-coffee-800">
                    <ShieldCheck className="h-3 w-3" />
                    مدیر فروشگاه
                  </span>
                )}
              </div>
            </div>
            <div className="mt-4 space-y-2.5 text-xs text-coffee-700">
              <p className="flex items-center gap-2">
                <Phone className="h-3.5 w-3.5 text-gold-500" />
                <a
                  href={`tel:${buyer?.phone ?? address?.phone ?? ""}`}
                  dir="ltr"
                  className="font-mono hover:text-coffee-950"
                >
                  {buyer?.phone ?? address?.phone ?? "—"}
                </a>
              </p>
              <p className="flex items-center gap-2">
                <Mail className="h-3.5 w-3.5 text-gold-500" />
                <span dir="ltr" className="truncate font-mono">
                  {buyer?.email ?? "—"}
                </span>
              </p>
              {buyer?.joined_at && (
                <p className="text-[11px] text-coffee-400">
                  عضویت از {jalaliDate(buyer.joined_at)}
                </p>
              )}
            </div>
          </div>

          <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
            <h3 className="mb-4 flex items-center gap-2 text-sm font-extrabold text-coffee-950">
              <MapPin className="h-4.5 w-4.5 text-gold-500" />
              آدرس تحویل
            </h3>
            <p className="text-xs leading-6 text-coffee-700">
              {address?.province}، {address?.city}
              <br />
              {address?.address}
            </p>
            <p className="mt-2 text-[11px] text-coffee-500">
              کد پستی:{" "}
              <span dir="ltr" className="font-mono">
                {address?.postal_code || "—"}
              </span>
            </p>
            <p className="mt-1 text-[11px] text-coffee-500">
              گیرنده: {address?.full_name ?? "—"} ·{" "}
              <span dir="ltr" className="font-mono">
                {address?.phone ?? "—"}
              </span>
            </p>
          </div>

          <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
            <h3 className="mb-4 text-sm font-extrabold text-coffee-950">
              مرحله‌های سفارش
            </h3>
            <OrderTimeline
              status={order.status}
              history={order.status_history}
              className="mb-5"
            />
            <div className="border-t border-coffee-100 pt-4">
              <OrderStatusControl id={order.id} status={order.status} compact />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

function Row({
  label,
  value,
  mono,
}: {
  label: string;
  value: string;
  mono?: boolean;
}) {
  return (
    <div className="rounded-2xl bg-cream-dark/40 px-3 py-2">
      <dt className="text-[10px] text-coffee-400">{label}</dt>
      <dd
        dir={mono ? "ltr" : undefined}
        className={`mt-0.5 font-bold text-coffee-900 ${mono ? "font-mono text-[11px] text-start" : ""}`}
      >
        {value}
      </dd>
    </div>
  );
}
