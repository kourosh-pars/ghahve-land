import type { Metadata } from "next";
import {
  Clock,
  Globe2,
  Mail,
  MapPin,
  MessageCircle,
  Navigation,
  Phone,
  Store,
} from "lucide-react";
import ContactForm from "@/components/contact-form";
import { BRANCHES, mapUrl } from "@/lib/branches";
import { getContent } from "@/lib/content";
import { faNum } from "@/lib/format";

export const metadata: Metadata = {
  title: "تماس با ما",
  description:
    "تلفن، وب‌سایت و آدرس شعبه‌های حضوری قهوه‌لند — قهوه روز سرزمینش بخر!",
};

const faNumber = (phone: string) =>
  phone.replace(/\d/g, (d) => "۰۱۲۳۴۵۶۷۸۹"[Number(d)]);

export default async function ContactPage() {
  const content = await getContent("contact");

  const cards = [
    {
      icon: Phone,
      title: "تلفن سفارش و پشتیبانی",
      value: content.phoneDisplay,
      href: `tel:+98${content.phone.replace(/^0/, "").replace(/\D/g, "").slice(0, 10)}`,
      ltr: true,
    },
    {
      icon: Globe2,
      title: "وب‌سایت",
      value: content.websiteDisplay,
      href: content.website,
      ltr: true,
      external: true,
    },
    {
      icon: Mail,
      title: "ایمیل",
      value: content.email,
      href: `mailto:${content.email}`,
      ltr: true,
    },
    {
      icon: Clock,
      title: "ساعات پاسخگویی",
      value: content.hours,
      ltr: false,
    },
  ];

  return (
    <div className="mx-auto max-w-6xl px-4 py-12 sm:px-6">
      <div className="mb-10 text-center">
        <h1 className="text-3xl font-black text-coffee-950">{content.title}</h1>
        <p className="mt-3 whitespace-pre-line text-sm text-coffee-500">
          {content.subtitle}
        </p>
        <p className="mt-2 text-xs font-medium text-gold-500">
          {content.slogan}
        </p>
      </div>

      <div className="grid gap-8 lg:grid-cols-[380px_1fr]">
        <div className="space-y-4">
          {cards.map((item) => {
            const body = (
              <>
                <span className="grid h-12 w-12 shrink-0 place-items-center rounded-2xl bg-gold-100 text-coffee-800">
                  <item.icon className="h-6 w-6" />
                </span>
                <div className="min-w-0">
                  <p className="text-xs text-coffee-400">{item.title}</p>
                  <p
                    className="mt-0.5 truncate text-sm font-bold text-coffee-900"
                    dir={item.ltr ? "ltr" : "rtl"}
                  >
                    {item.value}
                  </p>
                </div>
              </>
            );

            return item.href ? (
              <a
                key={item.title}
                href={item.href}
                target={item.external ? "_blank" : undefined}
                rel={item.external ? "noopener noreferrer" : undefined}
                data-reveal="up"
                className="flex items-center gap-4 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card transition hover:border-gold-300 hover:shadow-float"
              >
                {body}
              </a>
            ) : (
              <div
                key={item.title}
                data-reveal="up"
                className="flex items-center gap-4 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card"
              >
                {body}
              </div>
            );
          })}

          <div className="rounded-3xl border border-coffee-100 bg-cream p-5 text-xs leading-6 text-coffee-600">
            <p className="mb-1 flex items-center gap-1.5 font-bold text-coffee-900">
              <Store className="h-4 w-4 text-gold-500" />
              {faNum(BRANCHES.length)} شعبه حضوری
            </p>
            نزدیک‌ترین شعبه را از فهرست پایین صفحه انتخاب کنید و برای هماهنگی
            زنگ بزنید.
          </div>
        </div>

        <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card sm:p-8">
          <h2 className="mb-6 text-lg font-extrabold text-coffee-950">
            {content.formTitle}
          </h2>
          <ContactForm />
        </div>
      </div>

      {/* Branches */}
      <section id="branches" className="mt-14 scroll-mt-24">
        <div className="mb-6 flex flex-wrap items-end justify-between gap-2">
          <div>
            <h2 className="flex items-center gap-2 text-xl font-extrabold text-coffee-950">
              <MapPin className="h-5 w-5 text-gold-500" />
              {content.branchesTitle}
            </h2>
            <p className="mt-1 text-sm text-coffee-500">
              {content.branchesSubtitle}
            </p>
          </div>
        </div>

        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {BRANCHES.map((branch) => (
            <article
              key={branch.phone}
              data-reveal="up"
              className="flex flex-col gap-3 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card transition hover:-translate-y-0.5 hover:border-gold-300 hover:shadow-float"
            >
              <div className="flex items-start justify-between gap-2">
                <h3 className="text-sm font-extrabold text-coffee-950">
                  {branch.name}
                </h3>
                <span className="grid h-9 w-9 shrink-0 place-items-center rounded-xl bg-cream-dark text-coffee-700">
                  <MapPin className="h-4 w-4" />
                </span>
              </div>

              <p className="min-h-10 text-xs leading-6 text-coffee-600">
                {branch.address}
              </p>

              <div className="mt-auto flex items-center justify-between gap-2 border-t border-coffee-100 pt-3">
                <a
                  href={`tel:+98${branch.phone.slice(1)}`}
                  dir="ltr"
                  className="flex items-center gap-1.5 font-mono text-xs font-bold text-coffee-800 transition hover:text-coffee-600"
                >
                  <Phone className="h-3.5 w-3.5 text-gold-500" />
                  {faNumber(branch.phone)}
                </a>
                <a
                  href={mapUrl(branch.address)}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1 rounded-xl border border-coffee-200 px-2.5 py-1.5 text-[11px] font-bold text-coffee-700 transition hover:bg-coffee-50"
                >
                  <Navigation className="h-3.5 w-3.5" />
                  مسیریابی
                </a>
              </div>
            </article>
          ))}
        </div>

        <p className="mt-6 flex items-center justify-center gap-1.5 text-center text-[11px] text-coffee-400">
          <MessageCircle className="h-3.5 w-3.5" />
          برای سفارش تلفنی یا هماهنگی با هر شعبه، همان شماره را تماس بگیرید.
        </p>
      </section>
    </div>
  );
}
