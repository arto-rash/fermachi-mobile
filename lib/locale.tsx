import * as SecureStore from "expo-secure-store";
import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";
import { setApiLocale } from "./api";
import { setFormatLocale, titleCase } from "./format";
import { DEFAULT_LOCALE, dict, type Dict, type Locale, LOCALES } from "./i18n";

const LOCALE_KEY = "hf_locale";

/** A translator returns a string for a deep key and interpolates {placeholders}. */
export type Translator = (
  key: string,
  vars?: Record<string, string | number>,
) => string;

interface LocaleState {
  locale: Locale;
  setLocale: (next: Locale) => void;
  t: Translator;
}

const LocaleContext = createContext<LocaleState | undefined>(undefined);

function isLocale(v: string | null): v is Locale {
  return v != null && (LOCALES as string[]).includes(v);
}

/** Resolve a dotted key like "auth.signIn" against a dictionary. */
function resolve(d: Dict, key: string): string | undefined {
  let node: unknown = d;
  for (const part of key.split(".")) {
    if (node && typeof node === "object" && part in (node as object)) {
      node = (node as Record<string, unknown>)[part];
    } else {
      return undefined;
    }
  }
  return typeof node === "string" ? node : undefined;
}

function interpolate(s: string, vars?: Record<string, string | number>): string {
  if (!vars) return s;
  return s.replace(/\{(\w+)\}/g, (m, name) =>
    name in vars ? String(vars[name]) : m,
  );
}

export function makeTranslator(locale: Locale): Translator {
  return (key, vars) => {
    const value = resolve(dict[locale], key) ?? resolve(dict[DEFAULT_LOCALE], key);
    if (value == null) return key; // last resort: surface the key
    return interpolate(value, vars);
  };
}

/**
 * The label for a spec row. Listings carry whatever attributes their category
 * or their seller's sheet defines, so a key the dictionaries do not name falls
 * back to title case rather than surfacing a dotted key at the user.
 */
export function attributeLabel(t: Translator, key: string): string {
  const label = t(`attribute.${key}`);
  return label === `attribute.${key}` ? titleCase(key) : label;
}

export function LocaleProvider({ children }: { children: React.ReactNode }) {
  const [locale, setLocaleState] = useState<Locale>(DEFAULT_LOCALE);

  // Keep the non-hook formatters + API header in sync with the active locale.
  useEffect(() => {
    setFormatLocale(locale);
    setApiLocale(locale);
  }, [locale]);

  // Bootstrap: load a stored locale, defaulting to az.
  useEffect(() => {
    (async () => {
      try {
        const stored = await SecureStore.getItemAsync(LOCALE_KEY);
        if (isLocale(stored)) {
          setLocaleState(stored);
          setFormatLocale(stored);
        }
      } catch {
        /* keep default */
      }
    })();
  }, []);

  const setLocale = useCallback((next: Locale) => {
    setLocaleState(next);
    setFormatLocale(next);
    void SecureStore.setItemAsync(LOCALE_KEY, next).catch(() => undefined);
  }, []);

  const t = useMemo<Translator>(() => makeTranslator(locale), [locale]);

  const value = useMemo<LocaleState>(
    () => ({ locale, setLocale, t }),
    [locale, setLocale, t],
  );

  return <LocaleContext.Provider value={value}>{children}</LocaleContext.Provider>;
}

export function useLocale(): LocaleState {
  const ctx = useContext(LocaleContext);
  if (!ctx) throw new Error("useLocale must be used within a LocaleProvider");
  return ctx;
}

/** Convenience hook when you only need the translator. */
export function useT(): Translator {
  return useLocale().t;
}
