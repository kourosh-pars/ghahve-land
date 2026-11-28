-- Imported product catalog (122 items).
-- Source list cleaned: no third-party brand names or URLs.
-- Images stored locally under /public/images/imported.
-- Idempotent: existing slugs are skipped.

-- Extra categories for non-bean items
insert into public.categories (name, slug, icon, sort) values
  ('چای و دمنوش', 'tea', '🍵', 5),
  ('نوشیدنی فوری', 'instant', '🥤', 6),
  ('لوازم و ظروف', 'gear', '🥄', 7),
  ('شوینده و نظافت', 'care', '🧼', 8)
on conflict (slug) do nothing;

-- Remove the original demo catalog (replaced by the real list)
delete from public.products where slug in (
  'ethiopia-yirgacheffe','colombia-supremo','brazil-santos','kenya-aa',
  'sumatra-mandheling','guatemala-antigua','costa-rica-tarrazu','vietnam-robusta',
  'uganda-robusta','espresso-blend','arabica-house-blend','india-monsoon-malabar'
);

insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-100-tam-kynz-tlayy', 'دانه قهوه عربیکا 100% تام کینز ( طلایی)', 'danh ghhvh arbyka 100 tam kynz tlayy', 'دانه قهوه عربیکا 100% تام کینز ( طلایی)',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":300000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-100-tam-kynz-tlayy-1.jpg','/images/imported/danh-ghhvh-arbyka-100-tam-kynz-tlayy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-70-rvbvsta-kvly-sbz', 'دانه قهوه ۷۰% روبوستا کولی ( سبز)', 'danh ghhvh 70 rvbvsta kvly sbz', 'دانه قهوه ۷۰% روبوستا کولی ( سبز)',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1310000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-70-rvbvsta-kvly-sbz-1.png','/images/imported/danh-ghhvh-70-rvbvsta-kvly-sbz-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-90-rvbvsta-kvly-zrd', 'دانه قهوه ۹۰% روبوستا کولی (زرد)', 'danh ghhvh 90 rvbvsta kvly zrd', 'دانه قهوه ۹۰% روبوستا کولی (زرد)',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1290000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-90-rvbvsta-kvly-zrd-1.png','/images/imported/danh-ghhvh-90-rvbvsta-kvly-zrd-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-rabyn-hvd-100-rbvsta', 'قهوه رابین هود ۱۰۰% ربوستا', 'ghhvh rabyn hvd 100 rbvsta', 'قهوه رابین هود ۱۰۰% ربوستا در بسته ۱ کیلوگرمی، تجربه ی عالی عطر و طعم قهوه ربوستا پس اگر به دنبال قیمت کمتر، چربی و قند کمتری هستید، با مصرف قهوه ی رابین هود می توانید از طعم آن لذت ببرید.',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":100,"price":1549000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-rabyn-hvd-100-rbvsta-1.jpg','/images/imported/ghhvh-rabyn-hvd-100-rbvsta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-jk-v-danh-shramyz-70-rbvsta-30-arbyka', 'قهوه جک و دانه سحرآمیز ۷۰ ربوستا ۳۰ عربیکا', 'ghhvh jk v danh shramyz 70 rbvsta 30 arbyka', 'اگر شما هم جزو آن دسته از افرادی هستید که علاقه زیادی به کافئین دارند و همچنان می خواهند بوی خوش قهوه عربیکا را استشمام کنند، ما به شما قهوه میکس جک و دانه سحرآمیز را معرفی می کنیم. این قهوه میکس شده حاوی ۷۰% قهوه ربوستا و ۳۰% قهوه عربیکا است. با نگهداری این قهوه در جای خشک و خنک عمر دانه های قهوه خود را افرایش خواهید داد.',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1789000}]'::jsonb, 25, false, true,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/ghhvh-jk-v-danh-shramyz-70-rbvsta-30-arbyka-1.jpg','/images/imported/ghhvh-jk-v-danh-shramyz-70-rbvsta-30-arbyka-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rbvsta-100-kvly-ghrmz', 'دانه قهوه ربوستا ۱۰۰% کولی (قرمز)', 'danh ghhvh rbvsta 100 kvly ghrmz', 'دانه قهوه ربوستا ۱۰۰% کولی (قرمز)',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":100,"price":1250000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/danh-ghhvh-rbvsta-100-kvly-ghrmz-1.png','/images/imported/danh-ghhvh-rbvsta-100-kvly-ghrmz-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-shnl-ghrmzy-100-arbyka', 'قهوه شنل قرمزی ۱۰۰% عربیکا', 'ghhvh shnl ghrmzy 100 arbyka', 'دانه قهوه شنل قرمزی ۱۰۰% عربیکا، ۱ کیلوگرمی، ترش ترین قهوه‌لند، با طعم بی نظیر خود تمامی انتظارات شما را از یک فنجان قهوه لذیذ برآورده می کند.',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":100,"price":2669000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/ghhvh-shnl-ghrmzy-100-arbyka-1.jpg','/images/imported/ghhvh-shnl-ghrmzy-100-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-shazdh-kvchvlv-40-rbvsta-60-arbyka', 'قهوه شازده کوچولو ۴۰ ربوستا ۶۰ عربیکا', 'ghhvh shazdh kvchvlv 40 rbvsta 60 arbyka', 'قهوه شازده کوچولو با درصدهای ۶۰ عربیکا و ۴۰ ربوستا، می تواند نیاز روزانه ی شما را به انرژی تامین کنند تا در کنار کافئین، از طعم عربیکای غالب آن نیز بهره ببرید. این قهوه میکس که از دو نژاد متفاوت ربوستا و عربیکا تولید شده با بهترین درجه ی رست ارائه شده است.',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2219000}]'::jsonb, 25, false, true,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-shazdh-kvchvlv-40-rbvsta-60-arbyka-1.jpg','/images/imported/ghhvh-shazdh-kvchvlv-40-rbvsta-60-arbyka-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-rapanzl-80arbyka-20-rbvsta', 'قهوه راپانزل ۸۰عربیکا ۲۰ ربوستا', 'ghhvh rapanzl 80arbyka 20 rbvsta', 'قهوه راپانزل قهوه ۸۰عربیکا ۲۰ ربوستا ترکیبی از مناطق ( افریقا -اسیا و امریکای جنوبی ) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم و عطر زیاد و کافین بیشتر نسبت به قهوه عربیکا میپسندند . این قهوه برای دم اوری با ماشین اسپرسو و فرنچ پرس و موکاپات مناسب میباشد . طعم‌یادی قهوه راپانزل ؛ گرم، عمیق و دلنشین قهوه راپونزل انتخابی جذاب برای دوست‌داران قهوه‌هایی با طعم‌های گرم، کلاسیک و ماندگار است. این قهوه با ترکیب هوشمندانه‌ی شکلات شیری، آجیل و ادویه‌های گرم، فنجانی متعادل و خوش‌ساخت ارائه می‌دهد که هم برای نوشیدن روزانه و هم برای لحظات آرام و تأمل‌برانگیز ایده‌آل است. نت‌های ابتدایی؛ شکلات شیری 🍫 در اولین برخورد، طعم شکلات شیری به‌وضوح احساس می‌شود؛ طعمی نرم، شیرین و دلپذیر که حس راحتی و رضایت را از همان جرعه‌ی اول به همراه دارد. این ویژگی باعث می‌شود قهوه راپونزل برای افرادی که قهوه‌های ملایم و شکلاتی را ترجیح می‌دهند، بسیار دوست‌داشتنی باشد. نت‌های میانی؛ آجیل و عمق طعمی 🌰 پس از نت‌های شکلاتی، طعم آجیل به‌آرامی خود را نشان می‌دهد و ساختار قهوه را عمیق‌تر می‌کند. این نت آجیلی، نقش مهمی در ایجاد پس‌مزه‌ای قابل تشخیص و ماندگار دارد و باعث می‌شود فنجان قهوه شخصیتی منسجم و حرفه‌ای پیدا کند. نت‌های پایانی؛ ادویه‌های گرم و حس ماندگار 🌿 در انتهای طعم، ادویه‌های گرم ظاهر می‌شوند؛ یادآور دارچین ملایم یا ادویه‌های شیرین شرقی که بدون تندی آزاردهنده، گرما و پیچیدگی خاصی به قهوه می‌بخشند. این نت‌ها باعث می‌شوند قهوه راپونزل حس گرم، صمیمی و آرامش‌بخشی در دهان باقی بگذارد. ویژگی‌های حسی قهوه راپونزل اسیدیته: متوسط و متعادل شیرینی: ملایم و طبیعی تنواری (Body): متوسط پس‌مزه: آج...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2419000}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-rapanzl-80arbyka-20-rbvsta-1.jpg','/images/imported/ghhvh-rapanzl-80arbyka-20-rbvsta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-zvrv-80-rvbsta-20-arbyka', 'قهوه زورو ۸۰ روبستا ۲۰ عربیکا', 'ghhvh zvrv 80 rvbsta 20 arbyka', 'قهوه زورو ۸۰ روبستا ۲۰ عربیکا ۸۰ روبستا ۲۰ عربیکا، ترکیبی از مناطق(اسیا و امریکای جنوبی)برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم بسیار تلخ و کافین نسبتا بالا و طعم وعطر زیاد میپسندند.این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد .۸۰ روبستا ۲۰ عربیکا، ترکیبی از مناطق(اسیا و امریکای جنوبی)برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم بسیار تلخ و کافین نسبتا بالا و طعم وعطر زیاد میپسندند.این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد . طعم‌یادی قهوه زورو؛ تند، تاریک و بی‌پروا قهوه زورو قهوه‌ای است برای سلیقه‌های جسور؛ قهوه‌ای که با طعم‌های ادویه‌ای، تلخی بالا و تنواری زیاد شناخته می‌شود و از همان جرعه‌ی اول، قدرت و جسارت خود را آشکار می‌کند. این قهوه نه به‌دنبال ملایمت است و نه سازش؛ زورو قهوه‌ای است که حضورش را با اقتدار اعلام می‌کند و اثری ماندگار بر جای می‌گذارد. نت‌های ابتدایی؛ ادویه‌های تند و گرم 🌶️ در اولین برخورد، طعم ادویه‌ای به‌وضوح حس می‌شود؛ یادآور ادویه‌های گرم و تند که حس گرما و هیجان را به فنجان منتقل می‌کنند. این نت ادویه‌ای، طعمی خشک، نافذ و جدی دارد و باعث می‌شود قهوه زورو از همان ابتدا شخصیتی قاطع و متفاوت داشته باشد.ادویه‌ها در این قهوه نقش تزئینی ندارند، بلکه هسته‌ی اصلی طعم را تشکیل می‌دهند و فنجان را از حالت یکنواخت خارج می‌کنند. تلخی بالا؛ امضای شخصیت زورو تلخی در قهوه زورو بالا و برجسته است؛ تلخی‌ای که کاملاً هدفمند و کنترل‌شده طراحی شده است. این تلخی، تند و سوزان نیست، بلکه عمیق، خشک و ماندگار است و به‌خوبی با طعم‌های ادویه‌ای هماهنگ می‌شود.پس‌مزه‌ی تلخ این قهوه، طولانی و تأثیرگذار است و تا مد...',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1769000}]'::jsonb, 25, false, true,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/ghhvh-zvrv-80-rvbsta-20-arbyka-1.jpg','/images/imported/ghhvh-zvrv-80-rvbsta-20-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-hansl-v-grtl-50-rbvsta-50-arbyka', 'قهوه هانسل و گرتل ۵۰ % ربوستا ۵۰% عربیکا', 'ghhvh hansl v grtl 50 rbvsta 50 arbyka', 'قهوه هانسل و گرتل قهوه ترکیبی از مناطق( افریقا-اسیاشرقی و امریکاجنوبی) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را با غلظت و کافین بالا و طعم عطر زیاد میپسندند . این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد. ☕ قهوه هانسل و گرتل – ترکیب ۵۰٪ ربوستا و ۵۰٪ عربیکا ترکیب بی‌نظیر قهوه هانسل و گرتل با نسبت مساوی ۵۰٪ عربیکا و ۵۰٪ ربوستا، تجربه‌ای متعادل از عطر، طعم و انرژی را برای دوستداران واقعی قهوه فراهم می‌کند.دانه‌های عربیکا به این ترکیب عطر دل‌انگیز، طعم لطیف و اسیدیته‌ای مطبوع می‌بخشند، در حالی که ربوستا با قدرت کافئین بالاتر، کرمای غلیظ و طعمی تلخ‌تر و قوی‌تر، آن را کامل می‌کند. نتیجه‌ی این ترکیب، قهوه‌ای با عطر غنی، طعم متعادل و ماندگاری بالا است که برای اسپرسو، موکا پات و دستگاه‌های قهوه‌ساز خانگی یا حرفه‌ای انتخابی عالی محسوب می‌شود. 🔸 ویژگی‌ها: ترکیب متعادل ۵۰٪ عربیکا و ۵۰٪ ربوستا کرمای غلیظ و ماندگار عطر قوی و طعم متوازن مناسب برای اسپرسو و نوشیدنی‌های بر پایه آن انرژی‌بخش و خوش‌عطر طعم‌یادی قهوه هانسل و گرتل؛ عمیق، گرم و اصیل قهوه هانسل و گرتل نماینده‌ی قهوه‌هایی با طعم‌های کلاسیک، عمیق و اصیل است؛ قهوه‌ای که بر پایه‌ی طعم غالب آجیل رُست‌شده شکل گرفته و با تنواری بالا و تلخی متعادل، فنجانی قدرتمند و رضایت‌بخش ارائه می‌دهد. این قهوه انتخابی مطمئن برای کسانی است که به قهوه‌های جدی و بدون پیچیدگی‌های میوه‌ای علاقه دارند. نت‌های ابتدایی؛ آجیل رُست‌شده 🌰 در اولین جرعه، طعم آجیل رُست‌شده به‌وضوح خودنمایی می‌کند؛ طعمی گرم، عمیق و کمی دودی که یادآور فندق یا بادام برشته است. این نت، شخصیت اصلی قهوه هانسل و گرتل را می‌سازد و حس قهوه‌ای بالغ و حرفه‌ای ر...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2029000}]'::jsonb, 25, false, true,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-hansl-v-grtl-50-rbvsta-50-arbyka-1.jpg','/images/imported/ghhvh-hansl-v-grtl-50-rbvsta-50-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-dvn-kyshvt-60-rbvsta-40-arbyka', 'قهوه دون کیشوت ۶۰ ربوستا ۴۰ عربیکا', 'ghhvh dvn kyshvt 60 rbvsta 40 arbyka', 'قهوه دون کیشوت ۶۰ ربوستا ۴۰ عربیکا ۶۰ درصد ربوستا ۴۰ درصد عربیکا طعم‌یادی قهوه دون‌کیشوت؛ جسور، قدرتمند و بی‌مصالحه قهوه دون‌کیشوت قهوه‌ای برای همه نیست؛ این انتخابِ کسانی است که به‌دنبال طعم‌های قوی، تلخ و عمیق هستند و از قهوه انتظار شخصیت، قدرت و جسارت دارند. این قهوه با طعم‌یاد شکلات تلخ ۹۰٪ و آجیل، فنجانی سنگین، پرحجم و بی‌پروا ارائه می‌دهد که از اولین جرعه تا آخرین پس‌مزه، حضور خود را با اقتدار اعلام می‌کند. نت‌های ابتدایی؛ شکلات تلخ ۹۰٪ 🍫 در اولین برخورد، طعم شکلات تلخ ۹۰٪ به‌صورت مستقیم و بدون واسطه نمایان می‌شود؛ تلخی عمیق، خالص و جدی که یادآور شکلات‌های بسیار تلخ و حرفه‌ای است. این نت شکلاتی نه نرم و شیرین، بلکه قاطع، خشک و بالغ است و به‌خوبی نشان می‌دهد که دون‌کیشوت قهوه‌ای سازش‌ناپذیر است. نت‌های میانی؛ آجیل و ساختار طعمی 🌰 پس از تلخی اولیه، طعم آجیل به‌تدریج ظاهر می‌شود و ساختار طعمی قهوه را کامل‌تر می‌کند. این نت آجیلی، به تلخی شکلات عمق می‌بخشد و باعث می‌شود طعم‌ها تخت یا یک‌بعدی نباشند. حضور آجیل، تعادل نسبی ایجاد می‌کند؛ تعادلی که نه برای ملایم شدن، بلکه برای پیچیده‌تر شدن طعم است. تلخی بالا؛ امضای شخصیتی دون‌کیشوت تلخی در قهوه دون‌کیشوت بالا و برجسته است، اما کنترل‌شده و حرفه‌ای. این تلخی آزاردهنده یا سوزان نیست، بلکه عمیق، ماندگار و لایه‌لایه است و دقیقاً همان چیزی است که دوست‌داران قهوه‌های جدی به‌دنبال آن هستند.پس‌مزه‌ی تلخ شکلاتی این قهوه تا مدت‌ها در دهان باقی می‌ماند و تجربه‌ای قدرتمند از نوشیدن قهوه به‌جا می‌گذارد. تنواری بالا؛ فنجانی سنگین و پرقدرت یکی از مهم‌ترین ویژگی‌های دون‌کیشوت، تنواری (Body) بالای آن است. این ویژگی باعث می‌شود قهوه حس غلیظ...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1819000}]'::jsonb, 25, false, true,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/ghhvh-dvn-kyshvt-60-rbvsta-40-arbyka-1.jpg','/images/imported/ghhvh-dvn-kyshvt-60-rbvsta-40-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-shazdh-kvchvlv-40-rbvsta-60-arbyka', 'قهوه ۲۵۰ گرمی شازده کوچولو ۴۰ ربوستا ۶۰ عربیکا', 'ghhvh 250 grmy shazdh kvchvlv 40 rbvsta 60 arbyka', 'قهوه ۲۵۰ گرمی شازده کوچولو قهوه میکس شازده کوچولو ۴۰% ربوستا و ۶۰% عربیکا، در وزن ۱ کیلوگرمی، گزینه ای عالی برای کسانی که به دنبال تعادل بیشتر طعم ربوستا و عربیکا هستند. به عنوان یک عاشق قهوه عربیکا، عشق شما به قهوه یک نیروی محرکه در زندگی شماست. طرفداران قهوه به خوبی با کلماتی مانند عربیکا و ربوستا آشنا هستند. اما واقعا چقدر در مورد دانه های قهوه مورد علاقه خود می دانید؟ اگر عاشق قهوه عربیکا و طعم میوه ای آن هستید، قطعا کنجکاوید که این دانه قهوه از کجا می آید. قهوه عربیکا آب و هوای گرمسیری را ترجیح می دهد و در این مناطق رشد می کند. به همین دلیل است که بیشتر قهوه عربیکا در اطراف خط استوا کشت می شود. دانه عربیکا را از کجا باید تهیه کنیم؟ دانه های این قهوه را می توانید به صورت میکس یا ۱۰۰% عربیکا از فروشگاه اینترنتی قهوه‌لند به راحتی خریداری کنید. برای کسب اطلاعات بیشتر درباره ی دانه های عربیکا و روش تشخیص آن ها، با کارشناسان ما در ارتباط باشید . سوالات خود را از ما بپرسید. تفاوت های قهوه ربوستا و عربیکا تفاوت های زیادی بین دانه های ربوستا و عربیکا وجود دارد. در مزرعه، کشت قهوه ربوستا بسیار ساده تر است. دلیل آن این است که می تواند طیف وسیع تری از دما را تحمل کند، به ارتفاع زیاد نیاز ندارد و در برابر آفات و بیماری ها مقاوم تر است. در مورد فرآوری، دانه‌های عربیکا با دقت بیشتری چیده، دسته‌بندی و شسته می‌شوند و به همین دلیل دانه های عربیکا از مرغوبیت بیشترب برخوردار هستند. افرادی که به دنبال آرامش بیشتر هستند قهوه عربیکا را انتخاب می کنند در حالی که افرادی که در طول روز به انرژی بیشتری نیاز دارند می توانند با نوشیدن قهوه ربوستا، فعالیت های روزانه خود را بدون احساس خستگی انجام ده...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":569000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-250-grmy-shazdh-kvchvlv-40-rbvsta-60-arbyka-1.jpg','/images/imported/ghhvh-250-grmy-shazdh-kvchvlv-40-rbvsta-60-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-jk-v-danh-shramyz-70-rbvsta-30-arbyka', 'قهوه ۲۵۰ گرمی جک و دانه سحرآمیز ۷۰ ربوستا ۳۰ عربیکا', 'ghhvh 250 grmy jk v danh shramyz 70 rbvsta 30 arbyka', 'قهوه ۲۵۰ گرمی جک و دانه سحرآمیز قهوه میکس جک و دانه سحرآمیز ، در وزن ۱ کیلوگرمی، حاوی ۷۰% قهوه ربوستا و ۳۰% قهوه ی پرطرفدار عربیکا ۷ خواص Arabica Coffee در اینجا به برخی از فواید این قهوه اشاره می کنیم. این دانه ها: سرشار از آنتی اکسیدان هستند. حاوی کافئین هستند که به شما کمک می کند تا بتوانید هوشیار و متمرکز بمانید. کالری کمی دارند (بدون شیر یا شکر اضافه شده). حاوی مقادیر کمی ویتامین و مواد معدنی مانند نیاسین، منیزیم، ریبوفلاوین، منگنز و پتاسیم هستند. می توانند به شما کمک کند هیدراته بمانید. گفته می شود زمانی که در محصولات مراقبت از پوست استفاده می شود نتایج مفیدی دارند (مرطوب کننده، صاف کننده، تغذیه کننده و رنگ کننده). آرامش بخش و خوشمزه هستند. دانه عربیکا را از کجا باید تهیه کنیم؟ دانه های این قهوه را می توانید به صورت میکس یا ۱۰۰% عربیکا از فروشگاه اینترنتی قهوه‌لند به راحتی خریداری کنید. برای کسب اطلاعات بیشتر درباره ی دانه های عربیکا و روش تشخیص آن ها، با کارشناسان ما در ارتباط باشید . سوالات خود را از ما بپرسید. قهوه ربوستا چه طعمی دارد؟ قهوه ربوستا طعمی خاکی دارد و اغلب گفته می شود که طعمی تلخ، دانه مانند، با مزه بادام زمینی دارد که می تواند به کیفیت لوبیا و نحوه رست شدن آن ها بستگی داشته باشد. دانه های قهوه ربوستا حاوی کافئین بیشتر و قند کمتری نسبت به دانه های عربیکا هستند و بنابراین طعم قوی تر و تندتر از عربیکا دارند. در سرزمین اسپرسو (ایتالیا)، ربوستای با کیفیت بالا به دلیل خامه و طعمی که به اسپرسو می‌افزاید مورد نظر اکثریت جامعه است. بنابراین اگر به دنبال یک خامه غلیظ خوب در اسپرسوی خود هستید، قهوه ربوستا با کیفیت بالا می تواند این کار را انجام دهد. چه مقدار کا...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":459000}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/ghhvh-250-grmy-jk-v-danh-shramyz-70-rbvsta-30-arbyka-1.jpg','/images/imported/ghhvh-250-grmy-jk-v-danh-shramyz-70-rbvsta-30-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-hansl-v-grtl', 'قهوه ۲۵۰ گرمی هانسل و گرتل', 'ghhvh 250 grmy hansl v grtl', 'قهوه ۲۵۰ گرمی هانسل و گرتل قهوه‌لند قهوه ترکیبی از مناطق( افریقا-اسیاشرقی و امریکاجنوبی) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را با غلظت و کافین بالا و طعم عطر زیاد میپسندند . این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد. طعم‌یادی قهوه هانسل و گرتل؛ عمیق، گرم و اصیل قهوه هانسل و گرتل نماینده‌ی قهوه‌هایی با طعم‌های کلاسیک، عمیق و اصیل است؛ قهوه‌ای که بر پایه‌ی طعم غالب آجیل رُست‌شده شکل گرفته و با تنواری بالا و تلخی متعادل، فنجانی قدرتمند و رضایت‌بخش ارائه می‌دهد. این قهوه انتخابی مطمئن برای کسانی است که به قهوه‌های جدی و بدون پیچیدگی‌های میوه‌ای علاقه دارند. نت‌های ابتدایی؛ آجیل رُست‌شده 🌰 در اولین جرعه، طعم آجیل رُست‌شده به‌وضوح خودنمایی می‌کند؛ طعمی گرم، عمیق و کمی دودی که یادآور فندق یا بادام برشته است. این نت، شخصیت اصلی قهوه هانسل و گرتل را می‌سازد و حس قهوه‌ای بالغ و حرفه‌ای را منتقل می‌کند. تلخی متعادل؛ قدرت بدون تندی تلخی این قهوه متوسط و کنترل‌شده است؛ به‌اندازه‌ای که حس قدرت و جدیت را منتقل کند، اما هرگز آزاردهنده یا تند نمی‌شود. این تعادل در تلخی باعث می‌شود قهوه هانسل و گرتل هم برای اسپرسو و هم برای نوشیدن طولانی‌مدت، گزینه‌ای دلپذیر باشد. تنواری بالا؛ فنجانی پر و ماندگار یکی از ویژگی‌های شاخص این قهوه، تنواری بالای آن است. این تنواری باعث ایجاد حس پر، سنگین و غلیظ در دهان می‌شود و ماندگاری طعم را افزایش می‌دهد. به همین دلیل، پس‌مزه‌ی آجیلی این قهوه تا مدت‌ها در دهان باقی می‌ماند و تجربه‌ای کامل از نوشیدن قهوه ارائه می‌دهد. ویژگی‌های حسی قهوه هانسل و گرتل طعم غالب: آجیل رُست‌شده تلخی: متوسط و متعادل تنواری (Body): بالا پس‌مزه: آجیلی...',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":519000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/ghhvh-250-grmy-hansl-v-grtl-1.jpg','/images/imported/ghhvh-250-grmy-hansl-v-grtl-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-dvn-kyshvt-60-rbvsta-40-arbyka', 'قهوه ۲۵۰ گرمی دون کیشوت ۶۰ ربوستا ۴۰ عربیکا', 'ghhvh 250 grmy dvn kyshvt 60 rbvsta 40 arbyka', 'قهوه ۲۵۰ گرمی دون کیشوت ۶۰ درصد ربوستا ۴۰ درصد عربیکا طعم‌یادی قهوه دون‌کیشوت؛ جسور، قدرتمند و بی‌مصالحه قهوه دون‌کیشوت قهوه‌ای برای همه نیست؛ این انتخابِ کسانی است که به‌دنبال طعم‌های قوی، تلخ و عمیق هستند و از قهوه انتظار شخصیت، قدرت و جسارت دارند. این قهوه با طعم‌یاد شکلات تلخ ۹۰٪ و آجیل، فنجانی سنگین، پرحجم و بی‌پروا ارائه می‌دهد که از اولین جرعه تا آخرین پس‌مزه، حضور خود را با اقتدار اعلام می‌کند. نت‌های ابتدایی؛ شکلات تلخ ۹۰٪ 🍫 در اولین برخورد، طعم شکلات تلخ ۹۰٪ به‌صورت مستقیم و بدون واسطه نمایان می‌شود؛ تلخی عمیق، خالص و جدی که یادآور شکلات‌های بسیار تلخ و حرفه‌ای است. این نت شکلاتی نه نرم و شیرین، بلکه قاطع، خشک و بالغ است و به‌خوبی نشان می‌دهد که دون‌کیشوت قهوه‌ای سازش‌ناپذیر است. نت‌های میانی؛ آجیل و ساختار طعمی 🌰 پس از تلخی اولیه، طعم آجیل به‌تدریج ظاهر می‌شود و ساختار طعمی قهوه را کامل‌تر می‌کند. این نت آجیلی، به تلخی شکلات عمق می‌بخشد و باعث می‌شود طعم‌ها تخت یا یک‌بعدی نباشند. حضور آجیل، تعادل نسبی ایجاد می‌کند؛ تعادلی که نه برای ملایم شدن، بلکه برای پیچیده‌تر شدن طعم است. تلخی بالا؛ امضای شخصیتی دون‌کیشوت تلخی در قهوه دون‌کیشوت بالا و برجسته است، اما کنترل‌شده و حرفه‌ای. این تلخی آزاردهنده یا سوزان نیست، بلکه عمیق، ماندگار و لایه‌لایه است و دقیقاً همان چیزی است که دوست‌داران قهوه‌های جدی به‌دنبال آن هستند.پس‌مزه‌ی تلخ شکلاتی این قهوه تا مدت‌ها در دهان باقی می‌ماند و تجربه‌ای قدرتمند از نوشیدن قهوه به‌جا می‌گذارد. تنواری بالا؛ فنجانی سنگین و پرقدرت یکی از مهم‌ترین ویژگی‌های دون‌کیشوت، تنواری (Body) بالای آن است. این ویژگی باعث می‌شود قهوه حس غلیظ، پر و سنگی...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":479000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/ghhvh-250-grmy-dvn-kyshvt-60-rbvsta-40-arbyka-1.jpg','/images/imported/ghhvh-250-grmy-dvn-kyshvt-60-rbvsta-40-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-rapanzl-80arbyka-20-rbvsta', 'قهوه ۲۵۰ گرمی راپانزل ۸۰عربیکا ۲۰ ربوستا', 'ghhvh 250 grmy rapanzl 80arbyka 20 rbvsta', 'قهوه ۲۵۰ گرمی راپانزل قهوه ۸۰عربیکا ۲۰ ربوستا ترکیبی از مناطق ( افریقا -اسیا و امریکای جنوبی ) برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم و عطر زیاد و کافین بیشتر نسبت به قهوه عربیکا میپسندند . این قهوه برای دم اوری با ماشین اسپرسو و فرنچ پرس و موکاپات مناسب میباشد . طعم‌یادی قهوه راپونزل؛ گرم، عمیق و دلنشین قهوه راپونزل انتخابی جذاب برای دوست‌داران قهوه‌هایی با طعم‌های گرم، کلاسیک و ماندگار است. این قهوه با ترکیب هوشمندانه‌ی شکلات شیری، آجیل و ادویه‌های گرم، فنجانی متعادل و خوش‌ساخت ارائه می‌دهد که هم برای نوشیدن روزانه و هم برای لحظات آرام و تأمل‌برانگیز ایده‌آل است. نت‌های ابتدایی؛ شکلات شیری 🍫 در اولین برخورد، طعم شکلات شیری به‌وضوح احساس می‌شود؛ طعمی نرم، شیرین و دلپذیر که حس راحتی و رضایت را از همان جرعه‌ی اول به همراه دارد. این ویژگی باعث می‌شود قهوه راپونزل برای افرادی که قهوه‌های ملایم و شکلاتی را ترجیح می‌دهند، بسیار دوست‌داشتنی باشد. نت‌های میانی؛ آجیل و عمق طعمی 🌰 پس از نت‌های شکلاتی، طعم آجیل به‌آرامی خود را نشان می‌دهد و ساختار قهوه را عمیق‌تر می‌کند. این نت آجیلی، نقش مهمی در ایجاد پس‌مزه‌ای قابل تشخیص و ماندگار دارد و باعث می‌شود فنجان قهوه شخصیتی منسجم و حرفه‌ای پیدا کند. نت‌های پایانی؛ ادویه‌های گرم و حس ماندگار 🌿 در انتهای طعم، ادویه‌های گرم ظاهر می‌شوند؛ یادآور دارچین ملایم یا ادویه‌های شیرین شرقی که بدون تندی آزاردهنده، گرما و پیچیدگی خاصی به قهوه می‌بخشند. این نت‌ها باعث می‌شوند قهوه راپونزل حس گرم، صمیمی و آرامش‌بخشی در دهان باقی بگذارد. ویژگی‌های حسی قهوه راپونزل اسیدیته: متوسط و متعادل شیرینی: ملایم و طبیعی تنواری (Body): متوسط پس...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":619000}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-250-grmy-rapanzl-80arbyka-20-rbvsta-1.jpg','/images/imported/ghhvh-250-grmy-rapanzl-80arbyka-20-rbvsta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-rabyn-hvd-100-rbvsta', 'قهوه ۲۵۰ گرمی رابین هود ۱۰۰% ربوستا', 'ghhvh 250 grmy rabyn hvd 100 rbvsta', 'قهوه ۲۵۰ گرمی رابین هود ۱۰۰% ربوستا اگر طرفدار کافئین بالا و در مجموع بمب انرژی هستید، قهوه رابین هود ۱۰۰% ربوستا از آن مواردی است که می تواند روزتان را بسازد. این قهوه خالص ربوستا حاضر است شما را در طول روز پرانرژی نگه دارد. قهوه ربوستا چه طعمی دارد؟ قهوه ربوستا طعمی خاکی دارد و اغلب گفته می شود که طعمی تلخ، دانه مانند، با مزه بادام زمینی دارد که می تواند به کیفیت لوبیا و نحوه رست شدن آن ها بستگی داشته باشد. دانه های قهوه ربوستا حاوی کافئین بیشتر و قند کمتری نسبت به دانه های عربیکا هستند و بنابراین طعم قوی تر و تندتر از عربیکا دارند. در سرزمین اسپرسو (ایتالیا)، ربوستای با کیفیت بالا به دلیل خامه و طعمی که به اسپرسو می‌افزاید مورد نظر اکثریت جامعه است. بنابراین اگر به دنبال یک خامه غلیظ خوب در اسپرسوی خود هستید، قهوه ربوستا با کیفیت بالا می تواند این کار را انجام دهد طعم‌یادی قهوه رابین هود؛ قوی، پرقدرت و جاودانه قهوه رابین هود، همانند قهرمان افسانه‌ای‌اش، نماد قدرت، عدالت و سرزندگی است؛ قهوه‌ای که با طعم‌یادهای واضح آجیل رُست شده و تلخی بالای خود، تجربه‌ای پرانرژی و ماندگار از نوشیدن قهوه را رقم می‌زند. این قهوه مناسب افرادی است که به دنبال فنجانی قوی، پرحجم و با شخصیت برجسته هستند. نت‌های ابتدایی؛ آجیل رُست شده با قدرت و وضوح 🌰 در اولین لحظه نوشیدن، طعم آجیل رُست شده به شکلی کاملاً قابل تشخیص و برجسته حس می‌شود؛ طعمی گرم، کمی دودی و شیرین که انرژی و عمق خاصی به قهوه می‌بخشد. این نت آجیل، قلب طعمی قهوه رابین هود را شکل می‌دهد و آن را از قهوه‌های ساده و معمولی متمایز می‌کند. تلخی بالا؛ قدرتی بی‌رقیب ⚔️ تلخی در قهوه رابین هود بالا و برجسته است، اما کنترل‌شده و متعادل. این ...',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":389000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/ghhvh-250-grmy-rabyn-hvd-100-rbvsta-1.jpg','/images/imported/ghhvh-250-grmy-rabyn-hvd-100-rbvsta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-shnl-ghrmzy-100-arbyka', 'قهوه ۲۵۰ گرمی شنل قرمزی ۱۰۰% عربیکا', 'ghhvh 250 grmy shnl ghrmzy 100 arbyka', 'قهوه ۲۵۰ گرمی شنل قرمزی ۱۰۰% عربیکا قهوه عربیکا از آن دسته از قهوه هاییست که گونه های طعمی بسیار متفاوتی دارد و به عنوان خوش طعم ترین قهوه ی جهان شناخته می شود. قهوه عربیکا آرامش را برایتان به ارمغان می آورد. قهوه شنل قرمزی با درصد ۱۰۰ را می توانید مستقیما از سایت سفارش دهید و سپس از مزایای آن برخوردار شوید. چرا به آن قهوه عربیکا می گویند؟ طبق مقاله ThoughtCo.com، دانه های قهوه عربیکا در قرن هفتم از اتیوپی به عربستان رفت و به همین دلیل به این عنوان نام گذاری شده است. این نوشیدنی برای اولین بار توسط دانشمندان عرب کشف شد و اظهار کردند که این نوشیدنی به آنها کمک می کند ساعات کاری خود را طولانی کنند. طعم‌یادی قهوه شنل قرمزی؛ تجربه‌ای گرم، شیرین و متعادل قهوه شنل قرمزی انتخابی ایده‌آل برای کسانی است که به‌دنبال قهوه‌ای با شیرینی دلنشین، اسیدیته کنترل‌شده و طعمی چندلایه هستند. این قهوه با طعم‌یادی‌های خاص خود، تجربه‌ای متفاوت و عمیق از نوشیدن قهوه را ارائه می‌دهد؛ تجربه‌ای که هم برای مصرف روزانه و هم برای لحظات خاص کاملاً مناسب است. نت‌های ابتدایی؛ میوه‌های هسته‌دار 🍑 در اولین جرعه از قهوه شنل قرمزی، طعم میوه‌های هسته‌دار به‌خوبی احساس می‌شود؛ یادآور هلو، زردآلو یا آلو رسیده. این نت میوه‌ای باعث ایجاد حس طراوت و شادابی در شروع نوشیدن قهوه می‌شود و نشان‌دهنده کیفیت بالای دانه و رُست دقیق آن است.اسیدیته‌ی این قهوه متوسط است؛ نه آن‌قدر تیز که آزاردهنده باشد و نه آن‌قدر کم که طعم‌ها تخت و بی‌روح شوند. نت‌های میانی؛ آجیل و تعادل طعمی 🌰 پس از فروکش کردن نت‌های میوه‌ای، طعم آجیل به‌آرامی خود را نشان می‌دهد. این بخش از طعم‌یادی، حس گرمی و بالانس را به فنجان اضافه می‌کند و باعث می‌شود ...',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":679000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/ghhvh-250-grmy-shnl-ghrmzy-100-arbyka-1.jpg','/images/imported/ghhvh-250-grmy-shnl-ghrmzy-100-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-250-grmy-zvrv-80-rvbsta-20-arbyka', 'قهوه ۲۵۰ گرمی زورو ۸۰ روبستا ۲۰ عربیکا', 'ghhvh 250 grmy zvrv 80 rvbsta 20 arbyka', 'قهوه ۲۵۰ گرمی زورو قهوه‌لند ۸۰ روبستا ۲۰ عربیکا، ترکیبی از مناطق(اسیا و امریکای جنوبی)برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم بسیار تلخ و کافین نسبتا بالا و طعم وعطر زیاد میپسندند.این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد .۸۰ روبستا ۲۰ عربیکا، ترکیبی از مناطق(اسیا و امریکای جنوبی)برشته شده در کارخانه قهوه‌لند برای کسانی که قهوه را باطعم بسیار تلخ و کافین نسبتا بالا و طعم وعطر زیاد میپسندند.این قهوه برای دم اوری با ماشین اسپرسو و موکاپات مناسب میباشد . طعم‌یادی قهوه زورو؛ تند، تاریک و بی‌پروا قهوه زورو قهوه‌ای است برای سلیقه‌های جسور؛ قهوه‌ای که با طعم‌های ادویه‌ای، تلخی بالا و تنواری زیاد شناخته می‌شود و از همان جرعه‌ی اول، قدرت و جسارت خود را آشکار می‌کند. این قهوه نه به‌دنبال ملایمت است و نه سازش؛ زورو قهوه‌ای است که حضورش را با اقتدار اعلام می‌کند و اثری ماندگار بر جای می‌گذارد. نت‌های ابتدایی؛ ادویه‌های تند و گرم 🌶️ در اولین برخورد، طعم ادویه‌ای به‌وضوح حس می‌شود؛ یادآور ادویه‌های گرم و تند که حس گرما و هیجان را به فنجان منتقل می‌کنند. این نت ادویه‌ای، طعمی خشک، نافذ و جدی دارد و باعث می‌شود قهوه زورو از همان ابتدا شخصیتی قاطع و متفاوت داشته باشد.ادویه‌ها در این قهوه نقش تزئینی ندارند، بلکه هسته‌ی اصلی طعم را تشکیل می‌دهند و فنجان را از حالت یکنواخت خارج می‌کنند. تلخی بالا؛ امضای شخصیت زورو تلخی در قهوه زورو بالا و برجسته است؛ تلخی‌ای که کاملاً هدفمند و کنترل‌شده طراحی شده است. این تلخی، تند و سوزان نیست، بلکه عمیق، خشک و ماندگار است و به‌خوبی با طعم‌های ادویه‌ای هماهنگ می‌شود.پس‌مزه‌ی تلخ این قهوه، طولانی و تأثیرگذار است و تا مدت‌...',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":439000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/ghhvh-250-grmy-zvrv-80-rvbsta-20-arbyka-1.jpg','/images/imported/ghhvh-250-grmy-zvrv-80-rvbsta-20-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-rvanda', 'دانه قهوه عربیکا رواندا', 'danh ghhvh arbyka rvanda', 'دانه قهوه عربیکا رواندا',
   'رواندا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000007}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-rvanda-1.jpg','/images/imported/danh-ghhvh-arbyka-rvanda-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-vytnam-dark', 'دانه قهوه روبوستا ویتنام دارک', 'danh ghhvh rvbvsta vytnam dark', 'دانه قهوه روبوستا ویتنام دارک',
   'ویتنام', 'تیره', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-vytnam-dark-1.jpg','/images/imported/danh-ghhvh-rvbvsta-vytnam-dark-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('lyvan-ykbar-msrf-2-shat-dvbl', 'لیوان یکبار مصرف 2 شات دوبل', 'lyvan ykbar msrf 2 shat dvbl', 'لیوان یکبار مصرف 2 شات دوبل',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/lyvan-ykbar-msrf-2-shat-dvbl-1.jpg','/images/imported/lyvan-ykbar-msrf-2-shat-dvbl-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-mvka-mvkarabya-1-kylvgrm', 'دانه قهوه موکا موکارابیا - ۱ کیلوگرم', 'danh ghhvh mvka mvkarabya 1 kylvgrm', 'دانه قهوه موکا موکارابیا - ۱ کیلوگرم',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000001}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-mvka-mvkarabya-1-kylvgrm-1.jpg','/images/imported/danh-ghhvh-mvka-mvkarabya-1-kylvgrm-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-przydnt-mvkarabya-1-kylvgrm', 'دانه قهوه پرزیدنت موکارابیا - ۱ کیلوگرم', 'danh ghhvh przydnt mvkarabya 1 kylvgrm', 'دانه قهوه پرزیدنت موکارابیا - ۱ کیلوگرم',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000004}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-przydnt-mvkarabya-1-kylvgrm-1.jpg','/images/imported/danh-ghhvh-przydnt-mvkarabya-1-kylvgrm-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-1951-mvkarabya-mylanv-1-kylvgrm', 'دانه قهوه 1951 موکارابیا میلانو - ۱ کیلوگرم', 'danh ghhvh 1951 mvkarabya mylanv 1 kylvgrm', 'دانه قهوه 1951 موکارابیا میلانو - ۱ کیلوگرم',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000006}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-1951-mvkarabya-mylanv-1-kylvgrm-1.jpg','/images/imported/danh-ghhvh-1951-mvkarabya-mylanv-1-kylvgrm-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-nykaragvyh', 'دانه قهوه عربیکا نیکاراگوئه', 'danh ghhvh arbyka nykaragvyh', 'دانه قهوه عربیکا نیکاراگوئه',
   'نیکاراگوئه', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000002}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-nykaragvyh-1.jpg','/images/imported/danh-ghhvh-arbyka-nykaragvyh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('lyvan-ykbar-msrf-360-sy-sy', 'لیوان یکبار مصرف 360 سی سی', 'lyvan ykbar msrf 360 sy sy', 'لیوان یکبار مصرف 360 سی سی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000007}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/lyvan-ykbar-msrf-360-sy-sy-1.jpg','/images/imported/lyvan-ykbar-msrf-360-sy-sy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-brzyl-santvs', 'دانه قهوه برزیل سانتوس', 'danh ghhvh brzyl santvs', 'دانه قهوه برزیل سانتوس',
   'برزیل', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000002}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-brzyl-santvs-1.jpg','/images/imported/danh-ghhvh-brzyl-santvs-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('lyvan-ykbar-msrf-180-sy-sy', 'لیوان یکبار مصرف 180 سی سی', 'lyvan ykbar msrf 180 sy sy', 'لیوان یکبار مصرف 180 سی سی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/lyvan-ykbar-msrf-180-sy-sy-1.jpg','/images/imported/lyvan-ykbar-msrf-180-sy-sy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-r-gal-mvkarabya-1-kylvgrm', 'دانه قهوه رِگال موکارابیا - ۱ کیلوگرم', 'danh ghhvh r gal mvkarabya 1 kylvgrm', 'دانه قهوه رِگال موکارابیا - ۱ کیلوگرم',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000001}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-r-gal-mvkarabya-1-kylvgrm-1.jpg','/images/imported/danh-ghhvh-r-gal-mvkarabya-1-kylvgrm-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('lyvan-ykbar-msrf-220-sy-sy', 'لیوان یکبار مصرف 220 سی سی', 'lyvan ykbar msrf 220 sy sy', 'لیوان یکبار مصرف 220 سی سی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2550255}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/lyvan-ykbar-msrf-220-sy-sy-1.jpg','/images/imported/lyvan-ykbar-msrf-220-sy-sy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('lyvan-kaghzy-shat-kvchk', 'لیوان کاغذی شات کوچک', 'lyvan kaghzy shat kvchk', 'لیوان کاغذی شات کوچک',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/lyvan-kaghzy-shat-kvchk-1.jpg','/images/imported/lyvan-kaghzy-shat-kvchk-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-atyvpy', 'دانه قهوه عربیکا اتیوپی', 'danh ghhvh arbyka atyvpy', 'دانه قهوه عربیکا اتیوپی',
   'اتیوپی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-atyvpy-1.jpg','/images/imported/danh-ghhvh-arbyka-atyvpy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-arbyka-klmbya-svprymv', 'قهوه عربیکا کلمبیا سوپریمو', 'ghhvh arbyka klmbya svprymv', 'قهوه عربیکا کلمبیا سوپریمو',
   'کلمبیا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/ghhvh-arbyka-klmbya-svprymv-1.jpg','/images/imported/ghhvh-arbyka-klmbya-svprymv-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-andvnzy-layt', 'دانه قهوه روبوستا اندونزی لایت', 'danh ghhvh rvbvsta andvnzy layt', 'دانه قهوه روبوستا اندونزی لایت',
   'اندونزی', 'روشن', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-andvnzy-layt-1.jpg','/images/imported/danh-ghhvh-rvbvsta-andvnzy-layt-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-brzyl-ryv', 'دانه قهوه عربیکا برزیل ریو', 'danh ghhvh arbyka brzyl ryv', 'دانه قهوه عربیکا برزیل ریو',
   'برزیل', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-brzyl-ryv-1.jpg','/images/imported/danh-ghhvh-arbyka-brzyl-ryv-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-avganda-1-kylvgrmy', 'دانه قهوه عربیکا اوگاندا ۱ کیلوگرمی', 'danh ghhvh arbyka avganda 1 kylvgrmy', 'دانه قهوه عربیکا اوگاندا ۱ کیلوگرمی',
   'اوگاندا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-avganda-1-kylvgrmy-1.jpg','/images/imported/danh-ghhvh-arbyka-avganda-1-kylvgrmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-chryaa', 'دانه قهوه روبوستا چریAA', 'danh ghhvh rvbvsta chryaa', 'دانه قهوه روبوستا چریAA',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-chryaa-1.jpg','/images/imported/danh-ghhvh-rvbvsta-chryaa-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-py-by-pb', 'قهوه پی بی PB', 'ghhvh py by pb', 'قهوه پی بی PB',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/ghhvh-py-by-pb-1.jpg','/images/imported/ghhvh-py-by-pb-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-vytnam-shklaty-layt', 'دانه قهوه روبوستا ویتنام شکلاتی لایت', 'danh ghhvh rvbvsta vytnam shklaty layt', 'دانه قهوه روبوستا ویتنام شکلاتی لایت',
   'ویتنام', 'روشن', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-layt-1.jpg','/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-layt-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-avganda-rvbvsta-1-kylvgrmy', 'دانه قهوه اوگاندا-روبوستا ۱ کیلوگرمی', 'danh ghhvh avganda rvbvsta 1 kylvgrmy', 'دانه قهوه اوگاندا-روبوستا ۱ کیلوگرمی',
   'اوگاندا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-avganda-rvbvsta-1-kylvgrmy-1.jpg','/images/imported/danh-ghhvh-avganda-rvbvsta-1-kylvgrmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('dan-ghhvh-brzyl-ryv-arbyka', 'دان قهوه برزیل ریو عربیکا', 'dan ghhvh brzyl ryv arbyka', 'دان قهوه برزیل ریو عربیکا',
   'برزیل', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1510000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/dan-ghhvh-brzyl-ryv-arbyka-1.jpg','/images/imported/dan-ghhvh-brzyl-ryv-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-klmbya', 'دانه قهوه کلمبیا', 'danh ghhvh klmbya', 'خرید دانه قهوه کلمبیا | برای خرید دانه قهوه کلمبیا بصورت عمده میتوانید با قهوه‌لند در تماس باشید',
   'کلمبیا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2580000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-klmbya-1.jpg','/images/imported/danh-ghhvh-klmbya-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-plnt-arbyka', 'دانه قهوه پلنت عربیکا', 'danh ghhvh plnt arbyka', 'دانه قهوه پلنت عربیکا | برای دانه قهوه پلنت عربیکا با قهوه‌لند کافه در ارتباط باشید هر بسته 250 گرمی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2110000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-plnt-arbyka-1.jpg','/images/imported/danh-ghhvh-plnt-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-andvnzy-1kylvgrmy', 'دانه قهوه اندونزی ۱کیلوگرمی', 'danh ghhvh andvnzy 1kylvgrmy', 'دانه قهوه اندونزی | برای خرید دانه قهوه اندونزی بصورت عمده میتوانید با کارشناسان ما در ارتباط باشید ( قهوه‌لند )',
   'اندونزی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":12800001}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-andvnzy-1kylvgrmy-1.jpg','/images/imported/danh-ghhvh-andvnzy-1kylvgrmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-vytnam-rvbsta-1-kylvgrm', 'دانه قهوه ویتنام روبستا ۱ کیلوگرم', 'danh ghhvh vytnam rvbsta 1 kylvgrm', 'دانه قهوه ویتنام روبستا ۱ کیلوگرم',
   'ویتنام', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":12200001}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-vytnam-rvbsta-1-kylvgrm-1.jpg','/images/imported/danh-ghhvh-vytnam-rvbsta-1-kylvgrm-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-arbyka-tanzanya', 'دانه قهوه عربیکا تانزانیا', 'danh ghhvh arbyka tanzanya', 'دانه قهوه عربیکا تانزانیا',
   'تانزانیا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2310000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-ghhvh-arbyka-tanzanya-1.jpg','/images/imported/danh-ghhvh-arbyka-tanzanya-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-vytnam-shklaty', 'دانه قهوه روبوستا ویتنام شکلاتی', 'danh ghhvh rvbvsta vytnam shklaty', 'دانه قهوه روبوستا ویتنام شکلاتی',
   'ویتنام', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1220000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-1.jpg','/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-andvnzy-dark', 'دانه قهوه روبوستا اندونزی _ دارک', 'danh ghhvh rvbvsta andvnzy dark', 'دانه قهوه روبوستا اندونزی _ دارک',
   'اندونزی', 'تیره', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-andvnzy-dark-1.jpg','/images/imported/danh-ghhvh-rvbvsta-andvnzy-dark-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rvbvsta-vytnam-shklaty-rvshn', 'دانه قهوه روبوستا ویتنام شکلاتی روشن', 'danh ghhvh rvbvsta vytnam shklaty rvshn', 'دانه قهوه روبوستا ویتنام شکلاتی روشن',
   'ویتنام', 'روشن', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1220000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-rvshn-1.jpg','/images/imported/danh-ghhvh-rvbvsta-vytnam-shklaty-rvshn-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghvh-myks-50-drsd-arbyka-50-drsd-rbvsta', 'دانه قوه میکس ۵۰ درصد عربیکا ۵۰ درصد ربوستا', 'danh ghvh myks 50 drsd arbyka 50 drsd rbvsta', 'دانه قوه میکس ۵۰ درصد عربیکا ۵۰ درصد ربوستا',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/danh-ghvh-myks-50-drsd-arbyka-50-drsd-rbvsta-1.jpg','/images/imported/danh-ghvh-myks-50-drsd-arbyka-50-drsd-rbvsta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-myks-80-drsd-rbvsta-20-drsd-arbyka', 'دانه قهوه میکس ۸۰ درصد ربوستا ۲۰ درصد عربیکا', 'danh ghhvh myks 80 drsd rbvsta 20 drsd arbyka', 'دانه قهوه میکس 80 درصد ربوستا 20 درصد عربیکا | قهوه‌لند',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1369000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/danh-ghhvh-myks-80-drsd-rbvsta-20-drsd-arbyka-1.jpg','/images/imported/danh-ghhvh-myks-80-drsd-rbvsta-20-drsd-arbyka-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-myks-shnl-ghrmzy', 'دانه قهوه میکس شنل قرمزی', 'danh ghhvh myks shnl ghrmzy', 'دانه قهوه میکس شنل قرمزی',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":2669000}]'::jsonb, 25, false, true,
   (select id from public.categories where slug = 'blends'), ARRAY['/images/imported/danh-ghhvh-myks-shnl-ghrmzy-1.jpg','/images/imported/danh-ghhvh-myks-shnl-ghrmzy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('rkv-kafy-3-1', 'رکو کافی 3*1', 'rkv kafy 3 1', 'رکو کافی 3*1',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/rkv-kafy-3-1-1.jpg','/images/imported/rkv-kafy-3-1-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('chay-syah-sylan-astrang-mvmnty', 'چای سیاه سیلان استرانگ مومنتی', 'chay syah sylan astrang mvmnty', 'چای سیاه سیلان استرانگ مومنتی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/chay-syah-sylan-astrang-mvmnty-1.jpg','/images/imported/chay-syah-sylan-astrang-mvmnty-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('arkv-kafy-1-2', 'ارکو کافی 1*2', 'arkv kafy 1 2', 'ارکو کافی 1*2',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/arkv-kafy-1-2-1.jpg','/images/imported/arkv-kafy-1-2-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('dmnvsh-rvyal-jazmyn', 'دمنوش رویال جازمین', 'dmnvsh rvyal jazmyn', 'دمنوش رویال جازمین',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/dmnvsh-rvyal-jazmyn-1.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('dmnvsh-mvln-rvzh-mvmnty', 'دمنوش مولن روژ مومنتی', 'dmnvsh mvln rvzh mvmnty', 'دمنوش مولن روژ مومنتی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/dmnvsh-mvln-rvzh-mvmnty-1.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('chay-syah-prshyn-brkfst', 'چای سیاه پرشین برکفست', 'chay syah prshyn brkfst', 'چای سیاه پرشین برکفست',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/chay-syah-prshyn-brkfst-1.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('kapvchynv-ltra-sadh-1-5-kylvgrm', 'کاپوچینو لترا ساده 1.5 کیلوگرم', 'kapvchynv ltra sadh 1 5 kylvgrm', 'کاپوچینو لترا ساده 1.5 کیلوگرم',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/kapvchynv-ltra-sadh-1-5-kylvgrm-1.jpg','/images/imported/kapvchynv-ltra-sadh-1-5-kylvgrm-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('hat-chaklt-dark-1-kylv-grmy', 'هات چاکلت دارک 1 کیلو گرمی', 'hat chaklt dark 1 kylv grmy', 'هات چاکلت دارک 1 کیلو گرمی',
   'نامشخص', 'تیره', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/hat-chaklt-dark-1-kylv-grmy-1.jpg','/images/imported/hat-chaklt-dark-1-kylv-grmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('hat-chaklt-prmyvm-ltra', 'هات چاکلت پرمیوم لترا', 'hat chaklt prmyvm ltra', 'هات چاکلت پرمیوم لترا',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/hat-chaklt-prmyvm-ltra-1.jpg','/images/imported/hat-chaklt-prmyvm-ltra-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('kafy-myks-ltra-sadh-2-kylvgrmy', 'کافی میکس لترا ساده 2 کیلوگرمی', 'kafy myks ltra sadh 2 kylvgrmy', 'کافی میکس لترا ساده 2 کیلوگرمی',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/kafy-myks-ltra-sadh-2-kylvgrmy-1.jpg','/images/imported/kafy-myks-ltra-sadh-2-kylvgrmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-brzyl-santvz', 'دانه قهوه برزیل سانتوز', 'danh ghhvh brzyl santvz', 'دانه قهوه برزیل سانتوز',
   'برزیل', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1650000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-brzyl-santvz-1.jpg','/images/imported/danh-ghhvh-brzyl-santvz-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-dark-fvl-kafyyn', 'دانه قهوه دارک فول کافئین', 'danh ghhvh dark fvl kafyyn', 'دانه قهوه دارک فول کافئین',
   'نامشخص', 'تیره', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1350000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-dark-fvl-kafyyn-1.jpg','/images/imported/danh-ghhvh-dark-fvl-kafyyn-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-rychard-fvl-kafyyn', 'دانه قهوه ریچارد فول کافئین', 'danh ghhvh rychard fvl kafyyn', 'دانه قهوه ریچارد فول کافئین',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1275000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/danh-ghhvh-rychard-fvl-kafyyn-1.jpg','/images/imported/danh-ghhvh-rychard-fvl-kafyyn-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('hat-chaklt-santvs', 'هات چاکلت سانتوس', 'hat chaklt santvs', 'هات چاکلت سانتوس',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/hat-chaklt-santvs-1.jpg','/images/imported/hat-chaklt-santvs-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('macha-50-grmy', 'ماچا ۵۰ گرمی', 'macha 50 grmy', 'ماچا ۵۰ گرمی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":50,"price":72000050}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/macha-50-grmy-1.jpg','/images/imported/macha-50-grmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('chay-macha-100-grmy', 'چای ماچا ۱۰۰ گرمی', 'chay macha 100 grmy', 'چای ماچا ۱۰۰ گرمی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":100,"price":1390000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/chay-macha-100-grmy-1.jpg','/images/imported/chay-macha-100-grmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('chay-macha-250-grmy', 'چای ماچا ۲۵۰ گرمی', 'chay macha 250 grmy', 'چای ماچا ۲۵۰ گرمی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":250,"price":3250000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/chay-macha-250-grmy-1.jpg','/images/imported/chay-macha-250-grmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-ghhvh-gbry-70-drsd-rbvsta', 'دانه قهوه گبری ۷۰ درصد ربوستا', 'danh ghhvh gbry 70 drsd rbvsta', 'دانه قهوه گبری ۷۰ درصد ربوستا',
   'ترکیبی', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1510000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'robusta'), ARRAY['/images/imported/danh-ghhvh-gbry-70-drsd-rbvsta-1.jpg','/images/imported/danh-ghhvh-gbry-70-drsd-rbvsta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('chay-macha-1-kylvgrmy', 'چای ماچا ۱ کیلوگرمی', 'chay macha 1 kylvgrmy', 'چای ماچا ۱ کیلوگرمی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1050000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/chay-macha-1-kylvgrmy-1.jpg','/images/imported/chay-macha-1-kylvgrmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('pvdr-yk-kylvyy-bk-vash-avrganyk-pvly-kf', 'پودر یک کیلویی بک واش اورگانیک پولی کف', 'pvdr yk kylvyy bk vash avrganyk pvly kf', 'پودر یک کیلویی بک واش اورگانیک پولی کف',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1618000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/pvdr-yk-kylvyy-bk-vash-avrganyk-pvly-kf-1.png','/images/imported/pvdr-yk-kylvyy-bk-vash-avrganyk-pvly-kf-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('chay-macha-500-grmy', 'چای ماچا ۵۰۰ گرمی', 'chay macha 500 grmy', 'چای ماچا ۵۰۰ گرمی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":500,"price":6000000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'tea'), ARRAY['/images/imported/chay-macha-500-grmy-1.jpg','/images/imported/chay-macha-500-grmy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('maya-shstshvy-yk-lytry-avrganyk-pvly-kf', 'مایع شستشوی یک لیتری اورگانیک پولی کف', 'maya shstshvy yk lytry avrganyk pvly kf', 'مایع شستشوی یک لیتری اورگانیک پولی کف',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1441000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/maya-shstshvy-yk-lytry-avrganyk-pvly-kf-1.png','/images/imported/maya-shstshvy-yk-lytry-avrganyk-pvly-kf-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('pvdr-900-grmy-bk-vash-pvly-kf', 'پودر ۹۰۰ گرمی بک واش پولی کف', 'pvdr 900 grmy bk vash pvly kf', 'پودر ۹۰۰ گرمی بک واش پولی کف',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1488000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/pvdr-900-grmy-bk-vash-pvly-kf-1.png','/images/imported/pvdr-900-grmy-bk-vash-pvly-kf-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('fyltr-kaghzy-kldbrv-tady', 'فیلتر کاغذی کلدبرو تادی', 'fyltr kaghzy kldbrv tady', 'فیلتر کاغذی کلدبرو تادی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":3750000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/fyltr-kaghzy-kldbrv-tady-1.jpg','/images/imported/fyltr-kaghzy-kldbrv-tady-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('maya-maya-shstshvy-nazl-yk-lytry-pvly-kf', 'مایع مایع شستشوی نازل یک لیتری پولی کف', 'maya maya shstshvy nazl yk lytry pvly kf', 'مایع مایع شستشوی نازل یک لیتری پولی کف',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1424000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/maya-maya-shstshvy-nazl-yk-lytry-pvly-kf-1.png','/images/imported/maya-maya-shstshvy-nazl-yk-lytry-pvly-kf-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghvry-pyrks', 'قوری پیرکس', 'ghvry pyrks', 'قوری پیرکس',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":400000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/ghvry-pyrks-1.jpg','/images/imported/ghvry-pyrks-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('bskt-sayz-85', 'بسکت سایز 85', 'bskt sayz 85', 'بسکت سایز 85',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":18000085}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/bskt-sayz-85-1.jpg','/images/imported/bskt-sayz-85-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('shykr-tmam-astyl-3-tykh', 'شیکر تمام استیل ۳ تیکه', 'shykr tmam astyl 3 tykh', 'شیکر تمام استیل ۳ تیکه',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/shykr-tmam-astyl-3-tykh-1.jpg','/images/imported/shykr-tmam-astyl-3-tykh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('mvkapat', 'موکاپات', 'mvkapat', 'موکاپات یکی از وسیله های کوچک و قابل حمل برادی تهیه اسپرسو است که در مقایسه با دستگاه اسپرسوساز، کیفیت بسیار بالایی دارد.',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/mvkapat-1.jpg','/images/imported/mvkapat-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('kap-lath', 'کاپ لاته', 'kap lath', 'کاپ لاته',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/kap-lath-1.jpg','/images/imported/kap-lath-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('rsvb-zday-ykhsaz-mashyn-zrfshvyy-v-stvh-flzy', 'رسوب زدای یخساز ، ماشین ظرفشویی و سطوح فلزی', 'rsvb zday ykhsaz mashyn zrfshvyy v stvh flzy', 'رسوب زدای یخساز ، ماشین ظرفشویی و سطوح فلزی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":420000}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/rsvb-zday-ykhsaz-mashyn-zrfshvyy-v-stvh-flzy-1.jpg','/images/imported/rsvb-zday-ykhsaz-mashyn-zrfshvyy-v-stvh-flzy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('kmks-gtr', 'کمکس گتر', 'kmks gtr', 'با استفاده از کمکس گتر و فیلتر کاغذی می توانید طعم خالص و واقعی قهوه را امتحان کنید و با روشی آسان از نوشیدن قهوه خود لذت ببرید',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":420000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/kmks-gtr-1.png','/images/imported/kmks-gtr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('aspry-tmyz-knndh-asyab-ghhvh-hvpr', 'اسپری تمیز کننده اسیاب قهوه هوپر', 'aspry tmyz knndh asyab ghhvh hvpr', 'اسپری تمیز کننده اسیاب قهوه هوپر',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/aspry-tmyz-knndh-asyab-ghhvh-hvpr-1.jpg','/images/imported/aspry-tmyz-knndh-asyab-ghhvh-hvpr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('srvr-700-myl-shyshh-ay', 'سرور 700 میل شیشه ای', 'srvr 700 myl shyshh ay', 'سرور 700 میل شیشه ای',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":5390007}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/srvr-700-myl-shyshh-ay-1.jpg','/images/imported/srvr-700-myl-shyshh-ay-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('srvr-1000-myl-shyshh-ay', 'سرور 1000 میل شیشه ای', 'srvr 1000 myl shyshh ay', 'سرور 1000 میل شیشه ای',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":5500001}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/srvr-1000-myl-shyshh-ay-1.jpg','/images/imported/srvr-1000-myl-shyshh-ay-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('pychr-trh-mvtv', 'پیچر طرح موتو', 'pychr trh mvtv', 'پیچر طرح موتو',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":480000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/pychr-trh-mvtv-1.jpg','/images/imported/pychr-trh-mvtv-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('fnjan-v60-ghhvh', 'فنجان v60 قهوه', 'fnjan v60 ghhvh', 'فنجان v60 قهوه',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":42500060}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/fnjan-v60-ghhvh-1.jpg','/images/imported/fnjan-v60-ghhvh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('pychr-mvta', 'پیچر موتا', 'pychr mvta', 'پیچر موتا',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/pychr-mvta-1.jpg','/images/imported/pychr-mvta-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('asyab-chvby-dsty', 'آسیاب چوبی دستی', 'asyab chvby dsty', 'آسیاب چوبی دستی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/asyab-chvby-dsty-1.jpg','/images/imported/asyab-chvby-dsty-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('asyab-sramyky-grd-513', 'آسیاب سرامیکی گرد 513', 'asyab sramyky grd 513', 'آسیاب سرامیکی گرد 513',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/asyab-sramyky-grd-513-1.jpg','/images/imported/asyab-sramyky-grd-513-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('flask-astyl-drb-chvby', 'فلاسک استیل درب چوبی', 'flask astyl drb chvby', 'خرید فلاسک استیل درب چوبی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/flask-astyl-drb-chvby-1.jpg','/images/imported/flask-astyl-drb-chvby-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('flask-astyl-asprt', 'فلاسک استیل اسپرت', 'flask astyl asprt', 'فلاسک استیل اسپرت',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/flask-astyl-asprt-1.jpg','/images/imported/flask-astyl-asprt-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('travl-kafy-dv-drb', 'تراول کافی دو درب', 'travl kafy dv drb', 'تراول کافی دو درب',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/travl-kafy-dv-drb-1.jpg','/images/imported/travl-kafy-dv-drb-2.png'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('travl-kafy-trh-kvkakvla', 'تراول کافی طرح کوکاکولا', 'travl kafy trh kvkakvla', 'خرید تراول کافی طرح کوکاکولا | برای خرید تراول کافی طرح کوکاکولا میتوانید با ما در ارتباط باشید',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/travl-kafy-trh-kvkakvla-1.jpg','/images/imported/travl-kafy-trh-kvkakvla-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-jvsh-v-asprsv-saz-dsty-mdl-2-cup', 'قهوه جوش و اسپرسو ساز دستی مدل 2 Cup', 'ghhvh jvsh v asprsv saz dsty mdl 2 cup', 'قهوه جوش و اسپرسو ساز دستی مدل 2 Cup',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-2-cup-1.jpg','/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-2-cup-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-jvsh-v-asprsv-saz-dsty-mdl-3-cup', 'قهوه جوش و اسپرسو ساز دستی مدل 3 Cup', 'ghhvh jvsh v asprsv saz dsty mdl 3 cup', 'قهوه جوش و اسپرسو ساز دستی مدل 3 Cup',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-3-cup-1.jpg','/images/imported/ghhvh-jvsh-v-asprsv-saz-dsty-mdl-3-cup-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('travl-mag-sayz-mtvst', 'تراول ماگ سایز متوسط', 'travl mag sayz mtvst', 'خرید تراول ماگ سایز متوسط | برای خرید تراول ماگ سایز متوسط با فروشگاه قهوه‌لند تماس بگیرید',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/travl-mag-sayz-mtvst-1.jpg','/images/imported/travl-mag-sayz-mtvst-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('frnch-prs-shyshh-ay-klasyk-350ml', 'فرنچ ‌پرس شیشه ای کلاسیک 350ml', 'frnch prs shyshh ay klasyk 350ml', 'فرنچ ‌پرس شیشه ای کلاسیک 350ml',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-1.jpg','/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('frnch-prs', 'فرنچ پرس', 'frnch prs', 'فرنچ پرس',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/frnch-prs-1.jpg','/images/imported/frnch-prs-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('frnch-prs-shyshh-ay-klasyk-350ml-2', 'فرنچ ‌پرس شیشه ای کلاسیک 350ml', 'frnch prs shyshh ay klasyk 350ml 2', 'فرنچ ‌پرس شیشه ای کلاسیک 350ml',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-2-1.jpg','/images/imported/frnch-prs-shyshh-ay-klasyk-350ml-2-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('kapvchynv-arkvkafy', 'کاپوچینو ارکوکافی', 'kapvchynv arkvkafy', 'کاپوچینو ارکوکافی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'instant'), ARRAY['/images/imported/kapvchynv-arkvkafy-1.jpg','/images/imported/kapvchynv-arkvkafy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ktl-brghy-flv-mdl-stagg-ekg', 'کتل برقی فلو مدل Stagg EKG', 'ktl brghy flv mdl stagg ekg', 'کتل برقی فلو مدل Stagg EKG',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":23900000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/ktl-brghy-flv-mdl-stagg-ekg-1.jpg','/images/imported/ktl-brghy-flv-mdl-stagg-ekg-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('tmpr-rngy-gtr', 'تمپر رنگی گتر', 'tmpr rngy gtr', 'تمپر رنگی گتر',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":250000}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/tmpr-rngy-gtr-1.jpg','/images/imported/tmpr-rngy-gtr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('nak-baks', 'ناک باکس', 'nak baks', 'ناک باکس یکی از ضروری تری لوازم اکسسوری در کنار دستگاه اسپرسوساز شما به شما می رود که از این طریق می توانید استفاده بهینه ای از تفاله قهوه خود کنید',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/nak-baks-1.jpg','/images/imported/nak-baks-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('nak-baks-gtr', 'ناک باکس گتر', 'nak baks gtr', 'ناک باکس گتر',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":250000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/nak-baks-gtr-1.jpg','/images/imported/nak-baks-gtr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('tmpr-gtr-sayz-58', 'تمپر گتر سایز ۵۸', 'tmpr gtr sayz 58', 'تمپر گتر سایز ۵۸',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/tmpr-gtr-sayz-58-1.jpg','/images/imported/tmpr-gtr-sayz-58-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('tmpr-ghhvh', 'تمپر قهوه', 'tmpr ghhvh', 'تمپر قهوه',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/tmpr-ghhvh-1.jpg','/images/imported/tmpr-ghhvh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('nak-baks-bzrg-bvmbr', 'ناک باکس بزرگ بومبر', 'nak baks bzrg bvmbr', 'ناک باکس بزرگ بومبر',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/nak-baks-bzrg-bvmbr-1.jpg','/images/imported/nak-baks-bzrg-bvmbr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('nak-baks-gytr', 'ناک باکس گیتر', 'nak baks gytr', 'ناک باکس گیتر',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":1182000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/nak-baks-gytr-1.jpg','/images/imported/nak-baks-gytr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('nak-baks-bvmr', 'ناک باکس بومر', 'nak baks bvmr', 'ناک باکس بومر',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/nak-baks-bvmr-1.jpg','/images/imported/nak-baks-bvmr-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('asyab-dsty-ghhvh-payh-chvby', 'اسیاب دستی قهوه پایه چوبی', 'asyab dsty ghhvh payh chvby', 'اسیاب دستی قهوه پایه چوبی',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":7693000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/asyab-dsty-ghhvh-payh-chvby-1.jpg','/images/imported/asyab-dsty-ghhvh-payh-chvby-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('kld-brv-toddy', 'کلد برو Toddy', 'kld brv toddy', 'کلد برو Toddy | برای خرید کلد برو Toddy با کارشناسان فروش قهوه‌لند در تماس باشید',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":8500000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/kld-brv-toddy-1.jpg','/images/imported/kld-brv-toddy-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('frnch-prs-astyl', 'فرنچ پرس استیل', 'frnch prs astyl', 'فرنچ پرس استیل',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/frnch-prs-astyl-1.jpg','/images/imported/frnch-prs-astyl-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-jvsh-msy-mdl-jzvh-3-nfrh', 'قهوه جوش مسی مدل جذوه ۳ نفره', 'ghhvh jvsh msy mdl jzvh 3 nfrh', 'قهوه جوش مسی مدل جذوه ۳ نفره',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/ghhvh-jvsh-msy-mdl-jzvh-3-nfrh-1.jpg','/images/imported/ghhvh-jvsh-msy-mdl-jzvh-3-nfrh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-jvsh-msy-4-nfrh', 'قهوه جوش مسی ۴ نفره', 'ghhvh jvsh msy 4 nfrh', 'قهوه جوش مسی ۴ نفره',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/ghhvh-jvsh-msy-4-nfrh-1.jpg','/images/imported/ghhvh-jvsh-msy-4-nfrh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('jzvh-msy-6-nfrh', 'جذوه مسی ۶ نفره', 'jzvh msy 6 nfrh', 'جذوه مسی ۶ نفره',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, true, false,
   (select id from public.categories where slug = 'specialty'), ARRAY['/images/imported/jzvh-msy-6-nfrh-1.jpg','/images/imported/jzvh-msy-6-nfrh-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('danh-100-arbyka-klmbya-santvs', 'دانه 100% عربیکا کلمبیا سانتوس', 'danh 100 arbyka klmbya santvs', 'دانه 100% عربیکا کلمبیا سانتوس',
   'کلمبیا', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":450000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'arabica'), ARRAY['/images/imported/danh-100-arbyka-klmbya-santvs-1.jpg','/images/imported/danh-100-arbyka-klmbya-santvs-2.jpg'])
on conflict (slug) do nothing;
insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('ghhvh-jvsh-msy-mdl-jzvh-6-nfrh', 'قهوه جوش مسی مدل جذوه ۶ نفره', 'ghhvh jvsh msy mdl jzvh 6 nfrh', 'قهوه جوش مسی مدل جذوه ۶ نفره',
   'نامشخص', 'متوسط', null, ARRAY[]::text[],
   '[{"weight_g":1000,"price":150000}]'::jsonb, 25, false, false,
   (select id from public.categories where slug = 'gear'), ARRAY['/images/imported/ghhvh-jvsh-msy-mdl-jzvh-6-nfrh-1.jpg','/images/imported/ghhvh-jvsh-msy-mdl-jzvh-6-nfrh-2.jpg'])
on conflict (slug) do nothing;
