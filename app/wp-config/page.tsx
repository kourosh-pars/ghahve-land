import type { Metadata } from "next";
import NotWordPress from "@/components/not-wordpress";

export const metadata: Metadata = {
  title: "wp-config.php",
  robots: { index: false, follow: false },
};

export default function WpConfigPage() {
  return <NotWordPress path="/wp-config.php" />;
}
