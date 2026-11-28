"use client";

import { Menu, X } from "lucide-react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";
import Logo from "@/components/logo";
import SearchBox from "@/components/search-box";
import CartButton from "@/components/cart-button";
import UserMenu from "@/components/user-menu";
import { NAV_LINKS } from "@/lib/constants";
import { cn } from "@/lib/utils";

export default function Navbar() {
  const pathname = usePathname();
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <header className="sticky top-0 z-40 border-b border-coffee-100 bg-cream/90 backdrop-blur-md">
      <div className="mx-auto flex h-18 max-w-7xl items-center gap-4 px-4 sm:px-6">
        <Logo />

        {/* Desktop links */}
        <nav className="hidden items-center gap-1 lg:flex">
          {NAV_LINKS.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className={cn(
                "rounded-full px-4 py-2 text-sm font-medium transition",
                pathname.startsWith(link.href)
                  ? "bg-coffee-100 text-coffee-900"
                  : "text-coffee-700 hover:bg-coffee-50",
              )}
            >
              {link.label}
            </Link>
          ))}
        </nav>

        <div className="ms-auto hidden min-w-64 max-w-sm flex-1 sm:block">
          <SearchBox />
        </div>

        <div className="ms-auto flex items-center gap-2 sm:ms-0">
          <CartButton />
          <div className="hidden sm:block">
            <UserMenu />
          </div>
          <button
            className="grid h-10 w-10 place-items-center rounded-xl border border-coffee-200 text-coffee-800 lg:hidden"
            onClick={() => setMobileOpen((o) => !o)}
            aria-label="منو"
          >
            {mobileOpen ? (
              <X className="h-5 w-5" />
            ) : (
              <Menu className="h-5 w-5" />
            )}
          </button>
        </div>
      </div>

      {/* Mobile panel */}
      {mobileOpen && (
        <div className="border-t border-coffee-100 bg-cream px-4 py-4 lg:hidden">
          <SearchBox className="mb-3" onDone={() => setMobileOpen(false)} />
          <nav className="flex flex-col gap-1">
            {NAV_LINKS.map((link) => (
              <Link
                key={link.href}
                href={link.href}
                onClick={() => setMobileOpen(false)}
                className={cn(
                  "rounded-xl px-4 py-2.5 text-sm font-medium",
                  pathname.startsWith(link.href)
                    ? "bg-coffee-100 text-coffee-900"
                    : "text-coffee-800 hover:bg-coffee-50",
                )}
              >
                {link.label}
              </Link>
            ))}
            <Link
              href="/login"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-4 py-2.5 text-sm font-medium text-coffee-800 hover:bg-coffee-50"
            >
              ورود / ثبت‌نام
            </Link>
          </nav>
        </div>
      )}
    </header>
  );
}
