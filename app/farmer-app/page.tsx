import React from "react";
import type { Metadata } from "next";
import { FarmerAppShell } from "@/components/farmer-app/farmer-app-shell";

export const metadata: Metadata = {
  title: "Samwad Kisan · Farmer-First Mobile Application",
  description:
    "Voice-friendly, visual, vernacular digital assistant for farmers in Madhya Pradesh. Crop advice, Mandi rates, FPO discovery, and My Farm activity records.",
};

export default function FarmerAppPage() {
  return <FarmerAppShell />;
}
