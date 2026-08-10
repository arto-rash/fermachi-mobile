import { useCallback, useRef, useState } from "react";
import { DELIGHT_POOL } from "./Delights";

/**
 * The boot screen's animation: a farm delight plays, and when it finishes
 * another random one takes over, for as long as the app is still loading.
 *
 * Reuses the celebration pool (tractor, bee, windmill, sprout…) rather than a
 * spinner. Each delight is a one-shot that reports `onDone`, so looping here is
 * a remount with a fresh key.
 */
export function LoadingDelight() {
  // Track the index, not the component, so we can refuse an immediate repeat:
  // the same tractor twice in a row reads as a stuck screen, not a loop.
  const [pick, setPick] = useState(() => Math.floor(Math.random() * DELIGHT_POOL.length));
  const run = useRef(0);

  const next = useCallback(() => {
    run.current += 1;
    setPick((prev) => {
      if (DELIGHT_POOL.length < 2) return prev;
      const roll = Math.floor(Math.random() * (DELIGHT_POOL.length - 1));
      return roll >= prev ? roll + 1 : roll;
    });
  }, []);

  const Delight = DELIGHT_POOL[pick];

  // The key remounts the delight so its entry animation replays from the top.
  return <Delight key={`${pick}-${run.current}`} onDone={next} />;
}
