import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";

/** PATCH { id, is_admin } — promote/demote. */
export async function PATCH(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body?.id || typeof body.is_admin !== "boolean") {
    return NextResponse.json({ error: "invalid body" }, { status: 400 });
  }
  const { error } = await admin
    .from("profiles")
    .update({ is_admin: body.is_admin })
    .eq("id", body.id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}

/** POST { id, action: "ban" | "unban" } */
export async function POST(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );
  const body = await request.json().catch(() => null);
  if (!body?.id || !["ban", "unban"].includes(body.action)) {
    return NextResponse.json({ error: "invalid body" }, { status: 400 });
  }
  const { error } = await admin.auth.admin.updateUserById(body.id, {
    ban_duration: body.action === "ban" ? "876000h" : "none",
  });
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}
