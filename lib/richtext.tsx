import type { ReactNode } from "react";
import { cn } from "@/lib/utils";

/**
 * Small, dependency-free renderer for the markdown subset we let admins use
 * inside product descriptions: headings, paragraphs, bullet/numbered lists,
 * quotes, simple tables, horizontal rules, **bold** and `code`.
 *
 * It renders React elements directly (no dangerouslySetInnerHTML), so any
 * stray HTML in old descriptions is shown as plain text instead of executing.
 */

type Block =
  | { type: "heading"; level: 2 | 3 | 4; text: string }
  | { type: "paragraph"; text: string }
  | { type: "list"; ordered: boolean; items: string[] }
  | { type: "quote"; text: string }
  | { type: "table"; head: string[]; rows: string[][] }
  | { type: "hr" };

const TABLE_SEPARATOR = /^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?$/;

function splitRow(line: string): string[] {
  return line
    .replace(/^\||\|$/g, "")
    .split("|")
    .map((cell) => cell.trim());
}

export function parseRichText(input: string): Block[] {
  const lines = (input ?? "").replace(/\r\n/g, "\n").split("\n");
  const blocks: Block[] = [];
  let paragraph: string[] = [];

  const flushParagraph = () => {
    if (paragraph.length) {
      blocks.push({ type: "paragraph", text: paragraph.join(" ") });
      paragraph = [];
    }
  };

  for (let i = 0; i < lines.length; i++) {
    const raw = lines[i];
    const line = raw.trim();

    if (!line) {
      flushParagraph();
      continue;
    }

    // table: header row followed by a separator row
    if (
      line.startsWith("|") &&
      i + 1 < lines.length &&
      TABLE_SEPARATOR.test(lines[i + 1].trim())
    ) {
      flushParagraph();
      const head = splitRow(line);
      const rows: string[][] = [];
      i += 2;
      while (i < lines.length && lines[i].trim().startsWith("|")) {
        rows.push(splitRow(lines[i].trim()));
        i++;
      }
      i--;
      blocks.push({ type: "table", head, rows });
      continue;
    }

    const heading = /^(#{1,4})\s+(.*)$/.exec(line);
    if (heading) {
      flushParagraph();
      const level = Math.min(4, Math.max(2, heading[1].length)) as 2 | 3 | 4;
      blocks.push({ type: "heading", level, text: heading[2].trim() });
      continue;
    }

    if (/^(-{3,}|\*{3,}|_{3,})$/.test(line)) {
      flushParagraph();
      blocks.push({ type: "hr" });
      continue;
    }

    if (line.startsWith(">")) {
      flushParagraph();
      blocks.push({ type: "quote", text: line.replace(/^>\s?/, "") });
      continue;
    }

    if (/^([-*•])\s+/.test(line) || /^\d+[.)]\s+/.test(line)) {
      flushParagraph();
      const ordered = /^\d+[.)]\s+/.test(line);
      const items: string[] = [];
      while (i < lines.length) {
        const current = lines[i].trim();
        const matches = ordered
          ? /^\d+[.)]\s+(.*)$/.exec(current)
          : /^[-*•]\s+(.*)$/.exec(current);
        if (!matches) break;
        items.push(matches[1].trim());
        i++;
      }
      i--;
      blocks.push({ type: "list", ordered, items });
      continue;
    }

    paragraph.push(line);
  }
  flushParagraph();

  // merge lists of the same kind that were separated by blank lines
  const merged: Block[] = [];
  for (const block of blocks) {
    const last = merged[merged.length - 1];
    if (
      block.type === "list" &&
      last?.type === "list" &&
      last.ordered === block.ordered
    ) {
      last.items = [...last.items, ...block.items];
      continue;
    }
    merged.push(block);
  }
  return merged;
}

