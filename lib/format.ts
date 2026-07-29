// Display formatters – mirrors hello-farmer-web/lib/format.ts.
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

// Currency symbols we render ourselves. Engine Intl support for the AZN symbol
// (₼) under the az locale is unreliable (some runtimes fall back to the "AZN"
// code), so we format the number with Intl and append the symbol explicitly.
const CURRENCY_SYMBOLS: Record<string, string> = {
  AZN: "₼",
  USD: "$",
  EUR: "€",
  RUB: "₽",
  TRY: "₺",
};

let LOCALE_TAG = LOCALE_TAGS.az;
let activeLocale: Locale = "az";

/** Switch the Intl tag used by the date/number formatters below. */
export function setFormatLocale(locale: Locale): void {
  activeLocale = locale;
  LOCALE_TAG = LOCALE_TAGS[locale] ?? LOCALE_TAGS.az;
}

// Backend category names come from the API in Azerbaijani only (one `name`
// column + a stable English `slug`). Translate by slug for en/ru; az falls
// through to the API name. Keyed slugs come from the backend CatalogSeeder.
const CATEGORY_NAMES: Partial<Record<Locale, Record<string, string>>> = {
  en: {
    tractor: "Tractor",
    harvester: "Combine harvester",
    drone: "Agri-drone",
    "sprayer-rig": "Sprayer rig",
    irrigation: "Irrigation equipment",
    plowing: "Plowing",
    harrowing: "Harrowing",
    planting: "Planting",
    spraying: "Spraying",
    harvesting: "Harvesting",
    baling: "Baling",
    transport: "Transport",
    agronomy: "Agronomy consulting",
    veterinary: "Veterinary service",
    "soil-testing": "Soil testing",
    "labor-crew": "Labor crew",
    seed: "Seeds",
    fertilizer: "Fertilizer",
    feed: "Animal feed",
    produce: "Grain & produce",
    livestock: "Livestock",
    // Taxonomy nodes (sub/sub-sub categories)
    "plant-protection": "Plant protection",
    "fertilizer-nitrogen": "Nitrogen fertilizers",
    "fertilizer-urea": "Urea",
    "fertilizer-ammonium-nitrate": "Ammonium nitrate",
    "fertilizer-ammonium-sulfate": "Ammonium sulfate",
    "fertilizer-phosphorus": "Phosphorus fertilizers",
    "fertilizer-superphosphate": "Superphosphate",
    "fertilizer-ammophos": "Ammophos",
    "fertilizer-potassium": "Potassium fertilizers",
    "fertilizer-potassium-sulfate": "Potassium sulfate",
    "fertilizer-potassium-chloride": "Potassium chloride",
    "fertilizer-potassium-nitrate": "Potassium nitrate",
    "fertilizer-complex": "Complex (NPK)",
    "fertilizer-npk": "NPK fertilizer",
    "fertilizer-nitroammophoska": "Nitroammophoska",
    "fertilizer-organic": "Organic fertilizers",
    "fertilizer-manure": "Manure",
    "fertilizer-compost": "Compost",
    "fertilizer-biohumus": "Vermicompost",
    "fertilizer-micro": "Micronutrient fertilizers",
    "seed-grain": "Cereal crops",
    "seed-wheat": "Wheat seed",
    "seed-barley": "Barley seed",
    "seed-corn": "Corn seed",
    "seed-vegetable": "Vegetable seeds",
    "seed-tomato": "Tomato seed",
    "seed-cucumber": "Cucumber seed",
    "seed-potato": "Seed potato",
    "seed-forage": "Forage crops",
    "seed-alfalfa": "Alfalfa seed",
    herbicides: "Herbicides",
    insecticides: "Insecticides",
    fungicides: "Fungicides",
    "feed-roughage": "Roughage (hay, straw)",
    "feed-compound": "Compound feed",
    "feed-grain": "Grain feed",
    "produce-grain": "Grain",
    "produce-fruit": "Fruit",
    "produce-vegetable": "Vegetables",
    "livestock-cattle": "Cattle",
    "livestock-sheep": "Sheep & goats",
    "livestock-poultry": "Poultry",
  },
  ru: {
    tractor: "Трактор",
    harvester: "Комбайн",
    drone: "Агродрон",
    "sprayer-rig": "Опрыскиватель",
    irrigation: "Поливочное оборудование",
    plowing: "Вспашка",
    harrowing: "Боронование",
    planting: "Посев",
    spraying: "Опрыскивание",
    harvesting: "Уборка урожая",
    baling: "Тюкование",
    transport: "Перевозка",
    agronomy: "Консультация агронома",
    veterinary: "Ветеринарные услуги",
    "soil-testing": "Анализ почвы",
    "labor-crew": "Рабочая бригада",
    seed: "Семена",
    fertilizer: "Удобрения",
    feed: "Корм для животных",
    produce: "Зерно и урожай",
    livestock: "Скот",
    // Узлы таксономии (под/под-под категории)
    "plant-protection": "Защита растений",
    "fertilizer-nitrogen": "Азотные удобрения",
    "fertilizer-urea": "Карбамид",
    "fertilizer-ammonium-nitrate": "Аммиачная селитра",
    "fertilizer-ammonium-sulfate": "Сульфат аммония",
    "fertilizer-phosphorus": "Фосфорные удобрения",
    "fertilizer-superphosphate": "Суперфосфат",
    "fertilizer-ammophos": "Аммофос",
    "fertilizer-potassium": "Калийные удобрения",
    "fertilizer-potassium-sulfate": "Сульфат калия",
    "fertilizer-potassium-chloride": "Хлорид калия",
    "fertilizer-potassium-nitrate": "Нитрат калия",
    "fertilizer-complex": "Комплексные (NPK)",
    "fertilizer-npk": "NPK удобрение",
    "fertilizer-nitroammophoska": "Нитроаммофоска",
    "fertilizer-organic": "Органические удобрения",
    "fertilizer-manure": "Навоз",
    "fertilizer-compost": "Компост",
    "fertilizer-biohumus": "Биогумус",
    "fertilizer-micro": "Микроудобрения",
    "seed-grain": "Зерновые культуры",
    "seed-wheat": "Семена пшеницы",
    "seed-barley": "Семена ячменя",
    "seed-corn": "Семена кукурузы",
    "seed-vegetable": "Семена овощей",
    "seed-tomato": "Семена томата",
    "seed-cucumber": "Семена огурца",
    "seed-potato": "Семенной картофель",
    "seed-forage": "Кормовые культуры",
    "seed-alfalfa": "Семена люцерны",
    herbicides: "Гербициды",
    insecticides: "Инсектициды",
    fungicides: "Фунгициды",
    "feed-roughage": "Грубые корма (сено, солома)",
    "feed-compound": "Комбикорм",
    "feed-grain": "Зерновой корм",
    "produce-grain": "Зерно",
    "produce-fruit": "Фрукты",
    "produce-vegetable": "Овощи",
    "livestock-cattle": "КРС",
    "livestock-sheep": "Овцы и козы",
    "livestock-poultry": "Птица",
  },
};

