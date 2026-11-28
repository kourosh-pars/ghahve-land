import type { Metadata } from "next";
import { Clock, Mail, MapPin, Phone } from "lucide-react";
import ContactForm from "@/components/contact-form";

export const metadata: Metadata = {
  title: "تماس با ما",
  description: "راه‌های ارتباط با قهوه‌لند",
};

const info = [
  { icon: Phone, title: "تلفن", value: "۰۲۱-۱۲۳۴۵۶۷۸", dir: "ltr" },
  { icon: Mail, title: "ایمیل", value: "hello@ghahveland.ir", dir: "ltr" },
  {
    icon: MapPin,
    title: "آدرس",
    value: "تهران، خیابان انقلاب، کوچه قهوه، پلاک ۱",
    dir: "rtl",
  },
  {
    icon: Clock,
    title: "ساعات پاسخگویی",
    value: "همه‌روزه از ۹ صبح تا ۹ شب",
    dir: "rtl",
  },
];

export default function ContactPage() {
  return (
    <div className="mx-auto max-w-6xl px-4 py-12 sm:px-6">
      <div className="mb-10 text-center">
        <h1 className="text-3xl font-black text-coffee-950">تماس با ما</h1>
        <p className="mt-3 text-sm text-coffee-500">
          سوالی دارید؟ فرم زیر را پر کنید یا مستقیم با ما در ارتباط باشید.
        </p>
      </div>

      <div className="grid gap-8 lg:grid-cols-[380px_1fr]">
        <div className="space-y-4">
          {info.map((item) => (
            <div
              key={item.title}
              className="flex items-center gap-4 rounded-3xl border border-coffee-100 bg-white p-5 shadow-card"
            >
              <span className="grid h-12 w-12 shrink-0 place-items-center rounded-2xl bg-gold-100 text-coffee-800">
                <item.icon className="h-6 w-6" />
              </span>
              <div>
                <p className="text-xs text-coffee-400">{item.title}</p>
                <p
                  className="mt-0.5 text-sm font-bold text-coffee-900"
                  dir={item.dir}
                >
                  {item.value}
                </p>
              </div>
            </div>
          ))}
        </div>

        <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card sm:p-8">
          <h2 className="mb-6 text-lg font-extrabold text-coffee-950">
            ارسال پیام
          </h2>
          <ContactForm />
        </div>
      </div>
    </div>
  );
}
