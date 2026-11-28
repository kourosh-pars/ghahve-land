import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";
import { CONTENT_KEYS, type ContentKey } from "@/lib/content-defaults";

export async function PUT(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );

  const body = (await request.json().catch(() => null)) as {
    key?: string;
    data?: unknown;
  } | null;

  const key = body?.key as ContentKey | undefined;
  if (!key || !CONTENT_KEYS.includes(key)) {
    return NextResponse.json({ error: "invalid section" }, { status: 400 });
  }
  if (
    !body?.data ||
    typeof body.data !== "object" ||
    Array.isArray(body.data)
  ) {
    return NextResponse.json({ error: "invalid data" }, { status: 400 });
  }

  const { error } = await admin.from("site_content").upsert(
    {
      key,
      data: body.data,
      updated_at: new Date().toISOString(),
    },
    { onConflict: "key" },
  );

  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}
