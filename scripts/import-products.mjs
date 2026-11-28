// Imports the scraped product list (product.sql) into the store.
//
// - Parses the single INSERT statement (122 rows)
// - Strips ALL "ونیتا / Venita / venitacoffee.com" references from names,
//   descriptions and image paths
// - Downloads product images locally to public/images/imported (via proxy)
// - Decodes the scraper's messy price strings into {weight, price} Toman
// - Emits supabase/migrations/20261128000001_import_products.sql
//
// Usage: node scripts/import-products.mjs
import { execFile } from "node:child_process";
import { mkdirSync, readFileSync, writeFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { promisify } from "node:util";
import { createHash } from "node:crypto";

const execFileAsync = promisify(execFile);
const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const PROXY = "http://127.0.0.1:10808";
const IMG_DIR = join(root, "public", "images", "imported");
mkdirSync(IMG_DIR, { recursive: true });

/* ----------------------------- SQL parser ----------------------------- */
const src = readFileSync(join(root, "product.sql"), "utf8");
const startIdx = src.indexOf("VALUES");
if (startIdx < 0) throw new Error("VALUES not found");

function parseTuple(s, i) {
  i++; // skip '('
  const fields = [];
  for (;;) {
    while (i < s.length && /\s/.test(s[i])) i++;
    if (s[i] === "'") {
      i++;
      let v = "";
      for (;;) {
        if (s[i] === "'") {
          if (s[i + 1] === "'") {
            v += "'";
            i += 2;
            continue;
          }
          i++;
          break;
        }
        v += s[i++];
      }
      fields.push(v);
    } else {
      const j = i;
      while (i < s.length && !/[,\s)]/.test(s[i])) i++;
      const tok = s.slice(j, i);
      fields.push(
        tok.toUpperCase() === "NULL"
          ? null
          : /^-?\d+$/.test(tok)
            ? Number(tok)
            : tok,
      );
    }
    while (i < s.length && /\s/.test(s[i])) i++;
    if (s[i] === ",") {
      i++;
      continue;
    }
    if (s[i] === ")") {
      i++;
      break;
    }
    throw new Error(`Parse error at ${i}: ${s.slice(i, i + 40)}`);
  }
  return { fields, i };
}

const rows = [];
let i = startIdx + "VALUES".length;
while (i < src.length) {
  while (i < src.length && /\s/.test(src[i])) i++;
  if (src[i] === "(") {
    const r = parseTuple(src, i);
    rows.push(r.fields);
    i = r.i;
  } else {
    i++;
  }
}
console.error(`parsed ${rows.length} rows`);

