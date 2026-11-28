import { Check, Circle, X } from "lucide-react";
import { jalaliDateTime } from "@/lib/format";
import {
  ORDER_STATUS_FA,
  ORDER_STEPS,
  ORDER_STEP_DESC,
} from "@/lib/constants";
import type { OrderStatusEvent } from "@/lib/types";
import { cn } from "@/lib/utils";

/**
 * Vertical order timeline. Every step shows its description and the moment it
 * was reached (from orders.status_history).
 */
export default function OrderTimeline({
  status,
  history,
  className,
}: {
  status: string;
  history?: OrderStatusEvent[] | null;
  className?: string;
}) {
  const events = history ?? [];
  const at = (step: string) => events.find((e) => e.status === step)?.at;

  const currentIndex = (ORDER_STEPS as readonly string[]).indexOf(status);
  const stopped = status === "cancelled" || status === "failed";
  const stoppedAt = events.find((e) => e.status === status)?.at;

  return (
    <div className={className}>
      {stopped && (
        <div className="mb-4 flex items-start gap-2 rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-xs text-red-700">
          <X className="mt-0.5 h-4 w-4 shrink-0" />
          <div>
            <p className="font-bold">{ORDER_STATUS_FA[status]}</p>
            {stoppedAt && (
              <p className="mt-0.5 text-[11px] text-red-500">
                {jalaliDateTime(stoppedAt)}
              </p>
            )}
          </div>
        </div>
      )}

      <ol>
        {(ORDER_STEPS as readonly string[]).map((step, i) => {
          const done = currentIndex >= i;
          const date = at(step);
          const isLast = i === ORDER_STEPS.length - 1;

          return (
            <li key={step} className="relative flex gap-3 pb-5 last:pb-0">
              {!isLast && (
                <span
                  aria-hidden
                  className={cn(
                    "absolute inset-s-3.75 top-8 h-[calc(100%-1rem)] w-0.5 rounded",
                    currentIndex > i ? "bg-coffee-800" : "bg-coffee-100",
                  )}
                />
              )}
              <span
                className={cn(
                  "z-10 grid h-8 w-8 shrink-0 place-items-center rounded-full text-[11px] font-bold",
                  done
                    ? "bg-coffee-900 text-cream"
                    : "border border-coffee-200 bg-white text-coffee-300",
                )}
              >
                {done ? (
                  <Check className="h-4 w-4" />
                ) : (
                  <Circle className="h-3 w-3" />
                )}
              </span>
              <div className="min-w-0 pt-0.5">
                <p
                  className={cn(
                    "text-sm font-bold",
                    done ? "text-coffee-950" : "text-coffee-400",
                  )}
                >
                  {ORDER_STATUS_FA[step]}
                </p>
                <p className="mt-0.5 text-[11px] leading-5 text-coffee-500">
                  {ORDER_STEP_DESC[step]}
                </p>
                {date && (
                  <p className="mt-1 text-[10px] text-coffee-400">
                    {jalaliDateTime(date)}
                  </p>
                )}
              </div>
            </li>
          );
        })}
      </ol>
    </div>
  );
}
