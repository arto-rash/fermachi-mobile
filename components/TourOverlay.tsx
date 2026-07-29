import { router } from "expo-router";
import { useCallback, useEffect, useRef, useState } from "react";
import {
  Animated,
  Easing,
  type LayoutChangeEvent,
  Pressable,
  StyleSheet,
  Text,
  View,
} from "react-native";
import { Button } from "@/components/ui";
import { useT } from "@/lib/locale";
import { useTour, type TourRect } from "@/lib/tour";
import { colors, font, radius, spacing } from "@/theme";

const DIM = "rgba(15, 23, 19, 0.72)";
// Breathing room left around a spotlit target.
const PAD = 6;
// How long to keep retrying a measurement while the target screen mounts/lays out.
// Starts at 0 so same-screen targets resolve on the next frame (no visible gap).
const RETRY_DELAYS = [0, 140, 380, 680, 1000];

/**
 * Full-screen coach-mark overlay, mounted once at the root above the navigator.
 * It drives navigation itself (each step's `route`) so the tour can walk inside
 * every screen, then spotlights a measured section there. All geometry is
 * relative to the overlay's own window origin, so spotlights line up regardless
 * of the status-bar height. Transitions between steps are animated: the spotlight
 * slides/resizes to the next target and the card cross-fades in. Off-screen or
 * unmeasurable targets degrade to a centered explanation card.
 */
