import Image from "next/image";
import Link from "next/link";
import { ArrowLeft, Coffee } from "lucide-react";
import { buttonClasses } from "@/components/ui";

export default function AboutTeaser() {
  return (
    <section className="mx-auto max-w-7xl px-4 py-14 sm:px-6">
      <div
        data-reveal="zoom"
        className="grid overflow-hidden rounded-[2rem] border border-coffee-100 bg-white shadow-card lg:grid-cols-2"
      >
        <div className="relative min-h-72">
          <Image
            src="/images/p2.svg"
            alt="دانه قهوه در دست"
            fill
            sizes="(max-width: 1024px) 100vw, 50vw"
            className="object-cover"
          />
        </div>
        <div className="flex flex-col justify-center p-8 sm:p-12">
          <span className="mb-3 inline-flex w-fit items-center gap-2 text-xs font-bold text-gold-500">
            <Coffee className="h-4 w-4" />
            داستان قهوه‌لند
          </span>
          <h2 className="text-2xl font-black leading-relaxed text-coffee-950 sm:text-3xl">
            ما به قهوه، مثل یک هنر نگاه می‌کنیم
          </h2>
          <p className="mt-4 text-sm leading-7 text-coffee-600">
            از انتخاب مستقیم مزارع در اتیوپی، کلمبیا و کنیا تا رُست دقیق با
            پروفایل‌های اختصاصی — هر بسته قهوه‌لند نتیجه یک سفر کامل است. ما
            دانه سبز را وارد می‌کنیم و تازه رُست‌شده به دست شما می‌رسانیم.
          </p>
          <ul className="mt-5 space-y-2 text-sm text-coffee-700">
            <li className="flex items-center gap-2">
              <span className="h-1.5 w-1.5 rounded-full bg-gold-500" />
              ارتباط مستقیم با ۱۴ مزرعه منتخب
            </li>
            <li className="flex items-center gap-2">
              <span className="h-1.5 w-1.5 rounded-full bg-gold-500" />
              رُست‌های اختصاصی روشن تا تیره
            </li>
            <li className="flex items-center gap-2">
              <span className="h-1.5 w-1.5 rounded-full bg-gold-500" />
              بسته‌بندی با دریچه یک‌طرفه برای حفظ تازگی
            </li>
          </ul>
          <div className="mt-7">
            <Link href="/about" className={buttonClasses("dark", "md")}>
              بیشتر بدانید
              <ArrowLeft className="h-4 w-4" />
            </Link>
          </div>
        </div>
      </div>
    </section>
  );
}
