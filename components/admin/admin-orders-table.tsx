"use client";

import { useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import Link from "next/link";
import { toast } from "sonner";
import { ArrowLeft, Loader2, Search } from "lucide-react";
import type { Order } from "@/lib/types";
import { faGroup, faNum, jalaliDateTime } from "@/lib/format";
import { ORDER_STATUS_COLOR, ORDER_STATUS_FA } from "@/lib/constants";
import { Badge, Input } from "@/components/ui";
import { cn } from "@/lib/utils";

const STATUSES = Object.keys(ORDER_STATUS_FA);

export default function AdminOrdersTable({ orders }: { orders: Order[] }) {
  const router = useRouter();
  const [updating, setUpdating] = useState<string | null>(null);
  const [status, setStatus] = useState<string>("all");
  const [query, setQuery] = useState("");

  const counts = useMemo(() => {
    const map: Record<string, number> = { all: orders.length };
    for (const o of orders) map[o.status] = (map[o.status] ?? 0) + 1;
    return map;
  }, [orders]);

  const visible = useMemo(() => {
    const term = query.trim().toLowerCase();
    return orders.filter((o) => {
      if (status !== "all" && o.status !== status) return false;
      if (!term) return true;
      const haystack = [
        o.id,
        o.ref_id ?? "",
        o.authority ?? "",
        o.address?.full_name ?? "",
        o.address?.phone ?? "",
        o.address?.city ?? "",
        o.address?.province ?? "",
      ]
        .join(" ")
        .toLowerCase();
      return haystack.includes(term);
    });
  }, [orders, status, query]);

  const changeStatus = async (order: Order, next: string) => {
    setUpdating(order.id);
    const res = await fetch("/api/admin/orders", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: order.id, status: next }),
    });
    const json = await res.json();
    setUpdating(null);
    if (!res.ok) {
      toast.error(json.error ?? "به‌روزرسانی ناموفق بود");
      return;
    }
    toast.success(`وضعیت به «${ORDER_STATUS_FA[next]}» تغییر کرد`);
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
    <div className="space-y-4">
      {/* Filters */}
      <div className="flex flex-col gap-3 rounded-3xl border border-coffee-100 bg-white p-3 shadow-card lg:flex-row lg:items-center">
        <div className="no-scrollbar flex flex-1 gap-1.5 overflow-x-auto">
          {["all", ...STATUSES].map((s) => {
            const count = counts[s] ?? 0;
            if (s !== "all" && count === 0) return null;
            const active = status === s;
            return (
              <button
                key={s}
                onClick={() => setStatus(s)}
                className={cn(
                  "flex shrink-0 items-center gap-1.5 rounded-xl px-3 py-2 text-xs font-bold transition",
                  active
                    ? "bg-coffee-900 text-cream"
                    : "text-coffee-600 hover:bg-coffee-50",
                )}
              >
                {s === "all" ? "همه" : ORDER_STATUS_FA[s]}
                <span
                  className={cn(
                    "rounded-md px-1.5 py-0.5 text-[10px]",
                    active ? "bg-white/15" : "bg-cream-dark text-coffee-500",
                  )}
                >
                  {faNum(count)}
                </span>
              </button>
            );
          })}
        </div>
        <div className="relative lg:w-72">
          <Search className="absolute end-3 top-1/2 h-4 w-4 -translate-y-1/2 text-coffee-300" />
          <Input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="جستجو: نام، موبایل، کد سفارش..."
            className="pe-9"
          />
        </div>
      </div>

      {visible.length === 0 ? (
        <div className="rounded-3xl border border-dashed border-coffee-200 bg-white/50 p-12 text-center text-sm text-coffee-400">
          سفارشی با این مشخصات پیدا نشد.
        </div>
      ) : (
        <div className="overflow-x-auto rounded-3xl border border-coffee-100 bg-white shadow-card">
          <table className="w-full min-w-220 text-sm">
            <thead>
              <tr className="border-b border-coffee-100 text-xs text-coffee-400">
                <th className="p-4 text-start font-medium">سفارش</th>
                <th className="p-4 text-start font-medium">گیرنده</th>
                <th className="p-4 text-start font-medium">مبلغ</th>
                <th className="p-4 text-start font-medium">پیگیری</th>
                <th className="p-4 text-start font-medium">وضعیت</th>
                <th className="p-4" />
              </tr>
            </thead>
            <tbody>
              {visible.map((o) => (
                <tr
                  key={o.id}
                  className="border-b border-coffee-50 last:border-0 hover:bg-cream/50"
                >
                  <td className="p-4">
                    <Link
                      href={`/admin/orders/${o.id}`}
                      dir="ltr"
                      className="font-mono text-xs font-bold text-coffee-800 hover:text-coffee-600"
                    >
                      #{o.id.slice(0, 8)}
                    </Link>
                    <p className="mt-1 text-[10px] text-coffee-400">
                      {jalaliDateTime(o.created_at)}
                    </p>
                  </td>
                  <td className="p-4">
                    <p className="font-bold text-coffee-900">
                      {o.address?.full_name ?? "—"}
                    </p>
                    <p className="text-[11px] text-coffee-400" dir="ltr">
                      {o.address?.phone ?? "—"}
                    </p>
                    <p className="text-[10px] text-coffee-400">
                      {o.address?.province}، {o.address?.city}
                    </p>
                  </td>
                  <td className="p-4 font-bold text-coffee-900">
                    {faGroup(o.payable_amount)}
                  </td>
                  <td
                    className="p-4 font-mono text-[11px] text-coffee-500"
                    dir="ltr"
                  >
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
                        aria-label="تغییر وضعیت"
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
                  <td className="p-4 text-end">
                    <Link
                      href={`/admin/orders/${o.id}`}
                      className="inline-flex items-center gap-1 rounded-xl border border-coffee-200 px-3 py-1.5 text-xs font-bold text-coffee-700 transition hover:bg-coffee-50"
                    >
                      جزئیات
                      <ArrowLeft className="h-3.5 w-3.5" />
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
