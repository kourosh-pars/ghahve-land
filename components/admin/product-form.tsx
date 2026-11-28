"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import { ImagePlus, Loader2, Save, Trash2, X } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import type { BrandSummary, Category, Product, Tag } from "@/lib/types";
import DescriptionEditor from "@/components/admin/description-editor";
import { Button, Field, Input, Select } from "@/components/ui";

const WEIGHTS = [250, 500, 1000];

export default function ProductForm({
  initial,
  categories,
  tags,
  brands,
}: {
  initial?: Product | null;
  categories: Category[];
  tags: Tag[];
  brands: BrandSummary[];
}) {
  const router = useRouter();
  const [name, setName] = useState(initial?.name ?? "");
  const [nameEn, setNameEn] = useState(initial?.name_en ?? "");
  const [slug, setSlug] = useState(initial?.slug ?? "");
  const [description, setDescription] = useState(initial?.description ?? "");
  const [origin, setOrigin] = useState(initial?.origin ?? "");
  const [brand, setBrand] = useState(initial?.brand ?? "قهوه‌لند");
  const [brandSlug, setBrandSlug] = useState(
    initial?.brand_slug ?? "ghahveland",
  );
  const [roast, setRoast] = useState(initial?.roast ?? "متوسط");
  const [process, setProcess] = useState(initial?.process ?? "");
  const [notes, setNotes] = useState(initial?.flavor_notes?.join("، ") ?? "");
  const [stock, setStock] = useState(initial?.stock?.toString() ?? "0");
  const [categoryId, setCategoryId] = useState(initial?.category_id ?? "");
  const [isNew, setIsNew] = useState(initial?.is_new ?? false);
  const [isBest, setIsBest] = useState(initial?.is_bestseller ?? false);
  const [prices, setPrices] = useState<Record<string, string>>({
    "250":
      initial?.prices.find((p) => p.weight_g === 250)?.price.toString() ?? "",
    "500":
      initial?.prices.find((p) => p.weight_g === 500)?.price.toString() ?? "",
    "1000":
      initial?.prices.find((p) => p.weight_g === 1000)?.price.toString() ?? "",
  });
  const [images, setImages] = useState<string[]>(initial?.images ?? []);
  const [tagIds, setTagIds] = useState<string[]>(
    initial?.product_tags?.map((pt) => pt.tags.id) ?? [],
  );
  const [uploading, setUploading] = useState(false);
  const [saving, setSaving] = useState(false);

  const handleUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploading(true);
    const supabase = createClient();
    const path = `public/${Date.now()}-${file.name.replace(/[^\w.-]/g, "_")}`;
    const { error } = await supabase.storage
      .from("products")
      .upload(path, file);
    if (error) {
      toast.error("بارگذاری تصویر ناموفق بود");
      setUploading(false);
      return;
    }
    const { data } = supabase.storage.from("products").getPublicUrl(path);
    setImages((imgs) => [...imgs, data.publicUrl]);
    setUploading(false);
    toast.success("تصویر بارگذاری شد");
  };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!name || !nameEn || !slug) {
      toast.error("نام، نام انگلیسی و شناسه (slug) الزامی است");
      return;
    }
    const payload = {
      name,
      name_en: nameEn,
      slug: slug.toLowerCase().replace(/\s+/g, "-"),
      description,
      origin,
      brand: brand.trim() || "قهوه‌لند",
      brand_slug: brandSlug.trim() || "ghahveland",
      roast,
      process: process || null,
      flavor_notes: notes
        .split(/[،,]/)
        .map((s) => s.trim())
        .filter(Boolean),
      prices: WEIGHTS.map((w) => ({
        weight_g: w,
        price: Number(prices[String(w)] ?? 0),
      })).filter((p) => p.price > 0),
      stock: Math.max(0, Number(stock) || 0),
      category_id: categoryId || null,
      is_new: isNew,
      is_bestseller: isBest,
      images,
      tags: tagIds,
    };

    setSaving(true);
    const res = await fetch("/api/admin/products", {
      method: initial ? "PUT" : "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(initial ? { ...payload, id: initial.id } : payload),
    });
    const json = await res.json();
    setSaving(false);
    if (!res.ok) {
      toast.error(json.error ?? "ذخیره محصول ناموفق بود");
      return;
    }
    toast.success(initial ? "محصول به‌روزرسانی شد" : "محصول ساخته شد");
    router.push("/admin/products");
    router.refresh();
  };

  return (
    <form onSubmit={submit} className="grid gap-8 lg:grid-cols-[1fr_320px]">
      <div className="space-y-6 rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
        <h2 className="text-lg font-extrabold text-coffee-950">
          اطلاعات محصول
        </h2>
        <div className="grid gap-5 sm:grid-cols-2">
          <Field label="نام محصول (فارسی)">
            <Input
              value={name}
              onChange={(e) => setName(e.target.value)}
              required
            />
          </Field>
          <Field label="نام انگلیسی">
            <Input
              dir="ltr"
              className="text-left"
              value={nameEn}
              onChange={(e) => setNameEn(e.target.value)}
              required
            />
          </Field>
          <Field
            label="شناسه (slug)"
            hint="آدرس صفحه محصول، فقط حروف انگلیسی و خط تیره"
          >
            <Input
              dir="ltr"
              className="text-left font-mono"
              value={slug}
              onChange={(e) => setSlug(e.target.value)}
              placeholder="ethiopia-yirgacheffe"
              required
            />
          </Field>
          <Field label="برند">
            <Select
              value={brandSlug}
              onChange={(e) => {
                const next = brands.find((b) => b.slug === e.target.value);
                setBrandSlug(e.target.value);
                if (next) setBrand(next.name);
              }}
            >
              {brands.map((b) => (
                <option key={b.id} value={b.slug}>
                  {b.name}
                </option>
              ))}
            </Select>
          </Field>
          <Field label="خاستگاه">
            <Input
              value={origin}
              onChange={(e) => setOrigin(e.target.value)}
              placeholder="مثلاً: اتیوپی"
            />
          </Field>
          <Field label="درجه رُست">
            <Select value={roast} onChange={(e) => setRoast(e.target.value)}>
              <option>روشن</option>
              <option>متوسط</option>
              <option>تیره</option>
            </Select>
          </Field>
          <Field label="روش فرآوری">
            <Input
              value={process}
              onChange={(e) => setProcess(e.target.value)}
              placeholder="مثلاً: شسته"
            />
          </Field>
          <Field label="دسته‌بندی">
            <Select
              value={categoryId}
              onChange={(e) => setCategoryId(e.target.value)}
            >
              <option value="">بدون دسته</option>
              {categories.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.name}
                </option>
              ))}
            </Select>
          </Field>
          <Field label="موجودی (بسته)">
            <Input
              type="number"
              dir="ltr"
              className="text-left"
              value={stock}
              onChange={(e) => setStock(e.target.value)}
            />
          </Field>
          <div className="sm:col-span-2">
            <Field label="نت‌های طعمی" hint="با ویرگول جدا کنید">
              <Input
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
                placeholder="گل یاس، لیمو، عسل"
              />
            </Field>
          </div>
          <div className="sm:col-span-2">
            <Field
              label="توضیحات محصول"
              hint="با ابزار بالا عنوان، لیست و جدول اضافه کنید؛ پیش‌نمایش همان چیزی است که مشتری می‌بیند"
            >
              <DescriptionEditor
                value={description}
                onChange={setDescription}
              />
            </Field>
          </div>
        </div>

        <div>
          <h3 className="mb-3 text-sm font-bold text-coffee-900">
            قیمت بر اساس وزن (تومان)
          </h3>
          <div className="grid gap-4 sm:grid-cols-3">
            {WEIGHTS.map((w) => (
              <Field key={w} label={`${w} گرم`}>
                <Input
                  type="number"
                  dir="ltr"
                  className="text-left"
                  placeholder="0"
                  value={prices[String(w)]}
                  onChange={(e) =>
                    setPrices((p) => ({ ...p, [String(w)]: e.target.value }))
                  }
                />
              </Field>
            ))}
          </div>
        </div>
      </div>

      <div className="space-y-6">
        <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
          <h3 className="mb-4 text-sm font-bold text-coffee-900">
            تصاویر محصول
          </h3>
          <div className="grid grid-cols-3 gap-2">
            {images.map((src, i) => (
              <div
                key={src + i}
                className="group relative aspect-square overflow-hidden rounded-xl border border-coffee-100 bg-cream-dark"
              >
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={src} alt="" className="h-full w-full object-cover" />
                <button
                  type="button"
                  onClick={() =>
                    setImages((imgs) => imgs.filter((_, j) => j !== i))
                  }
                  className="absolute end-1 top-1 grid h-6 w-6 place-items-center rounded-lg bg-red-600 text-white opacity-0 transition group-hover:opacity-100"
                  aria-label="حذف تصویر"
                >
                  <X className="h-3.5 w-3.5" />
                </button>
              </div>
            ))}
            <label className="grid aspect-square cursor-pointer place-items-center rounded-xl border-2 border-dashed border-coffee-200 text-coffee-400 transition hover:border-coffee-400 hover:text-coffee-600">
              {uploading ? (
                <Loader2 className="h-5 w-5 animate-spin" />
              ) : (
                <ImagePlus className="h-5 w-5" />
              )}
              <input
                type="file"
                accept="image/*"
                className="hidden"
                onChange={handleUpload}
              />
            </label>
          </div>
          <p className="mt-2 text-[11px] text-coffee-400">
            حداقل یک تصویر برای نمایش در فروشگاه لازم است.
          </p>
        </div>

        <div className="space-y-3 rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
          <h3 className="text-sm font-bold text-coffee-900">برچسب‌ها</h3>
          <label className="flex cursor-pointer items-center gap-3 text-sm text-coffee-700">
            <input
              type="checkbox"
              checked={isNew}
              onChange={(e) => setIsNew(e.target.checked)}
              className="h-4.5 w-4.5 accent-coffee-800"
            />
            محصول جدید
          </label>
          <label className="flex cursor-pointer items-center gap-3 text-sm text-coffee-700">
            <input
              type="checkbox"
              checked={isBest}
              onChange={(e) => setIsBest(e.target.checked)}
              className="h-4.5 w-4.5 accent-coffee-800"
            />
            پرفروش
          </label>
        </div>

        <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
          <h3 className="mb-3 text-sm font-bold text-coffee-900">
            برچسب‌های محتوایی
          </h3>
          <div className="flex flex-wrap gap-2">
            {tags.map((t) => {
              const active = tagIds.includes(t.id);
              return (
                <button
                  key={t.id}
                  type="button"
                  onClick={() =>
                    setTagIds((ids) =>
                      active ? ids.filter((x) => x !== t.id) : [...ids, t.id],
                    )
                  }
                  className={
                    active
                      ? "rounded-full border border-coffee-900 bg-coffee-900 px-3 py-1.5 text-xs font-bold text-cream transition"
                      : "rounded-full border border-coffee-200 bg-white px-3 py-1.5 text-xs font-medium text-coffee-600 transition hover:border-coffee-400"
                  }
                >
                  {t.name}
                </button>
              );
            })}
          </div>
          <p className="mt-2 text-[11px] text-coffee-400">
            می‌توانید برچسب‌های جدید را از بخش «برچسب‌ها» بسازید.
          </p>
        </div>

        <Button
          type="submit"
          size="lg"
          className="w-full"
          disabled={saving || uploading}
        >
          {saving ? (
            <Loader2 className="h-5 w-5 animate-spin" />
          ) : (
            <Save className="h-5 w-5" />
          )}
          {initial ? "ذخیره تغییرات" : "ایجاد محصول"}
        </Button>
        {initial && (
          <Button
            type="button"
            variant="outline"
            className="w-full text-red-600"
            onClick={() => router.push("/admin/products")}
          >
            <Trash2 className="h-4 w-4" />
            انصراف
          </Button>
        )}
      </div>
    </form>
  );
}
