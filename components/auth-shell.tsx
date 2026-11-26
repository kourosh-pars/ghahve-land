import { Suspense, type ReactNode } from "react";
import Logo from "@/components/logo";

export default function AuthShell({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle: string;
  children: ReactNode;
}) {
  return (
    <div className="mx-auto flex max-w-md flex-col px-4 py-14 sm:px-6">
      <div className="mb-8 text-center">
        <Logo className="justify-center" />
      </div>
      <div className="rounded-[2rem] border border-coffee-100 bg-white p-7 shadow-float sm:p-9">
        <h1 className="text-xl font-black text-coffee-950">{title}</h1>
        <p className="mb-7 mt-2 text-sm text-coffee-500">{subtitle}</p>
        <Suspense>{children}</Suspense>
      </div>
    </div>
  );
}
