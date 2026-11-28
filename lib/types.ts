// Hand-written DB types (mirror supabase/migrations). Regenerate with
// `supabase gen types typescript` once the local stack is running, if desired.

export type PriceVariant = { weight_g: number; price: number }; // Toman

export interface Product {
  id: string;
  slug: string;
  name: string; // fa
  name_en: string;
  description: string; // fa
  origin: string; // fa
  brand: string; // fa brand name
  brand_slug: string;
  roast: string; // fa: روشن / متوسط / تیره
  process: string | null; // fa: شسته / طبیعی ...
  flavor_notes: string[];
  prices: PriceVariant[];
  stock: number;
  is_new: boolean;
  is_bestseller: boolean;
  category_id: string | null;
  images: string[];
  avg_rating: number;
  created_at: string;
  categories?: { id: string; name: string; slug: string } | null;
  product_tags?: { tags: Tag }[] | null;
}

export interface Tag {
  id: string;
  name: string;
  slug: string;
  created_at?: string;
}

export interface Category {
  id: string;
  name: string;
  slug: string;
  icon: string;
  sort: number;
}

export interface Brand {
  id: string;
  name: string;
  slug: string;
  logo_url: string | null;
  description: string;
  website: string | null;
  sort: number;
  created_at?: string;
}

export interface BrandSummary extends Brand {
  count: number;
}

export interface Profile {
  id: string;
  full_name: string | null;
  phone: string | null;
  is_admin: boolean;
  created_at: string;
}

export interface CartItem {
  id: string;
  user_id: string;
  product_id: string;
  weight_g: number;
  qty: number;
  created_at: string;
}

export type OrderStatus =
  | "pending_payment"
  | "paid"
  | "failed"
  | "processing"
  | "shipped"
  | "delivered"
  | "cancelled";

export interface OrderAddress {
  full_name: string;
  phone: string;
  province: string;
  city: string;
  address: string;
  postal_code: string;
}

export interface OrderStatusEvent {
  status: OrderStatus;
  at: string;
}

export interface Order {
  id: string;
  user_id: string;
  status: OrderStatus;
  total_amount: number;
  shipping_fee: number;
  payable_amount: number;
  authority: string | null;
  ref_id: string | null;
  address: OrderAddress;
  status_history?: OrderStatusEvent[] | null;
  created_at: string;
}

export interface OrderBuyer {
  full_name: string | null;
  phone: string | null;
  email: string | null;
  is_admin: boolean;
  joined_at: string | null;
}

export interface OrderItem {
  id: string;
  order_id: string;
  product_id: string;
  name: string;
  weight_g: number;
  qty: number;
  unit_price: number;
  line_total: number;
}

export interface Review {
  id: string;
  product_id: string;
  user_id: string;
  rating: number;
  comment: string | null;
  created_at: string;
  profiles?: { full_name: string | null } | null;
}

export type TicketStatus = "open" | "answered" | "closed";

export interface ContactMessage {
  id: string;
  name: string;
  email: string | null;
  phone: string | null;
  subject: string;
  body: string;
  is_read: boolean;
  status: TicketStatus;
  reply: string | null;
  replied_at: string | null;
  updated_at: string;
  created_at: string;
}
