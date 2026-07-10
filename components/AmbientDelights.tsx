import { useEffect, useRef, useState } from "react";
import { Dimensions, View } from "react-native";
import { Bee, Butterfly, Dragonfly, Drone, Ladybug } from "./Delights";
import { TractorDriveBy } from "./TractorDriveBy";

const W = Dimensions.get("window").width;
const H = Dimensions.get("window").height;

type Delight = React.ComponentType<{ onDone?: () => void }>;

// Left→right travelers, skimming the bottom of the screen. Tractor already drives
// along the very bottom; the airborne ones get pushed down so they don't cross
// the middle.
const TRAVELERS: { Comp: Delight; drop: number }[] = [
  { Comp: TractorDriveBy, drop: 0 },
  { Comp: Bee, drop: H * 0.3 },
  { Comp: Butterfly, drop: H * 0.26 },
  { Comp: Dragonfly, drop: H * 0.3 },
  { Comp: Ladybug, drop: H * 0.22 },
  { Comp: Drone, drop: H * 0.36 },
];

// Fruits that get gently knife-sliced in a bottom corner. Emptied by request
// (#13 removed the fruit delights); when empty, only travelers spawn.
const CORNER: Delight[] = [];

// First appearance ~12s in (so a fresh session sees one), then one every 1.5–3 minutes.
const FIRST_MS = 12_000;
const GAP_MS = 90_000;
const GAP_JITTER = 90_000;

type Spawn = { id: number; kind: "fly"; idx: number } | { id: number; kind: "corner"; idx: number; right: boolean };

/**
 * Mount once near the app root. Renders nothing most of the time; occasionally a
 * delight crosses the bottom (a traveler) or pops in a bottom corner (a fruit),
 * then schedules the next. pointerEvents is off, so it never intercepts touches
 * or slows anything down — it's just background life.
 */
export function AmbientDelights() {
  const [spawn, setSpawn] = useState<Spawn | null>(null);
  const count = useRef(0);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const fire = () => {
    count.current += 1;
    const id = count.current;
    // Force a traveler when there are no corner delights left (#13).
    if (CORNER.length === 0 || Math.random() < 0.55) {
      setSpawn({ id, kind: "fly", idx: Math.floor(Math.random() * TRAVELERS.length) });
    } else {
      setSpawn({ id, kind: "corner", idx: Math.floor(Math.random() * CORNER.length), right: Math.random() < 0.5 });
    }
  };

  useEffect(() => {
    timer.current = setTimeout(fire, FIRST_MS + Math.random() * 10_000);
    return () => {
      if (timer.current) clearTimeout(timer.current);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  if (!spawn) return null;
  const onDone = () => {
    setSpawn(null);
    timer.current = setTimeout(fire, GAP_MS + Math.random() * GAP_JITTER);
  };

  if (spawn.kind === "fly") {
    const { Comp, drop } = TRAVELERS[spawn.idx];
    return (
      <View pointerEvents="none" style={{ position: "absolute", left: 0, right: 0, top: 0, bottom: 0, transform: [{ translateY: drop }] }}>
        <Comp key={spawn.id} onDone={onDone} />
      </View>
    );
  }

  // Corner pop-in: a small box anchored in a bottom corner; the delight (which
  // self-centers) lands inside it, low and off to the side. The slice pieces are
  // free to spray past the box edges.
  const Comp = CORNER[spawn.idx];
  return (
    <View
      pointerEvents="none"
      style={{ position: "absolute", width: Math.min(170, W * 0.5), height: 210, bottom: H * 0.08, [spawn.right ? "right" : "left"]: W * 0.01 }}
    >
      <Comp key={spawn.id} onDone={onDone} />
    </View>
  );
}
