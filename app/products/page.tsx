import type { Metadata } from "next";
import Link from "next/link";
import { PackageSearch } from "lucide-react";
import ProductCard from "@/components/product-card";
import ProductFilters, { SortSelect } from "@/components/product-filters";
import { EmptyState } from "@/components/ui";
import { getBrands, getCategories, getProducts, getTags } from "@/lib/data";
import { faNum } from "@/lib/format";
import { qs } from "@/lib/qs";

export const metadata: Metadata = {
  title: "محصولات",
  description:
    "خرید آنلاین انواع دانه قهوه تازه — عربیکا، روبوستا و اسپشیالیتی",
};

const PAGE_SIZE = 12;

function getStr(v: unknown): string | undefined {
  return typeof v === "string" && v.length ? v : undefined;
}

export default async function ProductsPage(props: PageProps<"/products">) {
  const sp = await props.searchParams;
  const q = getStr(sp.q) ?? "";
  const category = getStr(sp.category);
  const tag = getStr(sp.tag);
  const brand = getStr(sp.brand);
  const roast = getStr(sp.roast);
  const weight = getStr(sp.weight) ? Number(getStr(sp.weight)) : undefined;
  const sort = getStr(sp.sort) ?? "newest";
  const minPrice = getStr(sp.minPrice)
    ? Number(getStr(sp.minPrice))
    : undefined;
  const maxPrice = getStr(sp.maxPrice)
    ? Number(getStr(sp.maxPrice))
    : undefined;
  const page = Math.max(1, Number(getStr(sp.page)) || 1);

  const [{ items, total }, categories, tags, brands] = await Promise.all([
    getProducts({
      q,
      category,
      tag,
      brand,
      roast,
      weight,
      sort,
      minPrice,
      maxPrice,
      page,
      pageSize: PAGE_SIZE,
    }),
    getCategories(),
    getTags(),
    getBrands(),
  ]);

  const totalPages = Math.max(1, Math.ceil(total / PAGE_SIZE));
  const activeBrand = brand ? brands.find((b) => b.slug === brand) : undefined;

  const pageLink = (p: number) =>
    `/products${qs({
      q: q || undefined,
      category,
      tag,
      brand,
      roast,
      weight: weight?.toString(),
      minPrice: minPrice?.toString(),
      maxPrice: maxPrice?.toString(),
      sort,
      page: p > 1 ? String(p) : undefined,
    })}`;

  return (
    <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-2xl font-black text-coffee-950 sm:text-3xl">
          {activeBrand ? `محصولات ${activeBrand.name}` : "محصولات قهوه‌لند"}
        </h1>
        <p className="mt-2 text-sm text-coffee-500">
          {q ? (
            <>
              نتایج جستجو برای «
              <span className="font-bold text-coffee-800">{q}</span>»
            </>
          ) : weight ? (
            <>
              نمایش بسته‌های{" "}
              <span className="font-bold text-coffee-800">
                {faNum(weight)} گرمی
              </span>{" "}
              — همه برندها و دسته‌ها
            </>
          ) : (
            "دانه‌های تازه‌رُست‌شده، مستقیم از مزارع منتخب"
          )}
        </p>
      </div>

      <div className="grid gap-8 lg:grid-cols-[280px_1fr]">
        <ProductFilters
          categories={categories}
          brands={brands}
          tags={tags}
          active={{
            q,
            category,
            tag,
            brand,
            roast,
            weight,
            minPrice,
            maxPrice,
            sort,
          }}
        />

        <div>
          {/* Toolbar */}
          <div className="mb-5 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-coffee-100 bg-white px-4 py-3 shadow-card">
            <span className="text-sm text-coffee-600">
              <span className="font-black text-coffee-950">{faNum(total)}</span>{" "}
              محصول یافت شد
            </span>
            <SortSelect value={sort} />
          </div>

          {items.length === 0 ? (
            <EmptyState
              icon={<PackageSearch className="h-12 w-12" />}
              title="محصولی یافت نشد"
              description="فیلترها را تغییر دهید یا عبارت دیگری جستجو کنید."
              action={
                <Link
                  href="/products"
                  className="text-sm font-bold text-coffee-700 underline"
                >
                  مشاهده همه محصولات
                </Link>
              }
            />
          ) : (
            <>
              <div className="grid grid-cols-2 gap-4 sm:grid-cols-3 xl:grid-cols-4">
                {items.map((p) => (
                  <ProductCard key={p.id} product={p} />
                ))}
              </div>

              {totalPages > 1 && (
                <nav
                  className="mt-10 flex items-center justify-center gap-2"
                  aria-label="صفحه‌بندی"
                >
                  {Array.from({ length: totalPages }, (_, i) => i + 1).map(
                    (p) => (
                      <Link
                        key={p}
                        href={pageLink(p)}
                        aria-current={p === page ? "page" : undefined}
                        className={
                          p === page
                            ? "grid h-10 w-10 place-items-center rounded-xl bg-coffee-900 text-sm font-bold text-cream"
                            : "grid h-10 w-10 place-items-center rounded-xl border border-coffee-200 bg-white text-sm font-medium text-coffee-700 transition hover:bg-coffee-50"
                        }
                      >
                        {faNum(p)}
                      </Link>
                    ),
                  )}
                </nav>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
}
