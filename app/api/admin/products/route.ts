import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";

function validateAdmin(headers: Headers): boolean {
  // Authorization handled by service-role key usage; additionally require a
  // simple shared token to keep this endpoint from being abused if deployed.
  const token = process.env.ADMIN_API_TOKEN;
  if (!token) return true;
  return headers.get("x-admin-token") === token;
}

export async function POST(request: Request) {
  if (!validateAdmin(request.headers)) {
    return NextResponse.json({ error: "forbidden" }, { status: 403 });
  }
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body)
    return NextResponse.json({ error: "invalid body" }, { status: 400 });

  const { tags, ...payload } = body;
  const { data: product, error } = await admin
    .from("products")
    .insert(payload)
    .select("id")
    .single();
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });

  if (Array.isArray(tags) && product) {
    await syncProductTags(admin, product.id, tags);
  }
  return NextResponse.json({ ok: true });
}

export async function PUT(request: Request) {
  if (!validateAdmin(request.headers)) {
    return NextResponse.json({ error: "forbidden" }, { status: 403 });
  }
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body?.id)
    return NextResponse.json({ error: "invalid body" }, { status: 400 });
  const { id, tags, ...patch } = body;

  const { error } = await admin.from("products").update(patch).eq("id", id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });

  if (Array.isArray(tags)) {
    await syncProductTags(admin, id, tags);
  }
  return NextResponse.json({ ok: true });
}

async function syncProductTags(
  admin: NonNullable<ReturnType<typeof getAdminClient>>,
  productId: string,
  tagIds: string[],
) {
  await admin.from("product_tags").delete().eq("product_id", productId);
  if (tagIds.length > 0) {
    await admin
      .from("product_tags")
      .insert(tagIds.map((tag_id) => ({ product_id: productId, tag_id })));
  }
}

export async function DELETE(request: Request) {
  if (!validateAdmin(request.headers)) {
    return NextResponse.json({ error: "forbidden" }, { status: 403 });
  }
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const id = new URL(request.url).searchParams.get("id");
  if (!id) return NextResponse.json({ error: "id required" }, { status: 400 });

  const { error } = await admin.from("products").delete().eq("id", id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}
