import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Classic dynamic model: pages using cookies()/searchParams render at
  // request time. `cacheComponents` mode is incompatible with the
  // auth-session data flow used by this app.
  cacheComponents: false,
  partialPrefetching: false,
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
