import { BadgeCheck, Headset, ShieldCheck, Truck } from "lucide-react";

const items = [
  {
    icon: Truck,
    title: "ارسال سریع",
    desc: "تحویل ۱ تا ۳ روز کاری در سراسر کشور",
  },
  {
    icon: BadgeCheck,
    title: "تازگی تضمینی",
    desc: "رُست هفتگی و بسته‌بندی بلافاصله پس از آن",
  },
  {
    icon: ShieldCheck,
    title: "پرداخت امن",
    desc: "درگاه پرداخت زرین‌پال با نماد اعتماد",
  },
  {
    icon: Headset,
    title: "پشتیبانی واقعی",
    desc: "پاسخگویی همه‌روزه از ۹ صبح تا ۹ شب",
  },
];

export default function Features() {
  return (
    <section className="border-y border-coffee-100 bg-white/60">
      <div className="mx-auto grid max-w-7xl grid-cols-2 gap-6 px-4 py-10 sm:px-6 lg:grid-cols-4">
        {items.map((f) => (
          <div
            key={f.title}
            data-reveal="up"
            className="group flex items-start gap-3.5 rounded-2xl p-2 transition hover:bg-cream/60 sm:p-3"
          >
            <span className="grid h-12 w-12 shrink-0 place-items-center rounded-2xl bg-gold-100 text-coffee-800 transition group-hover:-rotate-6 group-hover:bg-gold-300">
              <f.icon className="h-6 w-6" />
            </span>
            <div>
              <h3 className="text-sm font-extrabold text-coffee-950">
                {f.title}
              </h3>
              <p className="mt-1 text-xs leading-5 text-coffee-500">{f.desc}</p>
            </div>
          </div>
        ))}
      </div>
    </section>
  );
}
