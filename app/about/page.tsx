import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { Coffee, Globe2, Leaf, Users } from "lucide-react";
import { buttonClasses } from "@/components/ui";

export const metadata: Metadata = {
  title: "درباره ما",
  description: "داستان قهوه‌لند؛ از مزرعه تا فنجان شما",
};

const values = [
  {
    icon: Leaf,
    title: "تازگی بی‌چون‌وچرا",
    desc: "رُست هفتگی در حجم کم تا هر بسته در اوج عطر و طعم به دست شما برسد.",
  },
  {
    icon: Globe2,
    title: "تأمین مستقیم",
    desc: "خرید مستقیم دانه سبز از مزارع اتیوپی، کلمبیا، کنیا و سوماترا.",
  },
  {
    icon: Coffee,
    title: "رُست تخصصی",
    desc: "پروفایل رُست اختصاصی برای هر خاستگاه با تجهیزات دقیق.",
  },
  {
    icon: Users,
    title: "جامعه قهوه‌دوستان",
    desc: "آموزش، محتوا و رویداد برای علاقه‌مندان جدی قهوه.",
  },
];

export default function AboutPage() {
  return (
    <div className="mx-auto max-w-7xl px-4 py-12 sm:px-6">
      {/* Hero */}
      <section className="grid overflow-hidden rounded-[2rem] border border-coffee-100 bg-white shadow-card lg:grid-cols-2">
        <div className="flex flex-col justify-center p-8 sm:p-14">
          <span className="mb-3 text-xs font-bold text-gold-500">
            درباره قهوه‌لند
          </span>
          <h1 className="text-3xl font-black leading-relaxed text-coffee-950 sm:text-4xl">
            یک فنجان خوب،
            <br />
            یک دنیا دقت
          </h1>
          <p className="mt-5 text-sm leading-8 text-coffee-600">
            قهوه‌لند در سال ۱۳۹۸ با یک دستگاه رُست کوچک و یک رؤیای بزرگ شروع شد:
            رساندن قهوه‌ی واقعاً تازه به دست ایرانی‌ها. امروز با همکاری مستقیم
            با مزارع منتخب و تیم رُست حرفه‌ای، هر هفته دانه‌های تازه برشته
            می‌کنیم و در کمتر از ۴۸ ساعت به سراسر کشور ارسال می‌کنیم.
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
      <section className="mt-14">
        <h2 className="mb-8 text-2xl font-black text-coffee-950">
          چرا قهوه‌لند؟
        </h2>
        <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-4">
          {values.map((v) => (
            <div
              key={v.title}
              className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card"
            >
              <span className="mb-4 grid h-12 w-12 place-items-center rounded-2xl bg-gold-100 text-coffee-800">
                <v.icon className="h-6 w-6" />
              </span>
              <h3 className="text-sm font-extrabold text-coffee-950">
                {v.title}
              </h3>
              <p className="mt-2 text-xs leading-6 text-coffee-500">{v.desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Numbers */}
      <section className="coffee-texture mt-14 rounded-[2rem] bg-coffee-950 p-8 text-cream sm:p-14">
        <div className="grid gap-8 text-center sm:grid-cols-3">
          <Stat value="+۵" label="سال تجربه رُست" />
          <Stat value="+۱۲" label="خاستگاه قهوه" />
          <Stat value="+۲۰هزار" label="فنجان رضایت" />
        </div>
      </section>

      <section className="mt-14 pb-8 text-center">
        <h2 className="text-2xl font-black text-coffee-950">
          آماده‌اید قهوه تازه را تجربه کنید؟
        </h2>
        <p className="mt-3 text-sm text-coffee-500">
          دانه‌های این هفته تازه از رُست بیرون آمده‌اند.
        </p>
        <Link href="/products" className={buttonClasses("dark", "lg", "mt-6")}>
          شروع خرید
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