/**
 * Localize a backend category name (stored in Azerbaijani) by its stable slug,
 * following the active locale. Falls back to the API name for az or any slug we
 * don't have a translation for. Returns "" when no name is given so callers can
 * `|| fallback`.
 */
export function categoryName(name: string | null | undefined, slug: string | null | undefined): string {
  if (!name) return "";
  if (!slug) return name;
  return CATEGORY_NAMES[activeLocale]?.[slug] ?? name;
}

/**
 * "Gübrə › Kaliumlu gübrələr › Kalium sulfat" from a listing's category_path,
 * each segment localized by slug. The separator is ›, not an em-dash.
 */
export function categoryPathLabel(path: { name: string; slug: string }[] | undefined | null): string {
  if (!path?.length) return "";
  return path.map((n) => categoryName(n.name, n.slug)).join(" › ");
}

// Production sectors (registration wizard) — same pattern: az uses the API name,
// en/ru are mapped by slug.
const SECTOR_NAMES: Partial<Record<Locale, Record<string, string>>> = {
  en: {
    "crop-production": "Field crops",
    horticulture: "Vegetables",
    orchard: "Fruit & orchard",
    viticulture: "Vineyards",
    greenhouse: "Greenhouse",
    floriculture: "Flowers & nursery",
    livestock: "Livestock",
    dairy: "Dairy",
    poultry: "Poultry",
    swine: "Swine",
    aquaculture: "Aquaculture",
    apiculture: "Beekeeping",
    forestry: "Forestry",
  },
  ru: {
    "crop-production": "Полевые культуры",
    horticulture: "Овощеводство",
    orchard: "Садоводство",
    viticulture: "Виноградарство",
    greenhouse: "Теплицы",
    floriculture: "Цветоводство",
    livestock: "Животноводство",
    dairy: "Молочное",
    poultry: "Птицеводство",
    swine: "Свиноводство",
    aquaculture: "Аквакультура",
    apiculture: "Пчеловодство",
    forestry: "Лесное хозяйство",
  },
};

