import type { Metadata } from "next";
import Link from "next/link";
import {
  AlertTriangle,
  CircleDollarSign,
  Package,
  ShoppingBag,
  Wallet,
} from "lucide-react";
import { getAdminStats, getAllOrdersAdmin } from "@/lib/data";
import { faNum, faGroup, jalaliDate } from "@/lib/format";
import { ORDER_STATUS_COLOR, ORDER_STATUS_FA } from "@/lib/constants";
import { Badge } from "@/components/ui";

export const metadata: Metadata = { title: "داشبورد مدیریت" };

export default async function AdminDashboard() {
  const [stats, orders] = await Promise.all([
    getAdminStats(),
    getAllOrdersAdmin(),
  ]);

  const cards = [
    {
      label: "درآمد کل (تومان)",
      value: faGroup(stats.revenue),
      icon: CircleDollarSign,
      tone: "bg-emerald-50 text-emerald-700",
    },
    {
      label: "کل سفارش‌ها",
      value: faNum(stats.orders),
      icon: ShoppingBag,
      tone: "bg-sky-50 text-sky-700",
    },
    {
      label: "در انتظار پرداخت",
      value: faNum(stats.pending),
      icon: Wallet,
      tone: "bg-amber-50 text-amber-700",
    },
    {
      label: "محصولات",
      value: faNum(stats.products),
      icon: Package,
      tone: "bg-violet-50 text-violet-700",
    },
  ];

  return (
    <div className="space-y-8">
      {stats.lowStock > 0 && (
        <div className="flex items-center gap-3 rounded-2xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-800">
          <AlertTriangle className="h-5 w-5 shrink-0" />
          <span>
            <span className="font-black">{faNum(stats.lowStock)}</span> محصول با
            موجودی کمتر از ۱۰ بسته دارید.
          </span>
        </div>
      )}

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {cards.map((c) => (
          <div
            key={c.label}
            className="flex items-center gap-4 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card"
          >
            <span
              className={`grid h-12 w-12 place-items-center rounded-2xl ${c.tone}`}
            >
              <c.icon className="h-6 w-6" />
            </span>
            <div>
              <p className="text-xs text-coffee-500">{c.label}</p>
              <p className="mt-0.5 text-xl font-black text-coffee-950">
                {c.value}
              </p>
            </div>
          </div>
        ))}
      </div>

      <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
        <div className="mb-4 flex items-center justify-between">
          <h2 className="text-lg font-extrabold text-coffee-950">
            آخرین سفارش‌ها
          </h2>
          <Link
            href="/admin/orders"
            className="text-xs font-bold text-coffee-600 hover:text-coffee-900"
          >
            مشاهده همه
          </Link>
        </div>
        <div className="overflow-x-auto">
          <table className="w-full min-w-125 text-sm">
            <thead>
              <tr className="border-b border-coffee-100 text-start text-xs text-coffee-400">
                <th className="pb-3 text-start font-medium">شماره</th>
                <th className="pb-3 text-start font-medium">تاریخ</th>
                <th className="pb-3 text-start font-medium">مبلغ</th>
                <th className="pb-3 text-start font-medium">وضعیت</th>
              </tr>
            </thead>
            <tbody>
              {orders.slice(0, 6).map((o) => (
                <tr
                  key={o.id}
                  className="border-b border-coffee-50 last:border-0"
                >
                  <td
                    className="py-3 font-mono text-xs text-coffee-500"
                    dir="ltr"
                  >
                    {o.id.slice(0, 8)}
                  </td>
                  <td className="py-3 text-coffee-700">
                    {jalaliDate(o.created_at)}
                  </td>
                  <td className="py-3 font-bold text-coffee-900">
                    {faGroup(o.payable_amount)}
                  </td>
                  <td className="py-3">
                    <Badge className={ORDER_STATUS_COLOR[o.status]}>
                      {ORDER_STATUS_FA[o.status] ?? o.status}
                    </Badge>
                  </td>
                </tr>
              ))}
              {orders.length === 0 && (
                <tr>
                  <td colSpan={4} className="py-8 text-center text-coffee-400">
                    هنوز سفارشی ثبت نشده است.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
