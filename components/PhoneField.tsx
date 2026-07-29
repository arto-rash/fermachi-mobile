import { Ionicons } from "@expo/vector-icons";
import {
  AsYouType,
  type CountryCode,
  getCountryCallingCode,
  Metadata,
  parsePhoneNumberFromString,
} from "libphonenumber-js";
import { useEffect, useMemo, useRef, useState } from "react";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";
import { FlatList, Modal, Pressable, Text, TextInput, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { flagEmoji, localizedCountries } from "@/lib/countries";
import { useLocale, useT } from "@/lib/locale";
import { colors, font, radius, spacing } from "@/theme";

function callingCode(country: CountryCode): string {
  try {
    return getCountryCallingCode(country);
  } catch {
    return "";
  }
}

// The longest national number the country allows, from libphonenumber metadata
// (AZ 9, TR 13, DE 15…). Used to cap input so the user can't over-type past a
// valid number. 15 is the E.164 national-significant-number ceiling (fallback).
const phoneMeta = new Metadata();
function maxNationalDigits(country: CountryCode): number {
  try {
    phoneMeta.selectNumberingPlan(country);
    // `possibleLengths()` isn't in the public typings but is stable at runtime.
    const lengths = (phoneMeta.numberingPlan as unknown as { possibleLengths(): number[] })?.possibleLengths?.() ?? [];
    return lengths.length ? Math.max(...lengths) : 15;
  } catch {
    return 15;
  }
}

/** Lowercase + strip diacritics, so "turkiye" matches "Türkiye". */
function fold(s: string): string {
  return s.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
}

// Group a national number as-you-type. libphonenumber's per-country AsYouType
// only formats some countries (AZ needs a trunk "0" and stays unspaced), so we
// format the full international string and strip the "+<code> " prefix — that
// gives the international grouping (e.g. AZ "103120665" → "10 312 06 65").
function formatNational(raw: string, country: CountryCode): string {
  const digits = raw.replace(/\D/g, "");
  if (!digits) return "";
  const cc = callingCode(country);
  const intl = new AsYouType().input(`+${cc}${digits}`);
  const prefix = `+${cc}`;
  return (intl.startsWith(prefix) ? intl.slice(prefix.length) : intl).replace(/^\s+/, "");
}

function parseInitial(value: string, fallback: CountryCode): { country: CountryCode; national: string } {
  const parsed = value ? parsePhoneNumberFromString(value.trim()) : undefined;
  if (parsed?.country) {
    return { country: parsed.country, national: formatNational(parsed.nationalNumber, parsed.country) };
  }
  return { country: fallback, national: "" };
}

/**
 * International phone input: a country button (flag + dial code) that opens a
 * searchable picker, plus a national-number field that formats as-you-type per
 * the selected country (libphonenumber `AsYouType`). Emits the best-effort
 * E.164 string up via `onChangeE164` so the parent just stores + submits it.
 */
export function PhoneField({
  label,
  value,
  onChangeE164,
  error,
  defaultCountry = "AZ",
}: {
  label?: string;
  value: string;
  onChangeE164: (v: string) => void;
  error?: string;
  defaultCountry?: CountryCode;
}) {
  const t = useT();
  const { locale } = useLocale();
  const insets = useSafeAreaInsets();

  // Country + national number as typed. Seeded from the incoming value.
  const init = useMemo(() => parseInitial(value, defaultCountry), []); // eslint-disable-line react-hooks/exhaustive-deps
  const [country, setCountry] = useState<CountryCode>(init.country);
  const [national, setNational] = useState(init.national);
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const keyboardPad = useKeyboardHeight();

  // The last E.164 we handed up. Anything else arriving in `value` came from the
  // parent (a demo-login chip, a reset), so the display has to catch up.
  const lastEmitted = useRef(value);

  useEffect(() => {
    // Our own emission echoing back: re-parsing it would reformat mid-keystroke
    // and fight the caret.
    if (value === lastEmitted.current) return;
    const next = parseInitial(value, defaultCountry);
    setCountry(next.country);
    setNational(next.national);
    lastEmitted.current = value;
  }, [value, defaultCountry]);

  function emit(nextNational: string, nextCountry: CountryCode) {
    const digits = nextNational.replace(/\D/g, "");
    const next = digits
      ? parsePhoneNumberFromString(digits, nextCountry)?.number ?? `+${callingCode(nextCountry)}${digits}`
      : "";
    lastEmitted.current = next;
    onChangeE164(next);
  }

  function onType(raw: string) {
    const digits = raw.replace(/\D/g, "");
    // Cap at the selected country's maximum length so the user can't keep typing
    // past a valid number (AZ stops at 9, TR at 13, etc.).
    if (digits.length > maxNationalDigits(country)) return;
    const formatted = formatNational(raw, country);
    setNational(formatted);
    emit(formatted, country);
  }

  function pickCountry(code: CountryCode) {
    setCountry(code);
    setOpen(false);
    setQuery("");
    const reformatted = formatNational(national, code);
    setNational(reformatted);
    emit(reformatted, code);
  }

  // Only built when the picker is actually opened. The field itself never
  // needs the list, and paying for it on mount is what made every screen with
  // a phone input (login, register) slow to appear.
  const countries = useMemo(
    () =>
      open
        ? localizedCountries(locale)
            .map((c) => ({ name: c.name, code: c.code.toUpperCase() as CountryCode }))
            .filter((c) => callingCode(c.code) !== "")
        : [],
    [locale, open],
  );
  const filtered = useMemo(() => {
    // Diacritic-insensitive so "turk" also matches "Türkiye".
    const q = fold(query.trim().replace(/^\+/, ""));
    if (!q) return countries;
    return countries.filter((c) => fold(c.name).includes(q) || callingCode(c.code).includes(q));
  }, [countries, query]);

  return (
    <View style={{ gap: 6 }}>
      {label && <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{label}</Text>}
      <View style={{ flexDirection: "row", alignItems: "stretch", gap: spacing.sm }}>
        <Pressable
          onPress={() => setOpen(true)}
          style={{
            flexDirection: "row",
            alignItems: "center",
            gap: 5,
            backgroundColor: "#fff",
            borderWidth: 1,
            borderColor: error ? colors.danger : colors.border,
            borderRadius: radius.md,
            paddingHorizontal: 12,
            paddingVertical: 12,
          }}
        >
          <Text style={{ fontSize: 18 }}>{flagEmoji(country)}</Text>
          <Text style={{ fontSize: font.base, color: colors.foreground, fontWeight: "700" }}>+{callingCode(country)}</Text>
          <Ionicons name="chevron-down" size={14} color={colors.muted} />
        </Pressable>
        <TextInput
          value={national}
          onChangeText={onType}
          keyboardType="phone-pad"
          placeholder="50 123 45 67"
          placeholderTextColor={colors.mutedSoft}
          style={{
            flex: 1,
            backgroundColor: "#fff",
            borderWidth: 1,
            borderColor: error ? colors.danger : colors.border,
            borderRadius: radius.md,
            paddingVertical: 12,
            paddingHorizontal: 14,
            color: colors.foreground,
            fontSize: font.base,
          }}
        />
      </View>
      {error && <Text style={{ fontSize: font.xs, color: colors.danger }}>{error}</Text>}

      <Modal visible={open} animationType="slide" transparent onRequestClose={() => setOpen(false)}>
        <View style={{ flex: 1, backgroundColor: "rgba(0,0,0,0.35)", justifyContent: "flex-end" }}>
          <View
            style={{
              backgroundColor: colors.background,
              borderTopLeftRadius: 22,
              borderTopRightRadius: 22,
              paddingTop: spacing.md,
              paddingBottom: insets.bottom + spacing.md,
              maxHeight: "78%",
            }}
          >
            <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", paddingHorizontal: spacing.lg, paddingBottom: spacing.sm }}>
              <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>{t("auth.phoneCountry")}</Text>
              <Pressable onPress={() => setOpen(false)} hitSlop={8}>
                <Ionicons name="close" size={24} color={colors.muted} />
              </Pressable>
            </View>
            <View style={{ paddingHorizontal: spacing.lg, paddingBottom: spacing.sm }}>
              <TextInput
                value={query}
                onChangeText={setQuery}
                placeholder={t("auth.phoneSearch")}
                placeholderTextColor={colors.mutedSoft}
                autoFocus
                style={{
                  backgroundColor: "#fff",
                  borderWidth: 1,
                  borderColor: colors.border,
                  borderRadius: radius.md,
                  paddingVertical: 10,
                  paddingHorizontal: 14,
                  color: colors.foreground,
                  fontSize: font.base,
                }}
              />
            </View>
            <FlatList
              data={filtered}
              keyExtractor={(c) => c.code}
              keyboardShouldPersistTaps="handled"
              // The search keyboard covers the bottom of the sheet; pad so the
              // last countries can still scroll into view.
              contentContainerStyle={{ paddingBottom: keyboardPad }}
              renderItem={({ item }) => {
                const on = item.code === country;
                return (
                  <Pressable
                    onPress={() => pickCountry(item.code)}
                    style={{
                      flexDirection: "row",
                      alignItems: "center",
                      gap: spacing.md,
                      paddingHorizontal: spacing.lg,
                      paddingVertical: spacing.md,
                      backgroundColor: on ? colors.primarySoft : "transparent",
                    }}
                  >
                    <Text style={{ fontSize: 22 }}>{flagEmoji(item.code)}</Text>
                    <Text style={{ flex: 1, fontSize: font.base, color: colors.foreground }} numberOfLines={1}>
                      {item.name}
                    </Text>
                    <Text style={{ fontSize: font.base, color: colors.muted, fontWeight: "600" }}>+{callingCode(item.code)}</Text>
                    {on && <Ionicons name="checkmark" size={18} color={colors.primary} />}
                  </Pressable>
                );
              }}
            />
          </View>
        </View>
      </Modal>
    </View>
  );
}
