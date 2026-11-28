import type { Metadata } from "next";
import { getTicketsAdmin } from "@/lib/data";
import AdminTickets from "@/components/admin/admin-tickets";
import { faNum } from "@/lib/format";

export const metadata: Metadata = { title: "تیکت‌های پشتیبانی" };

export default async function AdminTicketsPage() {
  const tickets = await getTicketsAdmin();
  const open = tickets.filter((t) => t.status === "open").length;

  return (
    <div>
      <h2 className="mb-1 text-lg font-extrabold text-coffee-950">
        تیکت‌های پشتیبانی{" "}
        <span className="text-sm font-normal text-coffee-400">
          ({faNum(tickets.length)})
        </span>
      </h2>
      <p className="mb-5 text-xs text-coffee-500">
        {open > 0
          ? `${faNum(open)} تیکت باز منتظر پاسخ است.`
          : "همه‌ی تیکت‌ها پاسخ داده شده‌اند."}
      </p>
      <AdminTickets tickets={tickets} />
    </div>
  );
}
