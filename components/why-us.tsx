import { Award, FlaskConical, ShieldCheck, Truck } from "lucide-react";

const items = [
  {
    key: "top-tier",
    label: "قهوه تاپ‌تیر",
    en: "Top Tier Coffee",
    desc: "دانه‌های اسپشیالیتی با نمره کیفی ۸۰ به بالا و رُست تازه",
    accent: "from-coffee-800 to-coffee-950",
    icon: Award,
  },
  {
    key: "blends",
    label: "میکس‌های ویژه",
    en: "Special Blends",
    desc: "ترکیب‌های اختصاصی قهوه‌لند، دقیقاً برای ذائقه ایرانی",
    accent: "from-gold-500 to-amber-600",
    icon: FlaskConical,
  },
  {
    key: "enamad",
    label: "اینماد",
    en: "eNamad Certified",
    desc: "نماد اعتماد الکترونیکی؛ خرید امن با ضمانت بازگشت وجه",
    accent: "from-emerald-600 to-emerald-800",
    icon: ShieldCheck,
  },
  {
    key: "delivery",
    label: "ارسال تازه",
    en: "Fresh Delivery",
    desc: "بسته‌بندی یک‌طرفه با شیر یک‌طرفه و ارسال ۲۴ ساعته",
    accent: "from-coffee-600 to-coffee-800",
    icon: Truck,
  },
];

export default function WhyUs() {
  return (
    <section className="border-b border-coffee-100 bg-cream">
      <div className="mx-auto max-w-7xl px-4 py-8 sm:px-6">
        <div className="mb-6 flex flex-wrap items-end justify-between gap-2">
          <div>
            <h2 className="text-lg font-extrabold text-coffee-950">
              چرا قهوه‌لند؟
            </h2>
            <p className="mt-1 text-xs text-coffee-500">
              نشان‌هایی که خیال‌تان را راحت می‌کنند
            </p>
          </div>
          <span className="text-[11px] text-coffee-400">
            تضمین کیفیت و اصالت کالا
          </span>
        </div>

        <div className="grid grid-cols-2 gap-3 sm:gap-4 lg:grid-cols-4">
          {items.map((item) => (
            <div
              key={item.key}
              data-reveal="up"
              className="flex flex-col items-start gap-2.5 rounded-2xl border border-coffee-100 bg-white p-3.5 shadow-card transition hover:-translate-y-0.5 hover:shadow-float sm:flex-row sm:items-center sm:gap-3 sm:p-4"
            >
              <span
                className={`grid h-11 w-11 shrink-0 place-items-center rounded-2xl bg-linear-to-br ${item.accent} text-white shadow-inner sm:h-14 sm:w-14`}
              >
                <item.icon className="h-5.5 w-5.5 sm:h-7 sm:w-7" />
              </span>
              <div className="min-w-0">
                <p className="text-[13px] font-extrabold leading-5 text-coffee-950 sm:text-sm">
                  {item.label}
                </p>
                <p className="text-[9px] font-medium tracking-wide text-gold-500 sm:text-[10px]">
                  {item.en}
                </p>
                <p className="mt-1 text-[11px] leading-5 text-coffee-500">
                  {item.desc}
                </p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
