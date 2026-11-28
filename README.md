# قهوه‌لند ☕ — فروشگاه اینترنتی دانه قهوه

فروشگاه فارسی (RTL) فروش دانه قهوه با **Next.js 16 (App Router) + Supabase خود-میزبان + درگاه زرین‌پال (Sandbox)**.

## امکانات

- لندینگ: هیرو + اسلاید پرفروش‌ها، کاروسل تازه‌رسیده‌ها، دسته‌بندی‌ها
- صفحه محصولات با جستجوی فارسی، فیلتر و صفحه‌بندی
- صفحه تک‌محصول: گالری، انتخاب وزن و رُست، دیدگاه‌ها، محصولات مشابه
- سبد خرید (Zustand + localStorage + مرج با دیتابیس پس از ورود)
- تسویه حساب + پرداخت زرین‌پال Sandbox + صفحه نتیجه پرداخت
- ورود / ثبت‌نام / بازیابی رمز (Supabase Auth) و حساب کاربری با تاریخچه سفارش
- پنل مدیریت: داشبورد، CRUD محصولات با آپلود تصویر، مدیریت وضعیت سفارش‌ها
- فارسی کامل: فونت وزیرمتن، تاریخ شمسی، اعداد فارسی، قیمت به تومان

## اجرا

```bash
npm install

# بک‌اند: ابتدا Docker Desktop را اجرا کنید
npx supabase start        # استک Postgres/Auth/Storage
npx supabase db reset     # مایگریشن + سید (۱۲ محصول نمونه)

# کلیدهای چاپ‌شده را در .env.local کپی کنید (از .env.example الگو بگیرید)

npm run dev               # http://localhost:3000
```

> مستندات کامل بک‌اند: [`backend.md`](./backend.md)

## صفحات

`/` لندینگ · `/products` · `/products/[slug]` · `/cart` · `/checkout` · `/payment/result` · `/login` · `/signup` · `/forgot-password` · `/account` · `/admin` · `/about` · `/contact` · `/faq`

## مدیریت ادمین

بعد از ثبت‌نام اولین کاربر، در SQL Editor استودیو:

```sql
update public.profiles set is_admin = true where id = '<user-id>';
```

## دستورات

```bash
npm run lint && npm run build   # بررسی نهایی
npx supabase stop               # توقف استک
npx supabase db diff -f name    # مایگریشن از تغییرات استودیو
```

## Deploy on Vercel

The easiest way to deploy your Next.js app is to use the [Vercel Platform](https://vercel.com/new?utm_medium=default-template&filter=next.js&utm_source=create-next-app&utm_campaign=create-next-app-readme) from the creators of Next.js.

Check out our [Next.js deployment documentation](https://nextjs.org/docs/app/building-your-application/deploying) for more details.
