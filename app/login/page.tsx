import type { Metadata } from "next";
import AuthShell from "@/components/auth-shell";
import LoginForm from "@/components/login-form";

export const metadata: Metadata = {
  title: "ورود",
};

export default function LoginPage() {
  return (
    <AuthShell
      title="ورود به قهوه‌لند"
      subtitle="خوش برگشتید! با حساب خود وارد شوید."
    >
      <LoginForm />
    </AuthShell>
  );
}
