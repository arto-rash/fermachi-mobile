/**
 * Design tokens mirrored from the Fermachi web app (app/globals.css).
 * Keep these in sync with the web palette so brand stays consistent.
 */

export const colors = {
  background: "#f6f7f3",
  foreground: "#0f1a14",
  card: "#ffffff",
  muted: "#6b7167",
  mutedSoft: "#9aa094",
  border: "#e3e6dd",
  borderSoft: "#eef1ea",

  primary: "#1f6b3a",
  primaryDark: "#19582f",
  primaryForeground: "#f4fbf3",
  primarySoft: "#e3f3e7",

  accent: "#d8a23b",
  accentSoft: "#fbedd2",

  danger: "#c0392b",
  dangerSoft: "#fbe1de",

  info: "#2c6fb0",
  infoSoft: "#dfeaf8",

  // status pills
  amber: "#8a5a14",
  amberSoft: "#fbedd2",
  green: "#19582f",
  greenSoft: "#e3f3e7",
  red: "#8a2418",
  redSoft: "#fbe1de",
  blue: "#194d80",
  blueSoft: "#dfeaf8",
  gray: "#4b5048",
  graySoft: "#ecedea",

  white: "#ffffff",
  star: "#e0a92e",
} as const;

export const radius = {
  sm: 8,
  md: 10,
  lg: 14,
  xl: 20,
  pill: 999,
} as const;

export const spacing = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24,
  xxl: 32,
} as const;

export const font = {
  xs: 12,
  sm: 13,
  base: 15,
  md: 16,
  lg: 18,
  xl: 22,
  xxl: 28,
} as const;

export const shadow = {
  card: {
    shadowColor: "#10231a",
    shadowOpacity: 0.08,
    shadowRadius: 16,
    shadowOffset: { width: 0, height: 6 },
    elevation: 3,
  },
  // A stronger lift for things that should feel premium (sheets, the gallery).
  raised: {
    shadowColor: "#10231a",
    shadowOpacity: 0.12,
    shadowRadius: 22,
    shadowOffset: { width: 0, height: 10 },
    elevation: 6,
  },
  // Tinted green glow so the primary action reads as the hero control.
  primary: {
    shadowColor: "#1f6b3a",
    shadowOpacity: 0.3,
    shadowRadius: 14,
    shadowOffset: { width: 0, height: 6 },
    elevation: 4,
  },
} as const;

export type StatusTone = "green" | "amber" | "red" | "blue" | "gray";

/** Map a booking/tractor/payment status to a badge tone. */
export function statusTone(status?: string | null): StatusTone {
  switch (status) {
    case "completed":
    case "accepted":
    case "available":
    case "paid":
    case "active":
      return "green";
    case "pending":
    case "in_progress":
    case "processing":
    case "busy":
      return "amber";
    case "declined":
    case "cancelled":
    case "failed":
    case "inactive":
    case "suspended":
      return "red";
    case "scheduled":
    case "maintenance":
    case "refunded":
      return "blue";
    default:
      return "gray";
  }
}

export const toneStyles: Record<StatusTone, { bg: string; fg: string }> = {
  green: { bg: colors.greenSoft, fg: colors.green },
  amber: { bg: colors.amberSoft, fg: colors.amber },
  red: { bg: colors.redSoft, fg: colors.red },
  blue: { bg: colors.blueSoft, fg: colors.blue },
  gray: { bg: colors.graySoft, fg: colors.gray },
};
