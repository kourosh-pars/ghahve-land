/**
 * Default copy for the pages that can be edited from the admin panel.
 *
 * These values are the fallback whenever a section has never been saved to the
 * `public.site_content` table (or the table/backend is unreachable), so the
 * site always renders exactly as designed.
 */

export interface HeroContent {
  badge: string;
  titleLine1: string;
  titleLine2: string;
  description: string;
  primaryLabel: string;
  primaryHref: string;
  secondaryLabel: string;
  secondaryHref: string;
  stats: { value: string; label: string }[];
}

export interface AboutContent {
  badge: string;
  titleLine1: string;
  titleLine2: string;
  intro: string;
  valuesTitle: string;
  values: { title: string; desc: string }[];
  stats: { value: string; label: string }[];
  ctaTitle: string;
  ctaText: string;
  ctaLabel: string;
  ctaHref: string;
}

export interface FaqContent {
  title: string;
  subtitle: string;
  items: { q: string; a: string }[];
}

export interface ContactContent {
  title: string;
  subtitle: string;
  slogan: string;
  phone: string;
  phoneDisplay: string;
  email: string;
  website: string;
  websiteDisplay: string;
  hours: string;
  formTitle: string;
  branchesTitle: string;
  branchesSubtitle: string;
}

export interface ContentShapes {
  hero: HeroContent;
  about: AboutContent;
  faq: FaqContent;
  contact: ContactContent;
}

export type ContentKey = keyof ContentShapes;

export const CONTENT_KEYS: ContentKey[] = ["hero", "about", "faq", "contact"];

export const CONTENT_LABELS: Record<ContentKey, string> = {
  hero: "صفحه اصلی (هیرو)",
  about: "درباره ما",
  faq: "سوالات متداول",
  contact: "تماس با ما",
};

