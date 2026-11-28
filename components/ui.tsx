import type {
  ButtonHTMLAttributes,
  InputHTMLAttributes,
  ReactNode,
  SelectHTMLAttributes,
  TextareaHTMLAttributes,
} from "react";
import { cn } from "@/lib/utils";
import { toman } from "@/lib/format";

/* ------------------------------ Button ------------------------------ */
type ButtonVariant =
  | "primary"
  | "gold"
  | "outline"
  | "ghost"
  | "danger"
  | "dark";
type ButtonSize = "sm" | "md" | "lg" | "icon";

const buttonVariants: Record<ButtonVariant, string> = {
  primary:
    "bg-coffee-800 text-cream hover:bg-coffee-700 focus-visible:ring-coffee-500",
  gold: "bg-gold-500 text-coffee-950 hover:bg-gold-300 focus-visible:ring-gold-500",
  outline:
    "border border-coffee-300 bg-white/60 text-coffee-900 hover:bg-coffee-50 focus-visible:ring-coffee-400",
  ghost: "text-coffee-800 hover:bg-coffee-100 focus-visible:ring-coffee-400",
  danger: "bg-red-600 text-white hover:bg-red-700 focus-visible:ring-red-500",
  dark: "bg-coffee-950 text-cream hover:bg-coffee-900 focus-visible:ring-coffee-700",
};

const buttonSizes: Record<ButtonSize, string> = {
  sm: "h-9 px-4 text-sm",
  md: "h-11 px-6 text-sm",
  lg: "h-13 px-8 text-base",
  icon: "h-10 w-10",
};

export function buttonClasses(
  variant: ButtonVariant = "primary",
  size: ButtonSize = "md",
  className?: string,
) {
  return cn(
    "inline-flex items-center justify-center gap-2 rounded-xl font-medium transition-all",
    "focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-offset-2",
    "disabled:pointer-events-none disabled:opacity-50 active:scale-[0.98]",
    buttonVariants[variant],
    buttonSizes[size],
    className,
  );
}

export function Button({
  variant = "primary",
  size = "md",
  className,
  ...props
}: ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: ButtonVariant;
  size?: ButtonSize;
}) {
  return (
    <button className={buttonClasses(variant, size, className)} {...props} />
  );
}

/* ------------------------------ Badge ------------------------------ */
export function Badge({
  children,
  className,
  tone = "default",
}: {
  children: ReactNode;
  className?: string;
  tone?: "default" | "gold" | "green" | "red" | "dark";
}) {
  const tones = {
    default: "bg-coffee-100 text-coffee-800",
    gold: "bg-gold-100 text-coffee-800",
    green: "bg-emerald-100 text-emerald-800",
    red: "bg-red-100 text-red-700",
    dark: "bg-coffee-950 text-cream",
  };
  return (
    <span
      className={cn(
        "inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-xs font-medium",
        tones[tone],
        className,
      )}
    >
      {children}
    </span>
  );
}

/* ------------------------------ Inputs ------------------------------ */
const fieldClasses =
  "w-full rounded-xl border border-coffee-200 bg-white px-4 py-2.5 text-sm text-coffee-950 placeholder:text-coffee-400/70 transition-colors focus:border-coffee-500 focus:outline-none focus:ring-2 focus:ring-coffee-500/20 disabled:bg-coffee-50";

export function Input({
  className,
  ...props
}: InputHTMLAttributes<HTMLInputElement>) {
  return <input className={cn(fieldClasses, className)} {...props} />;
}

export function Textarea({
  className,
  ...props
}: TextareaHTMLAttributes<HTMLTextAreaElement>) {
  return (
    <textarea className={cn(fieldClasses, "min-h-28", className)} {...props} />
  );
}

export function Select({
  className,
  children,
  ...props
}: SelectHTMLAttributes<HTMLSelectElement>) {
  return (
    <select
      className={cn(fieldClasses, "cursor-pointer", className)}
      {...props}
    >
      {children}
    </select>
  );
}

export function Field({
  label,
  error,
  children,
  hint,
}: {
  label: string;
  error?: string;
  hint?: string;
  children: ReactNode;
}) {
  return (
    <label className="block space-y-1.5">
      <span className="text-sm font-medium text-coffee-900">{label}</span>
      {children}
      {hint && !error && (
        <span className="block text-xs text-coffee-500">{hint}</span>
      )}
      {error && <span className="block text-xs text-red-600">{error}</span>}
    </label>
  );
}

/* ------------------------------ Price ------------------------------ */
export function Price({
  value,
  className,
  prefix = "",
}: {
  value: number;
  className?: string;
  prefix?: string;
}) {
  return (
    <span className={cn("font-bold text-coffee-900", className)}>
      {prefix && (
        <span className="text-coffee-500 font-normal text-sm me-1">
          {prefix}
        </span>
      )}
      {toman(value)}
    </span>
  );
}

/* ------------------------------ Misc ------------------------------ */
export function SectionHeader({
  title,
  subtitle,
  action,
}: {
  title: ReactNode;
  subtitle?: string;
  action?: ReactNode;
}) {
  return (
    <div className="mb-8 flex flex-wrap items-end justify-between gap-4">
      <div>
        <h2 className="text-2xl font-extrabold text-coffee-950 sm:text-3xl">
          {title}
        </h2>
        {subtitle && <p className="mt-2 text-coffee-600">{subtitle}</p>}
      </div>
      {action}
    </div>
  );
}

export function EmptyState({
  icon,
  title,
  description,
  action,
}: {
  icon?: ReactNode;
  title: string;
  description?: string;
  action?: ReactNode;
}) {
  return (
    <div className="flex flex-col items-center justify-center rounded-3xl border border-dashed border-coffee-200 bg-white/50 px-6 py-16 text-center">
      {icon && <div className="mb-4 text-coffee-300">{icon}</div>}
      <h3 className="text-lg font-bold text-coffee-900">{title}</h3>
      {description && (
        <p className="mt-2 max-w-sm text-sm text-coffee-500">{description}</p>
      )}
      {action && <div className="mt-6">{action}</div>}
    </div>
  );
}
