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
  const [ticketCode, setTicketCode] = useState<string | null>(null);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!email.trim() && !phone.trim()) {
      toast.error("برای پیگیری پاسخ، شماره تماس یا ایمیل را وارد کنید");
      return;
    }

    setSending(true);
    const supabase = createClient();
    const { data, error } = await supabase.rpc("submit_ticket", {
      p_name: name,
      p_email: email,
      p_phone: phone,
      p_subject: subject,
      p_body: body,
    });
    setSending(false);

    if (error) {
      toast.error("ثبت تیکت ناموفق بود؛ دوباره تلاش کنید");
      return;
    }

    const code = typeof data === "string" ? data.slice(0, 8) : null;
    setTicketCode(code);
    toast.success("تیکت شما ثبت شد", {
      description: code
        ? `شماره پیگیری تیکت: ${code}`
        : "به‌زودی پاسخ می‌دهیم",
    });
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
        <Field label="ایمیل (اختیاری)">
          <Input
            type="email"
            dir="ltr"
            className="text-left"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
        </Field>
        <Field label="شماره تماس (برای پیگیری)">
          <Input
            dir="ltr"
            className="text-left"
            value={phone}
            onChange={(e) => setPhone(e.target.value)}
            placeholder="09123456789"
          />
        </Field>
        <Field label="موضوع تیکت">
          <Select value={subject} onChange={(e) => setSubject(e.target.value)}>
            {SUBJECTS.map((s) => (
              <option key={s} value={s}>
                {s}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <Field label="متن تیکت">
        <Textarea
          rows={6}
          value={body}
          onChange={(e) => setBody(e.target.value)}
          required
          placeholder="مشکل یا سوالتان را بنویسید..."
        />
      </Field>

      {ticketCode && (
        <p className="rounded-2xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-xs leading-6 text-emerald-800">
          تیکت شما با شماره پیگیری{" "}
          <span dir="ltr" className="font-mono font-bold">
            {ticketCode}
          </span>{" "}
          ثبت شد. پاسخ را از طریق همین شماره پیگیری کنید.
        </p>
      )}

      <Button type="submit" size="lg" disabled={sending}>
        {sending ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : (
          <Send className="h-5 w-5" />
        )}
        ارسال تیکت
      </Button>
    </form>
  );
}
