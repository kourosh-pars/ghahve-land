"use client";

import { useState, type ReactNode } from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { Loader2, Plus, RotateCcw, Save, Trash2 } from "lucide-react";
import { Button, Field, Input } from "@/components/ui";
import {
  CONTENT_DEFAULTS,
  CONTENT_LABELS,
  type ContentKey,
  type ContentShapes,
} from "@/lib/content-defaults";
import { cn } from "@/lib/utils";

const TABS: ContentKey[] = ["hero", "about", "faq", "contact"];

export default function AdminContent({ initial }: { initial: ContentShapes }) {
  const router = useRouter();
  const [tab, setTab] = useState<ContentKey>("hero");
  const [busy, setBusy] = useState<ContentKey | null>(null);

  const [hero, setHero] = useState(initial.hero);
  const [about, setAbout] = useState(initial.about);
  const [faq, setFaq] = useState(initial.faq);
  const [contact, setContact] = useState(initial.contact);

  const save = async (key: ContentKey, data: unknown) => {
    setBusy(key);
    const res = await fetch("/api/admin/content", {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ key, data }),
    });
    const json = await res.json();
    setBusy(null);
    if (!res.ok) {
      toast.error(json.error ?? "ذخیره تغییرات ناموفق بود");
      return;
    }
    toast.success(`متن «${CONTENT_LABELS[key]}» ذخیره شد`);
    router.refresh();
  };

  const saveButton = (key: ContentKey, data: unknown) => (
    <div className="flex flex-wrap items-center justify-end gap-2 border-t border-coffee-100 pt-4">
      <Button
        type="button"
        variant="ghost"
        size="sm"
        className="text-coffee-500"
        onClick={() => {
          if (key === "hero") setHero(CONTENT_DEFAULTS.hero);
          if (key === "about") setAbout(CONTENT_DEFAULTS.about);
          if (key === "faq") setFaq(CONTENT_DEFAULTS.faq);
          if (key === "contact") setContact(CONTENT_DEFAULTS.contact);
          toast.info("متن پیش‌فرض در فرم قرار گرفت (برای اعمال، ذخیره کنید)");
        }}
      >
        <RotateCcw className="h-4 w-4" />
        متن پیش‌فرض
      </Button>
      <Button
        type="button"
        size="sm"
        disabled={busy !== null}
        onClick={() => save(key, data)}
      >
        {busy === key ? (
          <Loader2 className="h-4 w-4 animate-spin" />
        ) : (
          <Save className="h-4 w-4" />
        )}
        ذخیره
      </Button>
    </div>
  );

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-lg font-extrabold text-coffee-950">متن‌های سایت</h2>
        <p className="mt-1 text-xs text-coffee-500">
          متن‌های صفحه اصلی، درباره ما، سوالات متداول و تماس با ما را از اینجا
          ویرایش کنید. تغییرات بلافاصله روی سایت اعمال می‌شود.
        </p>
      </div>

      <div className="no-scrollbar flex gap-1.5 overflow-x-auto rounded-3xl border border-coffee-100 bg-white p-2 shadow-card">
        {TABS.map((key) => (
          <button
            key={key}
            onClick={() => setTab(key)}
            className={cn(
              "shrink-0 rounded-2xl px-4 py-2 text-xs font-bold transition",
              tab === key
                ? "bg-coffee-900 text-cream"
                : "text-coffee-600 hover:bg-coffee-50",
            )}
          >
            {CONTENT_LABELS[key]}
          </button>
        ))}
      </div>

      <div className="rounded-3xl border border-coffee-100 bg-white p-5 shadow-card sm:p-6">
        {tab === "hero" && (
          <div className="space-y-4">
            <Text
              label="برچسب بالای عنوان"
              value={hero.badge}
              onChange={(badge) => setHero({ ...hero, badge })}
            />
            <div className="grid gap-4 sm:grid-cols-2">
              <Text
                label="خط اول عنوان"
                value={hero.titleLine1}
                onChange={(titleLine1) => setHero({ ...hero, titleLine1 })}
              />
              <Text
                label="خط دوم عنوان (طلایی)"
                value={hero.titleLine2}
                onChange={(titleLine2) => setHero({ ...hero, titleLine2 })}
              />
            </div>
            <Text
              label="توضیحات"
              value={hero.description}
              onChange={(description) => setHero({ ...hero, description })}
              rows={3}
            />
            <div className="grid gap-4 sm:grid-cols-2">
              <Text
                label="دکمه اصلی"
                value={hero.primaryLabel}
                onChange={(primaryLabel) => setHero({ ...hero, primaryLabel })}
              />
              <Text
                label="لینک دکمه اصلی"
                value={hero.primaryHref}
                onChange={(primaryHref) => setHero({ ...hero, primaryHref })}
                dir="ltr"
              />
              <Text
                label="دکمه دوم"
                value={hero.secondaryLabel}
                onChange={(secondaryLabel) =>
                  setHero({ ...hero, secondaryLabel })
                }
              />
              <Text
                label="لینک دکمه دوم"
                value={hero.secondaryHref}
                onChange={(secondaryHref) =>
                  setHero({ ...hero, secondaryHref })
                }
                dir="ltr"
              />
            </div>
            <ListEditor
              label="آمار (۳ مورد پیشنهاد می‌شود)"
              items={hero.stats}
              onChange={(stats) => setHero({ ...hero, stats })}
              make={() => ({ value: "", label: "" })}
              render={(item, patch) => (
                <div className="grid gap-3 sm:grid-cols-2">
                  <Text
                    label="عدد"
                    value={item.value}
                    onChange={(value) => patch({ value })}
                  />
                  <Text
                    label="برچسب"
                    value={item.label}
                    onChange={(label) => patch({ label })}
                  />
                </div>
              )}
            />
            {saveButton("hero", hero)}
          </div>
        )}

        {tab === "about" && (
          <div className="space-y-4">
            <div className="grid gap-4 sm:grid-cols-3">
              <Text
                label="برچسب"
                value={about.badge}
                onChange={(badge) => setAbout({ ...about, badge })}
              />
              <Text
                label="خط اول عنوان"
                value={about.titleLine1}
                onChange={(titleLine1) => setAbout({ ...about, titleLine1 })}
              />
              <Text
                label="خط دوم عنوان"
                value={about.titleLine2}
                onChange={(titleLine2) => setAbout({ ...about, titleLine2 })}
              />
            </div>
            <Text
              label="متن معرفی"
              value={about.intro}
              onChange={(intro) => setAbout({ ...about, intro })}
              rows={5}
            />
            <Text
              label="عنوان بخش ویژگی‌ها"
              value={about.valuesTitle}
              onChange={(valuesTitle) => setAbout({ ...about, valuesTitle })}
            />
            <ListEditor
              label="ویژگی‌ها"
              items={about.values}
              onChange={(values) => setAbout({ ...about, values })}
              make={() => ({ title: "", desc: "" })}
              render={(item, patch) => (
                <div className="space-y-3">
                  <Text
                    label="عنوان"
                    value={item.title}
                    onChange={(title) => patch({ title })}
                  />
                  <Text
                    label="توضیح"
                    value={item.desc}
                    onChange={(desc) => patch({ desc })}
                    rows={2}
                  />
                </div>
              )}
            />
            <ListEditor
              label="اعداد و آمار"
              items={about.stats}
              onChange={(stats) => setAbout({ ...about, stats })}
              make={() => ({ value: "", label: "" })}
              render={(item, patch) => (
                <div className="grid gap-3 sm:grid-cols-2">
                  <Text
                    label="عدد"
                    value={item.value}
                    onChange={(value) => patch({ value })}
                  />
                  <Text
                    label="برچسب"
                    value={item.label}
                    onChange={(label) => patch({ label })}
                  />
                </div>
              )}
            />
            <div className="grid gap-4 sm:grid-cols-2">
              <Text
                label="عنوان پایانی"
                value={about.ctaTitle}
                onChange={(ctaTitle) => setAbout({ ...about, ctaTitle })}
              />
              <Text
                label="متن پایانی"
                value={about.ctaText}
                onChange={(ctaText) => setAbout({ ...about, ctaText })}
              />
              <Text
                label="دکمه پایانی"
                value={about.ctaLabel}
                onChange={(ctaLabel) => setAbout({ ...about, ctaLabel })}
              />
              <Text
                label="لینک دکمه"
                value={about.ctaHref}
                onChange={(ctaHref) => setAbout({ ...about, ctaHref })}
                dir="ltr"
              />
            </div>
            {saveButton("about", about)}
          </div>
        )}

        {tab === "faq" && (
          <div className="space-y-4">
            <div className="grid gap-4 sm:grid-cols-2">
              <Text
                label="عنوان صفحه"
                value={faq.title}
                onChange={(title) => setFaq({ ...faq, title })}
              />
              <Text
                label="زیرعنوان"
                value={faq.subtitle}
                onChange={(subtitle) => setFaq({ ...faq, subtitle })}
              />
            </div>
            <ListEditor
              label="پرسش و پاسخ‌ها"
              items={faq.items}
              onChange={(items) => setFaq({ ...faq, items })}
              make={() => ({ q: "", a: "" })}
              render={(item, patch) => (
                <div className="space-y-3">
                  <Text
                    label="سوال"
                    value={item.q}
                    onChange={(q) => patch({ q })}
                  />
                  <Text
                    label="پاسخ"
                    value={item.a}
                    onChange={(a) => patch({ a })}
                    rows={3}
                  />
                </div>
              )}
            />
            {saveButton("faq", faq)}
          </div>
        )}

        {tab === "contact" && (
          <div className="space-y-4">
            <div className="grid gap-4 sm:grid-cols-2">
              <Text
                label="عنوان صفحه"
                value={contact.title}
                onChange={(title) => setContact({ ...contact, title })}
              />
              <Text
                label="شعار"
                value={contact.slogan}
                onChange={(slogan) => setContact({ ...contact, slogan })}
              />
            </div>
            <Text
              label="زیرعنوان"
              value={contact.subtitle}
              onChange={(subtitle) => setContact({ ...contact, subtitle })}
              rows={2}
            />
            <div className="grid gap-4 sm:grid-cols-2">
              <Text
                label="شماره تماس (برای لینک)"
                value={contact.phone}
                onChange={(phone) => setContact({ ...contact, phone })}
                dir="ltr"
                hint="مثال: 09170061161"
              />
              <Text
                label="نمایش شماره"
                value={contact.phoneDisplay}
                onChange={(phoneDisplay) =>
                  setContact({ ...contact, phoneDisplay })
                }
                hint="مثال: ۰۹۱۷ ۰۰۶۱ ۱۶۱"
              />
              <Text
                label="ایمیل"
                value={contact.email}
                onChange={(email) => setContact({ ...contact, email })}
                dir="ltr"
              />
              <Text
                label="ساعات پاسخگویی"
                value={contact.hours}
                onChange={(hours) => setContact({ ...contact, hours })}
              />
              <Text
                label="آدرس وب‌سایت"
                value={contact.website}
                onChange={(website) => setContact({ ...contact, website })}
                dir="ltr"
              />
              <Text
                label="نمایش وب‌سایت"
                value={contact.websiteDisplay}
                onChange={(websiteDisplay) =>
                  setContact({ ...contact, websiteDisplay })
                }
                dir="ltr"
              />
              <Text
                label="عنوان فرم"
                value={contact.formTitle}
                onChange={(formTitle) => setContact({ ...contact, formTitle })}
              />
              <Text
                label="عنوان بخش شعبه‌ها"
                value={contact.branchesTitle}
                onChange={(branchesTitle) =>
                  setContact({ ...contact, branchesTitle })
                }
              />
            </div>
            <Text
              label="زیرعنوان بخش شعبه‌ها"
              value={contact.branchesSubtitle}
              onChange={(branchesSubtitle) =>
                setContact({ ...contact, branchesSubtitle })
              }
            />
            <p className="rounded-2xl bg-cream/60 px-4 py-3 text-[11px] leading-5 text-coffee-500">
              آدرس و شماره شعبه‌ها در فایل{" "}
              <code className="font-mono">lib/branches.ts</code> نگهداری می‌شود.
            </p>
            {saveButton("contact", contact)}
          </div>
        )}
      </div>
    </div>
  );
}

