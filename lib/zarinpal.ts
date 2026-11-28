// Zarinpal v4 REST integration (server-only).
// Sandbox:  https://sandbox.zarinpal.com/pg/v4/payment/...
// Live:     https://payment.zarinpal.com/pg/v4/payment/...
import { SITE_URL } from "@/lib/constants";

const SANDBOX = process.env.ZARINPAL_SANDBOX === "true";

function baseUrl() {
  return SANDBOX
    ? "https://sandbox.zarinpal.com"
    : "https://payment.zarinpal.com";
}

export function zarinpalMerchantId() {
  return process.env.ZARINPAL_MERCHANT_ID ?? "";
}

export function zarinpalConfigured() {
  return Boolean(zarinpalMerchantId());
}

export async function zarinpalRequest(params: {
  amount: number; // Toman
  description: string;
  email?: string;
  mobile?: string;
}): Promise<
  { ok: true; authority: string; url: string } | { ok: false; error: string }
> {
  try {
    const res = await fetch(`${baseUrl()}/pg/v4/payment/request.json`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({
        merchant_id: zarinpalMerchantId(),
        amount: params.amount,
        callback_url: `${SITE_URL}/payment/result`,
        description: params.description,
        metadata: {
          email: params.email,
          mobile: params.mobile,
        },
      }),
      cache: "no-store",
    });
    const json = await res.json();
    if (json?.data?.authority) {
      return {
        ok: true,
        authority: json.data.authority,
        url: `${baseUrl()}/pg/StartPay/${json.data.authority}`,
      };
    }
    const msg =
      json?.errors?.message ?? json?.errors?.code ?? "خطای نامشخص از زرین‌پال";
    return { ok: false, error: String(msg) };
  } catch (err) {
    return { ok: false, error: `اتصال به زرین‌پال برقرار نشد: ${String(err)}` };
  }
}

export async function zarinpalVerify(params: {
  amount: number; // Toman
  authority: string;
}): Promise<{ ok: true; refId: string } | { ok: false; error: string }> {
  try {
    const res = await fetch(`${baseUrl()}/pg/v4/payment/verify.json`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({
        merchant_id: zarinpalMerchantId(),
        amount: params.amount,
        authority: params.authority,
      }),
      cache: "no-store",
    });
    const json = await res.json();
    if (json?.data?.code === 100 || json?.data?.code === 101) {
      return { ok: true, refId: String(json.data.ref_id) };
    }
    return {
      ok: false,
      error: String(
        json?.errors?.message ?? json?.data?.code ?? "تأیید پرداخت ناموفق",
      ),
    };
  } catch (err) {
    return { ok: false, error: `اتصال به زرین‌پال برقرار نشد: ${String(err)}` };
  }
}