/** Localize a sector name (stored in Azerbaijani) by its stable slug. */
export function sectorName(name: string | null | undefined, slug: string | null | undefined): string {
  if (!name) return "";
  if (!slug) return name;
  return SECTOR_NAMES[activeLocale]?.[slug] ?? name;
}

// Constructing an Intl.NumberFormat is expensive on Hermes, and a listing grid
// formats a price per card. Build it once.
let MONEY_FORMATTER: Intl.NumberFormat | null = null;
function moneyFormatter(): Intl.NumberFormat {
  MONEY_FORMATTER ??= new Intl.NumberFormat(LOCALE_TAG, { maximumFractionDigits: 0 });
  return MONEY_FORMATTER;
}

export function fmtMoney(
  amount: number | null | undefined,
  currency: string | null | undefined = DEFAULT_CURRENCY,
): string {
  if (amount === null || amount === undefined) return "–";
  const ccy = (currency || DEFAULT_CURRENCY).toUpperCase();
  let num: string;
  try {
    num = moneyFormatter().format(amount);
  } catch {
    num = amount.toFixed(0);
  }
  const sym = CURRENCY_SYMBOLS[ccy];
  // az/ru put the symbol after the amount ("80 ₼"); fall back to the ISO code
  // before the amount for currencies we don't carry a symbol for.
  return sym ? `${num} ${sym}` : `${ccy} ${num}`;
}

export function fmtCompactMoney(
  amount: number | null | undefined,
  currency: string | null | undefined = DEFAULT_CURRENCY,
): string {
  if (amount === null || amount === undefined) return "–";
  const ccy = (currency || DEFAULT_CURRENCY).toUpperCase();
  const sym = ccy === "AZN" ? "₼" : ccy + " ";
  if (amount >= 1_000_000) return `${(amount / 1_000_000).toFixed(1)}M ${sym}`;
  if (amount >= 1_000) return `${(amount / 1_000).toFixed(1)}K ${sym}`;
  return `${amount} ${sym}`;
}

// We format month/weekday names ourselves rather than via Intl: the runtime's
// `az` locale data is incomplete (months render as "M06", weekdays fall back to
// English), so toLocaleDateString produced ugly mixed output like
// "M06 11, Thu 11:40". These tables keep dates correct on every engine.
const MONTHS_LONG: Record<Locale, string[]> = {
  az: ["Yanvar", "Fevral", "Mart", "Aprel", "May", "İyun", "İyul", "Avqust", "Sentyabr", "Oktyabr", "Noyabr", "Dekabr"],
  en: ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"],
  ru: ["Январь", "Февраль", "Март", "Апрель", "Май", "Июнь", "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"],
};
const MONTHS_SHORT: Record<Locale, string[]> = {
  az: ["Yan", "Fev", "Mar", "Apr", "May", "İyun", "İyul", "Avq", "Sen", "Okt", "Noy", "Dek"],
  en: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
  ru: ["янв", "фев", "мар", "апр", "май", "июн", "июл", "авг", "сен", "окт", "ноя", "дек"],
};
// Short weekday names, indexed by Date.getDay() (0 = Sunday).
const WEEKDAYS_SHORT: Record<Locale, string[]> = {
  az: ["B.", "B.E", "Ç.A", "Ç.", "C.A", "C.", "Ş."],
  en: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
  ru: ["вс", "пн", "вт", "ср", "чт", "пт", "сб"],
};

