import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";

type BrandPayload = {
  name?: string;
  slug?: string;
  logo_url?: string | null;
  description?: string;
  website?: string | null;
  sort?: number;
};

function clean(body: BrandPayload) {
  const patch: Record<string, unknown> = {};
  if (body.name !== undefined) patch.name = body.name.trim();
  if (body.slug !== undefined)
    patch.slug = body.slug.trim().toLowerCase().replace(/\s+/g, "-");
  if (body.logo_url !== undefined) patch.logo_url = body.logo_url || null;
  if (body.description !== undefined) patch.description = body.description;
  if (body.website !== undefined) patch.website = body.website || null;
  if (body.sort !== undefined) patch.sort = Number(body.sort) || 0;
  return patch;
}

function errorMessage(code: string | undefined, message: string) {
  if (code === "23505")
    return "این شناسه (slug) قبلاً برای برند دیگری ثبت شده است.";
  if (code === "23503")
    return "این برند محصول دارد؛ ابتدا برند محصولات را تغییر دهید.";
  return message;
}

export async function POST(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = (await request.json().catch(() => null)) as BrandPayload | null;
  const patch = body ? clean(body) : {};
  if (!patch.name || !patch.slug) {
    return NextResponse.json(
      { error: "نام و شناسه (slug) الزامی است" },
      { status: 400 },
    );
  }

  const { error } = await admin.from("brands").insert(patch);
  if (error)
    return NextResponse.json(
      { error: errorMessage(error.code, error.message) },
      { status: 500 },
    );
  return NextResponse.json({ ok: true });
}

export async function PUT(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = (await request.json().catch(() => null)) as
    | (BrandPayload & { id?: string })
    | null;
  if (!body?.id)
    return NextResponse.json({ error: "id required" }, { status: 400 });

  const { id, ...rest } = body;
  const patch = clean(rest);
  if (patch.name === "") {
    return NextResponse.json({ error: "نام برند الزامی است" }, { status: 400 });
  }

  const { error } = await admin.from("brands").update(patch).eq("id", id);
  if (error)
    return NextResponse.json(
      { error: errorMessage(error.code, error.message) },
      { status: 500 },
    );
  return NextResponse.json({ ok: true });
}

export async function DELETE(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const id = new URL(request.url).searchParams.get("id");
  if (!id) return NextResponse.json({ error: "id required" }, { status: 400 });

  // remove the stored logo file as well (best effort)
  const { data } = await admin
    .from("brands")
    .select("logo_url")
    .eq("id", id)
    .maybeSingle();
  const logo = data?.logo_url as string | null | undefined;
  if (logo?.includes("/object/public/brands/")) {
    const path = logo.split("/object/public/brands/")[1];
    if (path)
      await admin.storage.from("brands").remove([decodeURIComponent(path)]);
  }

  const { error } = await admin.from("brands").delete().eq("id", id);
  if (error)
    return NextResponse.json(
      { error: errorMessage(error.code, error.message) },
      { status: 500 },
    );
  return NextResponse.json({ ok: true });
}
