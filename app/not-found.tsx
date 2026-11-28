import Link from "next/link";
import { Coffee } from "lucide-react";
import { buttonClasses } from "@/components/ui";

export default function NotFound() {
  return (
    <div className="mx-auto flex max-w-md flex-col items-center px-4 py-24 text-center">
      <span className="grid h-20 w-20 place-items-center rounded-full bg-coffee-100 text-coffee-400">
        <Coffee className="h-10 w-10" />
      </span>
      <p className="mt-6 text-6xl font-black text-coffee-200">۴۰۴</p>
      <h1 className="mt-2 text-2xl font-black text-coffee-950">
        صفحه‌ای که دنبالش بودید پیدا نشد
      </h1>
      <p className="mt-3 text-sm leading-7 text-coffee-500">
        شاید این فنجان قهوه را تمام کرده باشیم! به صفحه اصلی برگردید و از
        محصولات تازه دیدن کنید.
      </p>
      <Link href="/" className={buttonClasses("dark", "lg", "mt-8")}>
        بازگشت به خانه
      </Link>
    </div>
  );
}
