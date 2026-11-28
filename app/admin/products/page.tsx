import type { Metadata } from "next";
import Link from "next/link";
import { Plus } from "lucide-react";
import { getAllProductsAdmin } from "@/lib/data";
import AdminProductsTable from "@/components/admin/admin-products-table";
import { buttonClasses } from "@/components/ui";

export const metadata: Metadata = { title: "مدیریت محصولات" };

export default async function AdminProductsPage() {
  const products = await getAllProductsAdmin();
  return (
    <div>
      <div className="mb-5 flex items-center justify-between">
        <h2 className="text-lg font-extrabold text-coffee-950">
          محصولات{" "}
          <span className="text-sm font-normal text-coffee-400">
            ({products.length})
          </span>
        </h2>
        <Link
          href="/admin/products/new"
          className={buttonClasses("primary", "sm")}
        >
          <Plus className="h-4 w-4" />
          محصول جدید
        </Link>
      </div>
      <AdminProductsTable products={products} />
    </div>
  );
}
