import type { Metadata } from "next";
import NotWordPress from "@/components/not-wordpress";

export const metadata: Metadata = {
  title: "wp-login.php",
  robots: { index: false, follow: false },
};

export default function WpLoginPage() {
  return <NotWordPress path="/wp-login.php" />;
}
