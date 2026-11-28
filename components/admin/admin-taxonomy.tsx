"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import { toast } from "sonner";
import { Check, Loader2, Pencil, Plus, Trash2, X } from "lucide-react";
import { Button, Input } from "@/components/ui";
import { faNum } from "@/lib/format";

interface Row {
  id: string;
  name: string;
  slug: string;
  icon?: string;
  sort?: number;
}

export default function AdminTaxonomy({
  kind,
  items,
}: {
  kind: "categories" | "tags";
  items: Row[];
}) {
  const router = useRouter();
  const [rows, setRows] = useState<Row[]>(items);
  const [busy, setBusy] = useState(false);

  // new item form
  const [showNew, setShowNew] = useState(false);
  const [name, setName] = useState("");
  const [slug, setSlug] = useState("");
  const [icon, setIcon] = useState("☕");
  const [sort, setSort] = useState("0");

  // editing row
  const [editId, setEditId] = useState<string | null>(null);
  const [edit, setEdit] = useState<Row | null>(null);

  const api = `/api/admin/${kind}`;
  const label = kind === "categories" ? "دسته‌بندی" : "برچسب";

  const saveNew = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim() || !slug.trim()) {
      toast.error("نام و شناسه (slug) الزامی است");
      return;
    }
    setBusy(true);
    const res = await fetch(api, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        name: name.trim(),
        slug: slug.trim().toLowerCase().replace(/\s+/g, "-"),
        icon,
        sort: Number(sort) || 0,
      }),
    });
    const json = await res.json();
    setBusy(false);
    if (!res.ok) {
      toast.error(json.error ?? "ذخیره ناموفق بود");
      return;
    }
    toast.success(`${label} ساخته شد`);
    setName("");
    setSlug("");
    setShowNew(false);
    router.refresh();
  };

  const saveEdit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!edit || !edit.name.trim() || !edit.slug.trim()) return;
    setBusy(true);
    const res = await fetch(api, {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        id: edit.id,
        name: edit.name.trim(),
        slug: edit.slug.trim().toLowerCase().replace(/\s+/g, "-"),
        ...(kind === "categories"
          ? { icon: edit.icon ?? "☕", sort: Number(edit.sort ?? 0) }
          : {}),
      }),
    });
    const json = await res.json();
    setBusy(false);
    if (!res.ok) {
      toast.error(json.error ?? "به‌روزرسانی ناموفق بود");
      return;
    }
    toast.success(`${label} به‌روزرسانی شد`);
    setEditId(null);
    setEdit(null);
    router.refresh();
  };

  const remove = async (row: Row) => {
    if (!confirm(`${label} «${row.name}» حذف شود؟`)) return;
    setBusy(true);
    const res = await fetch(`${api}?id=${row.id}`, { method: "DELETE" });
    const json = await res.json();
    setBusy(false);
    if (!res.ok) {
      toast.error(json.error ?? "حذف ناموفق بود");
      return;
    }
    toast.success(`${label} حذف شد`);
    setRows((r) => r.filter((x) => x.id !== row.id));
    router.refresh();
  };

  return (
    <div className="rounded-3xl border border-coffee-100 bg-white p-6 shadow-card">
      <div className="mb-5 flex items-center justify-between">
        <h2 className="text-lg font-extrabold text-coffee-950">
          {kind === "categories" ? "دسته‌بندی‌ها" : "برچسب‌ها"}
          <span className="ms-2 text-sm font-normal text-coffee-400">
            ({faNum(rows.length)})
          </span>
        </h2>
        <Button size="sm" onClick={() => setShowNew((s) => !s)}>
          <Plus className="h-4 w-4" />
          {label} جدید
        </Button>
      </div>

      {showNew && (
        <form
          onSubmit={saveNew}
          className="mb-5 grid gap-3 rounded-2xl bg-cream-dark/60 p-4 sm:grid-cols-2 lg:grid-cols-4"
        >
          <Input
            placeholder="نام فارسی"
            value={name}
            onChange={(e) => setName(e.target.value)}
          />
          <Input
            placeholder="slug (انگلیسی)"
            dir="ltr"
            className="text-left font-mono"
            value={slug}
            onChange={(e) => setSlug(e.target.value)}
          />
          {kind === "categories" && (
            <>
              <Input
                placeholder="آیکون (ایموجی)"
                value={icon}
                onChange={(e) => setIcon(e.target.value)}
              />
              <Input
                type="number"
                dir="ltr"
                className="text-left"
                placeholder="ترتیب"
                value={sort}
                onChange={(e) => setSort(e.target.value)}
              />
            </>
          )}
          <div className="flex gap-2 sm:col-span-2 lg:col-span-4">
            <Button type="submit" size="sm" disabled={busy}>
              {busy ? (
                <Loader2 className="h-4 w-4 animate-spin" />
              ) : (
                <Check className="h-4 w-4" />
              )}
              ذخیره
            </Button>
            <Button
              type="button"
              size="sm"
              variant="ghost"
              onClick={() => setShowNew(false)}
            >
              <X className="h-4 w-4" />
              انصراف
            </Button>
          </div>
        </form>
      )}

      <div className="space-y-2">
        {rows.map((row) =>
          editId === row.id ? (
            <form
              key={row.id}
              onSubmit={saveEdit}
              className="flex flex-wrap items-center gap-2 rounded-2xl border border-gold-500/40 bg-gold-100/40 p-3"
            >
              <Input
                className="w-auto min-w-40 flex-1"
                value={edit?.name ?? ""}
                onChange={(e) =>
                  setEdit((ed) => (ed ? { ...ed, name: e.target.value } : ed))
                }
              />
              <Input
                className="w-auto min-w-32 flex-1"
                dir="ltr"
                value={edit?.slug ?? ""}
                onChange={(e) =>
                  setEdit((ed) => (ed ? { ...ed, slug: e.target.value } : ed))
                }
              />
              {kind === "categories" && (
                <>
                  <Input
                    className="w-24"
                    value={edit?.icon ?? ""}
                    onChange={(e) =>
                      setEdit((ed) =>
                        ed ? { ...ed, icon: e.target.value } : ed,
                      )
                    }
                  />
                  <Input
                    type="number"
                    dir="ltr"
                    className="w-24 text-left"
                    value={edit?.sort?.toString() ?? "0"}
                    onChange={(e) =>
                      setEdit((ed) =>
                        ed ? { ...ed, sort: Number(e.target.value) || 0 } : ed,
                      )
                    }
                  />
                </>
              )}
              <div className="flex gap-2">
                <Button type="submit" size="sm" disabled={busy}>
                  <Check className="h-4 w-4" />
                </Button>
                <Button
                  type="button"
                  size="sm"
                  variant="ghost"
                  onClick={() => {
                    setEditId(null);
                    setEdit(null);
                  }}
                >
                  <X className="h-4 w-4" />
                </Button>
              </div>
            </form>
          ) : (
            <div
              key={row.id}
              className="flex flex-wrap items-center gap-3 rounded-2xl border border-coffee-100 p-3"
            >
              {kind === "categories" && (
                <span className="grid h-10 w-10 place-items-center rounded-xl bg-coffee-50 text-lg">
                  {row.icon ?? "☕"}
                </span>
              )}
              <div className="min-w-0 flex-1">
                <p className="text-sm font-bold text-coffee-950">{row.name}</p>
                <p className="font-mono text-[11px] text-coffee-400" dir="ltr">
                  /{row.slug}
                </p>
              </div>
              {kind === "categories" && (
                <span className="text-xs text-coffee-400">
                  ترتیب: {faNum(row.sort ?? 0)}
                </span>
              )}
              <div className="flex gap-2">
                <button
                  onClick={() => {
                    setEditId(row.id);
                    setEdit(row);
                  }}
                  className="grid h-9 w-9 place-items-center rounded-xl border border-coffee-200 text-coffee-700 transition hover:bg-coffee-50"
                  aria-label="ویرایش"
                >
                  <Pencil className="h-4 w-4" />
                </button>
                <button
                  onClick={() => remove(row)}
                  disabled={busy}
                  className="grid h-9 w-9 place-items-center rounded-xl border border-red-200 text-red-500 transition hover:bg-red-50 disabled:opacity-50"
                  aria-label="حذف"
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            </div>
          ),
        )}
      </div>
    </div>
  );
}
