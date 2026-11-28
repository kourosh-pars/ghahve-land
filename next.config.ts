import type { NextConfig } from "next";

// Supabase Storage host (uploaded product/brand images live there)
const supabaseUrl = new URL(
  process.env.NEXT_PUBLIC_SUPABASE_URL ?? "http://127.0.0.1:54321",
);

const nextConfig: NextConfig = {
  images: {
    // admin-uploaded logos may be SVG
    dangerouslyAllowSVG: true,
    contentDispositionType: "inline",
    // local self-hosted Supabase resolves to 127.0.0.1; remote hosts in
    // production are public and don't need this flag.
    dangerouslyAllowLocalIP: true,
    remotePatterns: [
      {
        protocol: supabaseUrl.protocol.replace(":", "") as "http" | "https",
        hostname: supabaseUrl.hostname,
        port: supabaseUrl.port,
        pathname: "/storage/v1/object/public/**",
      },
      {
        protocol: "https",
        hostname: "*.supabase.co",
        pathname: "/storage/v1/object/public/**",
      },
    ],
  },
  // Classic dynamic model: pages using cookies()/searchParams render at
  // request time. `cacheComponents` mode is incompatible with the
  // auth-session data flow used by this app.
  cacheComponents: false,
  partialPrefetching: false,
  async rewrites() {
    // Easter egg: WordPress probe URLs lead to the "this is not WordPress" page.
    return [
      { source: "/wp-config.php", destination: "/wp-config" },
      { source: "/wp-login.php", destination: "/wp-login" },
      { source: "/wp-admin/index.php", destination: "/wp-admin" },
      { source: "/wp-admin/setup-config.php", destination: "/wp-admin" },
      { source: "/wp-admin/admin-ajax.php", destination: "/wp-admin" },
      { source: "/xmlrpc.php", destination: "/wp-admin" },
      { source: "/wordpress", destination: "/wp-admin" },
      { source: "/wp", destination: "/wp-admin" },
    ];
  },
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
