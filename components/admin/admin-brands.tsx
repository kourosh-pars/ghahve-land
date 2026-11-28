"use client";

import Image from "next/image";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import {
  Check,
  Globe,
  ImagePlus,
  Loader2,
  Pencil,
  Plus,
  Trash2,
  X,
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import type { BrandSummary } from "@/lib/types";
import { faNum } from "@/lib/format";
import { Button, Field, Input } from "@/components/ui";

type Draft = {
  name: string;
  slug: string;
  logo_url: string | null;
  description: string;
  website: string;
  sort: string;
};

const emptyDraft = (): Draft => ({
  name: "",
  slug: "",
  logo_url: null,
  description: "",
  website: "",
  sort: "0",
});

const toDraft = (b: BrandSummary): Draft => ({
  name: b.name,
  slug: b.slug,
  logo_url: b.logo_url,
  description: b.description ?? "",
  website: b.website ?? "",
  sort: String(b.sort ?? 0),
});

async function uploadBrandLogo(file: File): Promise<string | null> {
  const supabase = createClient();
  const path = `${Date.now()}-${file.name.replace(/[^\w.-]/g, "_")}`;
  const { error } = await supabase.storage
    .from("brands")
    .upload(path, file, { upsert: true });
  if (error) return null;
  return supabase.storage.from("brands").getPublicUrl(path).data.publicUrl;
}

export default function AdminBrands({ items }: { items: BrandSummary[] }) {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [uploading, setUploading] = useState(false);

  const [showNew, setShowNew] = useState(false);
  const [draft, setDraft] = useState<Draft>(emptyDraft());

  const [editId, setEditId] = useState<string | null>(null);
  const [editDraft, setEditDraft] = useState<Draft>(emptyDraft());

  const uploadLogo = async (file: File): Promise<string | null> => {
    setUploading(true);
    const url = await uploadBrandLogo(file);
    setUploading(false);
    if (!url) toast.error("بارگذاری لوگو ناموفق بود");
    return url;
  };

  const payloadOf = (d: Draft) => ({
    name: d.name.trim(),
    slug: d.slug.trim().toLowerCase().replace(/\s+/g, "-"),
    logo_url: d.logo_url,
    description: d.description,
    website: d.website.trim(),
    sort: Number(d.sort) || 0,
  });

  const create = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!draft.name.trim() || !draft.slug.trim()) {
      toast.error("نام و شناسه (slug) الزامی است");
      return;
    }
    setBusy(true);
    const res = await fetch("/api/admin/brands", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payloadOf(draft)),
    });
    const json = await res.json();
    setBusy(false);
    if (!res.ok) {
      toast.error(json.error ?? "ساخت برند ناموفق بود");
      return;
    }
    toast.success("برند ساخته شد");
    setDraft(emptyDraft());
    setShowNew(false);
    router.refresh();
  };

  const save = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!editId) return;
    setBusy(true);
    const res = await fetch("/api/admin/brands", {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: editId, ...payloadOf(editDraft) }),
    });
    const json = await res.json();
    setBusy(false);
    if (!res.ok) {
      toast.error(json.error ?? "ذخیره برند ناموفق بود");
      return;
    }
    toast.success("برند به‌روزرسانی شد");
    setEditId(null);
    router.refresh();
  };

  const remove = async (brand: BrandSummary) => {
    if (
      !window.confirm(
        `برند «${brand.name}» حذف شود؟ ${
          brand.count > 0
            ? `این برند ${faNum(brand.count)} محصول دارد و تا زمانی که محصولاتش به برند دیگری منتقل نشوند حذف نمی‌شود.`
            : ""
        }`,
      )
    )
      return;
    setBusy(true);
    const res = await fetch(`/api/admin/brands?id=${brand.id}`, {
      method: "DELETE",
    });
    const json = await res.json();
    setBusy(false);
    if (!res.ok) {
      toast.error(json.error ?? "حذف برند ناموفق بود");
      return;
    }
    toast.success("برند حذف شد");
    router.refresh();
  };

  const logoPicker = (
    value: string | null,
    onChange: (url: string | null) => void,
  ) => (
    <div className="flex items-center gap-3">
      <span className="relative grid h-16 w-16 shrink-0 place-items-center overflow-hidden rounded-2xl border border-coffee-100 bg-cream-dark text-coffee-300">
        {uploading ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : value ? (
          <Image
            src={value}
            alt="لوگو"
            fill
            sizes="64px"
            className="object-contain p-1.5"
          />
        ) : (
          <ImagePlus className="h-5 w-5" />
        )}
      </span>
      <div className="flex flex-wrap gap-2">
        <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-xl border border-coffee-200 bg-white px-3 py-1.5 text-xs font-medium text-coffee-700 transition hover:bg-coffee-50">
          انتخاب تصویر
          <input
            type="file"
            accept="image/*"
            className="hidden"
            onChange={async (e) => {
              const file = e.target.files?.[0];
              if (!file) return;
              const url = await uploadLogo(file);
              if (url) onChange(url);
            }}
          />
        </label>
        {value && (
          <button
            type="button"
            onClick={() => onChange(null)}
            className="inline-flex items-center gap-1 rounded-xl border border-coffee-200 px-3 py-1.5 text-xs text-red-600 transition hover:bg-red-50"
          >
            <X className="h-3.5 w-3.5" />
            حذف لوگو
          </button>
        )}
      </div>
    </div>
  );

  const fields = (d: Draft, set: (next: Draft) => void) => (
    <div className="grid gap-4 sm:grid-cols-2">
      <Field label="نام برند">
        <Input
          value={d.name}
          onChange={(e) => set({ ...d, name: e.target.value })}
          placeholder="مثلاً: موکارابیا"
          required
        />
      </Field>
      <Field label="شناسه (slug)" hint="در آدرس فیلتر برند استفاده می‌شود">
        <Input
          dir="ltr"
          className="text-left font-mono"
          value={d.slug}
          onChange={(e) => set({ ...d, slug: e.target.value })}
          placeholder="mokarabia"
          required
        />
      </Field>
      <div className="sm:col-span-2">
        <Field
          label="لوگوی برند"
          hint="PNG یا SVG با پس‌زمینه شفاف بهترین نتیجه را دارد"
        >
          {logoPicker(d.logo_url, (logo_url) => set({ ...d, logo_url }))}
        </Field>
      </div>
      <Field label="وب‌سایت">
        <Input
          dir="ltr"
          className="text-left"
          value={d.website}
          onChange={(e) => set({ ...d, website: e.target.value })}
          placeholder="https://"
        />
      </Field>
      <Field label="ترتیب نمایش" hint="عدد کوچک‌تر، بالاتر">
        <Input
          type="number"
          dir="ltr"
          className="text-left"
          value={d.sort}
          onChange={(e) => set({ ...d, sort: e.target.value })}
        />
      </Field>
      <div className="sm:col-span-2">
        <Field label="توضیح کوتاه">
          <textarea
            value={d.description}
            onChange={(e) => set({ ...d, description: e.target.value })}
            rows={3}
            className="w-full rounded-xl border border-coffee-200 bg-white px-3.5 py-2.5 text-sm text-coffee-900 outline-none transition focus:border-coffee-400 focus:ring-2 focus:ring-coffee-200"
            placeholder="چند جمله درباره این برند..."
          />
        </Field>
      </div>
    </div>
  );

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h2 className="text-lg font-extrabold text-coffee-950">برندها</h2>
          <p className="mt-1 text-xs text-coffee-500">
            {faNum(items.length)} برند — با لوگو، توضیح و ترتیب نمایش
          </p>
        </div>
        <Button
          size="sm"
          onClick={() => {
            setShowNew((s) => !s);
            setDraft(emptyDraft());
          }}
        >
          {showNew ? <X className="h-4 w-4" /> : <Plus className="h-4 w-4" />}
          {showNew ? "بستن" : "برند جدید"}
        </Button>
      </div>

      {showNew && (
        <form
          onSubmit={create}
          className="space-y-4 rounded-3xl border border-coffee-200 bg-white p-5 shadow-card"
        >
          <h3 className="text-sm font-bold text-coffee-900">برند جدید</h3>
          {fields(draft, setDraft)}
          <div className="flex justify-end">
            <Button type="submit" size="sm" disabled={busy || uploading}>
              {busy ? (
                <Loader2 className="h-4 w-4 animate-spin" />
              ) : (
                <Check className="h-4 w-4" />
              )}
              ساخت برند
            </Button>
          </div>
        </form>
      )}

      <div className="grid gap-4 lg:grid-cols-2">
        {items.map((brand) => (
          <div
            key={brand.id}
            className="rounded-3xl border border-coffee-100 bg-white p-5 shadow-card"
          >
            {editId === brand.id ? (
              <form onSubmit={save} className="space-y-4">
                <div className="flex items-center justify-between">
                  <h3 className="text-sm font-bold text-coffee-900">
                    ویرایش «{brand.name}»
                  </h3>
                  <button
                    type="button"
                    onClick={() => setEditId(null)}
                    className="rounded-lg p-1.5 text-coffee-400 transition hover:bg-coffee-50 hover:text-coffee-800"
                    aria-label="بستن"
                  >
                    <X className="h-4 w-4" />
                  </button>
                </div>
                {fields(editDraft, setEditDraft)}
                <div className="flex justify-end gap-2">
                  <Button
                    type="button"
                    variant="outline"
                    size="sm"
                    onClick={() => setEditId(null)}
                  >
                    انصراف
                  </Button>
                  <Button type="submit" size="sm" disabled={busy || uploading}>
                    {busy ? (
                      <Loader2 className="h-4 w-4 animate-spin" />
                    ) : (
                      <Check className="h-4 w-4" />
                    )}
                    ذخیره
                  </Button>
                </div>
              </form>
            ) : (
              <div className="flex items-start gap-4">
                <span className="relative grid h-16 w-16 shrink-0 place-items-center overflow-hidden rounded-2xl border border-coffee-100 bg-cream-dark text-sm font-black text-coffee-700">
                  {brand.logo_url ? (
                    <Image
                      src={brand.logo_url}
                      alt={brand.name}
                      fill
                      sizes="64px"
                      className="object-contain p-1.5"
                    />
                  ) : (
                    brand.name.slice(0, 2)
                  )}
                </span>

                <div className="min-w-0 flex-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <h3 className="text-sm font-extrabold text-coffee-950">
                      {brand.name}
                    </h3>
                    <span
                      dir="ltr"
                      className="rounded-md bg-cream-dark px-1.5 py-0.5 font-mono text-[10px] text-coffee-500"
                    >
                      {brand.slug}
                    </span>
                    <span className="rounded-full bg-gold-100 px-2 py-0.5 text-[10px] font-bold text-coffee-800">
                      {faNum(brand.count)} محصول
                    </span>
                  </div>
                  {brand.description && (
                    <p className="mt-1.5 line-clamp-2 text-xs leading-6 text-coffee-500">
                      {brand.description}
                    </p>
                  )}
                  {brand.website && (
                    <a
                      href={brand.website}
                      target="_blank"
                      rel="noopener noreferrer"
                      dir="ltr"
                      className="mt-1 inline-flex items-center gap-1 text-[11px] text-coffee-500 hover:text-coffee-800"
                    >
                      <Globe className="h-3 w-3" />
                      {brand.website}
                    </a>
                  )}
                </div>

                <div className="flex shrink-0 gap-1.5">
                  <button
                    type="button"
                    onClick={() => {
                      setEditId(brand.id);
                      setEditDraft(toDraft(brand));
                    }}
                    className="rounded-xl border border-coffee-200 p-2 text-coffee-600 transition hover:bg-coffee-50 hover:text-coffee-900"
                    aria-label="ویرایش"
                  >
                    <Pencil className="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    onClick={() => remove(brand)}
                    disabled={busy}
                    className="rounded-xl border border-coffee-200 p-2 text-red-600 transition hover:bg-red-50 disabled:opacity-40"
                    aria-label="حذف"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}
