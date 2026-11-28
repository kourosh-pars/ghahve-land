import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft } from "lucide-react";
import ProductGallery from "@/components/product-gallery";
import BuyBox from "@/components/buy-box";
import ProductTabs from "@/components/product-tabs";
import Reviews from "@/components/reviews";
import Carousel, { CarouselSlide } from "@/components/carousel";
import ProductCard from "@/components/product-card";
import { SectionHeader } from "@/components/ui";
import { getProductBySlug, getRelatedProducts, getReviews } from "@/lib/data";
import { SITE_NAME } from "@/lib/constants";

export async function generateMetadata(
  props: PageProps<"/products/[slug]">,
): Promise<Metadata> {
  const { slug } = await props.params;
  const product = await getProductBySlug(slug);
  if (!product) return { title: "محصول یافت نشد" };
  return {
    title: product.name,
    description: product.description.slice(0, 160),
    openGraph: {
      title: `${product.name} | ${SITE_NAME}`,
      description: product.description.slice(0, 160),
      images: product.images?.[0] ? [{ url: product.images[0] }] : [],
    },
  };
}

export default async function ProductPage(
  props: PageProps<"/products/[slug]">,
) {
  const { slug } = await props.params;
  const product = await getProductBySlug(slug);
  if (!product) notFound();

  const [related, reviews] = await Promise.all([
    getRelatedProducts(product, 8),
    getReviews(product.id),
  ]);

  return (
    <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6">
      {/* Breadcrumb */}
      <nav className="mb-6 flex flex-wrap items-center gap-1.5 text-xs text-coffee-500">
        <Link href="/" className="transition hover:text-coffee-800">
          خانه
        </Link>
        <ChevronLeft className="h-3.5 w-3.5" />
        <Link href="/products" className="transition hover:text-coffee-800">
          محصولات
        </Link>
        <ChevronLeft className="h-3.5 w-3.5" />
        <span className="max-w-52 truncate font-medium text-coffee-800">
          {product.name}
        </span>
      </nav>

      <div className="grid gap-8 lg:grid-cols-2">
        <ProductGallery images={product.images} name={product.name} />
        <BuyBox product={product} />
      </div>

      {/* Description, features & specs */}
      <ProductTabs product={product} />

      <Reviews productId={product.id} initial={reviews} />

      {/* Related */}
      {related.length > 0 && (
        <section className="mt-14">
          <SectionHeader
            title="محصولات مشابه"
            subtitle="شاید این قهوه‌ها را هم دوست داشته باشید"
          />
          <Carousel>
            {related.map((p) => (
              <CarouselSlide key={p.id}>
                <ProductCard product={p} />
              </CarouselSlide>
            ))}
          </Carousel>
        </section>
      )}
    </div>
  );
}
