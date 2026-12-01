import type React from "react";
import type { Metadata, Viewport } from "next";
import { AppProvider } from "@/components/providers/app-context";
import "./globals.css";

export const metadata: Metadata = {
  title: "SamwadTech OS | Regional Development Operating System",
  description:
    "Unified relational platform for communities, organisations, missions, geography, education, enterprise, partnerships, finance, and governance.",
};

export const viewport: Viewport = {
  themeColor: "#1f4e5b",
  width: "device-width",
  initialScale: 1,
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Almendra:ital,wght@0,400;0,700;1,400;1,700&family=Baloo+2:wght@400;500;600;700;800&family=Courier+Prime:ital,wght@0,400;0,700;1,400;1,700&family=Kalam:wght@300;400;700&family=Rouge+Script&family=Sofia&family=Tiro+Devanagari+Hindi:ital@0;1&display=swap"
          rel="stylesheet"
        />
      </head>
      <body className="antialiased bg-cream text-charcoal min-h-screen">
        <AppProvider>{children}</AppProvider>
      </body>
    </html>
  );
}
