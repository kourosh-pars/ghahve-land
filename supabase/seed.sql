-- GhahveLand seed data (runs on `supabase db reset` after migrations)
-- Prices are in Toman. Images are local placeholder artwork in /public/images.

-- ----------------------------------------------------------------
-- Categories
-- ----------------------------------------------------------------
insert into public.categories (name, slug, icon, sort) values
  ('اسپشیالیتی', 'specialty', '✨', 1),
  ('عربیکا', 'arabica', '🍒', 2),
  ('روبوستا', 'robusta', '☕', 3),
  ('ترکیبی', 'blends', '🎯', 4);

-- ----------------------------------------------------------------
-- Products
-- ----------------------------------------------------------------
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
(
  'ethiopia-yirgacheffe',
  'قهوه اتیوپی یرگاشف',
  'Ethiopia Yirgacheffe',
  E'یرگاشف، زادگاه قهوه‌های اسپشیالیتی، با عطر گل یاس و اسیدیته درخشان لیمو. این قهوه با فرآوری شسته، تمیزترین و میوه‌ای‌ترین تجربه را به شما می‌دهد.\n\nپیشنهاد دم‌آوری: V60 و Chemex با آب ۹۲ درجه.',
  'اتیوپی',
  'روشن',
  'شسته',
  ARRAY['گل یاس', 'لیمو', 'عسل'],
  '[{"weight_g": 250, "price": 225000}, {"weight_g": 500, "price": 430000}, {"weight_g": 1000, "price": 820000}]',
  40, true, true,
  (select id from public.categories where slug = 'specialty'),
  ARRAY['/images/p1.svg']
),
(
  'colombia-supremo',
  'قهوه کلمبیا سوپریمو',
  'Colombia Supremo',
  E'سوپریموی کلمبیا با رُست متوسط، ترکیبی متعادل از شیرینی کارامل و اسیدیته ملایم سیب قرمز دارد. انتخابی مطمئن برای شروع روز.\n\nمناسب برای تمام روش‌های دم‌آوری.',
  'کلمبیا',
  'متوسط',
  'شسته',
  ARRAY['کارامل', 'فندق', 'سیب قرمز'],
  '[{"weight_g": 250, "price": 195000}, {"weight_g": 500, "price": 370000}, {"weight_g": 1000, "price": 700000}]',
  60, false, true,
  (select id from public.categories where slug = 'arabica'),
  ARRAY['/images/p2.svg']
),
(
  'brazil-santos',
  'قهوه برزیل سانتوس',
  'Brazil Santos',
  E'قهوه‌ای کلاسیک با بدنه سنگین و نت‌های شکلات و بادام. سانتوس با فرآوری طبیعی شیرینی بالایی دارد و برای قهوه‌ساز و موکاپات عالی است.',
  'برزیل',
  'متوسط',
  'طبیعی',
  ARRAY['شکلات', 'بادام', 'ملاس'],
  '[{"weight_g": 250, "price": 165000}, {"weight_g": 500, "price": 310000}, {"weight_g": 1000, "price": 590000}]',
  75, false, false,
  (select id from public.categories where slug = 'arabica'),
  ARRAY['/images/p3.svg']
),
(
  'kenya-aa',
  'قهوه کنیا AA',
  'Kenya AA',
  E'کنیا AA با سایز دانه درشت و اسیدیته درخشان، یکی از محبوب‌ترین قهوه‌های آفریقاست. نت‌های توت سیاه و گریپ‌فروت آن در رُست روشن می‌درخشد.',
  'کنیا',
  'روشن',
  'شسته',
  ARRAY['توت سیاه', 'گریپ‌فروت', 'شکر قهوه‌ای'],
  '[{"weight_g": 250, "price": 245000}, {"weight_g": 500, "price": 470000}, {"weight_g": 1000, "price": 900000}]',
  30, true, false,
  (select id from public.categories where slug = 'specialty'),
  ARRAY['/images/p4.svg']
),
(
  'sumatra-mandheling',
  'قهوه سوماترا ماندهلینگ',
  'Sumatra Mandheling',
  E'ماندهلینگ سوماترا با بدنه پر و نت‌های خاکی و کاکائویی، قهوه‌ای سنگین و پیچیده برای طرفداران طعم‌های تیره و ادویه‌ای است.',
  'اندونزی',
  'تیره',
  'نیمه‌شسته',
  ARRAY['کاکائو', 'ادویه', 'خاک جنگلی'],
  '[{"weight_g": 250, "price": 205000}, {"weight_g": 500, "price": 390000}, {"weight_g": 1000, "price": 740000}]',
  45, false, false,
  (select id from public.categories where slug = 'arabica'),
  ARRAY['/images/p5.svg']
),
(
  'guatemala-antigua',
  'قهوه گواتمالا آنتیگوا',
  'Guatemala Antigua',
  E'آنتیگوآی گواتمالا از خاک آتشفشانی می‌آید؛ ترکیبی از شکلات تلخ و اسیدیته مرکبات با ته‌مایه‌ای دودی. قهوه‌ای ماندگار و خوش‌عطر.',
  'گواتمالا',
  'متوسط',
  'شسته',
  ARRAY['شکلات تلخ', 'مرکبات', 'دود'],
  '[{"weight_g": 250, "price": 215000}, {"weight_g": 500, "price": 410000}, {"weight_g": 1000, "price": 780000}]',
  50, false, false,
  (select id from public.categories where slug = 'arabica'),
  ARRAY['/images/p6.svg']
),
(
  'costa-rica-tarrazu',
  'قهوه کاستاریکا تارازو',
  'Costa Rica Tarrazu',
  E'تارازو از مناطق مرتفع کاستاریکا، با عطر گل و شیرینی عسل و پرتقال، یکی از تمیزترین قهوه‌های آمریکای مرکزی است.',
  'کاستاریکا',
  'روشن',
  'شسته',
  ARRAY['عسل', 'پرتقال', 'شکوفه'],
  '[{"weight_g": 250, "price": 235000}, {"weight_g": 500, "price": 450000}, {"weight_g": 1000, "price": 860000}]',
  25, true, false,
  (select id from public.categories where slug = 'specialty'),
  ARRAY['/images/p7.svg']
),
(
  'vietnam-robusta',
  'قهوه ویتنام روبوستا',
  'Vietnam Robusta',
  E'روبوستای ویتنام با کافئین بالا و کرمای غلیظ، پایه عالی برای اسپرسوهای پرکشش است. نت‌های کاکائو و مغزها با تلخی کامل.',
  'ویتنام',
  'تیره',
  'طبیعی',
  ARRAY['کاکائو', 'مغزها', 'غلات'],
  '[{"weight_g": 500, "price": 280000}, {"weight_g": 1000, "price": 530000}]',
  80, false, false,
  (select id from public.categories where slug = 'robusta'),
  ARRAY['/images/p8.svg']
),
(
  'uganda-robusta',
  'قهوه اوگاندا روبوستا',
  'Uganda Robusta',
  E'روبوستای اوگاندا با بدنه قوی و نت‌های شکلاتی، برای ترکیب‌های اسپرسو و نوشیدنی‌های شیر پایه عالی است.',
  'اوگاندا',
  'تیره',
  'طبیعی',
  ARRAY['شکلات', 'خاک', 'غلات'],
  '[{"weight_g": 500, "price": 250000}, {"weight_g": 1000, "price": 480000}]',
  65, false, false,
  (select id from public.categories where slug = 'robusta'),
  ARRAY['/images/p9.svg']
),
(
  'espresso-blend',
  'بلند اسپرسو ۷۰/۳۰',
  'Espresso Blend 70/30',
  E'ترکیب ۷۰٪ عربیکا و ۳۰٪ روبوستا با رُست تیره، ساخته‌شده برای شات‌های اسپرسوی خامه‌ای و تلخ‌دوست. انتخاب بارستاها.',
  'ترکیبی',
  'تیره',
  'ترکیبی',
  ARRAY['کاکائو', 'کارامل', 'خامه'],
  '[{"weight_g": 250, "price": 185000}, {"weight_g": 500, "price": 350000}, {"weight_g": 1000, "price": 660000}]',
  90, false, true,
  (select id from public.categories where slug = 'blends'),
  ARRAY['/images/p10.svg']
),
(
  'arabica-house-blend',
  'ترکیب عربیکا ۱۰۰٪',
  'Arabica House Blend 100%',
  E'ترکیبی خانگی از سه خاستگاه عربیکا با رُست متوسط؛ شیرینی فندق و عسل با اسیدیته ملایم. قهوه‌ای روزمره که خسته نمی‌کند.',
  'ترکیبی',
  'متوسط',
  'ترکیبی',
  ARRAY['فندق', 'عسل', 'کلوچه'],
  '[{"weight_g": 250, "price": 175000}, {"weight_g": 500, "price": 330000}, {"weight_g": 1000, "price": 620000}]',
  100, false, true,
  (select id from public.categories where slug = 'blends'),
  ARRAY['/images/p11.svg']
),
(
  'india-monsoon-malabar',
  'قهوه هند مونسون مالابار',
  'India Monsoon Malabar',
  E'دانه‌های مالابار که با بادهای مونسون فرآوری می‌شوند، بدنه‌ای سنگین و طعم‌های ادویه‌ای و چوبی دارند. قهوه‌ای خاص برای طبع‌های ماجراجو.',
  'هند',
  'تیره',
  'مونسون',
  ARRAY['ادویه', 'چوب', 'کاکائو'],
  '[{"weight_g": 250, "price": 199000}, {"weight_g": 500, "price": 380000}, {"weight_g": 1000, "price": 720000}]',
  35, true, false,
  (select id from public.categories where slug = 'arabica'),
  ARRAY['/images/p12.svg']
);

-- ----------------------------------------------------------------
-- Making the first user an admin:
--   1) sign up through the store UI
--   2) run in Supabase Studio SQL editor:
--      update public.profiles set is_admin = true where id = '<user-id>';
-- ----------------------------------------------------------------
