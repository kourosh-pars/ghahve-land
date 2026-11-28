import { NextResponse } from "next/server";
import { createClient } from "@/lib/supabase/server";
import { getAdminClient } from "@/lib/supabase/admin";
import { zarinpalConfigured, zarinpalRequest } from "@/lib/zarinpal";
import { FREE_SHIPPING_THRESHOLD, SHIPPING_FEE } from "@/lib/constants";
import {
  addressSchema,
  checkoutLineSchema,
  type CheckoutLine,
} from "@/lib/schemas";

export async function POST(request: Request) {
  // 1. Auth
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) {
    return NextResponse.json(
      { error: "ابتدا وارد حساب کاربری شوید" },
      { status: 401 },
    );
  }

  // 2. Validate payload
  const body = await request.json().catch(() => null);
  if (!body)
    return NextResponse.json({ error: "درخواست نامعتبر است" }, { status: 400 });
  const address = addressSchema.safeParse(body.address);
  const rawLines: unknown[] = Array.isArray(body.lines) ? body.lines : [];
  const parsedLines = rawLines.map((l) => checkoutLineSchema.safeParse(l));
  if (
    !address.success ||
    parsedLines.length === 0 ||
    parsedLines.some((p) => !p.success)
  ) {
    return NextResponse.json(
      { error: "اطلاعات ارسال ناقص است" },
      { status: 400 },
    );
  }
  const validLines = parsedLines
    .filter((p): p is { success: true; data: CheckoutLine } => p.success)
    .map((p) => p.data);

  const admin = getAdminClient();
  if (!admin) {
    return NextResponse.json(
      {
        error:
          "اتصال به پایگاه‌داده برقرار نیست (متغیرهای محیطی تنظیم نشده‌اند)",
      },
      { status: 500 },
    );
  }

  // 3. Re-price from DB (never trust client prices)
  const { data: products, error: productError } = await admin
    .from("products")
    .select("id, name, prices, stock")
    .in(
      "id",
      validLines.map((l) => l.product_id),
    );
  if (productError || !products) {
    return NextResponse.json(
      { error: "خطا در خواندن محصولات" },
      { status: 500 },
    );
  }

  let subtotal = 0;
  const orderItems: {
    product_id: string;
    name: string;
    weight_g: number;
    qty: number;
    unit_price: number;
    line_total: number;
  }[] = [];

  for (const line of validLines) {
    const product = products.find((p) => p.id === line.product_id);
    if (!product) {
      return NextResponse.json(
        { error: "محصولی در سفارش یافت نشد" },
        { status: 400 },
      );
    }
    const variant = (
      product.prices as { weight_g: number; price: number }[]
    ).find((v) => v.weight_g === line.weight_g);
    if (!variant) {
      return NextResponse.json(
        { error: "وزن انتخاب‌شده نامعتبر است" },
        { status: 400 },
      );
    }
    if (product.stock < line.qty) {
      return NextResponse.json(
        {
          error: `موجودی «${product.name}» کافی نیست (موجودی: ${product.stock})`,
        },
        { status: 409 },
      );
    }
    const lineTotal = variant.price * line.qty;
    subtotal += lineTotal;
    orderItems.push({
      product_id: product.id,
      name: product.name,
      weight_g: line.weight_g,
      qty: line.qty,
      unit_price: variant.price,
      line_total: lineTotal,
    });
  }

  if (subtotal <= 0) {
    return NextResponse.json({ error: "سبد خرید خالی است" }, { status: 400 });
  }

  const shippingFee = subtotal >= FREE_SHIPPING_THRESHOLD ? 0 : SHIPPING_FEE;
  const payable = subtotal + shippingFee;

  // 4. Zarinpal payment request
  if (!zarinpalConfigured()) {
    return NextResponse.json(
      { error: "درگاه پرداخت تنظیم نشده است (ZARINPAL_MERCHANT_ID)" },
      { status: 500 },
    );
  }

  const payment = await zarinpalRequest({
    amount: payable,
    description: `سفارش از قهوه‌لند — ${user.email ?? "کاربر"}`,
    email: user.email,
    mobile: address.data.phone,
  });
  if (!payment.ok) {
    return NextResponse.json({ error: payment.error }, { status: 502 });
  }

  // 5. Create pending order
  const { data: order, error: orderError } = await admin
    .from("orders")
    .insert({
      user_id: user.id,
      status: "pending_payment",
      total_amount: subtotal,
      shipping_fee: shippingFee,
      payable_amount: payable,
      authority: payment.authority,
      ref_id: null,
      address: {
        full_name: address.data.full_name,
        phone: address.data.phone,
        province: address.data.province,
        city: address.data.city,
        address: address.data.address,
        postal_code: address.data.postal_code ?? "",
      },
    })
    .select("id")
    .single();

  if (orderError || !order) {
    return NextResponse.json({ error: "خطا در ثبت سفارش" }, { status: 500 });
  }

  const { error: itemsError } = await admin
    .from("order_items")
    .insert(orderItems.map((item) => ({ ...item, order_id: order.id })));
  if (itemsError) {
    return NextResponse.json(
      { error: "خطا در ثبت اقلام سفارش" },
      { status: 500 },
    );
  }

  // The order now owns these lines — clear the user's persisted cart.
  await admin.from("cart_items").delete().eq("user_id", user.id);

  return NextResponse.json({ url: payment.url, authority: payment.authority });
}
