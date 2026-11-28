import Image from "next/image";
import Link from "next/link";
import { ArrowLeft, Leaf } from "lucide-react";
import { buttonClasses } from "@/components/ui";
import TopSellersCard from "@/components/top-sellers-card";
import type { Product } from "@/lib/types";

export default function Hero({ topSellers }: { topSellers: Product[] }) {
  return (
    <section className="relative overflow-hidden bg-coffee-950">
      <div className="mx-auto grid max-w-7xl gap-6 px-4 py-10 sm:px-6 lg:grid-cols-3 lg:py-14">
        {/* Banner */}
        <div className="relative overflow-hidden rounded-[2rem] shadow-float lg:col-span-2">
          <div className="absolute inset-0">
            <Image
              src="/images/hero.svg"
              alt="دانه‌های قهوه"
              fill
              priority
              sizes="(max-width: 1024px) 100vw, 66vw"
              className="object-cover"
            />
            <div className="absolute inset-0 bg-gradient-to-t from-coffee-950/90 via-coffee-950/40 to-coffee-950/10 sm:bg-gradient-to-l sm:from-coffee-950/90 sm:via-coffee-950/50 sm:to-transparent" />
          </div>
          <div className="relative z-10 flex min-h-[420px] flex-col justify-end p-7 text-cream sm:justify-center sm:p-12 lg:min-h-[480px]">
            <span className="mb-4 inline-flex w-fit items-center gap-1.5 rounded-full border border-gold-500/40 bg-gold-500/10 px-3 py-1 text-xs font-medium text-gold-300">
              <Leaf className="h-3.5 w-3.5" />
              رُست هفتگی · تازگی تضمینی
            </span>
            <h1 className="max-w-xl text-3xl font-black leading-[1.35] sm:text-4xl lg:text-5xl">
              دانه قهوه تازه،
              <br />
              <span className="text-gold-300">از مزرعه تا فنجان شما</span>
            </h1>
            <p className="mt-4 max-w-md text-sm leading-7 text-cream/75 sm:text-base">
              بهترین دانه‌های قهوه عربیکا و روبوستا از مزارع منتخب دنیا؛
              برشته‌شده در ایران و ارسال‌شده با عطر و طعم تازه به درِ خانه شما.
            </p>
            <div className="mt-8 flex flex-wrap items-center gap-3">
              <Link href="/products" className={buttonClasses("gold", "lg")}>
                مشاهده محصولات
                <ArrowLeft className="h-4.5 w-4.5" />
              </Link>
              <Link
                href="/about"
                className={buttonClasses(
                  "ghost",
                  "lg",
                  "border border-cream/25 text-cream hover:bg-white/10",
                )}
              >
                داستان ما
              </Link>
            </div>
            <div className="mt-10 flex items-center gap-8 text-cream/80">
              <Stat value="+۱۲" label="نوع دانه قهوه" />
              <span className="h-8 w-px bg-cream/20" />
              <Stat value="+۵۰" label="توزیع‌کننده همکار" />
              <span className="h-8 w-px bg-cream/20" />
              <Stat value="۴.۹" label="امتیاز مشتریان" />
            </div>
          </div>
        </div>

        {/* Top sellers slide card */}
        <TopSellersCard products={topSellers} />
      </div>
    </section>
  );
}

function Stat({ value, label }: { value: string; label: string }) {
  return (
    <div className="flex flex-col">
      <span className="text-lg font-black text-gold-300">{value}</span>
      <span className="text-xs text-cream/60">{label}</span>
    </div>
  );
}
