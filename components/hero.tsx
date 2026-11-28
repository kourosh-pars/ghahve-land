import Link from "next/link";
import { ArrowLeft, Leaf } from "lucide-react";
import { buttonClasses } from "@/components/ui";
import TopSellersCard from "@/components/top-sellers-card";
import HeroVideo from "@/components/hero-video";
import type { HeroContent } from "@/lib/content-defaults";
import type { Product } from "@/lib/types";

export default function Hero({
  topSellers,
  content,
}: {
  topSellers: Product[];
  content: HeroContent;
}) {
  return (
    <section className="relative isolate overflow-hidden bg-coffee-950">
      {/* Full-bleed background video with readability scrims */}
      <div className="absolute inset-0 -z-10">
        <HeroVideo />
        <div className="absolute inset-0 bg-coffee-950/30" />
        <div className="absolute inset-0 bg-linear-to-b from-coffee-950/75 via-coffee-950/35 to-coffee-950/80" />
        <div className="absolute inset-0 bg-linear-to-l from-coffee-950/65 via-transparent to-coffee-950/30" />
      </div>

      <div className="mx-auto grid max-w-7xl gap-6 px-4 py-10 sm:px-6 lg:grid-cols-3 lg:py-14">
        {/* Glassmorphism content card */}
        <div className="relative overflow-hidden rounded-[2rem] border border-white/25 bg-white/05 shadow-[inset_0_1px_0_rgba(255,255,255,0.35),0_30px_60px_-25px_rgba(15,8,3,0.75)] ring-1 ring-white/10 ring-inset backdrop-blur-md lg:col-span-2">
          <div
            aria-hidden
            className="pointer-events-none absolute inset-0 bg-linear-to-br from-white/25 via-white/5 to-transparent"
          />
          <div className="relative z-10 flex min-h-[420px] flex-col justify-end p-7 text-cream drop-shadow-[0_2px_12px_rgba(20,10,4,0.45)] sm:justify-center sm:p-12 lg:min-h-[480px]">
            <span className="mb-4 inline-flex w-fit animate-fade-up items-center gap-1.5 rounded-full border border-gold-500/40 bg-gold-500/15 px-3 py-1 text-xs font-medium text-gold-300 backdrop-blur-sm">
              <Leaf className="h-3.5 w-3.5" />
              {content.badge}
            </span>
            <h1 className="max-w-xl animate-fade-up text-3xl font-black leading-[1.35] [animation-delay:90ms] sm:text-4xl lg:text-5xl">
              {content.titleLine1}
              <br />
              <span className="text-gold-300">{content.titleLine2}</span>
            </h1>
            <p className="mt-4 max-w-md animate-fade-up text-sm leading-7 text-cream/75 [animation-delay:170ms] sm:text-base">
              {content.description}
            </p>
            <div className="mt-8 flex animate-fade-up flex-wrap items-center gap-3 [animation-delay:250ms]">
              <Link
                href={content.primaryHref || "/products"}
                className={buttonClasses("gold", "lg")}
              >
                {content.primaryLabel}
                <ArrowLeft className="h-4.5 w-4.5" />
              </Link>
              <Link
                href={content.secondaryHref || "/about"}
                className={buttonClasses(
                  "ghost",
                  "lg",
                  "border border-cream/25 text-cream hover:bg-white/10",
                )}
              >
                {content.secondaryLabel}
              </Link>
            </div>
            {content.stats.length > 0 && (
              <div className="mt-10 flex animate-fade-up flex-wrap items-center gap-8 text-cream/80 [animation-delay:330ms]">
                {content.stats.map((stat, index) => (
                  <span
                    key={`${stat.label}-${index}`}
                    className="flex items-center gap-8"
                  >
                    {index > 0 && <span className="h-8 w-px bg-cream/20" />}
                    <Stat value={stat.value} label={stat.label} />
                  </span>
                ))}
              </div>
            )}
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