const pad2 = (n: number) => String(n).padStart(2, "0");
const monthShort = (d: Date) => MONTHS_SHORT[activeLocale][d.getMonth()];
const monthLong = (d: Date) => MONTHS_LONG[activeLocale][d.getMonth()];
const hhmm = (d: Date) => `${pad2(d.getHours())}:${pad2(d.getMinutes())}`;

export function fmtDate(iso: string | null | undefined): string {
  if (!iso) return "–";
  const d = new Date(iso);
  return `${pad2(d.getDate())} ${monthShort(d)} ${d.getFullYear()}`;
}

/** Calendar header, e.g. "İyun 2026" – month name + year in the active locale. */
export function fmtMonthYear(date: Date): string {
  return `${monthLong(date)} ${date.getFullYear()}`;
}

/** Short weekday labels, Monday-first, in the active locale (for a calendar grid). */
export function weekdayLabels(): string[] {
  const w = WEEKDAYS_SHORT[activeLocale];
  return [w[1], w[2], w[3], w[4], w[5], w[6], w[0]];
}

/** Compact "day month, HH:MM" summary for the picker trigger. */
export function fmtWhenSummary(date: Date): string {
  return `${date.getDate()} ${monthLong(date)}, ${hhmm(date)}`;
}

export function fmtDateTime(iso: string | null | undefined): string {
  if (!iso) return "–";
  const d = new Date(iso);
  return `${pad2(d.getDate())} ${monthShort(d)}, ${hhmm(d)}`;
}

export function fmtTime(iso: string | null | undefined): string {
  if (!iso) return "–";
  return hhmm(new Date(iso));
}

/**
 * Local calendar-day key (e.g. "2026-06-26") for grouping chat messages into
 * day buckets (date separators). Same local-time basis as fmtTime/fmtDate.
 */
