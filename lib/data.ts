import { createClient } from "@/lib/supabase/server";
import { getAdminClient } from "@/lib/supabase/admin";
import type {
  Brand,
  BrandSummary,
  Category,
  ContactMessage,
  Order,
  OrderBuyer,
  OrderItem,
  Product,
  Review,
  Tag,
} from "@/lib/types";

export interface ProductQuery {
  q?: string;
  category?: string;
  tag?: string;
  brand?: string;
  roast?: string;
  weight?: number;
  minPrice?: number;
  maxPrice?: number;
  sort?: string;
  page?: number;
  pageSize?: number;
}

function minPrice(p: Product): number {
  return Math.min(...p.prices.map((v) => v.price));
}

async function withClient<T>(
  fn: (
    client: NonNullable<Awaited<ReturnType<typeof createClient>>>,
  ) => Promise<T>,
  fallback: T,
): Promise<T> {
  try {
    const client = await createClient();
    return await fn(client);
  } catch (err) {
    console.error("[supabase]", err);
    return fallback;
  }
}

export async function getCategories(): Promise<Category[]> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("categories")
      .select("*")
      .order("sort", { ascending: true });
    if (error) throw error;
    return (data ?? []) as Category[];
  }, []);
}

export async function getTags(): Promise<Tag[]> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("tags")
      .select("*")
      .order("name", { ascending: true });
    if (error) throw error;
    return (data ?? []) as Tag[];
  }, []);
}

/** Brands with product counts, in admin-defined order. */
export async function getBrands(): Promise<BrandSummary[]> {
  return withClient(async (c) => {
    const [{ data: brands, error }, { data: rows, error: countError }] =
      await Promise.all([
        c.from("brands").select("*").order("sort", { ascending: true }),
        c.from("products").select("brand_slug"),
      ]);
    if (error) throw error;
    if (countError) throw countError;

    const counts = new Map<string, number>();
    for (const row of (rows ?? []) as Pick<Product, "brand_slug">[]) {
      counts.set(row.brand_slug, (counts.get(row.brand_slug) ?? 0) + 1);
    }
    return ((brands ?? []) as Brand[]).map((b) => ({
      ...b,
      count: counts.get(b.slug) ?? 0,
    }));
  }, []);
}

/** How many products are sold in each common pack weight. */
export async function getWeightCounts(): Promise<Record<number, number>> {
  const weights = [250, 500, 1000];
  return withClient(async (c) => {
    const counts = await Promise.all(
      weights.map(async (weight_g) => {
        const { count } = await c
          .from("products")
          .select("id", { count: "exact", head: true })
          .filter("prices", "cs", JSON.stringify([{ weight_g }]));
        return [weight_g, count ?? 0] as const;
      }),
    );
    return Object.fromEntries(counts) as Record<number, number>;
  }, {});
}

export async function getProducts(query: ProductQuery = {}): Promise<{
  items: Product[];
  total: number;
}> {
  return withClient(
    async (c) => {
      let q = c
        .from("products")
        .select(
          "*, categories(id, name, slug), product_tags(tags(id, name, slug))",
          { count: "exact" },
        );

      if (query.q) {
        const term = `%${query.q.trim()}%`;
        q = q.or(
          `name.ilike.${term},name_en.ilike.${term},description.ilike.${term}`,
        );
      }
      if (query.category) q = q.eq("categories.slug", query.category);
      if (query.tag) {
        // Filter on the FK directly — two-level embed filters return nulls.
        const { data: tag } = await c
          .from("tags")
          .select("id")
          .eq("slug", query.tag)
          .maybeSingle();
        if (tag) q = q.eq("product_tags.tag_id", tag.id);
      }
      if (query.brand) q = q.eq("brand_slug", query.brand);
      if (query.weight) {
        // jsonb containment: matches any {weight_g} price variant
        q = q.filter(
          "prices",
          "cs",
          JSON.stringify([{ weight_g: query.weight }]),
        );
      }
      if (query.roast) q = q.eq("roast", query.roast);
      if (query.sort === "newest")
        q = q.order("created_at", { ascending: false });
      else if (query.sort === "rating")
        q = q.order("avg_rating", { ascending: false });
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
      return {
        items: items.slice(start, start + pageSize),
        total: items.length,
      };
    },
    { items: [], total: 0 },
  );
}

