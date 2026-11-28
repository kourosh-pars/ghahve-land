import type { Metadata } from "next";
import { getBrands } from "@/lib/data";
import AdminBrands from "@/components/admin/admin-brands";

export const metadata: Metadata = { title: "مدیریت برندها" };

export default async function AdminBrandsPage() {
  const brands = await getBrands();
  return <AdminBrands items={brands} />;
}
