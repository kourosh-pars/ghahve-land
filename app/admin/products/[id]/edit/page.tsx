import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { getAdminClient } from "@/lib/supabase/admin";
import { getBrands, getCategories, getTags } from "@/lib/data";
import ProductForm from "@/components/admin/product-form";
import type { Product } from "@/lib/types";

export const metadata: Metadata = { title: "ویرایش محصول" };

export default async function EditProductPage(
  props: PageProps<"/admin/products/[id]/edit">,
) {
  const { id } = await props.params;
  const admin = getAdminClient();
  let product: Product | null = null;
  if (admin) {
    const { data } = await admin
      .from("products")
      .select("*, product_tags(tags(id, name, slug))")
      .eq("id", id)
      .maybeSingle();
    product = (data as Product) ?? null;
  }
  if (!product) notFound();

  const [categories, tags, brands] = await Promise.all([
    getCategories(),
    getTags(),
    getBrands(),
  ]);
  return (
    <div>
      <h2 className="mb-6 text-lg font-extrabold text-coffee-950">
        ویرایش محصول
      </h2>
      <ProductForm
        initial={product}
        categories={categories}
        tags={tags}
        brands={brands}
      />
    </div>
  );
}
