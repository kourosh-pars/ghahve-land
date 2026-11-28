"use client";

import { useMemo, useState } from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import {
  CheckCircle2,
  ChevronDown,
  Clock,
  Loader2,
  Mail,
  Phone,
  RotateCcw,
  Search,
  Send,
  Trash2,
} from "lucide-react";
import type { ContactMessage, TicketStatus } from "@/lib/types";
import { faNum, jalaliDateTime } from "@/lib/format";
import { Badge, Button, Input } from "@/components/ui";
import { cn } from "@/lib/utils";

const STATUS_LABEL: Record<TicketStatus, string> = {
  open: "باز",
  answered: "پاسخ داده شده",
  closed: "بسته",
};

const STATUS_STYLE: Record<TicketStatus, string> = {
  open: "bg-amber-100 text-amber-800",
  answered: "bg-emerald-100 text-emerald-800",
  closed: "bg-stone-200 text-stone-600",
};

export default function AdminTickets({
  tickets,
}: {
  tickets: ContactMessage[];
}) {
  const router = useRouter();
  const [status, setStatus] = useState<"all" | TicketStatus>("all");
  const [query, setQuery] = useState("");
  const [openId, setOpenId] = useState<string | null>(null);
  const [draft, setDraft] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState<string | null>(null);

  const counts = useMemo(() => {
    const map: Record<string, number> = { all: tickets.length };
    for (const t of tickets) map[t.status] = (map[t.status] ?? 0) + 1;
    return map;
  }, [tickets]);

  const visible = useMemo(() => {
    const term = query.trim().toLowerCase();
    return tickets.filter((t) => {
      if (status !== "all" && t.status !== status) return false;
      if (!term) return true;
      return [t.name, t.email ?? "", t.phone ?? "", t.subject, t.body]
        .join(" ")
        .toLowerCase()
        .includes(term);
    });
  }, [tickets, status, query]);

  const patch = async (
    ticket: ContactMessage,
    changes: { status?: TicketStatus; reply?: string },
    successMessage: string,
  ) => {
    setBusy(ticket.id);
    const res = await fetch("/api/admin/tickets", {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: ticket.id, ...changes }),
    });
    const json = await res.json();
    setBusy(null);
    if (!res.ok) {
      toast.error(json.error ?? "به‌روزرسانی تیکت ناموفق بود");
      return;
    }
    toast.success(successMessage);
    router.refresh();
  };

  const remove = async (ticket: ContactMessage) => {
    if (!window.confirm(`تیکت «${ticket.subject}» حذف شود؟`)) return;
    setBusy(ticket.id);
    const res = await fetch(`/api/admin/tickets?id=${ticket.id}`, {
      method: "DELETE",
    });
    const json = await res.json();
    setBusy(null);
    if (!res.ok) {
      toast.error(json.error ?? "حذف تیکت ناموفق بود");
      return;
    }
    toast.success("تیکت حذف شد");
    router.refresh();
  };

  if (tickets.length === 0) {
    return (
      <div className="rounded-3xl border border-dashed border-coffee-200 bg-white/50 p-12 text-center text-sm text-coffee-400">
        هنوز تیکتی ثبت نشده است.
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex flex-col gap-3 rounded-3xl border border-coffee-100 bg-white p-3 shadow-card lg:flex-row lg:items-center">
        <div className="no-scrollbar flex flex-1 gap-1.5 overflow-x-auto">
          {(["all", "open", "answered", "closed"] as const).map((s) => {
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
                {s === "all" ? "همه" : STATUS_LABEL[s]}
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
            placeholder="جستجو: نام، موبایل، موضوع..."
            className="pe-9"
          />
        </div>
      </div>

      {visible.length === 0 ? (
        <div className="rounded-3xl border border-dashed border-coffee-200 bg-white/50 p-12 text-center text-sm text-coffee-400">
          تیکتی با این مشخصات پیدا نشد.
        </div>
      ) : (
        <div className="space-y-3">
          {visible.map((ticket) => {
            const expanded = openId === ticket.id;
            const isBusy = busy === ticket.id;
            const replyValue = draft[ticket.id] ?? ticket.reply ?? "";

            return (
              <article
                key={ticket.id}
                className="overflow-hidden rounded-3xl border border-coffee-100 bg-white shadow-card"
              >
                <button
                  type="button"
                  onClick={() => setOpenId(expanded ? null : ticket.id)}
                  className="flex w-full flex-wrap items-center gap-3 p-4 text-start transition hover:bg-cream/50"
                >
                  <Badge className={STATUS_STYLE[ticket.status]}>
                    {STATUS_LABEL[ticket.status]}
                  </Badge>
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-extrabold text-coffee-950">
                      {ticket.subject}
                    </p>
                    <p className="mt-0.5 text-[11px] text-coffee-400">
                      {ticket.name} · {jalaliDateTime(ticket.created_at)}
                    </p>
                  </div>
                  <ChevronDown
                    className={cn(
                      "h-4 w-4 shrink-0 text-coffee-400 transition",
                      expanded && "rotate-180",
                    )}
                  />
                </button>

                <div className="border-t border-coffee-100 p-4">
                  <p className="whitespace-pre-line text-sm leading-7 text-coffee-700">
                    {ticket.body}
                  </p>

                  <div className="mt-3 flex flex-wrap items-center gap-3 text-[11px]">
                    {ticket.phone && (
                      <a
                        href={`tel:${ticket.phone}`}
                        dir="ltr"
                        className="flex items-center gap-1 font-mono text-coffee-600 hover:text-coffee-900"
                      >
                        <Phone className="h-3.5 w-3.5 text-gold-500" />
                        {ticket.phone}
                      </a>
                    )}
                    {ticket.email && (
                      <a
                        href={`mailto:${ticket.email}`}
                        dir="ltr"
                        className="flex items-center gap-1 font-mono text-coffee-600 hover:text-coffee-900"
                      >
                        <Mail className="h-3.5 w-3.5 text-gold-500" />
                        {ticket.email}
                      </a>
                    )}
                    <span className="flex items-center gap-1 text-coffee-400">
                      <Clock className="h-3.5 w-3.5" />
                      {jalaliDateTime(ticket.created_at)}
                    </span>
                  </div>

                  {expanded && (
                    <div className="mt-4 space-y-3 border-t border-coffee-100 pt-4">
                      {ticket.reply && (
                        <div className="rounded-2xl border border-emerald-200 bg-emerald-50 p-3">
                          <p className="mb-1 flex items-center gap-1.5 text-[11px] font-bold text-emerald-800">
                            <CheckCircle2 className="h-3.5 w-3.5" />
                            پاسخ ثبت‌شده
                            {ticket.replied_at && (
                              <span className="font-normal text-emerald-600">
                                · {jalaliDateTime(ticket.replied_at)}
                              </span>
                            )}
                          </p>
                          <p className="whitespace-pre-line text-xs leading-6 text-emerald-900">
                            {ticket.reply}
                          </p>
                        </div>
                      )}

                      <div>
                        <p className="mb-1.5 text-xs font-bold text-coffee-600">
                          پاسخ به مشتری
                        </p>
                        <textarea
                          value={replyValue}
                          onChange={(e) =>
                            setDraft((d) => ({
                              ...d,
                              [ticket.id]: e.target.value,
                            }))
                          }
                          rows={3}
                          placeholder="پاسخ خود را بنویسید..."
                          className="w-full rounded-2xl border border-coffee-200 bg-white px-3.5 py-2.5 text-sm leading-7 text-coffee-900 outline-none transition focus:border-coffee-400 focus:ring-2 focus:ring-coffee-200"
                        />
                      </div>

                      <div className="flex flex-wrap items-center gap-2">
                        <Button
                          size="sm"
                          disabled={isBusy || !replyValue.trim()}
                          onClick={() =>
                            patch(
                              ticket,
                              { reply: replyValue },
                              "پاسخ تیکت ثبت شد",
                            )
                          }
                        >
                          {isBusy ? (
                            <Loader2 className="h-4 w-4 animate-spin" />
                          ) : (
                            <Send className="h-4 w-4" />
                          )}
                          ثبت پاسخ
                        </Button>

                        {ticket.status !== "closed" ? (
                          <Button
                            size="sm"
                            variant="outline"
                            disabled={isBusy}
                            onClick={() =>
                              patch(
                                ticket,
                                { status: "closed" },
                                "تیکت بسته شد",
                              )
                            }
                          >
                            بستن تیکت
                          </Button>
                        ) : (
                          <Button
                            size="sm"
                            variant="outline"
                            disabled={isBusy}
                            onClick={() =>
                              patch(ticket, { status: "open" }, "تیکت باز شد")
                            }
                          >
                            <RotateCcw className="h-4 w-4" />
                            بازگشایی
                          </Button>
                        )}

                        <Button
                          size="sm"
                          variant="ghost"
                          disabled={isBusy}
                          onClick={() => remove(ticket)}
                          className="text-red-600"
                        >
                          <Trash2 className="h-4 w-4" />
                          حذف
                        </Button>

                        <span
                          dir="ltr"
                          className="ms-auto font-mono text-[10px] text-coffee-300"
                        >
                          #{ticket.id.slice(0, 8)}
                        </span>
                      </div>
                    </div>
                  )}
                </div>
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
}
