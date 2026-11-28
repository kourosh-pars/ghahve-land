import Link from "next/link";
import { ArrowLeft, Sprout } from "lucide-react";
import Carousel, { CarouselSlide } from "@/components/carousel";
import ProductCard from "@/components/product-card";
import { SectionHeader, buttonClasses } from "@/components/ui";
import type { Product } from "@/lib/types";

export default function NewProductsCarousel({
  products,
}: {
  products: Product[];
}) {
  return (
    <section data-reveal="up" className="mx-auto max-w-7xl px-4 py-14 sm:px-6">
      <SectionHeader
        title={
          <span className="flex items-center gap-2">
            <Sprout className="h-7 w-7 text-gold-500" />
            تازه‌رسیده‌ها
          </span>
        }
        subtitle="جدیدترین دانه‌هایی که همین هفته رُست شده‌اند"
        action={
          <Link
            href="/products?sort=newest"
            className={buttonClasses("outline", "sm")}
          >
            همه محصولات
            <ArrowLeft className="h-4 w-4" />
          </Link>
        }
      />
      <Carousel>
        {products.map((p) => (
          <CarouselSlide key={p.id}>
            <ProductCard product={p} />
          </CarouselSlide>
        ))}
      </Carousel>
    </section>
  );
}
