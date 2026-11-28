"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { Loader2, UserPlus } from "lucide-react";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";
import { faAuthError, syncCartAfterLogin } from "@/lib/cart-sync";
import { Button, Input, Field } from "@/components/ui";

export default function SignupForm() {
  const router = useRouter();
  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [info, setInfo] = useState("");
  const [loading, setLoading] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setInfo("");
    if (password.length < 8) {
      setError("رمز عبور باید حداقل ۸ کاراکتر باشد");
      return;
    }
    setLoading(true);
    const supabase = createClient();
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: { data: { full_name: fullName } },
    });
    if (error) {
      setError(faAuthError(error.message));
      setLoading(false);
      return;
    }
    if (data.session) {
      await syncCartAfterLogin();
      toast.success("ثبت‌نام شما انجام شد!");
      router.push("/account");
      router.refresh();
      return;
    }
    setLoading(false);
    setInfo("یک ایمیل تأیید برای شما ارسال شد. پس از تأیید، وارد شوید.");
  };

  return (
    <form onSubmit={submit} className="space-y-5">
      {error && (
        <div className="rounded-2xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          {error}
        </div>
      )}
      {info && (
        <div className="rounded-2xl border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-700">
          {info}
        </div>
      )}
      <Field label="نام و نام خانوادگی">
        <Input
          placeholder="مثلاً: علی محمدی"
          value={fullName}
          onChange={(e) => setFullName(e.target.value)}
          required
        />
      </Field>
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
      <Field label="رمز عبور" hint="حداقل ۸ کاراکتر">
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
      <Button type="submit" className="w-full" size="lg" disabled={loading}>
        {loading ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : (
          <UserPlus className="h-5 w-5" />
        )}
        ایجاد حساب کاربری
      </Button>
      <p className="text-center text-sm text-coffee-500">
        قبلاً ثبت‌نام کرده‌اید؟{" "}
        <Link
          href="/login"
          className="font-bold text-coffee-800 hover:underline"
        >
          وارد شوید
        </Link>
      </p>
    </form>
  );
}
