import type { Metadata } from "next";
import { getCategories, getTags } from "@/lib/data";
import ProductForm from "@/components/admin/product-form";

export const metadata: Metadata = { title: "محصول جدید" };

export default async function NewProductPage() {
  const [categories, tags] = await Promise.all([getCategories(), getTags()]);
  return (
    <div>
      <h2 className="mb-6 text-lg font-extrabold text-coffee-950">
        ایجاد محصول جدید
      </h2>
      <ProductForm categories={categories} tags={tags} />
    </div>
  );
}
