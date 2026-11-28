"use client";

import { useState } from "react";
import { toast } from "sonner";
import { Loader2, Save } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { Button, Field, Input } from "@/components/ui";
import type { Profile } from "@/lib/types";

export default function ProfileForm({ profile }: { profile: Profile | null }) {
  const [fullName, setFullName] = useState(profile?.full_name ?? "");
  const [phone, setPhone] = useState(profile?.phone ?? "");
  const [newPassword, setNewPassword] = useState("");
  const [saving, setSaving] = useState(false);

  const save = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    const supabase = createClient();
    const {
      data: { user },
    } = await supabase.auth.getUser();
    if (!user) return;

    const { error } = await supabase
      .from("profiles")
      .upsert({ id: user.id, full_name: fullName, phone: phone || null });
    if (error) {
      toast.error("ذخیره اطلاعات با خطا مواجه شد");
      setSaving(false);
      return;
    }

    if (newPassword.length >= 8) {
      const { error: pwError } = await supabase.auth.updateUser({
        password: newPassword,
      });
      if (pwError) {
        toast.error("رمز عبور تغییر نکرد");
      } else {
        toast.success("رمز عبور تغییر کرد");
        setNewPassword("");
      }
    } else if (newPassword.length > 0) {
      toast.error("رمز عبور جدید باید حداقل ۸ کاراکتر باشد");
      setSaving(false);
      return;
    }

    toast.success("اطلاعات حساب ذخیره شد");
    setSaving(false);
  };

  return (
    <form onSubmit={save} className="max-w-lg space-y-5">
      <Field label="نام و نام خانوادگی">
        <Input
          value={fullName}
          onChange={(e) => setFullName(e.target.value)}
          placeholder="نام شما"
        />
      </Field>
      <Field label="شماره موبایل">
        <Input
          value={phone}
          onChange={(e) => setPhone(e.target.value)}
          placeholder="09123456789"
          dir="ltr"
          className="text-left"
        />
      </Field>
      <Field
        label="رمز عبور جدید"
        hint="برای تغییر رمز، حداقل ۸ کاراکتر وارد کنید؛ در غیر این صورت خالی بگذارید"
      >
        <Input
          type="password"
          dir="ltr"
          className="text-left"
          value={newPassword}
          onChange={(e) => setNewPassword(e.target.value)}
          placeholder="••••••••"
        />
      </Field>
      <Button type="submit" disabled={saving}>
        {saving ? (
          <Loader2 className="h-4.5 w-4.5 animate-spin" />
        ) : (
          <Save className="h-4.5 w-4.5" />
        )}
        ذخیره تغییرات
      </Button>
    </form>
  );
}