export function TourOverlay() {
  const { running, step, stepIndex, total, getTarget, next, skip } = useTour();
  const t = useT();
  const rootRef = useRef<View>(null);
  const lastRouteRef = useRef<string | null>(null);
  const [origin, setOrigin] = useState({ x: 0, y: 0 });
  const [size, setSize] = useState({ w: 0, h: 0 });
  const [rect, setRect] = useState<TourRect | null>(null);

  // Animated geometry for the spotlight hole + cross-fades. Layout values are
  // JS-driven (non-native); opacity/transform on the card are native-driven.
  const ax = useRef(new Animated.Value(0)).current;
  const ay = useRef(new Animated.Value(0)).current;
  const aw = useRef(new Animated.Value(0)).current;
  const ah = useRef(new Animated.Value(0)).current;
  const holeOp = useRef(new Animated.Value(0)).current; // spotlight (4 dims + ring)
  const dimOp = useRef(new Animated.Value(0)).current; // full-screen dim (centered)
  const cardTy = useRef(new Animated.Value(10)).current; // card lifts in (opacity stays 1)
  const hadRect = useRef(false);

  const onRootLayout = useCallback((e: LayoutChangeEvent) => {
    const { width, height } = e.nativeEvent.layout;
    setSize({ w: width, h: height });
    rootRef.current?.measureInWindow((x, y) => {
      if (typeof x === "number" && typeof y === "number") setOrigin({ x, y });
    });
  }, []);

  useEffect(() => {
    let cancelled = false;
    let timer: ReturnType<typeof setTimeout> | undefined;

    if (!running || !step) {
      setRect(null);
      lastRouteRef.current = null;
      hadRect.current = false;
      return;
    }

    // Drive navigation: go to this step's screen before showing it. Crossing to a
    // new screen should snap the spotlight to the next target, not slide across
    // from the old screen's position.
    if (step.route && step.route !== lastRouteRef.current) {
      lastRouteRef.current = step.route;
      hadRect.current = false;
      try {
        router.navigate(step.route as never);
      } catch {
        /* ignore navigation races */
      }
    }

    if (step.target == null) {
      setRect(null);
      return;
    }

    // Re-look up and measure the target on each attempt: after a navigation the
    // screen (and its registered target) may not exist yet for a few frames.
    let attempt = 0;
    const tryMeasure = () => {
      const measure = getTarget(step.target!);
      if (!measure) {
        attempt += 1;
        if (attempt < RETRY_DELAYS.length) timer = setTimeout(tryMeasure, RETRY_DELAYS[attempt]);
        return;
      }
      void measure().then((r) => {
        if (cancelled) return;
        const visible = r && (r.width > 0 || r.height > 0);
        const dy = r ? r.y - origin.y : 0;
        const onScreen = r && dy + r.height > 8 && dy < size.h - 8;
        if (visible && (size.h === 0 || onScreen)) {
          setRect({ x: r!.x - origin.x, y: dy, width: r!.width, height: r!.height });
          return;
        }
        attempt += 1;
        if (attempt < RETRY_DELAYS.length) timer = setTimeout(tryMeasure, RETRY_DELAYS[attempt]);
        else setRect(null); // give up -> centered explanation
      });
    };
    timer = setTimeout(tryMeasure, RETRY_DELAYS[0]);

    return () => {
      cancelled = true;
      if (timer) clearTimeout(timer);
    };
  }, [running, step, stepIndex, getTarget, origin.x, origin.y, size.h]);

  // Animate once per step, when the resolved rect settles (keying on `rect`, not
  // `stepIndex`, avoids a double-fire that made the card blink). The card never
  // drops to 0 opacity — it just lifts in — so there is no flash between steps.
  useEffect(() => {
    if (!running) return;

    cardTy.setValue(8);
    Animated.timing(cardTy, { toValue: 0, duration: 240, easing: Easing.out(Easing.cubic), useNativeDriver: true }).start();

    if (rect) {
      // Same-screen step-to-step slides the spotlight; arriving from a centered
      // step or a new screen snaps it into place (hadRect was cleared).
      if (!hadRect.current) {
        ax.setValue(rect.x);
        ay.setValue(rect.y);
        aw.setValue(rect.width);
        ah.setValue(rect.height);
      }
      const ease = { duration: 320, easing: Easing.inOut(Easing.cubic), useNativeDriver: false } as const;
      Animated.parallel([
        Animated.timing(ax, { toValue: rect.x, ...ease }),
        Animated.timing(ay, { toValue: rect.y, ...ease }),
        Animated.timing(aw, { toValue: rect.width, ...ease }),
        Animated.timing(ah, { toValue: rect.height, ...ease }),
        Animated.timing(holeOp, { toValue: 1, duration: 220, useNativeDriver: false }),
        Animated.timing(dimOp, { toValue: 0, duration: 220, useNativeDriver: false }),
      ]).start();
      hadRect.current = true;
    } else {
      Animated.parallel([
        Animated.timing(holeOp, { toValue: 0, duration: 220, useNativeDriver: false }),
        Animated.timing(dimOp, { toValue: 1, duration: 220, useNativeDriver: false }),
      ]).start();
      hadRect.current = false;
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [rect, running]);

  if (!running || !step) {
    // Keep an invisible probe mounted so the overlay origin is ready instantly
    // when a step begins (e.g. an immediate replay).
    return <View ref={rootRef} onLayout={onRootLayout} style={styles.probe} pointerEvents="none" />;
  }

  const isLast = stepIndex >= total - 1;

  // Place the card opposite the spotlight so it never covers the target. If the
  // target leaves no room above or below (e.g. it fills the screen), center it so
  // the card (and its Next button) always stays fully visible.
  const CARD_SPACE = 220;
  let cardPos: { top?: number; bottom?: number; justifyContent?: "center" };
  if (!rect) {
    cardPos = { top: 0, bottom: 0, justifyContent: "center" };
  } else {
    const above = rect.y;
    const below = size.h - (rect.y + rect.height);
    if (above < CARD_SPACE && below < CARD_SPACE) cardPos = { top: 0, bottom: 0, justifyContent: "center" };
    else if (below >= above) cardPos = { top: rect.y + rect.height + 14 };
    else cardPos = { bottom: size.h - rect.y + 14 };
  }

  // Spotlight rectangles derived from the animated geometry.
  const holeTop = Animated.subtract(ay, PAD);
  const holeLeft = Animated.subtract(ax, PAD);
  const holeW = Animated.add(aw, 2 * PAD);
  const holeH = Animated.add(ah, 2 * PAD);
  const belowTop = Animated.add(ay, Animated.add(ah, PAD));
  const rightLeft = Animated.add(ax, Animated.add(aw, PAD));

  return (
    <View ref={rootRef} onLayout={onRootLayout} style={StyleSheet.absoluteFill} pointerEvents="box-none">
      {/* Full-screen dim for centered steps. */}
      <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: DIM, opacity: dimOp }]} pointerEvents="auto" />

      {/* Spotlight: four dims around the hole + a ring. */}
      <Animated.View style={[styles.dim, { left: 0, right: 0, top: 0, height: holeTop, opacity: holeOp }]} />
      <Animated.View style={[styles.dim, { left: 0, right: 0, top: belowTop, bottom: 0, opacity: holeOp }]} />
      <Animated.View style={[styles.dim, { left: 0, top: holeTop, width: holeLeft, height: holeH, opacity: holeOp }]} />
      <Animated.View style={[styles.dim, { left: rightLeft, right: 0, top: holeTop, height: holeH, opacity: holeOp }]} />
      <Animated.View
        pointerEvents="none"
        style={{
          position: "absolute",
          left: holeLeft,
          top: holeTop,
          width: holeW,
          height: holeH,
          borderRadius: radius.md,
          borderWidth: 2,
          borderColor: colors.primary,
          opacity: holeOp,
        }}
      />

      <View style={[styles.cardWrap, cardPos]} pointerEvents="box-none">
        <Animated.View style={[styles.card, { transform: [{ translateY: cardTy }] }]}>
          <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground }}>{t(step.titleKey)}</Text>
          <Text style={{ fontSize: font.sm, color: colors.muted, lineHeight: 20 }}>{t(step.bodyKey)}</Text>
          <View style={{ flexDirection: "row", gap: 5, marginTop: 2, flexWrap: "wrap" }}>
            {Array.from({ length: total }).map((_, i) => (
              <View
                key={i}
                style={{
                  width: i === stepIndex ? 16 : 6,
                  height: 6,
                  borderRadius: 3,
                  backgroundColor: i === stepIndex ? colors.primary : colors.border,
                }}
              />
            ))}
          </View>
          <View style={styles.actions}>
            {!isLast ? (
              <Pressable onPress={skip} hitSlop={8} accessibilityRole="button">
                <Text style={{ color: colors.muted, fontWeight: "600", fontSize: font.sm }}>{t("tour.skip")}</Text>
              </Pressable>
            ) : (
              <View />
            )}
            <Button title={isLast ? t("tour.done") : t("tour.next")} onPress={next} icon={isLast ? "checkmark" : "chevron-forward"} />
          </View>
        </Animated.View>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  // A zero-size probe used only to capture the overlay's window origin while idle.
  probe: { position: "absolute", top: 0, left: 0, width: 1, height: 1, opacity: 0 },
  dim: { position: "absolute", backgroundColor: DIM },
  cardWrap: { position: "absolute", left: 0, right: 0, paddingHorizontal: spacing.lg },
  card: {
    backgroundColor: colors.card,
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    padding: spacing.lg,
    gap: spacing.sm,
    shadowColor: "#000",
    shadowOpacity: 0.18,
    shadowRadius: 14,
    shadowOffset: { width: 0, height: 6 },
    elevation: 8,
  },
  actions: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    marginTop: spacing.xs,
  },
});
