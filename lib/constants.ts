export const SITE_NAME = "قهوه‌لند";
export const SITE_NAME_EN = "GhahveLand";
export const SITE_DESCRIPTION =
  "فروشگاه اینترنتی قهوه‌لند؛ خرید آنلاین انواع دانه قهوه تازه رُست‌شده از بهترین مزارع دنیا با ارسال سریع به سراسر ایران.";

export const SITE_URL =
  process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000";

/** Author credits — shown in the browser console and on the easter-egg page. */
export const DEVELOPER = {
  name: "Ashkan Sadeghi",
  nameFa: "اشکان صادقی",
  organization: "Kourosh Pars",
  organizationFa: "کوروش پارس",
  role: "Full-Stack Developer",
  website: "https://portfolio-ashkan.vercel.app/",
  linkedin: "https://www.linkedin.com/in/mohammadhosseinsadeghi/",
  github: "https://github.com/Epic2077",
} as const;

/** Toman */
export const SHIPPING_FEE = 45_000;
export const FREE_SHIPPING_THRESHOLD = 1_000_000;

export const ROAST_OPTIONS = ["روشن", "متوسط", "تیره"] as const;
export const SORT_OPTIONS = [
  { value: "newest", label: "جدیدترین" },
  { value: "cheapest", label: "ارزان‌ترین" },
  { value: "expensive", label: "گران‌ترین" },
  { value: "rating", label: "محبوب‌ترین" },
] as const;

export const ORDER_STATUS_FA: Record<string, string> = {
  pending_payment: "در انتظار پرداخت",
  paid: "پرداخت شده",
  failed: "پرداخت ناموفق",
  processing: "در حال آماده‌سازی",
  shipped: "ارسال شده",
  delivered: "تحویل شده",
  cancelled: "لغو شده",
};

export const ORDER_STATUS_COLOR: Record<string, string> = {
  pending_payment: "bg-amber-100 text-amber-800",
  paid: "bg-emerald-100 text-emerald-800",
  failed: "bg-red-100 text-red-800",
  processing: "bg-sky-100 text-sky-800",
  shipped: "bg-violet-100 text-violet-800",
  delivered: "bg-green-100 text-green-800",
  cancelled: "bg-stone-200 text-stone-600",
};

/** The happy-path progression admins move an order through. */
export const ORDER_STEPS = [
  "pending_payment",
  "paid",
  "processing",
  "shipped",
  "delivered",
] as const;

export const ORDER_STEP_DESC: Record<string, string> = {
  pending_payment: "سفارش ثبت شده و منتظر پرداخت است",
  paid: "پرداخت با موفقیت انجام شد",
  processing: "سفارش در حال جمع‌آوری و بسته‌بندی است",
  shipped: "مرسوله تحویل پست یا تیپاکس شده است",
  delivered: "سفارش به مشتری تحویل شده است",
  failed: "پرداخت ناموفق بود",
  cancelled: "سفارش توسط مدیر لغو شده است",
};

export const NAV_LINKS = [
  { href: "/products", label: "محصولات" },
  { href: "/about", label: "درباره ما" },
  { href: "/contact", label: "تماس با ما" },
  { href: "/faq", label: "سوالات متداول" },
];
