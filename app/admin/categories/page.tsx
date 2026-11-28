import type { Metadata } from "next";
import { getCategories } from "@/lib/data";
import AdminTaxonomy from "@/components/admin/admin-taxonomy";

export const metadata: Metadata = { title: "مدیریت دسته‌بندی‌ها" };

export default async function AdminCategoriesPage() {
  const categories = await getCategories();
  return <AdminTaxonomy kind="categories" items={categories} />;
}