/* ---------------------------------- bits ---------------------------------- */

function Text({
  label,
  value,
  onChange,
  rows,
  dir,
  hint,
}: {
  label: string;
  value: string;
  onChange: (value: string) => void;
  rows?: number;
  dir?: "ltr" | "rtl";
  hint?: string;
}) {
  return (
    <Field label={label} hint={hint}>
      {rows ? (
        <textarea
          value={value}
          onChange={(e) => onChange(e.target.value)}
          rows={rows}
          dir={dir}
          className="w-full rounded-xl border border-coffee-200 bg-white px-3.5 py-2.5 text-sm leading-7 text-coffee-900 outline-none transition focus:border-coffee-400 focus:ring-2 focus:ring-coffee-200"
        />
      ) : (
        <Input
          value={value}
          onChange={(e) => onChange(e.target.value)}
          dir={dir}
          className={dir === "ltr" ? "text-left" : undefined}
        />
      )}
    </Field>
  );
}

function ListEditor<T>({
  label,
  items,
  onChange,
  make,
  render,
}: {
  label: string;
  items: T[];
  onChange: (items: T[]) => void;
  make: () => T;
  render: (item: T, patch: (patch: Partial<T>) => void) => ReactNode;
}) {
  return (
    <div className="space-y-3">
      <div className="flex items-center justify-between">
        <p className="text-xs font-bold text-coffee-600">{label}</p>
        <Button
          type="button"
          size="sm"
          variant="outline"
          onClick={() => onChange([...items, make()])}
        >
          <Plus className="h-3.5 w-3.5" />
          افزودن
        </Button>
      </div>
      {items.map((item, index) => (
        <div
          key={index}
          className="rounded-2xl border border-coffee-100 bg-cream/40 p-3"
        >
          <div className="mb-2 flex items-center justify-between">
            <span className="text-[10px] font-bold text-coffee-400">
              #{index + 1}
            </span>
            <button
              type="button"
              onClick={() => onChange(items.filter((_, i) => i !== index))}
              className="rounded-lg p-1.5 text-red-600 transition hover:bg-red-50"
              aria-label="حذف"
            >
              <Trash2 className="h-3.5 w-3.5" />
            </button>
          </div>
          {render(item, (patch) =>
            onChange(
              items.map((current, i) =>
                i === index ? { ...current, ...patch } : current,
              ),
            ),
          )}
        </div>
      ))}
    </div>
  );
}
