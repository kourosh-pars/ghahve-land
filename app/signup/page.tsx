import type { Metadata } from "next";
import AuthShell from "@/components/auth-shell";
import SignupForm from "@/components/signup-form";

export const metadata: Metadata = {
  title: "ثبت‌نام",
};

export default function SignupPage() {
  return (
    <AuthShell
      title="ساخت حساب جدید"
      subtitle="در کمتر از یک دقیقه عضو قهوه‌لند شوید."
    >
      <SignupForm />
    </AuthShell>
  );
}
