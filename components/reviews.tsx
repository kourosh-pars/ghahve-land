"use client";

import { Star } from "lucide-react";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { toast } from "sonner";
import { createClient } from "@/lib/supabase/client";
import type { Review } from "@/lib/types";
import { faNum, jalaliDate } from "@/lib/format";
import { Button, Textarea } from "@/components/ui";
import { cn } from "@/lib/utils";

export default function Reviews({
  productId,
  initial,
}: {
  productId: string;
  initial: Review[];
}) {
  const router = useRouter();
  const [rating, setRating] = useState(0);
  const [hover, setHover] = useState(0);
  const [comment, setComment] = useState("");
  const [saving, setSaving] = useState(false);
  const [authed, setAuthed] = useState<boolean | null>(null);

  useEffect(() => {
    createClient()
      .auth.getUser()
      .then(({ data }) => setAuthed(Boolean(data.user)));
  }, []);

  const reviews = initial;
  const avg =
    reviews.length > 0
      ? reviews.reduce((s, r) => s + r.rating, 0) / reviews.length
      : 0;

  const submit = async () => {
    if (!rating) {
      toast.error("لطفاً امتیاز خود را انتخاب کنید");
      return;
    }
    setSaving(true);
    const supabase = createClient();
    const { data: userData } = await supabase.auth.getUser();
    if (!userData.user) {
      toast.error("برای ثبت دیدگاه ابتدا وارد شوید");
      setSaving(false);
      return;
    }
    const { error } = await supabase.from("reviews").upsert(
      {
        product_id: productId,
        user_id: userData.user.id,
        rating,
        comment: comment.trim() || null,
      },
      { onConflict: "product_id,user_id" },
    );
    setSaving(false);
    if (error) {
      toast.error("ثبت دیدگاه با خطا مواجه شد");
      return;
    }
    toast.success("دیدگاه شما ثبت شد");
    setComment("");
    setRating(0);
    router.refresh();
  };

  return (
    <section data-reveal="up" className="mt-12">
      <div className="rounded-[2rem] border border-coffee-100 bg-white p-6 shadow-card sm:p-8">
        <div className="flex flex-wrap items-center justify-between gap-4 border-b border-coffee-100 pb-5">
          <h2 className="text-xl font-extrabold text-coffee-950">
            دیدگاه‌ها{" "}
            <span className="text-sm font-normal text-coffee-400">
              ({faNum(reviews.length)})
            </span>
          </h2>
          <div className="flex items-center gap-2 rounded-full bg-cream-dark px-4 py-2">
            <Star className="h-5 w-5 fill-gold-500 text-gold-500" />
            <span className="text-sm font-black text-coffee-900">
              {faNum(avg.toFixed(1))}
            </span>
            <span className="text-xs text-coffee-500">از ۵</span>
          </div>
        </div>

        {/* Form */}
        {authed === false && (
          <div className="mt-6 rounded-2xl bg-cream-dark/70 p-5 text-center text-sm text-coffee-600">
            برای ثبت دیدگاه باید{" "}
            <button
              onClick={() => router.push("/login")}
              className="font-bold text-coffee-800 underline"
            >
              وارد حساب کاربری
            </button>{" "}
            شوید.
          </div>
        )}
        {authed === true && (
          <div className="mt-6 rounded-2xl bg-cream-dark/70 p-5">
            <h3 className="mb-3 text-sm font-bold text-coffee-900">
              دیدگاه خود را بنویسید
            </h3>
            <div className="flex items-center gap-1" dir="ltr">
              {[1, 2, 3, 4, 5].map((i) => (
                <button
                  key={i}
                  onMouseEnter={() => setHover(i)}
                  onMouseLeave={() => setHover(0)}
                  onClick={() => setRating(i)}
                  aria-label={`امتیاز ${i}`}
                >
                  <Star
                    className={cn(
                      "h-7 w-7 transition",
                      (hover || rating) >= i
                        ? "fill-gold-500 text-gold-500"
                        : "fill-coffee-200 text-coffee-200",
                    )}
                  />
                </button>
              ))}
            </div>
            <Textarea
              className="mt-4"
              placeholder="تجربه خود از این قهوه را بنویسید..."
              value={comment}
              onChange={(e) => setComment(e.target.value)}
            />
            <Button className="mt-3" onClick={submit} disabled={saving}>
              {saving ? "در حال ثبت..." : "ثبت دیدگاه"}
            </Button>
          </div>
        )}

        {/* List */}
        <div className="mt-6 space-y-5">
          {reviews.length === 0 && (
            <p className="py-6 text-center text-sm text-coffee-400">
              هنوز دیدگاهی ثبت نشده — اولین نفر باشید!
            </p>
          )}
          {reviews.map((r) => (
            <div
              key={r.id}
              className="rounded-2xl border border-coffee-100 p-4"
            >
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="flex items-center gap-2.5">
                  <span className="grid h-10 w-10 place-items-center rounded-full bg-coffee-100 text-sm font-black text-coffee-800">
                    {(r.profiles?.full_name ?? "کاربر").charAt(0)}
                  </span>
                  <div>
                    <p className="text-sm font-bold text-coffee-900">
                      {r.profiles?.full_name ?? "کاربر مهمان"}
                    </p>
                    <p className="text-[11px] text-coffee-400">
                      {jalaliDate(r.created_at)}
                    </p>
                  </div>
                </div>
                <div className="flex gap-0.5" dir="ltr">
                  {[1, 2, 3, 4, 5].map((i) => (
                    <Star
                      key={i}
                      className={cn(
                        "h-4 w-4",
                        i <= r.rating
                          ? "fill-gold-500 text-gold-500"
                          : "fill-coffee-200 text-coffee-200",
                      )}
                    />
                  ))}
                </div>
              </div>
              {r.comment && (
                <p className="mt-3 text-sm leading-7 text-coffee-700">
                  {r.comment}
                </p>
              )}
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
