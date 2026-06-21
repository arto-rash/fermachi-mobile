import { useEffect, useState } from "react";
import { Text, type StyleProp, type TextStyle } from "react-native";

/** Eases a number up from 0 on mount (admin stats). */
export function CountUp({
  value,
  duration = 1100,
  style,
}: {
  value: number;
  duration?: number;
  style?: StyleProp<TextStyle>;
}) {
  const [n, setN] = useState(0);

  useEffect(() => {
    let raf = 0;
    let start: number | null = null;
    const tick = (t: number) => {
      if (start === null) start = t;
      const p = Math.min((t - start) / duration, 1);
      setN(value * (1 - Math.pow(1 - p, 3))); // easeOutCubic
      if (p < 1) raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [value, duration]);

  return <Text style={style}>{Math.round(n).toLocaleString()}</Text>;
}
