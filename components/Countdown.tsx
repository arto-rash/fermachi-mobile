import { useEffect, useState } from "react";
import { Text, type TextStyle } from "react-native";
import { useT } from "@/lib/locale";
import { colors } from "@/theme";

/**
 * Time left until an ISO instant, corrected by the API's clock: `serverNow`
 * comes from the same payload as `to`, so a phone whose clock is off still
 * shows the real remaining time. Under ten minutes the number turns red.
 */
export function Countdown({
  to,
  serverNow,
  compact = false,
  style,
  onZero,
}: {
  to: string | null;
  serverNow?: string | null;
  /** "2g 3s" on cards, "2g 03:14:05" on the detail screen. */
  compact?: boolean;
  style?: TextStyle;
  onZero?: () => void;
}) {
  const t = useT();
  const [clock, setClock] = useState<{ now: number; offset: number }>(() => ({
    now: Date.now(),
    offset: serverNow ? Date.parse(serverNow) - Date.now() : 0,
  }));

  useEffect(() => {
    // Re-sync the offset whenever a fresh payload arrives, then tick.
    setClock({ now: Date.now(), offset: serverNow ? Date.parse(serverNow) - Date.now() : 0 });
    const id = setInterval(() => setClock((prev) => ({ now: Date.now(), offset: prev.offset })), 1000);
    return () => clearInterval(id);
  }, [serverNow]);

  const target = to ? Date.parse(to) : NaN;
  const seconds = Number.isFinite(target)
    ? Math.max(0, Math.floor((target - (clock.now + clock.offset)) / 1000))
    : 0;
  const zero = seconds === 0;

  useEffect(() => {
    if (zero && onZero) onZero();
    // Only the moment it reaches zero matters.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [zero]);

  if (!to) return null;

  const d = Math.floor(seconds / 86400);
  const h = Math.floor((seconds % 86400) / 3600);
  const m = Math.floor((seconds % 3600) / 60);
  const sec = seconds % 60;
  const pad = (n: number) => String(n).padStart(2, "0");

  let text: string;
  if (zero) {
    text = t("auction.ended");
  } else if (compact) {
    text =
      d > 0
        ? `${d}${t("auction.dayShort")} ${h}${t("auction.hourShort")}`
        : h > 0
          ? `${h}${t("auction.hourShort")} ${m}${t("auction.minuteShort")}`
          : `${m}:${pad(sec)}`;
  } else {
    text =
      d > 0
        ? `${d}${t("auction.dayShort")} ${pad(h)}:${pad(m)}:${pad(sec)}`
        : `${pad(h)}:${pad(m)}:${pad(sec)}`;
  }

  const urgent = !zero && seconds < 600;

  return (
    <Text style={[{ fontVariant: ["tabular-nums"] }, urgent ? { color: colors.danger } : null, style]}>
      {text}
    </Text>
  );
}
