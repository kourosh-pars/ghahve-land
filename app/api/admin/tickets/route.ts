import { NextResponse } from "next/server";
import { getAdminClient } from "@/lib/supabase/admin";

const STATUSES = ["open", "answered", "closed"] as const;
type TicketStatus = (typeof STATUSES)[number];

export async function PATCH(request: Request) {
  const admin = getAdminClient();
  if (!admin)
    return NextResponse.json(
      { error: "backend not configured" },
      { status: 500 },
    );

  const body = (await request.json().catch(() => null)) as {
    id?: string;
    status?: TicketStatus;
    reply?: string;
  } | null;
  if (!body?.id)
    return NextResponse.json({ error: "id required" }, { status: 400 });

  const patch: Record<string, unknown> = {
    updated_at: new Date().toISOString(),
  };

  if (body.status !== undefined) {
    if (!STATUSES.includes(body.status)) {
      return NextResponse.json({ error: "invalid status" }, { status: 400 });
    }
    patch.status = body.status;
    patch.is_read = true;
  }

  if (body.reply !== undefined) {
    const reply = body.reply.trim();
    patch.reply = reply || null;
    if (reply) {
      patch.replied_at = new Date().toISOString();
      // answering a ticket closes the "open" state unless told otherwise
      if (body.status === undefined) patch.status = "answered";
      patch.is_read = true;
    }
  }

  const { error } = await admin
    .from("contact_messages")
    .update(patch)
    .eq("id", body.id);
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

  const { error } = await admin.from("contact_messages").delete().eq("id", id);
  if (error)
    return NextResponse.json({ error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true });
}
