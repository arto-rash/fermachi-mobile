import { View } from "react-native";

// The Fermachi mark: six rounded plots stepping down like a field. Drawn with
// plain Views (no SVG lib) — pure geometry renders crisp everywhere. Mirrors
// brand/logo-mark.svg: a centered 48-unit space, tiles 11 wide, radius 3.
const POS = [
  { x: 5.5, y: 5.5 },
  { x: 18.5, y: 5.5 },
  { x: 31.5, y: 5.5 },
  { x: 5.5, y: 18.5 },
  { x: 18.5, y: 18.5 },
  { x: 5.5, y: 31.5 },
];
const COLORS = ["#1f5d3b", "#3e8f63", "#f0c552", "#143a25", "#1f5d3b", "#3e8f63"];

/**
 * `size` is the square box in px. Pass `reversed` on dark surfaces to render
 * the all-cream mark (the dark-green tiles would otherwise vanish). `chip`
 * draws a light rounded plate behind the color mark for dark backgrounds.
 */
export function LogoMark({
  size = 40,
  reversed = false,
  chip,
}: {
  size?: number;
  reversed?: boolean;
  chip?: string;
}) {
  const k = size / 48;
  const inner = (
    <View style={{ width: size, height: size }}>
      {POS.map((t, i) => (
        <View
          key={i}
          style={{
            position: "absolute",
            left: t.x * k,
            top: t.y * k,
            width: 11 * k,
            height: 11 * k,
            borderRadius: 3 * k,
            backgroundColor: reversed ? "#f6f1e4" : COLORS[i],
          }}
        />
      ))}
    </View>
  );

  if (!chip) return inner;

  const pad = size * 0.16;
  const plate = size + pad * 2;
  return (
    <View
      style={{
        width: plate,
        height: plate,
        borderRadius: plate * 0.26,
        backgroundColor: chip,
        alignItems: "center",
        justifyContent: "center",
      }}
    >
      {inner}
    </View>
  );
}
