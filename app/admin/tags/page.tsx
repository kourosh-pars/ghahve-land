import type { Metadata } from "next";
import { getTags } from "@/lib/data";
import AdminTaxonomy from "@/components/admin/admin-taxonomy";

export const metadata: Metadata = { title: "مدیریت برچسب‌ها" };

export default async function AdminTagsPage() {
  const tags = await getTags();
  return <AdminTaxonomy kind="tags" items={tags} />;
}
