import { MapPin, Users, Compass, Cpu, Scale, LucideIcon } from "lucide-react";

export interface TechSpec {
  id: string;
  title: string;
  icon: LucideIcon;
  summary: string;
  points: string[];
}

export const TECH_SPECS: TechSpec[] = [
  {
    id: "geo",
    title: "1. Geographic Intelligence",
    icon: MapPin,
    summary: "Cadastral and administrative GIS modeling across Central India.",
    points: [
      "Spatial hierarchy: State -> 55 Districts -> 313 Blocks -> Gram Panchayats -> Villages -> Wards.",
      "Hydrological watershed mapping, waterbody health telemetry, and river basin layers (Narmada, Chambal, Betwa).",
      "Soil fertility contours and micro-climate agro-ecological zone mapping.",
    ],
  },
  {
    id: "net",
    title: "2. Community Networks",
    icon: Users,
    summary: "Decentralized trust graphs and identity for regional actors.",
    points: [
      "Unified Identity for farmers, village stewards, FPO directors, SHG leaders, and students.",
      "79 standardized RBAC roles across 10 role families with strict jurisdictional scopes.",
      "Verifiable credentialing and membership governance for Farmer Producer Companies.",
    ],
  },
  {
    id: "collab",
    title: "3. Collaboration Infrastructure",
    icon: Compass,
    summary: "Mission management engine connecting grassroots tasks to state targets.",
    points: [
      "Shared mission engine with milestones, multi-tier task allocations, and geo-tagged photo evidence.",
      "Multi-party institutional MoUs, joint operating procedures, and inter-departmental workflows.",
      "Offline-first sync capabilities for field workers and agricultural extension volunteers.",
    ],
  },
  {
    id: "ai",
    title: "4. Intelligence & Decision Support",
    icon: Cpu,
    summary: "Vernacular AI and data-driven matching algorithms.",
    points: [
      "Local-language voice engine supporting Hindi, Malvi, and Nimadi dialects for intuitive farmer querying.",
      "Algorithmic produce aggregation: matching local mandi supplies with bulk processing buyers.",
      "Computer vision preliminary pest triage with strict confidence thresholds and expert escalation.",
    ],
  },
  {
    id: "impact",
    title: "5. Impact Infrastructure",
    icon: Scale,
    summary: "Immutable ledgers and independent outcome verification.",
    points: [
      "Double-entry ledger tracking funding allocations, grant disbursements, and project expenses.",
      "Rural Development Credits (RDC) system for accredited student and volunteer fieldwork.",
      "Audit logs, consent governance, and public district-level progress dashboards.",
    ],
  },
];
