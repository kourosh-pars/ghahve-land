import type { Metadata } from "next";
import Link from "next/link";
import { CheckCircle2, XCircle } from "lucide-react";
import { getAdminClient } from "@/lib/supabase/admin";
import { zarinpalVerify } from "@/lib/zarinpal";
import { faNum, jalaliDateTime } from "@/lib/format";
import { buttonClasses } from "@/components/ui";
import CartClear from "@/components/cart-clear";
import type { Order } from "@/lib/types";

export const metadata: Metadata = { title: "نتیجه پرداخت" };

export default async function PaymentResultPage(
  props: PageProps<"/payment/result">,
) {
  const sp = await props.searchParams;
  const authority = typeof sp.Authority === "string" ? sp.Authority : "";
  const status = typeof sp.Status === "string" ? sp.Status : "";
  const message = typeof sp.Message === "string" ? sp.Message : "";

  const admin = getAdminClient();
  let order: Order | null = null;

  if (admin && authority) {
    const { data } = await admin
      .from("orders")
      .select("*")
      .eq("authority", authority)
      .maybeSingle();
    order = (data as Order) ?? null;
  }

  let outcome:
    | { kind: "success"; refId: string }
    | { kind: "failure"; error: string }
    | { kind: "missing" } = { kind: "missing" };

  if (!admin || !order) {
    outcome = { kind: "missing" };
  } else if (status === "OK" && order.status === "pending_payment") {
    const verify = await zarinpalVerify({
      amount: order.payable_amount,
      authority,
    });
    if (verify.ok) {
      // Atomic: mark paid + decrement stock
      await admin.rpc("mark_order_paid", {
        p_authority: authority,
        p_ref_id: verify.refId,
      });
      outcome = { kind: "success", refId: verify.refId };
    } else {
      await admin
        .from("orders")
        .update({ status: "failed" })
        .eq("id", order.id);
      outcome = { kind: "failure", error: verify.error };
    }
  } else if (order.status === "pending_payment") {
    await admin.from("orders").update({ status: "failed" }).eq("id", order.id);
    outcome = {
      kind: "failure",
      error: message || "پرداخت توسط کاربر لغو شد یا ناموفق بود.",
    };
  } else if (order.status === "paid") {
    outcome = { kind: "success", refId: order.ref_id ?? "" };
  } else {
    outcome = { kind: "failure", error: "وضعیت سفارش مشخص نیست." };
  }

  return (
    <div className="mx-auto max-w-xl px-4 py-16 sm:px-6">
      <div className="rounded-[2rem] border border-coffee-100 bg-white p-8 text-center shadow-float">
        {outcome.kind === "success" && (
          <>
            <CartClear />
            <span className="mx-auto mb-5 grid h-20 w-20 place-items-center rounded-full bg-emerald-100">
              <CheckCircle2 className="h-10 w-10 text-emerald-600" />
            </span>
            <h1 className="text-2xl font-black text-coffee-950">
              پرداخت با موفقیت انجام شد
            </h1>
            <p className="mt-3 text-sm leading-7 text-coffee-600">
              سفارش شما ثبت شد و به‌زودی آماده و ارسال می‌شود.
            </p>
            <div className="mt-6 rounded-2xl bg-cream-dark/70 p-5 text-sm">
              <div className="flex justify-between py-1">
                <span className="text-coffee-500">کد پیگیری پرداخت</span>
                <span className="font-black text-coffee-900" dir="ltr">
                  {faNum(outcome.refId)}
                </span>
              </div>
              {order && (
                <div className="flex justify-between py-1">
                  <span className="text-coffee-500">تاریخ سفارش</span>
                  <span className="font-bold text-coffee-900">
                    {jalaliDateTime(order.created_at)}
                  </span>
                </div>
              )}
            </div>
          </>
        )}

        {outcome.kind === "failure" && (
          <>
            <span className="mx-auto mb-5 grid h-20 w-20 place-items-center rounded-full bg-red-100">
              <XCircle className="h-10 w-10 text-red-600" />
            </span>
            <h1 className="text-2xl font-black text-coffee-950">
              پرداخت ناموفق بود
            </h1>
            <p className="mt-3 text-sm leading-7 text-coffee-600">
              {outcome.error}
            </p>
          </>
        )}

        {outcome.kind === "missing" && (
          <>
            <span className="mx-auto mb-5 grid h-20 w-20 place-items-center rounded-full bg-coffee-100">
              <XCircle className="h-10 w-10 text-coffee-500" />
            </span>
            <h1 className="text-2xl font-black text-coffee-950">
              سفارشی یافت نشد
            </h1>
            <p className="mt-3 text-sm leading-7 text-coffee-600">
              اطلاعات پرداخت موجود نیست؛ ممکن است آدرس صفحه ناقص باشد.
            </p>
          </>
        )}

        <div className="mt-8 flex flex-wrap justify-center gap-3">
          <Link href="/account?tab=orders" className={buttonClasses("primary")}>
            سفارش‌های من
          </Link>
          <Link href="/products" className={buttonClasses("outline")}>
            ادامه خرید
          </Link>
        </div>
      </div>
    </div>
  );
}
