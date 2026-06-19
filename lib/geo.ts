// Geolocation + reverse-geocoding helpers.
// Uses expo-location for the device position (Expo Go compatible) and a
// best-effort OpenStreetMap Nominatim lookup to turn coords into a region name.

import * as Location from "expo-location";

/** A simple [lng, lat] pair as MapLibre/GeoJSON expects. */
export type LngLat = [number, number];

/** Fallback map center when permission is denied / unavailable: roughly Azerbaijan. */
export const DEFAULT_CENTER: LngLat = [47.5769, 40.1431];

export interface CurrentLocation {
  /** [lng, lat] – ready to hand to MapPicker `center`. */
  center: LngLat;
  lat: number;
  lng: number;
  /** True when the coordinates came from the device (not the fallback). */
  fromDevice: boolean;
}

/**
 * Best-effort current position. Requests foreground permission; on denial or
 * failure returns the fallback center so the map still renders and the user can
 * tap to place the marker manually.
 */
export async function getCurrentLocation(fallback: LngLat = DEFAULT_CENTER): Promise<CurrentLocation> {
  try {
    const { status } = await Location.requestForegroundPermissionsAsync();
    if (status !== "granted") {
      return { center: fallback, lng: fallback[0], lat: fallback[1], fromDevice: false };
    }
    // A cached fix returns instantly; fall back to a fresh, balanced-accuracy read.
    const pos =
      (await Location.getLastKnownPositionAsync()) ??
      (await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.Balanced }));
    if (pos) {
      const { latitude, longitude } = pos.coords;
      return { center: [longitude, latitude], lat: latitude, lng: longitude, fromDevice: true };
    }
  } catch {
    /* fall through to fallback */
  }
  return { center: fallback, lng: fallback[0], lat: fallback[1], fromDevice: false };
}

/**
 * Best-effort reverse-geocode via OpenStreetMap Nominatim. Returns a coarse
 * region/locality name or null. Never throws – callers treat it as optional.
 */
export async function reverseGeocodeRegion(
  lat: number,
  lng: number,
  lang = "az",
): Promise<string | null> {
  try {
    const url = `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${lat}&lon=${lng}&accept-language=${lang}`;
    const res = await fetch(url, { headers: { "User-Agent": "Fermachi/1.0 (mobile)" } });
    if (!res.ok) return null;
    const json = (await res.json()) as { address?: Record<string, string | undefined> };
    const a = json.address ?? {};
    return (
      a.state ??
      a.region ??
      a.county ??
      a.city ??
      a.town ??
      a.village ??
      a.municipality ??
      null
    );
  } catch {
    return null;
  }
}
