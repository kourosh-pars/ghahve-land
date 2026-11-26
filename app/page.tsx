import Hero from "@/components/hero";
import CategoryStrip from "@/components/category-strip";
import NewProductsCarousel from "@/components/new-products-carousel";
import Features from "@/components/features";
import AboutTeaser from "@/components/about-teaser";
import { getBestSellers, getCategories, getNewProducts } from "@/lib/data";

export default async function Home() {
  const [topSellers, newProducts, categories] = await Promise.all([
    getBestSellers(6),
    getNewProducts(10),
    getCategories(),
  ]);

  return (
    <>
      <Hero topSellers={topSellers} />
      <CategoryStrip categories={categories} />
      <NewProductsCarousel products={newProducts} />
      <AboutTeaser />
      <Features />
    </>
  );
}
