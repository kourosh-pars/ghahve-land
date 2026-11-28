import Image from "next/image";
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
      <span
        className={cn(
          "relative grid h-11 w-11 shrink-0 place-items-center overflow-hidden rounded-xl bg-gray-900 shadow-card ring-1",
          light ? "ring-white/20" : "ring-coffee-100",
        )}
      >
        <Image
          src="/images/logo.png"
          alt="قهوه‌لند"
          fill
          sizes="44px"
          priority
          className="object-contain p-0.5"
        />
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
