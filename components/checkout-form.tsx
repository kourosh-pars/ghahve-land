"use client";

import Image from "next/image";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import { zodResolver } from "@hookform/resolvers/zod";
import { useForm } from "react-hook-form";
import { CreditCard, Loader2, ShieldCheck } from "lucide-react";
import { Button, Field, Input, Select } from "@/components/ui";
import {
  addressSchema,
  IRAN_PROVINCES,
  type AddressInput,
} from "@/lib/schemas";
import { FREE_SHIPPING_THRESHOLD, SHIPPING_FEE } from "@/lib/constants";
import { faGroup, toman } from "@/lib/format";
import { useCartStore } from "@/store/cart";

export default function CheckoutForm() {
  const router = useRouter();
  const { lines, hydrated, total } = useCartStore();
  const [loading, setLoading] = useState(false);

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<AddressInput>({ resolver: zodResolver(addressSchema) });

  const subtotal = total();
  const shipping =
    lines.length === 0 || subtotal >= FREE_SHIPPING_THRESHOLD
      ? 0
      : SHIPPING_FEE;
  const grand = subtotal + shipping;

  const onSubmit = async (address: AddressInput) => {
    if (!lines.length) {
      toast.error("سبد خرید شما خالی است");
      return;
    }
    setLoading(true);
    try {
      const res = await fetch("/api/zarinpal/request", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          address,
          lines: lines.map((l) => ({
            product_id: l.product.id,
            weight_g: l.weight_g,
            qty: l.qty,
          })),
        }),
      });
      const json = await res.json();
      if (!res.ok) {
        if (res.status === 401) {
          toast.error("ابتدا وارد حساب کاربری شوید");
          router.push("/login?next=/checkout");
          return;
        }
        toast.error(json.error ?? "خطا در ایجاد پرداخت");
        return;
      }
      if (json.url) {
        window.location.assign(json.url);
        return;
      }
      toast.error("پاسخی از درگاه دریافت نشد");
    } catch {
      toast.error("اتصال برقرار نشد، دوباره تلاش کنید");
    } finally {
      setLoading(false);
    }
  };

  if (!hydrated) {
    return <div className="h-96 animate-pulse rounded-3xl bg-coffee-100/50" />;
  }

  if (lines.length === 0) {
    return (
      <div className="rounded-3xl border border-coffee-100 bg-white p-10 text-center shadow-card">
        <p className="text-coffee-700">سبد خرید شما خالی است.</p>
        <button
          onClick={() => router.push("/products")}
          className="mt-4 text-sm font-bold text-coffee-800 underline"
        >
          بازگشت به محصولات
        </button>
      </div>
    );
  }

  return (
    <form
      onSubmit={handleSubmit(onSubmit)}
      className="grid gap-8 lg:grid-cols-[1fr_360px]"
    >
      {/* Address */}
      <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card sm:p-8">
        <h2 className="mb-6 text-lg font-extrabold text-coffee-950">
          اطلاعات ارسال سفارش
        </h2>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field label="نام و نام خانوادگی" error={errors.full_name?.message}>
            <Input placeholder="مثلاً: علی محمدی" {...register("full_name")} />
          </Field>
          <Field label="شماره موبایل" error={errors.phone?.message}>
            <Input
              placeholder="09123456789"
              dir="ltr"
              className="text-left"
              {...register("phone")}
            />
          </Field>
          <Field label="استان" error={errors.province?.message}>
            <Select defaultValue="" {...register("province")}>
              <option value="" disabled>
                انتخاب کنید...
              </option>
              {IRAN_PROVINCES.map((p) => (
                <option key={p} value={p}>
                  {p}
                </option>
              ))}
            </Select>
          </Field>
          <Field label="شهر" error={errors.city?.message}>
            <Input placeholder="مثلاً: تهران" {...register("city")} />
          </Field>
          <div className="sm:col-span-2">
            <Field label="نشانی کامل پستی" error={errors.address?.message}>
              <Input
                placeholder="خیابان، کوچه، پلاک، واحد..."
                {...register("address")}
              />
            </Field>
          </div>
          <Field label="کد پستی (اختیاری)" error={errors.postal_code?.message}>
            <Input
              placeholder="1234567890"
              dir="ltr"
              className="text-left"
              {...register("postal_code")}
            />
          </Field>
        </div>

        <div className="mt-6 flex items-start gap-2 rounded-2xl bg-cream-dark/70 p-4 text-xs leading-6 text-coffee-600">
          <ShieldCheck className="mt-0.5 h-4.5 w-4.5 shrink-0 text-gold-500" />
          پرداخت از طریق درگاه امن زرین‌پال انجام می‌شود. در محیط توسعه، پرداخت
          به صورت آزمایشی (Sandbox) است و مبلغی از حساب شما کسر نمی‌شود.
        </div>
      </div>

      {/* Summary */}
      <aside className="h-fit rounded-3xl border border-coffee-100 bg-white p-6 shadow-card lg:sticky lg:top-24">
        <h2 className="mb-4 text-lg font-extrabold text-coffee-950">
          سفارش شما
        </h2>
        <div className="max-h-72 space-y-3 overflow-y-auto pe-1">
          {lines.map((l) => {
            const price =
              l.product.prices.find((p) => p.weight_g === l.weight_g)?.price ??
              0;
            return (
              <div
                key={`${l.product.id}-${l.weight_g}`}
                className="flex items-center gap-3"
              >
                <span className="relative h-12 w-12 shrink-0 overflow-hidden rounded-xl bg-cream-dark">
                  <Image
                    src={l.product.image ?? "/images/p1.svg"}
                    alt=""
                    fill
                    sizes="48px"
                    className="object-cover"
                  />
                </span>
                <span className="min-w-0 flex-1">
                  <span className="block truncate text-xs font-bold text-coffee-900">
                    {l.product.name}
                  </span>
                  <span className="text-[11px] text-coffee-400">
                    {faGroup(l.weight_g)} گرم × {faGroup(l.qty)}
                  </span>
                </span>
                <span className="shrink-0 text-xs font-black text-coffee-900">
                  {faGroup(price * l.qty)} ت
                </span>
              </div>
            );
          })}
        </div>

        <dl className="mt-5 space-y-2.5 border-t border-coffee-100 pt-4 text-sm">
          <div className="flex justify-between text-coffee-600">
            <dt>جمع کالاها</dt>
            <dd>{toman(subtotal)}</dd>
          </div>
          <div className="flex justify-between text-coffee-600">
            <dt>هزینه ارسال</dt>
            <dd>{shipping === 0 ? "رایگان" : toman(shipping)}</dd>
          </div>
          <div className="flex justify-between pt-2 text-base font-black text-coffee-950">
            <dt>قابل پرداخت</dt>
            <dd>{toman(grand)}</dd>
          </div>
        </dl>

        <Button
          type="submit"
          size="lg"
          className="mt-6 w-full"
          disabled={loading}
        >
          {loading ? (
            <>
              <Loader2 className="h-5 w-5 animate-spin" />
              در حال اتصال به درگاه...
            </>
          ) : (
            <>
              <CreditCard className="h-5 w-5" />
              پرداخت {faGroup(grand)} تومان
            </>
          )}
        </Button>
        <p className="mt-3 text-center text-[11px] text-coffee-400">
          با پرداخت، قوانین و شرایط قهوه‌لند را می‌پذیرید.
        </p>
      </aside>
    </form>
  );
}
