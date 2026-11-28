"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { Check, Loader2, XCircle } from "lucide-react";
import { ORDER_STATUS_FA, ORDER_STEPS } from "@/lib/constants";
import { cn } from "@/lib/utils";
import { Button } from "@/components/ui";

const EXCEPTIONS = ["failed", "cancelled"];

export default function OrderStatusControl({
  id,
  status,
  compact = false,
}: {
  id: string;
  status: string;
  compact?: boolean;
}) {
  const router = useRouter();
  const [busy, setBusy] = useState<string | null>(null);

  const currentIndex = (ORDER_STEPS as readonly string[]).indexOf(status);

  const update = async (next: string) => {
    if (next === status) return;
    if (
      (next === "cancelled" || next === "failed") &&
      !window.confirm(
        `وضعیت سفارش به «${ORDER_STATUS_FA[next]}» تغییر کند؟ این کار قابل بازگشت است اما به مشتری اطلاع داده نمی‌شود.`,
      )
    )
      return;

    setBusy(next);
    const res = await fetch("/api/admin/orders", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id, status: next }),
    });
    const json = await res.json();
    setBusy(null);
    if (!res.ok) {
      toast.error(json.error ?? "تغییر وضعیت ناموفق بود");
      return;
    }
    toast.success(`وضعیت به «${ORDER_STATUS_FA[next]}» تغییر کرد`);
    router.refresh();
  };

  return (
    <div className={cn("space-y-3", compact && "space-y-2")}>
      <p className="text-xs font-bold text-coffee-500">
        مرحله سفارش را انتخاب کنید
      </p>

      <div className="flex flex-wrap gap-2">
        {(ORDER_STEPS as readonly string[]).map((step, i) => {
          const done = currentIndex > i;
          const active = status === step;
          const loading = busy === step;
          return (
            <button
              key={step}
              type="button"
              onClick={() => update(step)}
              disabled={busy !== null || active}
              className={cn(
                "inline-flex items-center gap-1.5 rounded-xl border px-3 py-2 text-xs font-bold transition disabled:cursor-default",
                active
                  ? "border-coffee-900 bg-coffee-900 text-cream"
                  : done
                    ? "border-emerald-200 bg-emerald-50 text-emerald-800 hover:border-emerald-400"
                    : "border-coffee-200 bg-white text-coffee-700 hover:border-coffee-400 hover:bg-coffee-50",
                busy !== null && !loading && "opacity-50",
              )}
            >
              {loading ? (
                <Loader2 className="h-3.5 w-3.5 animate-spin" />
              ) : done ? (
                <Check className="h-3.5 w-3.5" />
              ) : null}
              {ORDER_STATUS_FA[step]}
            </button>
          );
        })}
      </div>

      <div className="flex flex-wrap items-center gap-2 border-t border-coffee-100 pt-3">
        <span className="text-[11px] text-coffee-400">وضعیت‌های خاص:</span>
        {EXCEPTIONS.map((s) => (
          <Button
            key={s}
            type="button"
            size="sm"
            variant="outline"
            disabled={busy !== null || status === s}
            onClick={() => update(s)}
            className={cn(
              "h-8 px-3 text-xs",
              status === s ? "opacity-60" : "text-red-600",
            )}
          >
            {busy === s ? (
              <Loader2 className="h-3.5 w-3.5 animate-spin" />
            ) : (
              <XCircle className="h-3.5 w-3.5" />
            )}
            {ORDER_STATUS_FA[s]}
          </Button>
        ))}
      </div>
    </div>
  );
}
