import { Star } from "lucide-react";
import { cn } from "@/lib/utils";
import { faNum } from "@/lib/format";

export default function RatingStars({
  rating,
  className,
  size = 16,
}: {
  rating: number;
  className?: string;
  size?: number;
}) {
  return (
    <span
      className={cn("inline-flex items-center gap-0.5", className)}
      dir="ltr"
    >
      {[1, 2, 3, 4, 5].map((i) => (
        <Star
          key={i}
          size={size}
          className={cn(
            i <= Math.round(rating)
              ? "fill-gold-500 text-gold-500"
              : "fill-coffee-200 text-coffee-200",
          )}
        />
      ))}
      <span className="ms-1.5 text-xs text-coffee-500">
        {faNum(rating.toFixed(1))}
      </span>
    </span>
  );
}
