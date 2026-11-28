"use client";

import { useState } from "react";
import { Loader2, Send } from "lucide-react";
import Link from "next/link";
import { createClient } from "@/lib/supabase/client";
import { faAuthError } from "@/lib/cart-sync";
import { SITE_URL } from "@/lib/constants";
import { Button, Input, Field } from "@/components/ui";

export default function ForgotForm() {
  const [email, setEmail] = useState("");
  const [error, setError] = useState("");
  const [info, setInfo] = useState("");
  const [loading, setLoading] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError("");
    setInfo("");
    setLoading(true);
    const supabase = createClient();
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${SITE_URL}/account?reset=true`,
    });
    setLoading(false);
    if (error) {
      setError(faAuthError(error.message));
      return;
    }
    setInfo("لینک بازیابی رمز عبور به ایمیل شما ارسال شد.");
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
      <Field
        label="ایمیل حساب کاربری"
        hint="لینک بازیابی به این ایمیل ارسال می‌شود"
      >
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
      <Button type="submit" className="w-full" size="lg" disabled={loading}>
        {loading ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : (
          <Send className="h-5 w-5" />
        )}
        ارسال لینک بازیابی
      </Button>
      <p className="text-center text-sm text-coffee-500">
        <Link
          href="/login"
          className="font-bold text-coffee-800 hover:underline"
        >
          بازگشت به ورود
        </Link>
      </p>
    </form>
  );
}
