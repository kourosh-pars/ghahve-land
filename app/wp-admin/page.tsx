import type { Metadata } from "next";
import NotWordPress from "@/components/not-wordpress";

export const metadata: Metadata = {
  title: "wp-admin",
  robots: { index: false, follow: false },
};

export default function WpAdminPage() {
  return <NotWordPress path="/wp-admin" />;
}
