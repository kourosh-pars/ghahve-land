import { z } from "zod";

export const addressSchema = z.object({
  full_name: z.string().trim().min(2, "نام و نام خانوادگی را کامل وارد کنید"),
  phone: z
    .string()
    .trim()
    .regex(
      /^09\d{9}$/,
      "شماره موبایل معتبر نیست (مثال: ۰۹۱۲۳۴۵۶۷۸۹ را با ارقام انگلیسی وارد کنید)",
    ),
  province: z.string().trim().min(2, "استان را انتخاب کنید"),
  city: z.string().trim().min(2, "شهر را وارد کنید"),
  address: z.string().trim().min(10, "نشانی کامل پستی را وارد کنید"),
  postal_code: z.string().trim().optional(),
});

export type AddressInput = z.infer<typeof addressSchema>;

export const checkoutLineSchema = z.object({
  product_id: z.string().min(1),
  weight_g: z.number().int().positive(),
  qty: z.number().int().min(1).max(99),
});

export type CheckoutLine = z.infer<typeof checkoutLineSchema>;

export const IRAN_PROVINCES = [
  "آذربایجان شرقی",
  "آذربایجان غربی",
  "اردبیل",
  "اصفهان",
  "البرز",
  "ایلام",
  "بوشهر",
  "تهران",
  "چهارمحال و بختیاری",
  "خراسان جنوبی",
  "خراسان رضوی",
  "خراسان شمالی",
  "خوزستان",
  "زنجان",
  "سمنان",
  "سیستان و بلوچستان",
  "فارس",
  "قزوین",
  "قم",
  "کردستان",
  "کرمان",
  "کرمانشاه",
  "کهگیلویه و بویراحمد",
  "گلستان",
  "گیلان",
  "لرستان",
  "مازندران",
  "مرکزی",
  "هرمزگان",
  "همدان",
  "یزد",
] as const;
