import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { Coffee, Globe2, Leaf, Users } from "lucide-react";
import { buttonClasses } from "@/components/ui";
import { getContent } from "@/lib/content";

export const metadata: Metadata = {
  title: "درباره ما",
  description: "داستان قهوه‌لند؛ از مزرعه تا فنجان شما",
};

const VALUE_ICONS = [Leaf, Globe2, Coffee, Users];

export default async function AboutPage() {
  const content = await getContent("about");

  return (
    <div className="mx-auto max-w-7xl px-4 py-12 sm:px-6">
      {/* Hero */}
      <section
        data-reveal="zoom"
        className="grid overflow-hidden rounded-[2rem] border border-coffee-100 bg-white shadow-card lg:grid-cols-2"
      >
        <div className="flex flex-col justify-center p-8 sm:p-14">
          <span className="mb-3 text-xs font-bold text-gold-500">
            {content.badge}
          </span>
          <h1 className="text-3xl font-black leading-relaxed text-coffee-950 sm:text-4xl">
            {content.titleLine1}
            <br />
            {content.titleLine2}
          </h1>
          <p className="mt-5 whitespace-pre-line text-sm leading-8 text-coffee-600">
            {content.intro}
          </p>
        </div>
        <div className="relative min-h-80">
          <Image
            src="/images/p4.svg"
            alt="دانه قهوه"
            fill
            sizes="(max-width: 1024px) 100vw, 50vw"
            className="object-cover"
          />
        </div>
      </section>

      {/* Values */}
      {content.values.length > 0 && (
        <section className="mt-14">
          <h2 className="mb-8 text-2xl font-black text-coffee-950">
            {content.valuesTitle}
          </h2>
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
            {content.values.map((v, index) => {
              const Icon = VALUE_ICONS[index % VALUE_ICONS.length];
              return (
                <div
                  key={`${v.title}-${index}`}
                  data-reveal="up"
                  className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card transition hover:-translate-y-1 hover:border-gold-300 hover:shadow-float"
                >
                  <span className="mb-4 grid h-12 w-12 place-items-center rounded-2xl bg-gold-100 text-coffee-800">
                    <Icon className="h-6 w-6" />
                  </span>
                  <h3 className="text-sm font-extrabold text-coffee-950">
                    {v.title}
                  </h3>
                  <p className="mt-2 text-xs leading-6 text-coffee-500">
                    {v.desc}
                  </p>
                </div>
              );
            })}
          </div>
        </section>
      )}

      {/* Numbers */}
      {content.stats.length > 0 && (
        <section
          className="coffee-texture mt-14 rounded-[2rem] bg-coffee-950 p-8 text-cream sm:p-14"
          data-reveal="zoom"
        >
          <div className="grid gap-8 text-center sm:grid-cols-3">
            {content.stats.map((stat, index) => (
              <Stat
                key={`${stat.label}-${index}`}
                value={stat.value}
                label={stat.label}
              />
            ))}
          </div>
        </section>
      )}

      <section className="mt-14 pb-8 text-center" data-reveal="up">
        <h2 className="text-2xl font-black text-coffee-950">
          {content.ctaTitle}
        </h2>
        <p className="mt-3 whitespace-pre-line text-sm text-coffee-500">
          {content.ctaText}
        </p>
        <Link
          href={content.ctaHref || "/products"}
          className={buttonClasses("dark", "lg", "mt-6")}
        >
          {content.ctaLabel}
        </Link>
      </section>
    </div>
  );
}

function Stat({ value, label }: { value: string; label: string }) {
  return (
    <div>
      <p className="text-3xl font-black text-gold-300">{value}</p>
      <p className="mt-1 text-sm text-cream/60">{label}</p>
    </div>
  );
}