export const CONTENT_DEFAULTS: ContentShapes = {
  hero: {
    badge: "رُست هفتگی · تازگی تضمینی",
    titleLine1: "دانه قهوه تازه،",
    titleLine2: "از مزرعه تا فنجان شما",
    description:
      "بهترین دانه‌های قهوه عربیکا و روبوستا از مزارع منتخب دنیا؛ برشته‌شده در ایران و ارسال‌شده با عطر و طعم تازه به درِ خانه شما.",
    primaryLabel: "مشاهده محصولات",
    primaryHref: "/products",
    secondaryLabel: "داستان ما",
    secondaryHref: "/about",
    stats: [
      { value: "+۱۲", label: "نوع دانه قهوه" },
      { value: "+۵۰", label: "توزیع‌کننده همکار" },
      { value: "۴.۹", label: "امتیاز مشتریان" },
    ],
  },

  about: {
    badge: "درباره قهوه‌لند",
    titleLine1: "یک فنجان خوب،",
    titleLine2: "یک دنیا دقت",
    intro:
      "قهوه‌لند در سال ۱۳۹۸ با یک دستگاه رُست کوچک و یک رؤیای بزرگ شروع شد: رساندن قهوه‌ی واقعاً تازه به دست ایرانی‌ها. امروز با همکاری مستقیم با مزارع منتخب و تیم رُست حرفه‌ای، هر هفته دانه‌های تازه برشته می‌کنیم و در کمتر از ۴۸ ساعت به سراسر کشور ارسال می‌کنیم.",
    valuesTitle: "چرا قهوه‌لند؟",
    values: [
      {
        title: "تازگی بی‌چون‌وچرا",
        desc: "رُست هفتگی در حجم کم تا هر بسته در اوج عطر و طعم به دست شما برسد.",
      },
      {
        title: "تأمین مستقیم",
        desc: "خرید مستقیم دانه سبز از مزارع اتیوپی، کلمبیا، کنیا و سوماترا.",
      },
      {
        title: "رُست تخصصی",
        desc: "پروفایل رُست اختصاصی برای هر خاستگاه با تجهیزات دقیق.",
      },
      {
        title: "جامعه قهوه‌دوستان",
        desc: "آموزش، محتوا و رویداد برای علاقه‌مندان جدی قهوه.",
      },
    ],
    stats: [
      { value: "+۵", label: "سال تجربه رُست" },
      { value: "+۱۲", label: "خاستگاه قهوه" },
      { value: "+۲۰هزار", label: "فنجان رضایت" },
    ],
    ctaTitle: "آماده‌اید قهوه تازه را تجربه کنید؟",
    ctaText: "دانه‌های این هفته تازه از رُست بیرون آمده‌اند.",
    ctaLabel: "شروع خرید",
    ctaHref: "/products",
  },

  faq: {
    title: "سوالات متداول",
    subtitle: "پاسخ رایج‌ترین سوالات شما درباره خرید قهوه",
    items: [
      {
        q: "قهوه‌ها چه زمانی رُست می‌شوند؟",
        a: "ما هر هفته (شنبه و سه‌شنبه) دانه‌ها را رُست می‌کنیم و سفارش‌ها بلافاصله پس از رُست و خنک‌شدن بسته‌بندی و ارسال می‌شوند؛ بنابراین قهوه‌ای که دریافت می‌کنید حداکثر چند روز از رُست آن گذشته است.",
      },
      {
        q: "ارسال چقدر طول می‌کشد و هزینه آن چقدر است؟",
        a: "ارسال به تهران ۱ روز کاری و به شهرستان‌ها ۲ تا ۳ روز کاری زمان می‌برد. هزینه ارسال ۴۵,۰۰۰ تومان است و برای سفارش‌های بالای ۱,۰۰۰,۰۰۰ تومان رایگان است.",
      },
      {
        q: "کدام درجه رُست برای من مناسب است؟",
        a: "اگر به قهوه‌های میوه‌ای و اسیدی علاقه دارید، رُست روشن را انتخاب کنید. رُست متوسط متعادل‌ترین گزینه برای اکثر روش‌های دم‌آوری است و رُست تیره برای اسپرسو و قهوه‌های تلخ‌تر پیشنهاد می‌شود.",
      },
      {
        q: "تفاوت عربیکا و روبوستا چیست؟",
        a: "عربیکا طعمی لطیف‌تر، اسیدیته بیشتر و کافئین کمتر دارد، در حالی که روبوستا تلخ‌تر، پرکافئین‌تر و برای ترکیب‌های اسپرسو عالی است. در صفحه هر محصول مشخصات کامل ذکر شده است.",
      },
      {
        q: "قهوه را چگونه نگهداری کنم؟",
        a: "در ظرف دربسته، دور از نور مستقیم، گرما و رطوبت نگهداری کنید. برای حفظ حداکثری تازگی پیشنهاد می‌کنیم قهوه را طی ۴ تا ۶ هفته پس از باز شدن مصرف کنید.",
      },
      {
        q: "آیا امکان بازگشت کالا وجود دارد؟",
        a: "بله. اگر بسته‌بندی باز نشده باشد، تا ۷ روز پس از دریافت می‌توانید سفارش را مرجوع کنید. هزینه بازگشت با مشتری است مگر در موارد نقص یا آسیب در حمل‌ونقل.",
      },
      {
        q: "پرداخت چگونه انجام می‌شود؟",
        a: "پرداخت از طریق درگاه امن زرین‌پال انجام می‌شود و پس از پرداخت موفق، کد پیگیری و وضعیت سفارش در حساب کاربری شما نمایش داده می‌شود.",
      },
    ],
  },

  contact: {
    title: "تماس با ما",
    subtitle:
      "تیکت بفرستید؛ تیم پشتیبانی در سریع‌ترین زمان پاسخ می‌دهد. برای پیگیری، شماره تماس یا ایمیل خود را وارد کنید.",
    slogan: "قهوه روز سرزمینش بخر!",
    phone: "09170061161",
    phoneDisplay: "۰۹۱۷ ۰۰۶۱ ۱۶۱",
    email: "hello@ghahveland.ir",
    website: "https://ghahvesarzamin.com",
    websiteDisplay: "ghahvesarzamin.com",
    hours: "همه‌روزه از ۹ صبح تا ۹ شب",
    formTitle: "ارسال تیکت",
    branchesTitle: "شعبه‌های حضوری",
    branchesSubtitle:
      "قهوه تازه، همین‌جا دم می‌کشیم — یکی از شعبه‌ها را انتخاب کنید.",
  },
};