const INLINE = /(\*\*[^*]+\*\*|`[^`]+`)/g;

function renderInline(text: string, keyPrefix: string): ReactNode[] {
  return text.split(INLINE).map((part, index) => {
    const key = `${keyPrefix}-${index}`;
    if (part.startsWith("**") && part.endsWith("**") && part.length > 4) {
      return (
        <strong key={key} className="font-extrabold text-coffee-900">
          {part.slice(2, -2)}
        </strong>
      );
    }
    if (part.startsWith("`") && part.endsWith("`") && part.length > 2) {
      return (
        <code
          key={key}
          className="rounded-md bg-cream-dark px-1.5 py-0.5 text-[0.85em] text-coffee-800"
        >
          {part.slice(1, -1)}
        </code>
      );
    }
    return part;
  });
}

function renderBlock(block: Block, index: number): ReactNode {
  const key = `b-${index}`;

  switch (block.type) {
    case "heading": {
      if (block.level === 2) {
        return (
          <h3
            key={key}
            className="mt-6 flex items-center gap-2 text-lg font-extrabold text-coffee-950 first:mt-0"
          >
            <span className="h-4 w-1 rounded-full bg-gold-500" />
            {block.text}
          </h3>
        );
      }
      if (block.level === 3) {
        return (
          <h4
            key={key}
            className="mt-5 text-base font-extrabold text-coffee-900 first:mt-0"
          >
            {block.text}
          </h4>
        );
      }
      return (
        <h5
          key={key}
          className="mt-4 text-sm font-bold text-coffee-800 first:mt-0"
        >
          {block.text}
        </h5>
      );
    }

    case "paragraph":
      return (
        <p key={key} className="leading-8 text-coffee-700">
          {renderInline(block.text, key)}
        </p>
      );

    case "list":
      return block.ordered ? (
        <ol key={key} className="space-y-2 ps-1">
          {block.items.map((item, i) => (
            <li key={i} className="flex gap-2.5 leading-7 text-coffee-700">
              <span className="mt-1 grid h-5 w-5 shrink-0 place-items-center rounded-full bg-coffee-100 text-[10px] font-bold text-coffee-700">
                {i + 1}
              </span>
              <span>{renderInline(item, `${key}-${i}`)}</span>
            </li>
          ))}
        </ol>
      ) : (
        <ul key={key} className="grid gap-2 ps-1 sm:grid-cols-2">
          {block.items.map((item, i) => (
            <li key={i} className="flex gap-2.5 leading-7 text-coffee-700">
              <span className="mt-2.5 h-1.5 w-1.5 shrink-0 rounded-full bg-gold-500" />
              <span>{renderInline(item, `${key}-${i}`)}</span>
            </li>
          ))}
        </ul>
      );

    case "quote":
      return (
        <blockquote
          key={key}
          className="rounded-2xl border-s-4 border-gold-500 bg-cream-dark/60 px-4 py-3 text-coffee-800"
        >
          {renderInline(block.text, key)}
        </blockquote>
      );

    case "table":
      return (
        <div
          key={key}
          className="overflow-x-auto rounded-2xl border border-coffee-100"
        >
          <table className="w-full border-collapse text-start text-xs sm:text-sm">
            <thead>
              <tr className="bg-cream-dark/70 text-coffee-900">
                {block.head.map((cell, i) => (
                  <th
                    key={i}
                    className="border-b border-coffee-100 px-4 py-2.5 font-extrabold"
                  >
                    {renderInline(cell, `${key}-h-${i}`)}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {block.rows.map((row, r) => (
                <tr key={r} className="even:bg-cream/50">
                  {row.map((cell, c) => (
                    <td
                      key={c}
                      className="border-b border-coffee-50 px-4 py-2.5 text-coffee-700"
                    >
                      {renderInline(cell, `${key}-${r}-${c}`)}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      );

    case "hr":
      return <hr key={key} className="border-coffee-100" />;
  }
}

export function RichText({
  text,
  className,
  emptyText = "توضیحی برای این محصول ثبت نشده است.",
}: {
  text: string;
  className?: string;
  emptyText?: string;
}) {
  const blocks = parseRichText(text);
  if (!blocks.length) {
    return (
      <p className={cn("text-sm text-coffee-400", className)}>{emptyText}</p>
    );
  }
  return (
    <div className={cn("space-y-4 text-sm", className)}>
      {blocks.map(renderBlock)}
    </div>
  );
}
