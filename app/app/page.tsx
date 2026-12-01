import React from "react";
import type { Metadata } from "next";
import { FarmerAppShell } from "@/components/farmer-app/farmer-app-shell";

export const metadata: Metadata = {
  title: "SamwadTech Mobile App Experience",
  description: "Farmer-first mobile application interface for rural communities.",
};

export default function MobileAppRoutePage() {
  return <FarmerAppShell />;
}
