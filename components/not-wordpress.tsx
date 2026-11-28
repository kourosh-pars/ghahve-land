import Link from "next/link";
import {
  Coffee,
  Code2,
  Globe,
  Link2,
  Lock,
  Rocket,
  Server,
  Sparkles,
  Zap,
} from "lucide-react";
import { buttonClasses } from "@/components/ui";
import { DEVELOPER } from "@/lib/constants";

const STACK = [
  "Next.js 16 · App Router",
  "React Server Components",
  "TypeScript",
  "Tailwind CSS v4",
  "Supabase · PostgreSQL + Auth + Storage",
  "زرین‌پال",
  "فونت وزیرمتن",
  "تقویم جلالی",
];

const REASONS = [
  {
    icon: Zap,
    title: "سریع، چون سبک است",
    text: "صفحه‌ها با Server Components روی سرور رندر می‌شوند و فقط بخش‌های تعاملی به مرورگر می‌روند؛ خبری از ده‌ها پلاگین و اسکریپت اضافه نیست.",
  },
  {
    icon: Lock,
    title: "امن، به‌صورت پیش‌فرض",
    text: "احراز هویت با Supabase و کنترل دسترسی در سطح سطر (RLS) در خودِ دیتابیس؛ نه کوکی دستی و نه جدول یوزر در قالبی که هر افزونه‌ای بخواند.",
  },
  {
    icon: Server,
    title: "روی لبه‌ی تکنولوژی",
    text: "می‌شود بدون تغییر کد روی محیط‌های Edge اجرا شود؛ SEO کامل با متادیتای فارسی، sitemap و robots.",
  },
];

