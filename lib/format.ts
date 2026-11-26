// Persian formatting helpers: numbers, Toman currency, Jalali dates.

const faDigits = ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"];

export function faNum(value: number | string): string {
  return String(value).replace(/[0-9]/g, (d) => faDigits[Number(d)]);
}

/** 185000 -> "۱۸۵٬۰۰۰" */
export function faGroup(value: number): string {
  return faNum(Math.round(value).toLocaleString("en-US"));
}

/** 185000 -> "۱۸۵٬۰۰۰ تومان" */
export function toman(value: number): string {
  return `${faGroup(value)} تومان`;
}

/** 1250000 -> "۱٬۲۵۰٬۰۰۰" (unit-less, e.g. for admin tables) */
export function faCompact(value: number): string {
  return faGroup(value);
}

/** Jalali date: "۲۶ آبان ۱۴۰۵" */
export function jalaliDate(iso: string | Date | null | undefined): string {
  if (!iso) return "—";
  const d = typeof iso === "string" ? new Date(iso) : iso;
  if (Number.isNaN(d.getTime())) return "—";
  try {
    return new Intl.DateTimeFormat("fa-IR", {
      year: "numeric",
      month: "long",
      day: "numeric",
      calendar: "persian",
    }).format(d);
  } catch {
    return d.toLocaleDateString("fa-IR");
  }
}

/** Jalali datetime: "۲۶ آبان ۱۴۰۵، ۱۴:۳۰" */
export function jalaliDateTime(iso: string | Date | null | undefined): string {
  if (!iso) return "—";
  const d = typeof iso === "string" ? new Date(iso) : iso;
  if (Number.isNaN(d.getTime())) return "—";
  try {
    return new Intl.DateTimeFormat("fa-IR", {
      year: "numeric",
      month: "long",
      day: "numeric",
      hour: "2-digit",
      minute: "2-digit",
      calendar: "persian",
    }).format(d);
  } catch {
    return d.toLocaleString("fa-IR");
  }
}

/** "fa-IR" locale string for input type=date is not Persian; keep helper for display only. */
export const ROAST_STYLES: Record<string, string> = {
  "روشن": "bg-amber-100 text-amber-900",
  "متوسط": "bg-orange-100 text-orange-900",
  "تیره": "bg-stone-700 text-stone-100",
};
