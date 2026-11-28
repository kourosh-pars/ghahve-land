import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";

const ALLOWED_STATUSES = [
  "pending_payment",
  "paid",
  "failed",
  "processing",
  "shipped",
  "delivered",
  "cancelled",
];

export async function PATCH(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body?.id || !ALLOWED_STATUSES.includes(body.status)) {
    return NextResponse.json({ error: "invalid body" }, { status: 400 });
  }

  const { error } = await admin
    .from("orders")
    .update({ status: body.status })
    .eq("id", body.id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}
