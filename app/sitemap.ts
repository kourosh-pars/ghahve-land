import type { MetadataRoute } from "next";
import { SITE_URL } from "@/lib/constants";
import { getCategories, getProducts } from "@/lib/data";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const staticPages: MetadataRoute.Sitemap = [
    { url: SITE_URL, priority: 1 },
    { url: `${SITE_URL}/products`, priority: 0.9, changeFrequency: "daily" },
    { url: `${SITE_URL}/about`, priority: 0.6 },
    { url: `${SITE_URL}/contact`, priority: 0.6 },
    { url: `${SITE_URL}/faq`, priority: 0.5 },
    { url: `${SITE_URL}/login`, priority: 0.3 },
    { url: `${SITE_URL}/signup`, priority: 0.3 },
  ];

  const [products, categories] = await Promise.all([
    getProducts({ pageSize: 500 }),
    getCategories(),
  ]);

  const productPages: MetadataRoute.Sitemap = products.items.map((p) => ({
    url: `${SITE_URL}/products/${p.slug}`,
    lastModified: p.created_at ? new Date(p.created_at) : undefined,
    changeFrequency: "weekly",
    priority: 0.8,
  }));

  const categoryPages: MetadataRoute.Sitemap = categories.map((c) => ({
    url: `${SITE_URL}/products?category=${c.slug}`,
    changeFrequency: "weekly",
    priority: 0.7,
  }));

  return [...staticPages, ...productPages, ...categoryPages];
}
