import Link from "next/link";
import { cn } from "@/lib/utils";

export default function Logo({
  className,
  light = false,
}: {
  className?: string;
  light?: boolean;
}) {
  return (
    <Link href="/" className={cn("flex items-center gap-2.5", className)}>
      <span className="grid h-10 w-10 place-items-center rounded-xl bg-coffee-900 shadow-card">
        <svg viewBox="0 0 64 64" className="h-7 w-7" aria-hidden>
          <g transform="translate(32 32) rotate(-18)">
            <ellipse rx="13" ry="20" fill="#c09a6c" />
            <path
              d="M0 -16 C 11 -7, 11 7, 0 16"
              fill="none"
              stroke="#6c4930"
              strokeWidth="3.4"
              strokeLinecap="round"
            />
          </g>
        </svg>
      </span>
      <span className="flex flex-col leading-tight">
        <span
          className={cn(
            "text-lg font-black",
            light ? "text-cream" : "text-coffee-950",
          )}
        >
          قهوه‌لند
        </span>
        <span
          className={cn(
            "text-[11px]",
            light ? "text-cream/60" : "text-coffee-500",
          )}
        >
          دنیای تازه دانه قهوه
        </span>
      </span>
    </Link>
  );
}
