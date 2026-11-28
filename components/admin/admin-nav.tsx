"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  LayoutDashboard,
  Package,
  ShoppingBag,
  Tags,
  FolderTree,
  Crown,
  Users,
  Store,
  PenLine,
  MessageSquare,
} from "lucide-react";
import { cn } from "@/lib/utils";

const links = [
  { href: "/admin", label: "داشبورد", icon: LayoutDashboard, exact: true },
  { href: "/admin/products", label: "محصولات", icon: Package },
  { href: "/admin/categories", label: "دسته‌بندی‌ها", icon: FolderTree },
  { href: "/admin/tags", label: "برچسب‌ها", icon: Tags },
  { href: "/admin/brands", label: "برندها", icon: Store },
  { href: "/admin/content", label: "متن‌های سایت", icon: PenLine },
  { href: "/admin/bestsellers", label: "پرفروش‌ها", icon: Crown },
  { href: "/admin/orders", label: "سفارش‌ها", icon: ShoppingBag },
  { href: "/admin/tickets", label: "تیکت‌ها", icon: MessageSquare },
  { href: "/admin/users", label: "کاربران", icon: Users },
];

export default function AdminNav() {
  const pathname = usePathname();
  return (
    <nav className="flex flex-wrap gap-2">
      {links.map((l) => {
        const active = l.exact
          ? pathname === l.href
          : pathname.startsWith(l.href);
        return (
          <Link
            key={l.href}
            href={l.href}
            className={cn(
              "inline-flex items-center gap-2 rounded-2xl border px-5 py-2.5 text-sm font-bold transition",
              active
                ? "border-coffee-900 bg-coffee-900 text-cream"
                : "border-coffee-200 bg-white text-coffee-700 hover:bg-coffee-50",
            )}
          >
            <l.icon className="h-4.5 w-4.5" />
            {l.label}
          </Link>
        );
      })}
    </nav>
  );
}
