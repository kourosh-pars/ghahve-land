import Hero from "@/components/hero";
import WhyUs from "@/components/why-us";
import CategoryStrip from "@/components/category-strip";
import NewProductsCarousel from "@/components/new-products-carousel";
import ShopByWeight from "@/components/shop-by-weight";
import BrandsStrip from "@/components/brands-strip";
import Features from "@/components/features";
import AboutTeaser from "@/components/about-teaser";
import {
  getBestSellers,
  getBrands,
  getCategories,
  getNewProducts,
  getWeightCounts,
} from "@/lib/data";
import { getContent } from "@/lib/content";

export default async function Home() {
  const [topSellers, newProducts, categories, brands, weightCounts, hero] =
    await Promise.all([
      getBestSellers(6),
      getNewProducts(10),
      getCategories(),
      getBrands(),
      getWeightCounts(),
      getContent("hero"),
    ]);

  return (
    <>
      <Hero topSellers={topSellers} content={hero} />
      <WhyUs />
      <CategoryStrip categories={categories} />
      <NewProductsCarousel products={newProducts} />
      <ShopByWeight counts={weightCounts} />
      <BrandsStrip brands={brands} />
      <AboutTeaser />
      <Features />
    </>
  );
}
