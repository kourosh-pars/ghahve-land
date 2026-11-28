"use client";

import { createClient } from "@/lib/supabase/client";
import { cn } from "@/lib/utils";
import {
  LayoutDashboard,
  LogOut,
  Package,
  User as UserIcon,
  UserRound,
} from "lucide-react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState, type ReactNode } from "react";

interface AuthUser {
  id: string;
  email?: string;
  user_metadata?: { full_name?: string };
}

export default function UserMenu() {
  const router = useRouter();
  const [user, setUser] = useState<AuthUser | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [loading, setLoading] = useState(true);
  const [open, setOpen] = useState(false);
  const boxRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const supabase = createClient();
    const loadProfile = async (current: AuthUser | null) => {
      if (!current) {
        setIsAdmin(false);
        return;
      }
      const { data } = await supabase
        .from("profiles")
        .select("is_admin")
        .eq("id", current.id)
        .maybeSingle();
      setIsAdmin(Boolean(data?.is_admin));
    };

    supabase.auth.getUser().then(({ data }) => {
      setUser(data.user ?? null);
      void loadProfile(data.user ?? null);
      setLoading(false);
    });
    const { data: sub } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null);
      void loadProfile(session?.user ?? null);
      setLoading(false);
    });
    return () => sub.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    const onClick = (e: MouseEvent) => {
      if (boxRef.current && !boxRef.current.contains(e.target as Node))
        setOpen(false);
    };
    document.addEventListener("click", onClick);
    return () => document.removeEventListener("click", onClick);
  }, []);

  if (loading) {
    return <div className="h-10 w-10 animate-pulse rounded-xl bg-coffee-100" />;
  }

  if (!user) {
    return (
      <Link
        href="/login"
        className="inline-flex h-10 items-center gap-2 rounded-xl border border-coffee-300 bg-white/60 px-4 text-sm font-medium text-coffee-900 transition hover:bg-coffee-50"
      >
        <UserRound className="h-4.5 w-4.5" />
        ورود / ثبت‌نام
      </Link>
    );
  }

  const name =
    user.user_metadata?.full_name || user.email?.split("@")[0] || "کاربر";

  return (
    <div className="relative" ref={boxRef}>
      <button
        onClick={() => setOpen((o) => !o)}
        className="inline-flex h-10 items-center gap-2 rounded-xl border border-coffee-300 bg-white/60 px-3.5 text-sm font-medium text-coffee-900 transition hover:bg-coffee-50"
      >
        <UserIcon className="h-4.5 w-4.5" />
        <span className="max-w-24 truncate">{name}</span>
      </button>
      {open && (
        <div className="absolute end-0 top-12 z-50 w-52 overflow-hidden rounded-2xl border border-coffee-100 bg-white p-1.5 shadow-float">
          <MenuItem
            href="/account"
            icon={<UserRound className="h-4 w-4" />}
            onClick={() => setOpen(false)}
          >
            حساب کاربری
          </MenuItem>
          <MenuItem
            href="/account?tab=orders"
            icon={<Package className="h-4 w-4" />}
            onClick={() => setOpen(false)}
          >
            سفارش‌های من
          </MenuItem>
          {isAdmin && (
            <MenuItem
              href="/admin"
              icon={<LayoutDashboard className="h-4 w-4" />}
              onClick={() => setOpen(false)}
              highlight
            >
              پنل مدیریت
            </MenuItem>
          )}
          <div className="my-1 h-px bg-coffee-100" />
          <button
            onClick={async () => {
              const supabase = createClient();
              await supabase.auth.signOut();
              setOpen(false);
              router.push("/");
              router.refresh();
            }}
            className={cn(
              "flex w-full items-center gap-2.5 rounded-xl px-3 py-2 text-sm text-red-600 transition hover:bg-red-50",
            )}
          >
            <LogOut className="h-4 w-4" />
            خروج از حساب
          </button>
        </div>
      )}
    </div>
  );
}

function MenuItem({
  href,
  icon,
  onClick,
  highlight,
  children,
}: {
  href: string;
  icon: ReactNode;
  onClick: () => void;
  highlight?: boolean;
  children: ReactNode;
}) {
  return (
    <Link
      href={href}
      onClick={onClick}
      className={cn(
        "flex items-center gap-2.5 rounded-xl px-3 py-2 text-sm transition",
        highlight
          ? "bg-gold-100/70 font-bold text-coffee-950 hover:bg-gold-100"
          : "text-coffee-800 hover:bg-coffee-50",
      )}
    >
      {icon}
      {children}
    </Link>
  );
}