export async function getProductBySlug(slug: string): Promise<Product | null> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("products")
      .select(
        "*, categories(id, name, slug), product_tags(tags(id, name, slug))",
      )
      .eq("slug", slug)
      .maybeSingle();
    if (error) throw error;
    return (data as Product) ?? null;
  }, null);
}

export async function getBestSellers(limit = 6): Promise<Product[]> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("products")
      .select(
        "*, categories(id, name, slug), product_tags(tags(id, name, slug))",
      )
      .eq("is_bestseller", true)
      .order("avg_rating", { ascending: false })
      .limit(limit);
    if (error) throw error;
    return (data ?? []) as Product[];
  }, []);
}

export async function getNewProducts(limit = 10): Promise<Product[]> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("products")
      .select(
        "*, categories(id, name, slug), product_tags(tags(id, name, slug))",
      )
      .eq("is_new", true)
      .order("created_at", { ascending: false })
      .limit(limit);
    if (error) throw error;
    return (data ?? []) as Product[];
  }, []);
}

export async function getRelatedProducts(
  product: Product,
  limit = 4,
): Promise<Product[]> {
  return withClient(async (c) => {
    let q = c
      .from("products")
      .select(
        "*, categories(id, name, slug), product_tags(tags(id, name, slug))",
      )
      .neq("id", product.id)
      .limit(limit);
    if (product.category_id) q = q.eq("category_id", product.category_id);
    else q = q.order("created_at", { ascending: false });
    const { data, error } = await q;
    if (error) throw error;
    return (data ?? []) as Product[];
  }, []);
}

export async function getReviews(productId: string): Promise<Review[]> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("reviews")
      .select("*, profiles(full_name)")
      .eq("product_id", productId)
      .order("created_at", { ascending: false })
      .limit(50);
    if (error) throw error;
    return (data ?? []) as Review[];
  }, []);
}

export async function getOrders(userId: string): Promise<Order[]> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("orders")
      .select("*")
      .eq("user_id", userId)
      .order("created_at", { ascending: false })
      .limit(100);
    if (error) throw error;
    return (data ?? []) as Order[];
  }, []);
}

export async function getOrder(
  orderId: string,
): Promise<(Order & { order_items: unknown[] }) | null> {
  return withClient(async (c) => {
    const { data, error } = await c
      .from("orders")
      .select("*, order_items(*)")
      .eq("id", orderId)
      .maybeSingle();
    if (error) throw error;
    return data ?? null;
  }, null);
}

export async function getAllProductsAdmin(): Promise<Product[]> {
  const admin = getAdminClient();
  if (!admin) return [];
  try {
    const { data, error } = await admin
      .from("products")
      .select(
        "*, categories(id, name, slug), product_tags(tags(id, name, slug))",
      )
      .order("created_at", { ascending: false })
      .limit(500);
    if (error) throw error;
    return (data ?? []) as Product[];
  } catch (err) {
    console.error("[supabase]", err);
    return [];
  }
}

export interface AdminOrderDetail extends Order {
  order_items: OrderItem[];
  buyer: OrderBuyer | null;
}

