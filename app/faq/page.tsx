import type { Metadata } from "next";
import FaqAccordion from "@/components/faq-accordion";
import { getContent } from "@/lib/content";

export const metadata: Metadata = {
  title: "سوالات متداول",
  description: "پاسخ سوالات پرتکرار درباره خرید قهوه از قهوه‌لند",
};

export default async function FaqPage() {
  const content = await getContent("faq");

  return (
    <div className="mx-auto max-w-3xl px-4 py-12 sm:px-6">
      <div className="mb-10 text-center">
        <h1 className="text-3xl font-black text-coffee-950">{content.title}</h1>
        <p className="mt-3 whitespace-pre-line text-sm text-coffee-500">
          {content.subtitle}
        </p>
      </div>
      <FaqAccordion items={content.items} />
    </div>
  );
}
