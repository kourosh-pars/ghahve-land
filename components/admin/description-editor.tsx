"use client";

import { useRef, useState } from "react";
import {
  Bold,
  Eye,
  EyeOff,
  Heading2,
  Heading3,
  List,
  ListOrdered,
  Minus,
  Quote,
  Table2,
  Type,
} from "lucide-react";
import { RichText } from "@/lib/richtext";
import { cn } from "@/lib/utils";

type Insert = {
  key: string;
  label: string;
  icon: typeof Bold;
  /** wrap selected text with these, or insert a block snippet */
  wrap?: [string, string];
  block?: string;
};

const TOOLS: Insert[] = [
  { key: "h2", label: "عنوان", icon: Heading2, block: "\n## عنوان بخش\n" },
  { key: "h3", label: "زیرعنوان", icon: Heading3, block: "\n### زیرعنوان\n" },
  { key: "bold", label: "پررنگ", icon: Bold, wrap: ["**", "**"] },
  {
    key: "ul",
    label: "لیست",
    icon: List,
    block: "\n- ویژگی اول\n- ویژگی دوم\n- ویژگی سوم\n",
  },
  {
    key: "ol",
    label: "لیست شماره‌دار",
    icon: ListOrdered,
    block: "\n1. مرحله اول\n2. مرحله دوم\n3. مرحله سوم\n",
  },
  {
    key: "table",
    label: "جدول",
    icon: Table2,
    block:
      "\n| ویژگی | مقدار |\n| --- | --- |\n| خاستگاه | برزیل |\n| درجه رُست | متوسط |\n",
  },
  {
    key: "quote",
    label: "نقل‌قول",
    icon: Quote,
    block: "\n> یک نکته مهم درباره این قهوه\n",
  },
  { key: "hr", label: "خط جداکننده", icon: Minus, block: "\n---\n" },
  {
    key: "p",
    label: "پاراگراف",
    icon: Type,
    block: "\nمتن پاراگراف جدید...\n",
  },
];

export default function DescriptionEditor({
  value,
  onChange,
}: {
  value: string;
  onChange: (next: string) => void;
}) {
  const ref = useRef<HTMLTextAreaElement | null>(null);
  const [preview, setPreview] = useState(false);

  const insert = (tool: Insert) => {
    const el = ref.current;
    if (!el) {
      onChange(value + (tool.block ?? ""));
      return;
    }
    const start = el.selectionStart ?? value.length;
    const end = el.selectionEnd ?? value.length;
    const selected = value.slice(start, end);

    let snippet: string;
    if (tool.wrap) {
      snippet = `${tool.wrap[0]}${selected || "متن پررنگ"}${tool.wrap[1]}`;
    } else {
      snippet = tool.block ?? "";
    }

    const next = value.slice(0, start) + snippet + value.slice(end);
    onChange(next);

    requestAnimationFrame(() => {
      el.focus();
      const caret = start + snippet.length;
      el.setSelectionRange(caret, caret);
    });
  };

  return (
    <div className="overflow-hidden rounded-2xl border border-coffee-200 bg-white">
      <div className="flex flex-wrap items-center gap-1 border-b border-coffee-100 bg-cream/60 px-2 py-1.5">
        {TOOLS.map((tool) => (
          <button
            key={tool.key}
            type="button"
            onClick={() => insert(tool)}
            title={tool.label}
            className="flex items-center gap-1 rounded-lg px-2 py-1.5 text-[11px] font-medium text-coffee-600 transition hover:bg-white hover:text-coffee-950"
          >
            <tool.icon className="h-3.5 w-3.5" />
            <span className="hidden sm:inline">{tool.label}</span>
          </button>
        ))}
        <button
          type="button"
          onClick={() => setPreview((p) => !p)}
          className={cn(
            "ms-auto flex items-center gap-1.5 rounded-lg px-2.5 py-1.5 text-[11px] font-bold transition",
            preview
              ? "bg-coffee-900 text-cream"
              : "text-coffee-600 hover:bg-white hover:text-coffee-950",
          )}
        >
          {preview ? (
            <EyeOff className="h-3.5 w-3.5" />
          ) : (
            <Eye className="h-3.5 w-3.5" />
          )}
          پیش‌نمایش
        </button>
      </div>

      {preview ? (
        <div className="min-h-40 bg-white p-4">
          <RichText text={value} />
        </div>
      ) : (
        <textarea
          ref={ref}
          value={value}
          onChange={(e) => onChange(e.target.value)}
          rows={10}
          dir="rtl"
          placeholder={
            "## درباره این قهوه\nمتن را اینجا بنویسید...\n\n| ویژگی | مقدار |\n| --- | --- |\n| خاستگاه | برزیل |"
          }
          className="w-full resize-y bg-white px-4 py-3 text-sm leading-7 text-coffee-900 placeholder:text-coffee-300 focus:outline-none"
        />
      )}

      <p className="border-t border-coffee-100 bg-cream/40 px-4 py-2 text-[10px] text-coffee-400">
        پشتیبانی از <code className="font-mono">##</code> عنوان،{" "}
        <code className="font-mono">-</code> لیست، جدول با{" "}
        <code className="font-mono">|</code>،{" "}
        <code className="font-mono">**پررنگ**</code> و{" "}
        <code className="font-mono">&gt;</code> نقل‌قول. این متن در صفحه محصول
        در تب «توضیحات و ویژگی‌ها» نمایش داده می‌شود.
      </p>
    </div>
  );
}
