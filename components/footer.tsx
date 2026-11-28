import { Globe2, MapPin, Phone } from "lucide-react";
import Link from "next/link";
import Logo from "@/components/logo";
import NewsletterForm from "@/components/newsletter-form";
import { NAV_LINKS } from "@/lib/constants";
import { BRANCHES } from "@/lib/branches";
import { getContent } from "@/lib/content";
import { faNum } from "@/lib/format";

const columns = [
  {
    title: "دسترسی سریع",
    links: NAV_LINKS,
  },
  {
    title: "حساب کاربری",
    links: [
      { href: "/login", label: "ورود" },
      { href: "/signup", label: "ثبت‌نام" },
      { href: "/account", label: "حساب کاربری" },
      { href: "/account?tab=orders", label: "پیگیری سفارش" },
    ],
  },
  {
    title: "خدمات مشتریان",
    links: [
      { href: "/faq", label: "سوالات متداول" },
      { href: "/about", label: "درباره ما" },
      { href: "/contact", label: "تماس با ما" },
    ],
  },
];

export default async function Footer() {
  const contact = await getContent("contact");

  return (
    <footer className="coffee-texture bg-coffee-950 text-cream/80">
      <div className="mx-auto grid max-w-7xl gap-10 px-4 py-14 sm:px-6 md:grid-cols-2 lg:grid-cols-5">
        <div className="lg:col-span-2" data-reveal="up">
          <Logo light />
          <p className="mt-4 max-w-sm text-sm leading-7 text-cream/60">
            قهوه‌لند با هدف دسترسی آسان شما به تازه‌ترین دانه‌های قهوه از بهترین
            مزارع دنیا متولد شد. ما هر هفته رُست می‌کنیم تا شما همیشه قهوه تازه
            بنوشید.
          </p>
          <NewsletterForm />
        </div>

        {columns.map((col) => (
          <div key={col.title} data-reveal="up">
            <h3 className="mb-4 text-sm font-bold text-cream">{col.title}</h3>
            <ul className="space-y-2.5">
              {col.links.map((link) => (
                <li key={link.href}>
                  <Link
                    href={link.href}
                    className="text-sm text-cream/60 transition hover:text-gold-300"
                  >
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>
        ))}
      </div>

      <div className="border-t border-cream/10">
        <div className="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-4 px-4 py-5 text-xs text-cream/50 sm:px-6">
          <div className="flex flex-wrap items-center gap-5">
            <a
              href={`tel:+98${contact.phone.replace(/^0/, "").replace(/\D/g, "")}`}
              className="flex items-center gap-1.5 transition hover:text-gold-300"
            >
              <Phone className="h-3.5 w-3.5" />
              {contact.phoneDisplay}
            </a>
            <a
              href={contact.website}
              target="_blank"
              rel="noopener noreferrer"
              dir="ltr"
              className="flex items-center gap-1.5 transition hover:text-gold-300"
            >
              <Globe2 className="h-3.5 w-3.5" />
              {contact.websiteDisplay}
            </a>
            <Link
              href="/contact#branches"
              className="flex items-center gap-1.5 transition hover:text-gold-300"
            >
              <MapPin className="h-3.5 w-3.5" />
              {faNum(BRANCHES.length)} شعبه حضوری
            </Link>
          </div>
          <p>© ۱۴۰۵ قهوه‌لند — تمامی حقوق محفوظ است.</p>
        </div>
      </div>
    </footer>
  );
}
