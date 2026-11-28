/**
 * Contact details & physical branches.
 *
 * Values transcribed from the business card (قهوه اصیل / ghahvesarzamin.com).
 * Double-check the addresses before going live — a couple of words on the card
 * were hard to read; everything is editable in this single file.
 */

export const CONTACT = {
  /** main mobile line printed on the card: ۰۹۱۷ ۰۰۶۱ ۱۶۱ */
  phone: "09170061161",
  phoneDisplay: "۰۹۱۷ ۰۰۶۱ ۱۶۱",
  website: "https://ghahvesarzamin.com",
  websiteDisplay: "ghahvesarzamin.com",
  email: "hello@ghahveland.ir",
  hours: "همه‌روزه از ۹ صبح تا ۹ شب",
  slogan: "قهوه روز سرزمینش بخر!",
} as const;

export interface Branch {
  name: string;
  address: string;
  phone: string;
}

export const BRANCHES: Branch[] = [
  {
    name: "شعبه فرهنگ‌شهر",
    address: "فرهنگ‌شهر، بعد از سجادیه ۲",
    phone: "09172900391",
  },
  {
    name: "شعبه امیرکبیر",
    address: "بلوار امیرکبیر، نبش پل امام حسن",
    phone: "09172900392",
  },
  {
    name: "شعبه ستارخان",
    address: "خیابان ستارخان، روبه‌روی مجتمع فامنون",
    phone: "09172900393",
  },
  {
    name: "شعبه جمران",
    address: "بلوار جمران، روبه‌روی بیمه ۳",
    phone: "09172900394",
  },
  {
    name: "شعبه قائینی",
    address: "قائینی شمالی، به سمت دروازه کارون، نبش پاساژ مهتاب",
    phone: "09172900395",
  },
  {
    name: "شعبه مدرسه‌خان",
    address: "نبش مدرسه‌خان، روبه‌روی بازار حاجی",
    phone: "09172900396",
  },
  {
    name: "شعبه نادر",
    address: "خیابان نادر، نبش کوچه ۳۴، روبه‌روی اداره کشاورزی",
    phone: "09172900398",
  },
  {
    name: "شعبه آفرینش",
    address: "بلوار آفرینش، بین هاشم‌آباد و کوچه ۳۴ دشتی",
    phone: "09172900399",
  },
];

/** Google Maps search link for an address (no API key needed). */
export function mapUrl(address: string): string {
  return `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(
    address,
  )}`;
}