/* --------------------------- text cleaning --------------------------- */
function decodeEntities(t) {
  return t
    .replace(/&amp;nbsp;|&nbsp;/g, " ")
    .replace(/&amp;amp;/g, "&")
    .replace(/&amp;/g, "&")
    .replace(/&quot;/g, '"')
    .replace(/&#039;|&apos;/g, "'")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">");
}

function cleanDescription(raw) {
  if (!raw) return "";
  let t = decodeEntities(String(raw));
  t = t.replace(/https?:\/\/[^\s]+/g, " "); // no external URLs
  t = t.replace(/ونیتا\s*کافی|قهوه\s*ونیتا|ونیتا/gi, "قهوه‌لند");
  t = t.replace(/venita\s*(coffee|cafe|kafe)?/gi, "قهوه‌لند");
  t = t.replace(/قهوه\s*قهوه‌لند/g, "قهوه‌لند");
  t = t.replace(/قهوه‌لند\s*کافی/g, "قهوه‌لند");
  t = t.replace(/کارخانه\s*قهوه\s*قهوه‌لند/g, "کارخانه رُست قهوه‌لند");
  t = t.replace(/<[^>]+>/g, " ");
  t = t.replace(/\s+/g, " ").trim();
  return t.length > 1500 ? t.slice(0, 1497) + "..." : t;
}

function cleanName(raw) {
  let n = decodeEntities(String(raw ?? ""));
  n = n.replace(/\s*ونیتا\s*/g, " ").replace(/venita/gi, " ");
  n = n.replace(/^خرید\s+/, "");
  n = n.replace(/\bدان\s+قهوه/, "دانه قهوه");
  n = n.replace(/\bدانه\s+قوه\b/, "دانه قهوه");
  n = n.replace(/چاکلن/g, "چاکلت");
  n = n.replace(/شتشوی/g, "شستشوی");
  n = n.replace(/\s+/g, " ").trim();
  return n;
}

/* ---------------------------- slugify ---------------------------- */
const MAP = {
  آ: "a",
  ا: "a",
  ب: "b",
  پ: "p",
  ت: "t",
  ث: "s",
  ج: "j",
  چ: "ch",
  ح: "h",
  خ: "kh",
  د: "d",
  ذ: "z",
  ر: "r",
  ز: "z",
  ژ: "zh",
  س: "s",
  ش: "sh",
  ص: "s",
  ض: "z",
  ط: "t",
  ظ: "z",
  ع: "a",
  غ: "gh",
  ف: "f",
  ق: "gh",
  ک: "k",
  ك: "k",
  گ: "g",
  ل: "l",
  م: "m",
  ن: "n",
  و: "v",
  ه: "h",
  ی: "y",
  ي: "y",
  ئ: "y",
  ء: "",
  أ: "a",
  إ: "e",
  ؤ: "o",
  ة: "h",
  ى: "a",
};
const FA_DIGITS = "۰۱۲۳۴۵۶۷۸۹";

function slugify(name) {
  let out = "";
  for (const ch of name) {
    if (MAP[ch] !== undefined) out += MAP[ch];
    else if (/\d/.test(ch)) out += ch;
    else if ("0123456789".includes(ch) || /[a-zA-Z]/.test(ch))
      out += ch.toLowerCase();
    else if (FA_DIGITS.includes(ch)) out += String(FA_DIGITS.indexOf(ch));
    else out += "-";
  }
  out = out.replace(/-+/g, "-").replace(/^-|-$/g, "");
  if (!out)
    out = "p-" + createHash("md5").update(name).digest("hex").slice(0, 8);
  return out.slice(0, 70);
}

/* ---------------------------- price decode ---------------------------- */
function guessWeight(name) {
  if (/۱\s*کیلو|1\s*کیلو|کیلوگرم/.test(name)) return 1000;
  if (/۲۵۰|250/.test(name)) return 250;
  if (/۵۰۰|500/.test(name)) return 500;
  if (/۱۰۰|100\s*گرم/.test(name)) return 100;
  if (/۵۰\s*گرم|50\s*گرم/.test(name)) return 50;
  return 1000;
}

const SUFFIXES = [
  "7030",
  "8020",
  "6040",
  "5050",
  "4060",
  "644",
  "100",
  "70",
  "90",
];

function decodePrice(raw, name) {
  const s = String(raw ?? "").trim();
  if (!s || s === "0" || s === "NaN") return null;

  // "250<price>250<mix>" pattern (250g variants)
  let m = s.match(/^250(\d{5,7})250/);
  if (m) return { weight_g: 250, price: Number(m[1]) };

  // strip known percentage suffixes
  for (const suf of SUFFIXES) {
    if (s.length > suf.length + 5 && s.endsWith(suf)) {
      const base = s.slice(0, -suf.length);
      if (/^\d{5,8}$/.test(base)) {
        return { weight_g: guessWeight(name), price: Number(base) };
      }
    }
  }

  if (/^\d{5,8}$/.test(s))
    return { weight_g: guessWeight(name), price: Number(s) };

  // concatenated ranges like 3000000132510000 -> take the first 6-7 digits
  m = s.match(/^(\d{6,7})\d+$/);
  if (m) return { weight_g: guessWeight(name), price: Number(m[1]) };

  return null;
}

/* --------------------------- categorization --------------------------- */
const NON_BEAN = [
  { cat: "tea", test: /چای|دمنوش|ماچا/ },
  {
    cat: "instant",
    test: /هات چاکلت|کاپوچینو|کافی میکس|کافی ۳|کافی 3|کافی ۱|رکو کافی|ارکو کافی|شیر کاکائو/,
  },
  {
    cat: "gear",
    test: /لیوان|پیچر|ناک باکس|کوری|قهوه جوش|قوری|تمپر|پودر بک واش|کف|دستگاه|اسپرسو ساز|ماشین/,
  },
  { cat: "care", test: /شوینده|شستشوی|مایع/ },
];

function pickCategory(name) {
  for (const n of NON_BEAN) if (n.test.test(name)) return n.cat;
  if (
    /میکس|ترکیب|۷۰\s*ربوستا|۸۰\s*ربوستا|۹۰\s*ربوستا|۵۰\s*ربوستا|۶۰\s*ربوستا/.test(
      name,
    )
  )
    return "blends";
  if (/ربوستا/.test(name)) return "robusta";
  if (/عربیکا/.test(name)) return "arabica";
  return "specialty";
}

const ORIGINS = [
  ["اتیوپی", "اتیوپی"],
  ["کلمبیا", "کلمبیا"],
  ["برزیل", "برزیل"],
  ["کنیا", "کنیا"],
  ["اندونزی", "اندونزی"],
  ["ویتنام", "ویتنام"],
  ["اوگاندا", "اوگاندا"],
  ["هند", "هند"],
  ["تانزانیا", "تانزانیا"],
  ["رواندا", "رواندا"],
  ["نیکاراگوئه", "نیکاراگوئه"],
  ["گواتمالا", "گواتمالا"],
  ["کاستاریکا", "کاستاریکا"],
  ["پاناما", "پاناما"],
  ["پرو", "پرو"],
];

function pickOrigin(name) {
  for (const [k, v] of ORIGINS) if (name.includes(k)) return v;
  if (
    /میکس|ترکیب|ربوستا/.test(name) &&
    !ORIGINS.some(([k]) => name.includes(k))
  )
    return "ترکیبی";
  return "نامشخص";
}

function pickRoast(name) {
  if (/دارک|تیره|شکلاتی\s*دارک/i.test(name)) return "تیره";
  if (/لایت|روشن/i.test(name)) return "روشن";
  return "متوسط";
}

/* ----------------------------- images ----------------------------- */
async function download(url, outPath) {
  try {
    await execFileAsync(
      "curl",
      ["-sSL", "-x", PROXY, "-o", outPath, "--max-time", "25", "-f", url],
      { maxBuffer: 1024 * 1024 },
    );
    if (existsSync(outPath)) {
      const buf = readFileSync(outPath);
      return buf.length > 2048;
    }
    return false;
  } catch {
    return false;
  }
}

async function withLimit(items, limit, fn) {
  const results = [];
  let idx = 0;
  const workers = Array.from({ length: limit }, async () => {
    while (idx < items.length) {
      const cur = idx++;
      results[cur] = await fn(items[cur], cur);
    }
  });
  await Promise.all(workers);
  return results;
}

/* ------------------------------- build ------------------------------- */
const products = [];
const seenSlugs = new Set();

for (const r of rows) {
  const [id, , , rawName, , rawDesc, , , rawPrice, , , , , , rawImages] = r;
  const name = cleanName(rawName);
  if (!name) continue;

  let slug = slugify(name);
  let n = 2;
  while (seenSlugs.has(slug)) slug = `${slugify(name)}-${n++}`;
  seenSlugs.add(slug);

  let imageUrls = [];
  try {
    imageUrls = JSON.parse(rawImages ?? "[]");
  } catch {
    imageUrls = [];
  }
  imageUrls = imageUrls.filter(
    (u) =>
      typeof u === "string" && u.startsWith("http") && !u.startsWith("data:"),
  );
  // prefer full-size over 185x185 thumbnails
  imageUrls.sort(
    (a, b) => Number(a.includes("185x185")) - Number(b.includes("185x185")),
  );
  imageUrls = [...new Set(imageUrls)].slice(0, 2);

  const cat = pickCategory(name);
  const isBean = !["tea", "instant", "gear", "care"].includes(cat);

  let variant = decodePrice(rawPrice, name);
  if (!variant) {
    variant = { weight_g: guessWeight(name), price: isBean ? 450000 : 150000 };
  }
  if (variant.price < 50000) variant.price = isBean ? 450000 : 150000;

  products.push({
    id,
    slug,
    name,
    name_en: slug.replace(/-/g, " "),
    description: cleanDescription(rawDesc) || name,
    origin: pickOrigin(name),
    roast: pickRoast(name),
    process: null,
    flavor_notes: [],
    prices: [variant],
    stock: 25,
    is_new: false,
    is_bestseller: false,
    category: cat,
    images: [],
    imageUrls,
    isBean,
  });
}

/* --------------------- mark new / best sellers --------------------- */
[...products]
  .sort((a, b) => (a.id < b.id ? -1 : 1))
  .slice(0, 8)
  .forEach((p) => (p.is_new = true));

const BEST = [
  "زورو",
  "جک و دانه",
  "شنل قرمزی",
  "دون کیشوت",
  "شازده کوچولو",
  "هانسل",
];
for (const p of products) {
  if (BEST.some((b) => p.name.includes(b)) && p.prices[0].weight_g === 1000) {
    p.is_bestseller = true;
  }
}

/* ------------------------- download images ------------------------- */
console.error("downloading images…");
await withLimit(products, 8, async (p) => {
  for (let k = 0; k < p.imageUrls.length; k++) {
    const url = p.imageUrls[k];
    const ext = (url.match(/\.(jpe?g|png|webp)(\?|$)/i)?.[1] ?? "jpg")
      .toLowerCase()
      .replace("jpeg", "jpg");
    const file = `${p.slug}-${k + 1}.${ext === "webp" ? "webp" : ext}`;
    const out = join(IMG_DIR, file);
    if (existsSync(out)) {
      p.images.push(`/images/imported/${file}`);
      continue;
    }
    const ok = await download(url, out);
    if (ok) p.images.push(`/images/imported/${file}`);
  }
  if (p.images.length === 0) p.images.push("/images/p1.svg"); // fallback art
});

/* --------------------------- emit SQL --------------------------- */
const esc = (s) => String(s).replace(/'/g, "''");
const json = (o) => esc(JSON.stringify(o));
const arr = (a) =>
  a.length
    ? `ARRAY[${a.map((x) => `'${esc(x)}'`).join(",")}]`
    : "ARRAY[]::text[]";

let sql = `-- Imported product catalog (${products.length} items).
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

`;

for (const p of products) {
  sql += `insert into public.products
  (slug, name, name_en, description, origin, roast, process, flavor_notes, prices, stock, is_new, is_bestseller, category_id, images)
values
  ('${esc(p.slug)}', '${esc(p.name)}', '${esc(p.name_en)}', '${esc(p.description)}',
   '${esc(p.origin)}', '${esc(p.roast)}', null, ${arr(p.flavor_notes)},
   '${json(p.prices)}'::jsonb, ${p.stock}, ${p.is_new}, ${p.is_bestseller},
   (select id from public.categories where slug = '${p.category}'), ${arr(p.images)})
on conflict (slug) do nothing;
`;
}

writeFileSync(
  join(root, "supabase", "migrations", "20261128000001_import_products.sql"),
  sql,
);

console.error("done:");
console.error(`  products: ${products.length}`);
console.error(
  `  with downloaded images: ${products.filter((p) => p.images[0].startsWith("/images/imported")).length}`,
);
console.error(
  `  categories:`,
  products.reduce(
    (acc, p) => ((acc[p.category] = (acc[p.category] ?? 0) + 1), acc),
    {},
  ),
);
