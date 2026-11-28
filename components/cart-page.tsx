"use client";

import Image from "next/image";
import Link from "next/link";
import { Minus, Plus, ShoppingBag, Trash2 } from "lucide-react";
import { useCartStore } from "@/store/cart";
import { faGroup, faNum, toman } from "@/lib/format";
import { Button, EmptyState } from "@/components/ui";
import { FREE_SHIPPING_THRESHOLD, SHIPPING_FEE } from "@/lib/constants";

export default function CartPageClient() {
  const { lines, setQty, remove, total, hydrated } = useCartStore();

  if (!hydrated) {
    return (
      <div className="mx-auto max-w-5xl px-4 py-10 sm:px-6">
        <div className="h-64 animate-pulse rounded-3xl bg-coffee-100/50" />
      </div>
    );
  }

  const subtotal = total();
  const shipping =
    lines.length === 0 || subtotal >= FREE_SHIPPING_THRESHOLD
      ? 0
      : SHIPPING_FEE;
  const grand = subtotal + shipping;
  const toFreeShipping = FREE_SHIPPING_THRESHOLD - subtotal;

  if (lines.length === 0) {
    return (
      <div className="mx-auto max-w-5xl px-4 py-16 sm:px-6">
        <EmptyState
          icon={<ShoppingBag className="h-14 w-14" />}
          title="سبد خرید شما خالی است"
          description="هنوز محصولی به سبد اضافه نکرده‌اید. از دانه‌های تازه ما دیدن کنید!"
          action={
            <Link href="/products">
              <Button variant="dark">مشاهده محصولات</Button>
            </Link>
          }
        />
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-6xl px-4 py-10 sm:px-6">
      <h1 className="mb-8 text-2xl font-black text-coffee-950 sm:text-3xl">
        سبد خرید
      </h1>

      <div className="grid gap-8 lg:grid-cols-[1fr_360px]">
        {/* Lines */}
        <div className="space-y-4">
          {lines.map((line) => {
            const variant = line.product.prices.find(
              (p) => p.weight_g === line.weight_g,
            );
            const price = variant?.price ?? 0;
            return (
              <div
                key={`${line.product.id}-${line.weight_g}`}
                className="flex flex-wrap items-center gap-4 rounded-3xl border border-coffee-100 bg-white p-4 shadow-card"
              >
                <Link
                  href={`/products/${line.product.slug}`}
                  className="relative h-28 w-28 shrink-0 overflow-hidden rounded-2xl bg-cream-dark sm:h-32 sm:w-32"
                >
                  <Image
                    src={line.product.image ?? "/images/p1.svg"}
                    alt={line.product.name}
                    fill
                    sizes="96px"
                    className="object-cover"
                  />
                </Link>
                <div className="min-w-0 flex-1">
                  <Link
                    href={`/products/${line.product.slug}`}
                    className="block truncate text-sm font-bold text-coffee-950 hover:text-coffee-700"
                  >
                    {line.product.name}
                  </Link>
                  <p className="mt-1 text-xs text-coffee-500">
                    {faNum(line.weight_g)} گرم
                  </p>
                  <p className="mt-1 text-sm font-black text-coffee-900">
                    {faGroup(price)}{" "}
                    <span className="text-[11px] font-normal text-coffee-500">
                      تومان
                    </span>
                  </p>
                </div>
                <div className="flex items-center gap-1 rounded-full border border-coffee-200 bg-cream p-1">
                  <button
                    onClick={() =>
                      setQty(line.product.id, line.weight_g, line.qty - 1)
                    }
                    className="grid h-8 w-8 place-items-center rounded-full text-coffee-700 hover:bg-coffee-100"
                    aria-label="کمتر"
                  >
                    <Minus className="h-3.5 w-3.5" />
                  </button>
                  <span className="w-8 text-center text-sm font-black">
                    {faNum(line.qty)}
                  </span>
                  <button
                    onClick={() =>
                      setQty(line.product.id, line.weight_g, line.qty + 1)
                    }
                    className="grid h-8 w-8 place-items-center rounded-full text-coffee-700 hover:bg-coffee-100"
                    aria-label="بیشتر"
                  >
                    <Plus className="h-3.5 w-3.5" />
                  </button>
                </div>
                <div className="w-28 text-left text-sm font-black text-coffee-900">
                  {faGroup(price * line.qty)}
                  <span className="ms-1 text-[10px] font-normal text-coffee-400">
                    تومان
                  </span>
                </div>
                <button
                  onClick={() => remove(line.product.id, line.weight_g)}
                  className="grid h-9 w-9 place-items-center rounded-xl text-red-500 transition hover:bg-red-50"
                  aria-label="حذف"
                >
                  <Trash2 className="h-4.5 w-4.5" />
                </button>
              </div>
            );
          })}
        </div>

        {/* Summary */}
        <aside className="h-fit rounded-3xl border border-coffee-100 bg-white p-6 shadow-card lg:sticky lg:top-24">
          <h2 className="mb-5 text-lg font-extrabold text-coffee-950">
            خلاصه سفارش
          </h2>

          {toFreeShipping > 0 ? (
            <div className="mb-5 rounded-2xl bg-gold-100 p-4">
              <p className="text-xs leading-6 text-coffee-800">
                تا ارسال رایگان فقط{" "}
                <span className="font-black">
                  {faGroup(toFreeShipping)} تومان
                </span>{" "}
                مانده!
              </p>
              <div className="mt-2 h-2 overflow-hidden rounded-full bg-white">
                <div
                  className="h-full rounded-full bg-gold-500 transition-all"
                  style={{
                    width: `${Math.min(100, (subtotal / FREE_SHIPPING_THRESHOLD) * 100)}%`,
                  }}
                />
              </div>
            </div>
          ) : (
            <div className="mb-5 rounded-2xl bg-emerald-50 p-4 text-xs font-bold text-emerald-700">
              🎉 ارسال سفارش شما رایگان شد!
            </div>
          )}

          <dl className="space-y-3 text-sm">
            <div className="flex justify-between text-coffee-600">
              <dt>جمع کالاها</dt>
              <dd>{toman(subtotal)}</dd>
            </div>
            <div className="flex justify-between text-coffee-600">
              <dt>هزینه ارسال</dt>
              <dd>{shipping === 0 ? "رایگان" : toman(shipping)}</dd>
            </div>
            <div className="flex justify-between border-t border-coffee-100 pt-3 text-base font-black text-coffee-950">
              <dt>مبلغ قابل پرداخت</dt>
              <dd>{toman(grand)}</dd>
            </div>
          </dl>

          <Link href="/checkout" className="mt-6 block">
            <Button className="w-full" size="lg">
              ادامه و پرداخت
            </Button>
          </Link>
          <Link
            href="/products"
            className="mt-3 block text-center text-xs text-coffee-500 hover:text-coffee-800"
          >
            ادامه خرید
          </Link>
        </aside>
      </div>
    </div>
  );
}
