"use client";

import { useState } from "react";
import { toast } from "sonner";
import { Loader2, Send } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { Button, Field, Input, Select, Textarea } from "@/components/ui";

const SUBJECTS = [
  "سوال درباره سفارش",
  "همکاری و فروش عمده",
  "انتقاد یا پیشنهاد",
  "مشکل فنی",
  "سایر",
];

export default function ContactForm() {
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [phone, setPhone] = useState("");
  const [subject, setSubject] = useState(SUBJECTS[0]);
  const [body, setBody] = useState("");
  const [sending, setSending] = useState(false);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setSending(true);
    const supabase = createClient();
    const { error } = await supabase.from("contact_messages").insert({
      name,
      email: email || null,
      phone: phone || null,
      subject,
      body,
    });
    setSending(false);
    if (error) {
      toast.error("ارسال پیام ناموفق بود؛ دوباره تلاش کنید");
      return;
    }
    toast.success("پیام شما دریافت شد؛ به‌زودی پاسخ می‌دهیم");
    setName("");
    setEmail("");
    setPhone("");
    setBody("");
  };

  return (
    <form onSubmit={submit} className="space-y-5">
      <div className="grid gap-5 sm:grid-cols-2">
        <Field label="نام و نام خانوادگی">
          <Input
            value={name}
            onChange={(e) => setName(e.target.value)}
            required
          />
        </Field>
        <Field label="ایمیل">
          <Input
            type="email"
            dir="ltr"
            className="text-left"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
        </Field>
        <Field label="شماره تماس">
          <Input
            dir="ltr"
            className="text-left"
            value={phone}
            onChange={(e) => setPhone(e.target.value)}
            placeholder="09123456789"
          />
        </Field>
        <Field label="موضوع">
          <Select value={subject} onChange={(e) => setSubject(e.target.value)}>
            {SUBJECTS.map((s) => (
              <option key={s} value={s}>
                {s}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <Field label="متن پیام">
        <Textarea
          rows={6}
          value={body}
          onChange={(e) => setBody(e.target.value)}
          required
          placeholder="پیام خود را بنویسید..."
        />
      </Field>
      <Button type="submit" size="lg" disabled={sending}>
        {sending ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : (
          <Send className="h-5 w-5" />
        )}
        ارسال پیام
      </Button>
    </form>
  );
}
