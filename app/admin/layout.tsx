import Link from "next/link";
import { redirect } from "next/navigation";
import { ShieldAlert } from "lucide-react";
import { createClient } from "@/lib/supabase/server";
import AdminNav from "@/components/admin/admin-nav";
import { buttonClasses } from "@/components/ui";

export default async function AdminLayout({ children }: LayoutProps<"/admin">) {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  let isAdmin = false;
  if (user) {
    const { data: profile } = await supabase
      .from("profiles")
      .select("is_admin")
      .eq("id", user.id)
      .maybeSingle();
    isAdmin = Boolean(profile?.is_admin);
  }

  if (!user) redirect("/login?next=/admin");
  if (!isAdmin) {
    return (
      <div className="mx-auto max-w-md px-4 py-20 text-center">
        <ShieldAlert className="mx-auto mb-4 h-12 w-12 text-red-500" />
        <h1 className="text-xl font-black text-coffee-950">دسترسی غیرمجاز</h1>
        <p className="mt-2 text-sm text-coffee-500">
          این بخش فقط برای مدیران فروشگاه است.
        </p>
        <Link href="/" className={buttonClasses("primary", "md", "mt-6")}>
          بازگشت به فروشگاه
        </Link>
      </div>
    );
  }

  return (
    <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6">
      <div className="mb-8 flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-black text-coffee-950">
            مدیریت قهوه‌لند
          </h1>
          <p className="mt-1 text-sm text-coffee-500">پنل مدیریت فروشگاه</p>
        </div>
        <Link
          href="/"
          className="text-xs text-coffee-600 hover:text-coffee-900"
        >
          مشاهده فروشگاه ←
        </Link>
      </div>
      <AdminNav />
      <div className="mt-8">{children}</div>
    </div>
  );
}
