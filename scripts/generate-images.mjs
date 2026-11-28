// Generates coffee-themed SVG artwork for seed data (offline, no external assets).
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const outDir = join(root, "public", "images");
mkdirSync(outDir, { recursive: true });

const palettes = [
  {
    name: "ethiopia",
    bg1: "#2a2118",
    bg2: "#4a3520",
    bean: "#e3b26b",
    beanDark: "#8a6434",
    accent: "#f2d49b",
  },
  {
    name: "kenya",
    bg1: "#261a17",
    bg2: "#59281f",
    bean: "#d98e6e",
    beanDark: "#7c3c28",
    accent: "#f0b7a0",
  },
  {
    name: "brazil",
    bg1: "#241b13",
    bg2: "#573a1f",
    bean: "#c9955c",
    beanDark: "#6f4a24",
    accent: "#e6bc87",
  },
  {
    name: "sumatra",
    bg1: "#182018",
    bg2: "#32452a",
    bean: "#8fa86a",
    beanDark: "#465831",
    accent: "#b9c98f",
  },
  {
    name: "guatemala",
    bg1: "#161f1d",
    bg2: "#2c5545",
    bean: "#79b094",
    beanDark: "#35604a",
    accent: "#a8cfb9",
  },
  {
    name: "costarica",
    bg1: "#221a12",
    bg2: "#604020",
    bean: "#d8a462",
    beanDark: "#7d5222",
    accent: "#efc58e",
  },
  {
    name: "colombia",
    bg1: "#221516",
    bg2: "#5c2629",
    bean: "#cf7a6a",
    beanDark: "#7c3530",
    accent: "#e8a597",
  },
  {
    name: "vietnam",
    bg1: "#1b1410",
    bg2: "#3d2a1c",
    bean: "#a5784f",
    beanDark: "#55371f",
    accent: "#c99e6e",
  },
  {
    name: "uganda",
    bg1: "#211610",
    bg2: "#5a2f1d",
    bean: "#d68f5a",
    beanDark: "#7e441f",
    accent: "#ecb27f",
  },
  {
    name: "espresso",
    bg1: "#151210",
    bg2: "#2e231c",
    bean: "#8c6a4a",
    beanDark: "#44301e",
    accent: "#b79570",
  },
  {
    name: "arabica",
    bg1: "#211b12",
    bg2: "#524022",
    bean: "#d9b878",
    beanDark: "#7a5c2c",
    accent: "#efd3a0",
  },
  {
    name: "monsoon",
    bg1: "#1a1d16",
    bg2: "#454c2c",
    bean: "#b3a86a",
    beanDark: "#5d5a2e",
    accent: "#d3c98e",
  },
];

// deterministic pseudo random
function lcg(seed) {
  let s = seed % 2147483647;
  if (s <= 0) s += 2147483646;
  return () => ((s = (s * 16807) % 2147483647) - 1) / 2147483646;
}

function bean(cx, cy, scale, rot, pal) {
  const rx = 30 * scale;
  const ry = 46 * scale;
  return `
  <g transform="translate(${cx} ${cy}) rotate(${rot})">
    <ellipse rx="${rx}" ry="${ry}" fill="url(#beanGrad)" stroke="${pal.beanDark}" stroke-width="${Math.max(1.2, 1.6 * scale)}"/>
    <path d="M0 ${-ry * 0.82} C ${rx * 0.9} ${-ry * 0.35}, ${rx * 0.9} ${ry * 0.35}, 0 ${ry * 0.82}" fill="none" stroke="${pal.beanDark}" stroke-width="${Math.max(1.2, 1.8 * scale)}" stroke-linecap="round" opacity="0.9"/>
    <ellipse cx="${-rx * 0.34}" cy="${-ry * 0.36}" rx="${rx * 0.3}" ry="${ry * 0.18}" fill="#ffffff" opacity="0.10" transform="rotate(-12)"/>
  </g>`;
}

function render(w, h, palette, seed, count, hero = false) {
  const rnd = lcg(seed);
  const beans = [];
  for (let i = 0; i < count; i++) {
    const scale = 0.55 + rnd() * (hero ? 1.35 : 1.0);
    const x = w * (0.08 + rnd() * 0.84);
    const y = h * (0.1 + rnd() * 0.8);
    const rot = rnd() * 360;
    beans.push(bean(x, y, scale, rot, palette));
  }
  const circles = Array.from({ length: 6 }, () => {
    const r = 6 + rnd() * 26;
    return `<circle cx="${w * rnd()}" cy="${h * rnd()}" r="${r}" fill="${palette.accent}" opacity="${0.05 + rnd() * 0.1}"/>`;
  }).join("\n");
  const glow = hero
    ? `<circle cx="${w * 0.62}" cy="${h * 0.45}" r="${Math.min(w, h) * 0.42}" fill="url(#glow)" opacity="0.9"/>`
    : `<circle cx="${w * 0.5}" cy="${h * 0.45}" r="${w * 0.34}" fill="url(#glow)" opacity="0.9"/>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="${palette.bg1}"/>
      <stop offset="1" stop-color="${palette.bg2}"/>
    </linearGradient>
    <radialGradient id="glow" cx="0.5" cy="0.5" r="0.5">
      <stop offset="0" stop-color="${palette.accent}" stop-opacity="0.32"/>
      <stop offset="1" stop-color="${palette.accent}" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="beanGrad" cx="0.35" cy="0.3" r="0.9">
      <stop offset="0" stop-color="${palette.bean}"/>
      <stop offset="1" stop-color="${palette.beanDark}"/>
    </radialGradient>
  </defs>
  <rect width="${w}" height="${h}" fill="url(#bg)"/>
  ${glow}
  ${circles}
  ${beans.join("\n")}
</svg>`;
}

// hero banner 1600x900
writeFileSync(
  join(outDir, "hero.svg"),
  render(1600, 900, palettes[0], 7, 26, true),
);
// 12 product images 800x800
palettes.forEach((p, i) => {
  writeFileSync(
    join(outDir, `p${i + 1}.svg`),
    render(800, 800, p, 101 + i * 37, 9),
  );
});
console.log("generated", palettes.length + 1, "images in", outDir);
