import { useQuery } from "@tanstack/react-query";
import * as Location from "expo-location";
import { useCallback, useState } from "react";
import { qk } from "@/lib/query";
import { WeatherApi } from "@/lib/services";

/**
 * The forecast for the member's land, and the offer to use the phone's location
 * when the account knows of none.
 *
 * The permission prompt is only raised on a tap. Asking the moment the home
 * screen appears is how an app trains people to deny it, and iOS only gives one
 * chance to ask.
 */
export function useFarmWeather() {
  const [at, setAt] = useState<{ lat: number; lng: number } | null>(null);
  const [asking, setAsking] = useState(false);
  const [denied, setDenied] = useState(false);

  const query = useQuery({
    queryKey: qk.weather(at ?? undefined),
    queryFn: () => WeatherApi.get(at ?? undefined),
    // The API caches for half an hour; there is no point asking sooner.
    staleTime: 30 * 60_000,
  });

  const ask = useCallback(async () => {
    setAsking(true);
    try {
      const { status } = await Location.requestForegroundPermissionsAsync();
      if (status !== "granted") {
        setDenied(true);

        return;
      }
      // Balanced accuracy: a forecast grid is kilometres wide, so a GPS fix
      // would spend battery to no purpose.
      const pos = await Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.Balanced,
      });
      setAt({ lat: pos.coords.latitude, lng: pos.coords.longitude });
    } catch {
      setDenied(true);
    } finally {
      setAsking(false);
    }
  }, []);

  return {
    weather: query.data ?? null,
    loading: query.isLoading,
    /** True when there is nothing on the account and nothing offered yet. */
    needsLocation: !query.isLoading && !query.data && at === null,
    asking,
    denied,
    ask,
  };
}
