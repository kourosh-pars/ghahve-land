"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import { Ban, Loader2, ShieldCheck } from "lucide-react";
import type { AdminUserRow } from "@/lib/data";
import { faNum, jalaliDate } from "@/lib/format";
import { Badge } from "@/components/ui";
import { cn } from "@/lib/utils";

export default function AdminUsers({ users }: { users: AdminUserRow[] }) {
  const router = useRouter();
  const [busyId, setBusyId] = useState<string | null>(null);

  const toggleAdmin = async (u: AdminUserRow) => {
    setBusyId(u.id);
    const res = await fetch("/api/admin/users", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: u.id, is_admin: !u.is_admin }),
    });
    const json = await res.json();
    setBusyId(null);
    if (!res.ok) {
      toast.error(json.error ?? "به‌روزرسانی ناموفق بود");
      return;
    }
    toast.success(u.is_admin ? "دسترسی مدیریت برداشته شد" : "کاربر مدیر شد");
    router.refresh();
  };

  const toggleBan = async (u: AdminUserRow) => {
    if (u.is_admin) {
      toast.error("نمی‌توانید مدیر را مسدود کنید");
      return;
    }
    setBusyId(u.id);
    const res = await fetch("/api/admin/users", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: u.id, action: u.banned ? "unban" : "ban" }),
    });
    const json = await res.json();
    setBusyId(null);
    if (!res.ok) {
      toast.error(json.error ?? "عملیات ناموفق بود");
      return;
    }
    toast.success(u.banned ? "کاربر رفع مسدودی شد" : "کاربر مسدود شد");
    router.refresh();
  };

  return (
    <div className="overflow-x-auto rounded-3xl border border-coffee-100 bg-white shadow-card">
      <table className="w-full min-w-180 text-sm">
        <thead>
          <tr className="border-b border-coffee-100 text-xs text-coffee-400">
            <th className="p-4 text-start font-medium">کاربر</th>
            <th className="p-4 text-start font-medium">ایمیل</th>
            <th className="p-4 text-start font-medium">سفارش‌ها</th>
            <th className="p-4 text-start font-medium">تاریخ عضویت</th>
            <th className="p-4 text-start font-medium">نقش</th>
            <th className="p-4 text-start font-medium">عملیات</th>
          </tr>
        </thead>
        <tbody>
          {users.map((u) => (
            <tr
              key={u.id}
              className="border-b border-coffee-50 last:border-0 hover:bg-cream/50"
            >
              <td className="p-4">
                <div className="flex items-center gap-3">
                  <span className="grid h-10 w-10 place-items-center rounded-full bg-coffee-100 text-sm font-black text-coffee-800">
                    {(u.full_name ?? u.email ?? "؟").charAt(0)}
                  </span>
                  <div>
                    <p className="font-bold text-coffee-950">
                      {u.full_name ?? "بدون نام"}
                      {u.banned && (
                        <Badge tone="red" className="ms-2">
                          مسدود
                        </Badge>
                      )}
                    </p>
                    <p className="text-[11px] text-coffee-400" dir="ltr">
                      {u.phone ?? "—"}
                    </p>
                  </div>
                </div>
              </td>
              <td className="p-4 text-coffee-700" dir="ltr">
                {u.email ?? "—"}
              </td>
              <td className="p-4 font-bold text-coffee-900">
                {faNum(u.orders_count)}
              </td>
              <td className="p-4 text-coffee-500">
                {jalaliDate(u.created_at)}
              </td>
              <td className="p-4">
                <Badge tone={u.is_admin ? "gold" : "default"}>
                  {u.is_admin ? "مدیر" : "کاربر"}
                </Badge>
              </td>
              <td className="p-4">
                {busyId === u.id ? (
                  <Loader2 className="h-5 w-5 animate-spin text-coffee-400" />
                ) : (
                  <div className="flex gap-2">
                    <button
                      onClick={() => toggleAdmin(u)}
                      className={cn(
                        "inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold transition",
                        u.is_admin
                          ? "border-amber-300 bg-amber-50 text-amber-700 hover:bg-amber-100"
                          : "border-coffee-200 text-coffee-600 hover:bg-coffee-50",
                      )}
                    >
                      <ShieldCheck className="h-3.5 w-3.5" />
                      {u.is_admin ? "حذف مدیر" : "مدیر کردن"}
                    </button>
                    <button
                      onClick={() => toggleBan(u)}
                      className={cn(
                        "inline-flex items-center gap-1.5 rounded-xl border px-3 py-1.5 text-xs font-bold transition",
                        u.banned
                          ? "border-emerald-200 text-emerald-700 hover:bg-emerald-50"
                          : "border-red-200 text-red-600 hover:bg-red-50",
                      )}
                    >
                      <Ban className="h-3.5 w-3.5" />
                      {u.banned ? "رفع مسدودی" : "مسدود"}
                    </button>
                  </div>
                )}
              </td>
            </tr>
          ))}
          {users.length === 0 && (
            <tr>
              <td colSpan={6} className="p-8 text-center text-coffee-400">
                کاربری یافت نشد.
              </td>
            </tr>
          )}
        </tbody>
      </table>
    </div>
  );
}
