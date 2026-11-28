# قهوه‌لند — مستندات بک‌اند (Backend Architecture)

این سند معماری بک‌اند فروشگاه قهوه‌لند را توضیح می‌دهد: پایگاه‌داده، احراز هویت، امنیت (RLS)، جریان پرداخت زرین‌پال، و نحوه اجرای سلف‌هاست Supabase.

> Stack: **Next.js 16 (App Router) + Supabase خود-میزبان (Postgres, Auth, Storage) + زرین‌پال (Sandbox)**
> همه قیمت‌ها به **تومان** و تاریخ‌ها به **شمسی (Jalali)** در فرانت نمایش داده می‌شوند؛ در دیتابیس `timestamptz` UTC ذخیره می‌شود.

---

## ۱) معماری کلی

```
مرورگر (RTL فارسی)
   │  supabase-js (anon key)
   ├──────────────► Supabase PostgREST  (RLS فیلتر می‌کند)
   ├──────────────► Supabase Auth       (login/signup/session)
   ├──────────────► Supabase Storage    (تصاویر محصولات)
   │
Next.js Server
   ├── proxy.ts          → تازه‌سازی سشن + محافظت مسیرها
   ├── Server Components → خواندن داده (anon + سشن کاربر)
   ├── Route Handlers    → کارهای حساس با service-role key:
   │     /api/zarinpal/request  (ایجاد سفارش + درخواست پرداخت)
   │     /api/admin/products    (CRUD محصولات)
   │     /api/admin/orders      (تغییر وضعیت سفارش)
   └── /payment/result   → تأیید پرداخت و کسر موجودی
```

- **کلید anon** فقط در مرورگر؛ RLS امنیت داده را تضمین می‌کند.
- **کلید service-role** فقط سمت سرور (route handlers) و هرگز در مرورگر.
- سفارش **همیشه سمت سرور و با قیمت‌های دیتابیس** ساخته می‌شود؛ قیمت ارسالی از کلاینت هرگز قابل اعتماد نیست.

---

## ۲) مدل داده (اسکیما)

| جدول               | توضیح                               | فیلدهای کلیدی                                                                                                                                                          |
| ------------------ | ----------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `profiles`         | پروفایل کاربر (1:1 با `auth.users`) | `id`, `full_name`, `phone`, `is_admin`                                                                                                                                 |
| `categories`       | دسته‌بندی دانه                      | `name`, `slug`, `icon`, `sort`                                                                                                                                         |
| `products`         | محصولات (دانه قهوه)                 | `slug`, `name`, `name_en`, `origin`, `roast`, `process`, `flavor_notes[]`, `prices jsonb`, `stock`, `is_new`, `is_bestseller`, `category_id`, `images[]`, `avg_rating` |
| `cart_items`       | سبد ذخیره‌شده کاربر                 | `user_id`, `product_id`, `weight_g`, `qty` (unique بر سه‌تایی)                                                                                                         |
| `orders`           | سفارش‌ها                            | `status`, `total_amount`, `shipping_fee`, `payable_amount`, `authority`, `ref_id`, `address jsonb`                                                                     |
| `order_items`      | اقلام سفارش (اسنپ‌شات قیمت)         | `product_id`, `name`, `weight_g`, `qty`, `unit_price`, `line_total`                                                                                                    |
| `reviews`          | دیدگاه و امتیاز                     | `product_id`, `user_id`, `rating 1..5` (unique بر دوگانه)                                                                                                              |
| `contact_messages` | پیام‌های تماس با ما                 | `name`, `email`, `phone`, `subject`, `body`                                                                                                                            |

**`products.prices`** آرایه‌ای از `{ "weight_g": 250, "price": 225000 }` (تومان) است.

**وضعیت‌های سفارش:** `pending_payment → paid → processing → shipped → delivered` (و `failed`, `cancelled`).

### توابع دیتابیس

- `handle_new_user()` — تریگر روی `auth.users`؛ با ثبت‌نام، پروفایل می‌سازد.
- `refresh_product_rating()` — تریگر روی `reviews`؛ `avg_rating` محصول را به‌روز می‌کند.
- `is_admin()` — کمکی برای پالیسی‌های RLS.
- `mark_order_paid(authority, ref_id)` — اتمی: سفارش را paid می‌کند **و** موجودی را کم می‌کند (با `FOR UPDATE`).

### جستجوی فارسی

پستگرس FTS برای فارسی کار نمی‌کند؛ به جای آن افزونه **`pg_trgm`** با ایندکس GIN روی `name` و `name_en` فعال شده و کوئری‌ها از `ilike` استفاده می‌کنند.

---

## ۳) امنیت — ماتریس RLS

| جدول                                | خواندن                     | نوشتن                         |
| ----------------------------------- | -------------------------- | ----------------------------- |
| `profiles`                          | خود کاربر + ادمین          | خود + ادمین                   |
| `categories`                        | عمومی                      | فقط ادمین                     |
| `products`                          | عمومی                      | فقط ادمین                     |
| `cart_items`                        | فقط مالک                   | فقط مالک                      |
| `orders`                            | مالک + ادمین               | مالک (insert)، ادمین (update) |
| `order_items`                       | از طریق سفارش مالک + ادمین | فقط ادمین                     |
| `reviews`                           | عمومی                      | کاربرِ خودش                   |
| `contact_messages`                  | فقط ادمین                  | همه (anon)                    |
| `storage.objects` (باکت `products`) | عمومی                      | فقط ادمین                     |

ادمین‌شدن: بعد از ثبت‌نام اولین کاربر، در SQL Editor استودیو:

