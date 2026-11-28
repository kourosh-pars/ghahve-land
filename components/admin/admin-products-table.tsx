"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import Image from "next/image";
import Link from "next/link";
import { Loader2, Pencil, Trash2 } from "lucide-react";
import type { Product } from "@/lib/types";
import { faGroup } from "@/lib/format";
import { Badge } from "@/components/ui";

export default function AdminProductsTable({
  products,
}: {
  products: Product[];
}) {
  const router = useRouter();
  const [deleting, setDeleting] = useState<string | null>(null);

  const remove = async (p: Product) => {
    if (!confirm(`محصول «${p.name}» حذف شود؟`)) return;
    setDeleting(p.id);
    const res = await fetch(`/api/admin/products?id=${p.id}`, {
      method: "DELETE",
    });
    const json = await res.json();
    setDeleting(null);
    if (!res.ok) {
      toast.error(json.error ?? "حذف ناموفق بود");
      return;
    }
    toast.success("محصول حذف شد");
    router.refresh();
  };

  if (products.length === 0) {
    return (
      <div className="rounded-3xl border border-dashed border-coffee-200 bg-white/50 p-12 text-center text-sm text-coffee-400">
        هنوز محصولی ثبت نشده است.
      </div>
    );
  }

  return (
    <div className="overflow-x-auto rounded-3xl border border-coffee-100 bg-white shadow-card">
      <table className="w-full min-w-180 text-sm">
        <thead>
          <tr className="border-b border-coffee-100 text-xs text-coffee-400">
            <th className="p-4 text-start font-medium">محصول</th>
            <th className="p-4 text-start font-medium">دسته</th>
            <th className="p-4 text-start font-medium">قیمت پایه</th>
            <th className="p-4 text-start font-medium">موجودی</th>
            <th className="p-4 text-start font-medium">وضعیت</th>
            <th className="p-4 text-start font-medium">عملیات</th>
          </tr>
        </thead>
        <tbody>
          {products.map((p) => (
            <tr
              key={p.id}
              className="border-b border-coffee-50 last:border-0 hover:bg-cream/50"
            >
              <td className="p-4">
                <div className="flex items-center gap-3">
                  <span className="relative h-11 w-11 shrink-0 overflow-hidden rounded-xl bg-cream-dark">
                    <Image
                      src={p.images?.[0] ?? "/images/p1.svg"}
                      alt=""
                      fill
                      sizes="44px"
                      className="object-cover"
                    />
                  </span>
                  <div>
                    <p className="font-bold text-coffee-950">{p.name}</p>
                    <p
                      className="font-mono text-[11px] text-coffee-400"
                      dir="ltr"
                    >
                      /{p.slug}
                    </p>
                  </div>
                </div>
              </td>
              <td className="p-4 text-coffee-600">
                {p.categories?.name ?? "—"}
              </td>
              <td className="p-4 font-bold text-coffee-900">
                {faGroup(p.prices[0]?.price ?? 0)}
              </td>
              <td className="p-4">
                <span
                  className={
                    p.stock <= 0 ? "font-black text-red-600" : "text-coffee-700"
                  }
                >
                  {faGroup(p.stock)}
                </span>
              </td>
              <td className="p-4">
                <div className="flex gap-1.5">
                  {p.is_new && <Badge tone="green">جدید</Badge>}
                  {p.is_bestseller && <Badge tone="gold">پرفروش</Badge>}
                </div>
              </td>
              <td className="p-4">
                <div className="flex gap-2">
                  <Link
                    href={`/admin/products/${p.id}/edit`}
                    className="grid h-9 w-9 place-items-center rounded-xl border border-coffee-200 text-coffee-700 transition hover:bg-coffee-50"
                    aria-label="ویرایش"
                  >
                    <Pencil className="h-4 w-4" />
                  </Link>
                  <button
                    onClick={() => remove(p)}
                    disabled={deleting === p.id}
                    className="grid h-9 w-9 place-items-center rounded-xl border border-red-200 text-red-600 transition hover:bg-red-50 disabled:opacity-50"
                    aria-label="حذف"
                  >
                    {deleting === p.id ? (
                      <Loader2 className="h-4 w-4 animate-spin" />
                    ) : (
                      <Trash2 className="h-4 w-4" />
                    )}
                  </button>
                </div>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
