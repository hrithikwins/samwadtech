import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: "standalone",
  typescript: {
    ignoreBuildErrors: true,
  },
  images: {
    unoptimized: true,
  },
  async redirects() {
    return [
      {
        source: "/onboarding",
        destination: "/onboard",
        permanent: true,
      },
      {
        source: "/listings",
        destination: "/farmer-app?tab=market",
        permanent: false,
      },
      {
        source: "/charcha",
        destination: "/farmer-app?tab=community",
        permanent: false,
      },
      {
        source: "/farmer-app/index.html",
        destination: "/farmer-app",
        permanent: false,
      },
      {
        source: "/farmer",
        destination: "/farmer-app",
        permanent: false,
      },
      {
        source: "/market",
        destination: "/farmer-app?tab=market",
        permanent: false,
      },
      {
        source: "/community",
        destination: "/farmer-app?tab=community",
        permanent: false,
      },
    ];
  },
};

export default nextConfig;
