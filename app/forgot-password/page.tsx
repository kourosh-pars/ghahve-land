import type { Metadata } from "next";
import AuthShell from "@/components/auth-shell";
import ForgotForm from "@/components/forgot-form";

export const metadata: Metadata = {
  title: "بازیابی رمز عبور",
};

export default function ForgotPage() {
  return (
    <AuthShell
      title="بازیابی رمز عبور"
      subtitle="ایمیل خود را وارد کنید تا لینک بازیابی برایتان ارسال شود."
    >
      <ForgotForm />
    </AuthShell>
  );
}
