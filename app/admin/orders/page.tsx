import type { Metadata } from "next";
import { getAllOrdersAdmin } from "@/lib/data";
import AdminOrdersTable from "@/components/admin/admin-orders-table";

export const metadata: Metadata = { title: "مدیریت سفارش‌ها" };

export default async function AdminOrdersPage() {
  const orders = await getAllOrdersAdmin();
  return (
    <div>
      <h2 className="mb-5 text-lg font-extrabold text-coffee-950">
        سفارش‌ها{" "}
        <span className="text-sm font-normal text-coffee-400">
          ({orders.length})
        </span>
      </h2>
      <AdminOrdersTable orders={orders} />
    </div>
  );
}
