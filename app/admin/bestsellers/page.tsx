import type { Metadata } from "next";
import { getAllProductsAdmin } from "@/lib/data";
import AdminBestsellers from "@/components/admin/admin-bestsellers";

export const metadata: Metadata = { title: "مدیریت پرفروش‌ها" };

export default async function AdminBestsellersPage() {
  const products = await getAllProductsAdmin();
  return <AdminBestsellers products={products} />;
}
