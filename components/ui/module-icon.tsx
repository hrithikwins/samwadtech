import {
  Building2,
  Compass,
  GraduationCap,
  Handshake,
  HeartHandshake,
  Landmark,
  Layers,
  MapPin,
  Scale,
  ShieldCheck,
  Sparkles,
  Sprout,
  Store,
  Users,
  Video,
  type LucideProps,
} from "lucide-react";

const ICON_MAP: Record<string, React.ComponentType<LucideProps>> = {
  Layers,
  Users,
  ShieldCheck,
  MapPin,
  Building2,
  HeartHandshake,
  Compass,
  Sprout,
  GraduationCap,
  Store,
  Video,
  Handshake,
  Landmark,
  Scale,
  Sparkles,
};

interface ModuleIconProps extends LucideProps {
  name: string;
}

/** Render a Lucide icon by catalog key name. */
export function ModuleIcon({ name, ...props }: ModuleIconProps) {
  const Icon = ICON_MAP[name] ?? Layers;
  return <Icon {...props} />;
}
