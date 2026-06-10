// Display formatters — mirrors hello-farmer-web/lib/format.ts.
// The marketplace targets Azerbaijan: AZN currency by default. The Intl locale
// tag follows the app's active locale; LocaleProvider calls setFormatLocale on
// change since these functions are plain helpers, not hooks.
import type { Locale } from "./i18n";

export const DEFAULT_CURRENCY = "AZN";

const LOCALE_TAGS: Record<Locale, string> = {
  az: "az-AZ",
  en: "en-GB",
  ru: "ru-RU",
};

let LOCALE_TAG = LOCALE_TAGS.az;
let activeLocale: Locale = "az";

/** Switch the Intl tag used by the date/number formatters below. */
export function setFormatLocale(locale: Locale): void {
  activeLocale = locale;
  LOCALE_TAG = LOCALE_TAGS[locale] ?? LOCALE_TAGS.az;
}

export function fmtMoney(
  amount: number | null | undefined,
  currency: string | null | undefined = DEFAULT_CURRENCY,
): string {
  if (amount === null || amount === undefined) return "—";
  const ccy = (currency || DEFAULT_CURRENCY).toUpperCase();
  try {
    return new Intl.NumberFormat(LOCALE_TAG, {
      style: "currency",
      currency: ccy,
      maximumFractionDigits: 0,
    }).format(amount);
  } catch {
    return `${ccy} ${amount.toFixed(0)}`;
  }
}

export function fmtCompactMoney(
  amount: number | null | undefined,
  currency: string | null | undefined = DEFAULT_CURRENCY,
): string {
  if (amount === null || amount === undefined) return "—";
  const ccy = (currency || DEFAULT_CURRENCY).toUpperCase();
  const sym = ccy === "AZN" ? "₼" : ccy + " ";
  if (amount >= 1_000_000) return `${(amount / 1_000_000).toFixed(1)}M ${sym}`;
  if (amount >= 1_000) return `${(amount / 1_000).toFixed(1)}K ${sym}`;
  return `${amount} ${sym}`;
}

export function fmtDate(iso: string | null | undefined): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleDateString(LOCALE_TAG, {
    day: "2-digit",
    month: "short",
    year: "numeric",
  });
}

/** "Mon 12 Jun" style — weekday + day + month, in the active locale. */
export function fmtWeekday(date: Date): string {
  return date.toLocaleDateString(LOCALE_TAG, {
    weekday: "short",
    day: "2-digit",
    month: "short",
  });
}

export function fmtDateTime(iso: string | null | undefined): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleString(LOCALE_TAG, {
    day: "2-digit",
    month: "short",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export function fmtTime(iso: string | null | undefined): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleTimeString(LOCALE_TAG, {
    hour: "2-digit",
    minute: "2-digit",
  });
}

const RELATIVE_STRINGS: Record<
  Locale,
  { just: string; past: (s: string) => string; future: (s: string) => string }
> = {
  az: { just: "indicə", past: (s) => `${s} əvvəl`, future: (s) => `${s} sonra` },
  en: { just: "just now", past: (s) => `${s} ago`, future: (s) => `in ${s}` },
  ru: { just: "только что", past: (s) => `${s} назад`, future: (s) => `через ${s}` },
};

export function relative(iso: string | null | undefined): string {
  if (!iso) return "—";
  const diffMs = new Date(iso).getTime() - Date.now();
  const abs = Math.abs(diffMs);
  const mins = Math.round(abs / 60_000);
  const hrs = Math.round(abs / 3_600_000);
  const days = Math.round(abs / 86_400_000);
  const past = diffMs < 0;
  const r = RELATIVE_STRINGS[activeLocale] ?? RELATIVE_STRINGS.az;
  const fmt = (n: number, unit: string) =>
    past ? r.past(`${n}${unit}`) : r.future(`${n}${unit}`);
  if (mins < 1) return r.just;
  if (mins < 60) return fmt(mins, "m");
  if (hrs < 24) return fmt(hrs, "h");
  return fmt(days, "d");
}

export function initials(name?: string | null): string {
  if (!name) return "?";
  return name
    .trim()
    .split(/\s+/)
    .map((p) => p[0])
    .slice(0, 2)
    .join("")
    .toUpperCase();
}

export function titleCase(s?: string | null): string {
  if (!s) return "";
  return s.replace(/(^|[-_\s])(\w)/g, (_, sep, ch) => (sep ? " " : "") + ch.toUpperCase());
}

export function statusLabel(status?: string | null): string {
  if (!status) return "—";
  return titleCase(status.replace(/_/g, " "));
}

/** Short suffix for a listing/booking price unit, e.g. "/ha", "/hr". */
export function priceUnitLabel(unit?: string | null): string {
  switch (unit) {
    case "per_hour": return "/hr";
    case "per_day": return "/day";
    case "per_hectare": return "/ha";
    case "per_trip": return "/trip";
    case "per_item": return "/item";
    case "per_kg": return "/kg";
    default: return "";
  }
}

/** Distance helper for showing "x km away" when the API didn't compute it. */
export function haversineKm(
  a: { lat: number; lng: number },
  b: { lat: number; lng: number },
): number {
  const R = 6371;
  const dLat = ((b.lat - a.lat) * Math.PI) / 180;
  const dLng = ((b.lng - a.lng) * Math.PI) / 180;
  const lat1 = (a.lat * Math.PI) / 180;
  const lat2 = (b.lat * Math.PI) / 180;
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.asin(Math.sqrt(h));
}
