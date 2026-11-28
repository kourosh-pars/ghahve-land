"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import Link from "next/link";
import { Loader2 } from "lucide-react";
import type { Order } from "@/lib/types";
import { faGroup, jalaliDateTime } from "@/lib/format";
import { ORDER_STATUS_COLOR, ORDER_STATUS_FA } from "@/lib/constants";
import { Badge } from "@/components/ui";

const STATUSES = Object.keys(ORDER_STATUS_FA);

export default function AdminOrdersTable({ orders }: { orders: Order[] }) {
  const router = useRouter();
  const [updating, setUpdating] = useState<string | null>(null);

  const changeStatus = async (order: Order, status: string) => {
    setUpdating(order.id);
    const res = await fetch("/api/admin/orders", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: order.id, status }),
    });
    const json = await res.json();
    setUpdating(null);
    if (!res.ok) {
      toast.error(json.error ?? "به‌روزرسانی ناموفق بود");
      return;
    }
    toast.success("وضعیت سفارش تغییر کرد");
    router.refresh();
  };

  if (orders.length === 0) {
    return (
      <div className="rounded-3xl border border-dashed border-coffee-200 bg-white/50 p-12 text-center text-sm text-coffee-400">
        هنوز سفارشی ثبت نشده است.
      </div>
    );
  }

  return (
    <div className="overflow-x-auto rounded-3xl border border-coffee-100 bg-white shadow-card">
      <table className="w-full min-w-200 text-sm">
        <thead>
          <tr className="border-b border-coffee-100 text-xs text-coffee-400">
            <th className="p-4 text-start font-medium">شماره سفارش</th>
            <th className="p-4 text-start font-medium">تاریخ</th>
            <th className="p-4 text-start font-medium">گیرنده</th>
            <th className="p-4 text-start font-medium">مبلغ</th>
            <th className="p-4 text-start font-medium">کد پیگیری</th>
            <th className="p-4 text-start font-medium">وضعیت</th>
          </tr>
        </thead>
        <tbody>
          {orders.map((o) => (
            <tr
              key={o.id}
              className="border-b border-coffee-50 last:border-0 hover:bg-cream/50"
            >
              <td className="p-4">
                <Link
                  href={`/account/orders/${o.id}`}
                  className="font-mono text-xs text-coffee-600 underline"
                  dir="ltr"
                >
                  {o.id.slice(0, 8)}
                </Link>
              </td>
              <td className="p-4 text-coffee-600">
                {jalaliDateTime(o.created_at)}
              </td>
              <td className="p-4">
                <p className="font-bold text-coffee-900">
                  {o.address?.full_name ?? "—"}
                </p>
                <p className="text-[11px] text-coffee-400" dir="ltr">
                  {o.address?.phone}
                </p>
              </td>
              <td className="p-4 font-bold text-coffee-900">
                {faGroup(o.payable_amount)}
              </td>
              <td className="p-4 font-mono text-xs text-coffee-500" dir="ltr">
                {o.ref_id ?? "—"}
              </td>
              <td className="p-4">
                <div className="flex items-center gap-2">
                  <Badge className={ORDER_STATUS_COLOR[o.status]}>
                    {ORDER_STATUS_FA[o.status] ?? o.status}
                  </Badge>
                  <select
                    value={o.status}
                    disabled={updating === o.id}
                    onChange={(e) => changeStatus(o, e.target.value)}
                    className="cursor-pointer rounded-xl border border-coffee-200 bg-white px-2 py-1.5 text-xs text-coffee-800 focus:outline-none disabled:opacity-50"
                  >
                    {STATUSES.map((s) => (
                      <option key={s} value={s}>
                        {ORDER_STATUS_FA[s]}
                      </option>
                    ))}
                  </select>
                  {updating === o.id && (
                    <Loader2 className="h-4 w-4 animate-spin text-coffee-400" />
                  )}
                </div>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
