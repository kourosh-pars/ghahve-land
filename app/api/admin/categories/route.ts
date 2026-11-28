import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";

export async function POST(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body?.name || !body?.slug) {
    return NextResponse.json(
      { error: "name and slug are required" },
      { status: 400 },
    );
  }
  const { error } = await admin
    .from("categories")
    .insert({
      name: body.name,
      slug: body.slug,
      icon: body.icon ?? "☕",
      sort: Number(body.sort ?? 0),
    })
    .select("id")
    .single();
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}

export async function PUT(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body?.id)
    return NextResponse.json({ error: "id required" }, { status: 400 });
  const { id, ...patch } = body;
  const { error } = await admin.from("categories").update(patch).eq("id", id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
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
  const { error } = await admin.from("categories").delete().eq("id", id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}