```sql
update public.profiles set is_admin = true where id = '<user-id>';
```

---

## ۴) احراز هویت (Supabase Auth)

- روش v1: **ایمیل/رمز عبور** (`enable_confirmations = false` در `config.jsonc` برای لوکال).
- `proxy.ts` (جایگزین middleware در Next 16) روی هر درخواست سشن را refresh می‌کند:
  - مسیرهای محافظت‌شده: `/account`, `/checkout`, `/admin` → ریدایرکت به `/login?next=...`
  - کاربر لاگین‌شده در `/login|signup` → ریدایرکت به `/account`
- سبد مهمان (Zustand + localStorage) پس از ورود با `cart_items` مرج می‌شود (`lib/cart-sync.ts`).
- بازیابی رمز: `resetPasswordForEmail` با `redirectTo=/account?reset=true`.

---

## ۵) جریان پرداخت زرین‌پال (v4)

```
[1] POST /api/zarinpal/request  (سشن کاربر لازم است)
      ├─ اعتبارسنجی آدرس (zod) و اقلام
      ├─ قیمت‌گذاری مجدد از دیتابیس + بررسی موجودی
      ├─ POST https://sandbox.zarinpal.com/pg/v4/payment/request.json
      │    { merchant_id, amount (تومان), callback_url, description, metadata }
      ├─ ثبت orders (status=pending_payment, authority) + order_items
      └─ پاسخ: { url }

[2] ریدایرکت مرورگر → https://sandbox.zarinpal.com/pg/StartPay/{authority}

[3] بازگشت → GET /payment/result?Authority=...&Status=OK|NOK
      ├─ Status=OK → POST /pg/v4/payment/verify.json
      │     → rpc mark_order_paid(authority, ref_id)   ← paid + کسر موجودی
      └─ Status=NOK → orders.status = failed
```

متغیرهای محیطی:
| متغیر | مقدار لوکال |
|---|---|
| `ZARINPAL_MERCHANT_ID` | `1344b5d4-0048-11e8-94db-005056a205be` (مرچنت تست) |
| `ZARINPAL_SANDBOX` | `true` |
| `NEXT_PUBLIC_SITE_URL` | `http://localhost:3000` |

- Sandbox واقعی است و به callback قابل‌دسترس نیاز دارد؛ لوکال `localhost` کافی است، ولی برای تست از روی موبایل/سرور از تونل (ngrok) استفاده کنید و `NEXT_PUBLIC_SITE_URL` را به‌روز کنید.
- برای ورود به پرداخت Sandbox از شماره کارت تستی دلخواه استفاده کنید (مبلغ کسر نمی‌شود).

---

## ۶) اجرای لوکال (Self-hosted Supabase)

پیش‌نیاز: **Docker Desktop** در حال اجرا (سوپایبیس روی ویندوز ران‌تایم بومی ندارد).

```bash
# 1) اجرای استک سوپایبیس (Postgres + Auth + Storage + Studio + Mailpit)
npx supabase start
# خروجی شامل: URL، anon key، service role key → در .env.local کپی کنید

# 2) اعمال مایگریشن + سید
npx supabase db reset

# 3) فروشگاه
npm run dev
```

سرویس‌های لوکال:
| سرویس | آدرس |
|---|---|
| Studio | http://localhost:54323 |
| REST API | http://127.0.0.1:54321 |
| دیتابیس | postgresql://postgres:postgres@127.0.0.1:54322/postgres |
| ایمیل تست (Inbucket) | http://localhost:54324 |

دستورات پرکاربرد:

```bash
npx supabase status          # وضعیت استک
npx supabase stop            # توقف بدون پاک کردن داده
npx supabase db diff -f name # ساخت مایگریشن از تغییرات استودیو
npx supabase db reset        # اعمال دوباره مایگریشن‌ها + seed
```

---

## ۷) استقرار (Production)

1. **Supabase خود-میزبان روی VPS** (Docker Compose رسمی supabase/docker):
   - `enable_confirmations = true`، SMTP واقعی، TLS، backup روزانه `pg_dump`.
   - اعمال `supabase/migrations` و `supabase/seed.sql` در سرور.
2. **Next.js** روی Vercel یا Node Server:
   - `NEXT_PUBLIC_SUPABASE_URL/ANON_KEY` + `SUPABASE_SERVICE_ROLE_KEY` را از سرور پر کنید.
   - `ZARINPAL_SANDBOX=false` و مرچنت‌آیدی **واقعی** از پنل زرین‌پال.
   - `NEXT_PUBLIC_SITE_URL` → دامنه اصلی (callback پرداخت باید HTTPS عمومی باشد).
3. ادمین اول را طبق بخش ۳ بسازید و کلید `ADMIN_API_TOKEN` ست کنید.

---

## ۸) ملاحظات امنیتی مهم

- `SUPABASE_SERVICE_ROLE_KEY` هرگز وارد کد کلاینت نشود؛ فقط route handlers و `lib/supabase/admin.ts`.
- RLS به‌طور پیش‌فرض deny است — هر جدول جدید باید پالیسی بگیرد.
- `mark_order_paid` و ساخت سفارش، قیمت را از دیتابیس می‌خوانند (نه کلاینت).
- برای پروداکشن، `ADMIN_API_TOKEN` ست کنید و هدر `x-admin-token` را در کلاینت‌های ادمین ارسال کنید (فعلاً اختیاری).
- محدودیت نرخ احراز هویت در `config.jsonc → auth.rate_limit`.
