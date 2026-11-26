import { createClient } from "@/lib/supabase/server";
import { getAdminClient } from "@/lib/supabase/admin";
import type { Category, Order, Product, Review } from "@/lib/types";

export interface ProductQuery {
  q?: string;
  category?: string;
  roast?: string;
  minPrice?: number;
  maxPrice?: number;
  sort?: string;
  page?: number;
  pageSize?: number;
}

function minPrice(p: Product): number {
  return Math.min(...p.prices.map((v) => v.price));
}

async function withClient<T>(fn: (client: NonNullable<Awaited<ReturnType<typeof createClient>>>) => Promise<T>, fallback: T): Promise<T> {
  try {
    const client = await createClient();
    return await fn(client);
  } catch (err) {
    console.error("[supabase]", err);
    return fallback;
  }
}

export async function getCategories(): Promise<Category[]> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("categories")
        .select("*")
        .order("sort", { ascending: true });
      if (error) throw error;
      return (data ?? []) as Category[];
    },
    []
  );
}

export async function getProducts(query: ProductQuery = {}): Promise<{
  items: Product[];
  total: number;
}> {
  return withClient(
    async (c) => {
      let q = c
        .from("products")
        .select("*, categories(id, name, slug)", { count: "exact" });

      if (query.q) {
        const term = `%${query.q.trim()}%`;
        q = q.or(`name.ilike.${term},name_en.ilike.${term},description.ilike.${term}`);
      }
      if (query.category) q = q.eq("categories.slug", query.category);
      if (query.roast) q = q.eq("roast", query.roast);
      if (query.sort === "newest") q = q.order("created_at", { ascending: false });
      else if (query.sort === "rating") q = q.order("avg_rating", { ascending: false });
      else q = q.order("created_at", { ascending: false });

      const { data, error } = await q.limit(500);
      if (error) throw error;

      let items = (data ?? []) as Product[];
      if (query.minPrice !== undefined)
        items = items.filter((p) => minPrice(p) >= query.minPrice!);
      if (query.maxPrice !== undefined)
        items = items.filter((p) => minPrice(p) <= query.maxPrice!);
      if (query.sort === "cheapest")
        items = items.sort((a, b) => minPrice(a) - minPrice(b));
      if (query.sort === "expensive")
        items = items.sort((a, b) => minPrice(b) - minPrice(a));

      const pageSize = query.pageSize ?? 12;
      const page = query.page ?? 1;
      const start = (page - 1) * pageSize;
      return { items: items.slice(start, start + pageSize), total: items.length };
    },
    { items: [], total: 0 }
  );
}

export async function getProductBySlug(slug: string): Promise<Product | null> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("products")
        .select("*, categories(id, name, slug)")
        .eq("slug", slug)
        .maybeSingle();
      if (error) throw error;
      return (data as Product) ?? null;
    },
    null
  );
}

export async function getBestSellers(limit = 6): Promise<Product[]> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("products")
        .select("*, categories(id, name, slug)")
        .eq("is_bestseller", true)
        .order("avg_rating", { ascending: false })
        .limit(limit);
      if (error) throw error;
      return (data ?? []) as Product[];
    },
    []
  );
}

export async function getNewProducts(limit = 10): Promise<Product[]> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("products")
        .select("*, categories(id, name, slug)")
        .eq("is_new", true)
        .order("created_at", { ascending: false })
        .limit(limit);
      if (error) throw error;
      return (data ?? []) as Product[];
    },
    []
  );
}

export async function getRelatedProducts(
  product: Product,
  limit = 4
): Promise<Product[]> {
  return withClient(
    async (c) => {
      let q = c
        .from("products")
        .select("*, categories(id, name, slug)")
        .neq("id", product.id)
        .limit(limit);
      if (product.category_id) q = q.eq("category_id", product.category_id);
      else q = q.order("created_at", { ascending: false });
      const { data, error } = await q;
      if (error) throw error;
      return (data ?? []) as Product[];
    },
    []
  );
}

export async function getReviews(productId: string): Promise<Review[]> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("reviews")
        .select("*, profiles(full_name)")
        .eq("product_id", productId)
        .order("created_at", { ascending: false })
        .limit(50);
      if (error) throw error;
      return (data ?? []) as Review[];
    },
    []
  );
}

export async function getOrders(userId: string): Promise<Order[]> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("orders")
        .select("*")
        .eq("user_id", userId)
        .order("created_at", { ascending: false })
        .limit(100);
      if (error) throw error;
      return (data ?? []) as Order[];
    },
    []
  );
}

export async function getOrder(orderId: string): Promise<(Order & { order_items: unknown[] }) | null> {
  return withClient(
    async (c) => {
      const { data, error } = await c
        .from("orders")
        .select("*, order_items(*)")
        .eq("id", orderId)
        .maybeSingle();
      if (error) throw error;
      return data ?? null;
    },
    null
  );
}

export async function getAllProductsAdmin(): Promise<Product[]> {
  const admin = getAdminClient();
  if (!admin) return [];
  try {
    const { data, error } = await admin
      .from("products")
      .select("*")
      .order("created_at", { ascending: false })
      .limit(500);
    if (error) throw error;
    return (data ?? []) as Product[];
  } catch (err) {
    console.error("[supabase]", err);
    return [];
  }
}

export async function getAllOrdersAdmin(): Promise<Order[]> {
  const admin = getAdminClient();
  if (!admin) return [];
  try {
    const { data, error } = await admin
      .from("orders")
      .select("*")
      .order("created_at", { ascending: false })
      .limit(500);
    if (error) throw error;
    return (data ?? []) as Order[];
  } catch (err) {
    console.error("[supabase]", err);
    return [];
  }
}

export interface AdminStats {
  products: number;
  orders: number;
  pending: number;
  revenue: number;
  lowStock: number;
}

export async function getAdminStats(): Promise<AdminStats> {
  const admin = getAdminClient();
  const empty: AdminStats = { products: 0, orders: 0, pending: 0, revenue: 0, lowStock: 0 };
  if (!admin) return empty;
  try {
    const [{ count: products }, { count: orders }, { count: pending }, { data: paid }, { count: lowStock }] =
      await Promise.all([
        admin.from("products").select("id", { count: "exact", head: true }),
        admin.from("orders").select("id", { count: "exact", head: true }),
        admin.from("orders").select("id", { count: "exact", head: true }).eq("status", "pending_payment"),
        admin.from("orders").select("payable_amount").eq("status", "paid"),
        admin.from("products").select("id", { count: "exact", head: true }).lt("stock", 10),
      ]);
    const revenue = (paid ?? []).reduce((sum, o) => sum + Number(o.payable_amount ?? 0), 0);
    return {
      products: products ?? 0,
      orders: orders ?? 0,
      pending: pending ?? 0,
      revenue,
      lowStock: lowStock ?? 0,
    };
  } catch (err) {
    console.error("[supabase]", err);
    return empty;
  }
}
