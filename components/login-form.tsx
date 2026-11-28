"use client";

import { useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { toast } from "sonner";
import { Loader2, LogIn } from "lucide-react";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";
import { faAuthError, syncCartAfterLogin } from "@/lib/cart-sync";
import { Button, Input, Field } from "@/components/ui";

export default function LoginForm() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const next = searchParams.get("next");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setLoading(true);
    const supabase = createClient();
    const { error } = await supabase.auth.signInWithPassword({
      email,
      password,
    });
    if (error) {
      setError(faAuthError(error.message));
      setLoading(false);
      return;
    }
    await syncCartAfterLogin();
    toast.success("خوش آمدید!");
    router.push(next && next.startsWith("/") ? next : "/account");
    router.refresh();
  };

  return (
    <form onSubmit={submit} className="space-y-5">
      {error && (
        <div className="rounded-2xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          {error}
        </div>
      )}
      <Field label="ایمیل">
        <Input
          type="email"
          dir="ltr"
          className="text-left"
          placeholder="you@example.com"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
        />
      </Field>
      <Field label="رمز عبور">
        <Input
          type="password"
          dir="ltr"
          className="text-left"
          placeholder="••••••••"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
        />
      </Field>
      <div className="flex justify-end">
        <Link
          href="/forgot-password"
          className="text-xs text-coffee-600 hover:text-coffee-900"
        >
          رمز عبور را فراموش کرده‌اید؟
        </Link>
      </div>
      <Button type="submit" className="w-full" size="lg" disabled={loading}>
        {loading ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : (
          <LogIn className="h-5 w-5" />
        )}
        ورود به حساب
      </Button>
      <p className="text-center text-sm text-coffee-500">
        حساب ندارید؟{" "}
        <Link
          href={`/signup${next ? `?next=${next}` : ""}`}
          className="font-bold text-coffee-800 hover:underline"
        >
          ثبت‌نام کنید
        </Link>
      </p>
    </form>
  );
}
