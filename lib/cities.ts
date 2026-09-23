// Cities/districts a listing can be placed in: fetching, localized names,
// forgiving search and "which one am I in".

import { useQuery } from "@tanstack/react-query";
import type { Locale } from "@/lib/i18n";
import { qk } from "@/lib/query";
import { CitiesApi } from "@/lib/services";
import type { City } from "@/lib/types";

/** How far from a town centre a point may be and still count as in it (mirrors the API). */
export const NEAREST_MAX_KM = 60;

/** The list changes only with a backend deploy, so fetch it once per session. */
export function useCities() {
  return useQuery({
    queryKey: qk.cities,
    queryFn: () => CitiesApi.list(),
    staleTime: 24 * 60 * 60 * 1000,
    gcTime: 24 * 60 * 60 * 1000,
  });
}

export function cityName(city: City, locale: Locale): string {
  return city.name[locale] ?? city.name.az;
}

/**
 * Lowercase and fold Azerbaijani letters (plus any other accents) to plain
 * Latin, so "gence", "Gəncə" and "GƏNCƏ" all match.
 */
export function foldCity(s: string): string {
  return s
    .toLocaleLowerCase("az")
    .replace(/ə/g, "e")
    .replace(/ı/g, "i")
    .replace(/ö/g, "o")
    .replace(/ü/g, "u")
    .replace(/ş/g, "s")
    .replace(/ç/g, "c")
    .replace(/ğ/g, "g")
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .trim();
}

/** Cities whose az/en/ru name contains the query; prefix matches first. */
export function searchCities(cities: City[], query: string): City[] {
  const q = foldCity(query);
  if (!q) return cities;
  const scored: { c: City; rank: number }[] = [];
  for (const c of cities) {
    const names = [c.name.az, c.name.en, c.name.ru].map(foldCity);
    if (names.some((n) => n.startsWith(q))) scored.push({ c, rank: 0 });
    else if (names.some((n) => n.includes(q))) scored.push({ c, rank: 1 });
  }
  return scored.sort((a, b) => a.rank - b.rank).map((x) => x.c);
}

/**
 * Best guess at a city from free text such as a profile's region
 * ("Gəncə şəhəri", "Sheki", "Шеки"). Null when nothing is a clear match.
 */
export function guessCity(cities: City[], text: string | null | undefined): City | null {
  const q = foldCity(text ?? "");
  if (q.length < 3) return null;
  for (const c of cities) {
    const names = [c.name.az, c.name.en, c.name.ru].map(foldCity);
    if (names.some((n) => n === q || q.startsWith(n + " ") || q.includes(n))) return c;
  }
  return null;
}

function distanceKm(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const rad = Math.PI / 180;
  const dLat = (lat2 - lat1) * rad;
  const dLng = (lng2 - lng1) * rad;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(lat1 * rad) * Math.cos(lat2 * rad) * Math.sin(dLng / 2) ** 2;
  return 6371 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

/** The closest town centre, or null when none is within NEAREST_MAX_KM. */
export function nearestCity(cities: City[], lat: number, lng: number): City | null {
  let best: City | null = null;
  let bestKm = Infinity;
  for (const c of cities) {
    const km = distanceKm(lat, lng, c.lat, c.lng);
    if (km < bestKm) {
      best = c;
      bestKm = km;
    }
  }
  return bestKm <= NEAREST_MAX_KM ? best : null;
}