export async function getOrderAdmin(
  orderId: string,
): Promise<AdminOrderDetail | null> {
  const admin = getAdminClient();
  if (!admin) return null;
  try {
    const { data, error } = await admin
      .from("orders")
      .select("*, order_items(*)")
      .eq("id", orderId)
      .maybeSingle();
    if (error) throw error;
    if (!data) return null;

    const order = data as unknown as Order & { order_items: OrderItem[] };
    const [profileResult, userResult] = await Promise.all([
      admin
        .from("profiles")
        .select("full_name, phone, is_admin")
        .eq("id", order.user_id)
        .maybeSingle(),
      admin.auth.admin.getUserById(order.user_id).catch(() => null),
    ]);

    const profile = profileResult.data;
    const authUser = userResult?.data?.user ?? null;

    return {
      ...order,
      buyer: {
        full_name: profile?.full_name ?? order.address?.full_name ?? null,
        phone: profile?.phone ?? order.address?.phone ?? null,
        email: authUser?.email ?? null,
        is_admin: Boolean(profile?.is_admin),
        joined_at: authUser?.created_at ?? null,
      },
    };
  } catch (err) {
    console.error("[supabase]", err);
    return null;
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

export async function getAllTagsAdmin(): Promise<Tag[]> {
  const admin = getAdminClient();
  if (!admin) return [];
  try {
    const { data, error } = await admin
      .from("tags")
      .select("*")
      .order("name", { ascending: true });
    if (error) throw error;
    return (data ?? []) as Tag[];
  } catch (err) {
    console.error("[supabase]", err);
    return [];
  }
}

export interface AdminUserRow {
  id: string;
  full_name: string | null;
  phone: string | null;
  is_admin: boolean;
  email: string | null;
  banned: boolean;
  orders_count: number;
  created_at: string;
}

export async function getTicketsAdmin(): Promise<ContactMessage[]> {
  const admin = getAdminClient();
  if (!admin) return [];
  try {
    const { data, error } = await admin
      .from("contact_messages")
      .select("*")
      .order("created_at", { ascending: false })
      .limit(500);
    if (error) throw error;
    return (data ?? []) as ContactMessage[];
  } catch (err) {
    console.error("[supabase]", err);
    return [];
  }
}

export async function getAdminUsers(): Promise<AdminUserRow[]> {
  const admin = getAdminClient();
  if (!admin) return [];
  try {
    const [{ data: profiles }, { data: authUsers }, { data: orderRows }] =
      await Promise.all([
        admin
          .from("profiles")
          .select("id, full_name, phone, is_admin, created_at")
          .limit(1000),
        admin.auth.admin.listUsers({ perPage: 1000 }),
        admin.from("orders").select("user_id").limit(10000),
      ]);

    const users = authUsers?.users ?? [];
    const bannedIds = new Set(
      users.filter((u) => u.banned_until).map((u) => u.id),
    );
    const orderCounts = new Map<string, number>();
    for (const o of orderRows ?? []) {
      orderCounts.set(o.user_id, (orderCounts.get(o.user_id) ?? 0) + 1);
    }

    return (profiles ?? []).map((p) => {
      const u = users.find((x) => x.id === p.id);
      return {
        id: p.id,
        full_name: p.full_name,
        phone: p.phone,
        is_admin: Boolean(p.is_admin),
        email: u?.email ?? null,
        banned: bannedIds.has(p.id),
        orders_count: orderCounts.get(p.id) ?? 0,
        created_at: p.created_at,
      };
    });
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
  const empty: AdminStats = {
    products: 0,
    orders: 0,
    pending: 0,
    revenue: 0,
    lowStock: 0,
  };
  if (!admin) return empty;
  try {
    const [
      { count: products },
      { count: orders },
      { count: pending },
      { data: paid },
      { count: lowStock },
    ] = await Promise.all([
      admin.from("products").select("id", { count: "exact", head: true }),
      admin.from("orders").select("id", { count: "exact", head: true }),
      admin
        .from("orders")
        .select("id", { count: "exact", head: true })
        .eq("status", "pending_payment"),
      admin.from("orders").select("payable_amount").eq("status", "paid"),
      admin
        .from("products")
        .select("id", { count: "exact", head: true })
        .lt("stock", 10),
    ]);
    const revenue = (paid ?? []).reduce(
      (sum, o) => sum + Number(o.payable_amount ?? 0),
      0,
    );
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