export function dayKey(iso: string | null | undefined): string {
  if (!iso) return "";
  const d = new Date(iso);
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`;
}

const RELATIVE_STRINGS: Record<
  Locale,
  { just: string; past: (s: string) => string; future: (s: string) => string }
> = {
  az: { just: "indicə", past: (s) => `${s} əvvəl`, future: (s) => `${s} sonra` },
  en: { just: "just now", past: (s) => `${s} ago`, future: (s) => `in ${s}` },
  ru: { just: "только что", past: (s) => `${s} назад`, future: (s) => `через ${s}` },
};

// Localized duration units: "21 saat əvvəl" / "21h ago" / "21 ч назад".
// English keeps the compact no-space style; az/ru read as words with a space.
const RELATIVE_UNITS: Record<Locale, { sep: string; m: string; h: string; d: string }> = {
  az: { sep: " ", m: "dəq", h: "saat", d: "gün" },
  en: { sep: "", m: "m", h: "h", d: "d" },
  ru: { sep: " ", m: "мин", h: "ч", d: "дн" },
};

export function relative(iso: string | null | undefined): string {
  if (!iso) return "–";
  const diffMs = new Date(iso).getTime() - Date.now();
  const abs = Math.abs(diffMs);
  const mins = Math.round(abs / 60_000);
  const hrs = Math.round(abs / 3_600_000);
  const days = Math.round(abs / 86_400_000);
  const past = diffMs < 0;
  const r = RELATIVE_STRINGS[activeLocale] ?? RELATIVE_STRINGS.az;
  const u = RELATIVE_UNITS[activeLocale] ?? RELATIVE_UNITS.az;
  const fmt = (n: number, unit: string) => {
    const s = `${n}${u.sep}${unit}`;
    return past ? r.past(s) : r.future(s);
  };
  if (mins < 1) return r.just;
  if (mins < 60) return fmt(mins, u.m);
  if (hrs < 24) return fmt(hrs, u.h);
  return fmt(days, u.d);
}

/**
 * Azerbaijani-aware uppercase: "sil" -> "SİL" (dotted İ), "ışıq" -> "IŞIQ".
 * Plain toUpperCase() would wrongly give "SIL". Use for human-facing text.
 */
export function azUpper(s: string): string {
  return s.toLocaleUpperCase("az");
}

export function initials(name?: string | null): string {
  if (!name) return "?";
  return azUpper(name.trim().split(/\s+/).map((p) => p[0]).slice(0, 2).join(""));
}

export function titleCase(s?: string | null): string {
  if (!s) return "";
  return s.replace(/(^|[-_\s])(\w)/g, (_, sep, ch) => (sep ? " " : "") + azUpper(ch));
}

// Localized status labels for the badges on listing/booking cards. Kept here
// (like PRICE_UNIT_LABELS) so the formatter stays hook-free. Covers booking,
// listing and payment statuses; an unknown status falls back to title case.
const STATUS_LABELS: Record<Locale, Record<string, string>> = {
  az: {
    pending: "Gözləyir",
    accepted: "Qəbul edildi",
    declined: "İmtina edildi",
    scheduled: "Planlaşdırıldı",
    in_progress: "İcra olunur",
    completed: "Tamamlandı",
    cancelled: "Ləğv edildi",
    available: "Mövcuddur",
    busy: "Məşğuldur",
    maintenance: "Təmirdə",
    inactive: "Deaktiv",
    out_of_stock: "Stokda yoxdur",
    processing: "Emal olunur",
    failed: "Uğursuz",
    refunded: "Geri qaytarıldı",
  },
  en: {
    pending: "Pending",
    accepted: "Accepted",
    declined: "Declined",
    scheduled: "Scheduled",
    in_progress: "In progress",
    completed: "Completed",
    cancelled: "Cancelled",
    available: "Available",
    busy: "Busy",
    maintenance: "Maintenance",
    inactive: "Inactive",
    out_of_stock: "Out of stock",
    processing: "Processing",
    failed: "Failed",
    refunded: "Refunded",
  },
  ru: {
    pending: "Ожидает",
    accepted: "Принято",
    declined: "Отклонено",
    scheduled: "Запланировано",
    in_progress: "В процессе",
    completed: "Завершено",
    cancelled: "Отменено",
    available: "Доступно",
    busy: "Занято",
    maintenance: "На обслуживании",
    inactive: "Неактивно",
    out_of_stock: "Нет в наличии",
    processing: "Обработка",
    failed: "Ошибка",
    refunded: "Возвращено",
  },
};

export function statusLabel(status?: string | null): string {
  if (!status) return "–";
  const table = STATUS_LABELS[activeLocale] ?? STATUS_LABELS.az;
  return table[status] ?? STATUS_LABELS.az[status] ?? titleCase(status.replace(/_/g, " "));
}

// Localized price-unit suffixes. Kept here (not in the i18n dict) so the plain
// formatter helpers stay hook-free – callers like cards.tsx render these without
// a translator. Follows the active locale set via setFormatLocale().
const PRICE_UNIT_LABELS: Record<Locale, Record<string, string>> = {
  az: { per_hour: "/saat", per_day: "/gün", per_hectare: "/ha", per_trip: "/reys", per_item: "/ədəd", per_kg: "/kq" },
  en: { per_hour: "/hr", per_day: "/day", per_hectare: "/ha", per_trip: "/trip", per_item: "/item", per_kg: "/kg" },
  ru: { per_hour: "/час", per_day: "/день", per_hectare: "/га", per_trip: "/рейс", per_item: "/шт", per_kg: "/кг" },
};

/** Short suffix for a listing/booking price unit, e.g. "/ha", "/saat". */
export function priceUnitLabel(unit?: string | null): string {
  if (!unit) return "";
  const table = PRICE_UNIT_LABELS[activeLocale] ?? PRICE_UNIT_LABELS.az;
  return table[unit] ?? PRICE_UNIT_LABELS.az[unit] ?? "";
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