export default function NotWordPress({ path }: { path: string }) {
  return (
    <div className="mx-auto max-w-4xl px-4 py-14 sm:px-6">
      {/* Hero */}
      <div className="text-center">
        <span className="inline-flex items-center gap-1.5 rounded-full border border-gold-500/40 bg-gold-100/60 px-3 py-1 text-[11px] font-bold text-coffee-800">
          <Sparkles className="h-3.5 w-3.5" />
          EASTER EGG · ۲۰۰ OK
        </span>
        <h1 className="mt-5 text-3xl font-black leading-tight text-coffee-950 sm:text-4xl">
          اینجا وردپرس نیست 😄
        </h1>
        <p className="mx-auto mt-4 max-w-2xl text-sm leading-8 text-coffee-600">
          مسیر{" "}
          <code
            dir="ltr"
            className="rounded-md bg-coffee-100 px-1.5 py-0.5 font-mono text-xs text-coffee-800"
          >
            {path}
          </code>{" "}
          باز شد، اما نه برای اینکه فایل تنظیمات یا پنل مدیریت وردپرس را ببینی.
          قهوه‌لند با <b className="text-coffee-900">Next.js</b> و{" "}
          <b className="text-coffee-900">Supabase</b> ساخته شده — نه وردپرس، نه
          ووکامرس و نه هیچ پلاگینی. فنجان‌ات را بردار و ادامه بده ☕
        </p>
      </div>

      {/* Fake terminal */}
      <div className="mt-10 overflow-hidden rounded-3xl border border-coffee-800 bg-coffee-950 shadow-float">
        <div className="flex items-center gap-1.5 border-b border-white/10 px-4 py-2.5">
          <span className="h-2.5 w-2.5 rounded-full bg-red-400/80" />
          <span className="h-2.5 w-2.5 rounded-full bg-amber-300/80" />
          <span className="h-2.5 w-2.5 rounded-full bg-emerald-400/80" />
          <span className="ms-2 font-mono text-[10px] text-cream/40">
            ghahveland — bash
          </span>
        </div>
        <pre
          dir="ltr"
          className="overflow-x-auto p-5 font-mono text-[11px] leading-6 text-cream/85 sm:text-xs"
        >{`$ curl -I https://ghahveland.ir/wp-config.php
HTTP/2 200
x-powered-by : Next.js 16 (App Router)
content-type : text/html; charset=utf-8
cache        : server components · streamed

$ cat wp-config.php
# define('DB_NAME', 'wordpress');
→ bash: wp-config.php: No such file or directory

$ echo "Next.js + Supabase. No plugins were harmed." ☕`}</pre>
      </div>

      {/* Stack */}
      <div className="mt-10 grid gap-3 sm:grid-cols-2">
        {REASONS.map((reason) => (
          <div
            key={reason.title}
            className="rounded-3xl border border-coffee-100 bg-white p-5 shadow-card"
          >
            <span className="grid h-10 w-10 place-items-center rounded-2xl bg-gold-100 text-coffee-800">
              <reason.icon className="h-5 w-5" />
            </span>
            <h2 className="mt-3 text-sm font-extrabold text-coffee-950">
              {reason.title}
            </h2>
            <p className="mt-1.5 text-xs leading-6 text-coffee-500">
              {reason.text}
            </p>
          </div>
        ))}
        <div className="rounded-3xl border border-coffee-100 bg-cream p-5 shadow-card">
          <span className="grid h-10 w-10 place-items-center rounded-2xl bg-coffee-950 text-gold-300">
            <Rocket className="h-5 w-5" />
          </span>
          <h2 className="mt-3 text-sm font-extrabold text-coffee-950">
            پشته‌ی فنی
          </h2>
          <div className="mt-2 flex flex-wrap gap-1.5">
            {STACK.map((item) => (
              <span
                key={item}
                className="rounded-full bg-white px-2.5 py-1 text-[10px] font-medium text-coffee-600 shadow-sm"
              >
                {item}
              </span>
            ))}
          </div>
        </div>
      </div>

      {/* Developer */}
      <div className="mt-10 overflow-hidden rounded-3xl border border-coffee-100 bg-white shadow-card">
        <div className="flex flex-wrap items-center gap-4 border-b border-coffee-100 bg-cream/60 p-6">
          <span className="grid h-14 w-14 place-items-center rounded-2xl bg-coffee-950 text-xl font-black text-gold-300">
            {DEVELOPER.name.slice(0, 2).toUpperCase()}
          </span>
          <div className="min-w-0">
            <p className="text-[11px] text-coffee-400">
              طراحی و توسعه‌ی این فروشگاه
            </p>
            <p className="text-base font-extrabold text-coffee-950">
              {DEVELOPER.name}
              <span className="ms-1.5 text-xs font-medium text-coffee-500">
                ({DEVELOPER.nameFa})
              </span>
            </p>
            <p className="mt-0.5 text-[11px] text-coffee-500">
              {DEVELOPER.role} · {DEVELOPER.organization} (
              {DEVELOPER.organizationFa})
            </p>
          </div>
        </div>
        <div className="flex flex-wrap gap-2 p-4">
          <a
            href={DEVELOPER.website}
            target="_blank"
            rel="noopener noreferrer"
            className={buttonClasses("dark", "sm")}
          >
            <Globe className="h-4 w-4" />
            وب‌سایت
          </a>
          <a
            href={DEVELOPER.linkedin}
            target="_blank"
            rel="noopener noreferrer"
            className={buttonClasses("outline", "sm")}
          >
            <Link2 className="h-4 w-4" />
            LinkedIn
          </a>
          <a
            href={DEVELOPER.github}
            target="_blank"
            rel="noopener noreferrer"
            className={buttonClasses("outline", "sm")}
          >
            <Code2 className="h-4 w-4" />
            GitHub
          </a>
        </div>
      </div>

      <div className="mt-8 flex flex-wrap items-center justify-center gap-3">
        <Link href="/products" className={buttonClasses("gold", "lg")}>
          <Coffee className="h-4.5 w-4.5" />
          برو یه قهوه بخر
        </Link>
        <Link
          href="/"
          className={buttonClasses(
            "ghost",
            "lg",
            "border border-coffee-200 bg-white",
          )}
        >
          بازگشت به فروشگاه
        </Link>
      </div>
    </div>
  );
}
