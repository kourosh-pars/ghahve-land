import type { Metadata } from "next";
import AdminContent from "@/components/admin/admin-content";
import { getContent } from "@/lib/content";

export const metadata: Metadata = { title: "مدیریت متن‌های سایت" };

export default async function AdminContentPage() {
  const [hero, about, faq, contact] = await Promise.all([
    getContent("hero"),
    getContent("about"),
    getContent("faq"),
    getContent("contact"),
  ]);

  return <AdminContent initial={{ hero, about, faq, contact }} />;
}
