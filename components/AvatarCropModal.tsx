import { Ionicons } from "@expo/vector-icons";
import { Image } from "expo-image";
import { Modal, Pressable, Text, useWindowDimensions, View } from "react-native";
import { Gesture, GestureDetector } from "react-native-gesture-handler";
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withTiming,
} from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { Button } from "@/components/ui";
import { useT } from "@/lib/locale";
import { colors, font, spacing } from "@/theme";

/**
 * A crop choice in source-image pixels. x/y/w/h go to the server (which does
 * the actual pixel crop); srcW/srcH stay client-side so a preview can be drawn
 * before the upload happens (registration uploads only after the account
 * exists).
 */
export interface AvatarCrop {
  x: number;
  y: number;
  w: number;
  h: number;
  srcW: number;
  srcH: number;
}

const MAX_ZOOM = 5;

/**
 * Circular crop for profile photos: pan and pinch the picture under a fixed
 * round window, bank-card style. Pure JS on purpose — the installed builds
 * carry no native image-editing module, so the chosen rectangle is sent along
 * with the upload and cropped server-side.
 *
 * The dark surround with a round hole is one View: a huge border with a
 * borderRadius, so the transparent middle is the circle. No SVG dependency.
 */
export function AvatarCropModal({
  asset,
  onCancel,
  onConfirm,
}: {
  asset: { uri: string; width: number; height: number } | null;
  onCancel: () => void;
  onConfirm: (crop: AvatarCrop) => void;
}) {
  const t = useT();
  const insets = useSafeAreaInsets();
  const { width: winW, height: winH } = useWindowDimensions();

  // The round window. Fits phones and stays reasonable on tablets.
  const D = Math.min(320, Math.min(winW, winH * 0.6) - spacing.xl * 2);

  const srcW = asset?.width ?? 1;
  const srcH = asset?.height ?? 1;
  // At zoom 1 the short side exactly fills the circle, so there is never a
  // blank sliver inside the window.
  const baseScale = D / Math.min(srcW, srcH);

  const zoom = useSharedValue(1);
  const tx = useSharedValue(0);
  const ty = useSharedValue(0);
  const startZoom = useSharedValue(1);
  const startX = useSharedValue(0);
  const startY = useSharedValue(0);

  function clampAxis(value: number, overflow: number): number {
    "worklet";
    // How far the image may slide before the circle would show its edge.
    const max = Math.max(0, overflow / 2);
    return Math.min(max, Math.max(-max, value));
  }

  const pan = Gesture.Pan()
    .onStart(() => {
      startX.value = tx.value;
      startY.value = ty.value;
    })
    .onUpdate((e) => {
      const scale = baseScale * zoom.value;
      tx.value = clampAxis(startX.value + e.translationX, srcW * scale - D);
      ty.value = clampAxis(startY.value + e.translationY, srcH * scale - D);
    });

  const pinch = Gesture.Pinch()
    .onStart(() => {
      startZoom.value = zoom.value;
      startX.value = tx.value;
      startY.value = ty.value;
    })
    .onUpdate((e) => {
      const next = Math.min(MAX_ZOOM, Math.max(1, startZoom.value * e.scale));
      const factor = next / startZoom.value;
      zoom.value = next;
      // Scale the offset too, so the point under the circle's centre stays put
      // instead of the image appearing to drift while zooming.
      const scale = baseScale * next;
      tx.value = clampAxis(startX.value * factor, srcW * scale - D);
      ty.value = clampAxis(startY.value * factor, srcH * scale - D);
    });

  const gesture = Gesture.Simultaneous(pan, pinch);

  const imageStyle = useAnimatedStyle(() => {
    const scale = baseScale * zoom.value;
    return {
      width: srcW * scale,
      height: srcH * scale,
      transform: [{ translateX: tx.value }, { translateY: ty.value }],
    };
  });

  function confirm() {
    const scale = baseScale * zoom.value;
    // The circle's centre, expressed in source-image pixels.
    const cx = srcW / 2 - tx.value / scale;
    const cy = srcH / 2 - ty.value / scale;
    const w = D / scale;
    const crop: AvatarCrop = {
      x: Math.max(0, Math.round(cx - w / 2)),
      y: Math.max(0, Math.round(cy - w / 2)),
      w: Math.round(w),
      h: Math.round(w),
      srcW,
      srcH,
    };
    onConfirm(crop);
  }

  function reset() {
    zoom.value = withTiming(1);
    tx.value = withTiming(0);
    ty.value = withTiming(0);
  }

  // The hole overlay: border thickness generous enough to cover any screen
  // corner around the circle.
  const B = Math.max(winW, winH);

  return (
    <Modal visible={asset != null} animationType="fade" onRequestClose={onCancel}>
      <View style={{ flex: 1, backgroundColor: "#111", alignItems: "center", justifyContent: "center" }}>
        {asset && (
          <GestureDetector gesture={gesture}>
            <View style={{ width: winW, height: winH, alignItems: "center", justifyContent: "center" }}>
              <Animated.View style={imageStyle}>
                <Image source={{ uri: asset.uri }} style={{ width: "100%", height: "100%" }} contentFit="fill" />
              </Animated.View>

              {/* The round window. pointerEvents none so gestures reach the image. */}
              <View
                pointerEvents="none"
                style={{
                  position: "absolute",
                  width: D + B * 2,
                  height: D + B * 2,
                  borderRadius: (D + B * 2) / 2,
                  borderWidth: B,
                  borderColor: "rgba(0,0,0,0.62)",
                }}
              />
              <View
                pointerEvents="none"
                style={{
                  position: "absolute",
                  width: D,
                  height: D,
                  borderRadius: D / 2,
                  borderWidth: 2,
                  borderColor: "rgba(255,255,255,0.9)",
                }}
              />
            </View>
          </GestureDetector>
        )}

        {/* Chrome above the overlay. */}
        <View style={{ position: "absolute", top: insets.top + spacing.md, left: spacing.lg, right: spacing.lg, flexDirection: "row", justifyContent: "space-between", alignItems: "center" }}>
          <Pressable onPress={onCancel} hitSlop={10} style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: "rgba(255,255,255,0.14)", alignItems: "center", justifyContent: "center" }}>
            <Ionicons name="close" size={22} color="#fff" />
          </Pressable>
          <Text style={{ color: "#fff", fontSize: font.base, fontWeight: "700" }}>{t("imagePicker.cropTitle")}</Text>
          <Pressable onPress={reset} hitSlop={10} style={{ width: 40, height: 40, borderRadius: 20, backgroundColor: "rgba(255,255,255,0.14)", alignItems: "center", justifyContent: "center" }}>
            <Ionicons name="refresh" size={20} color="#fff" />
          </Pressable>
        </View>

        <View style={{ position: "absolute", left: spacing.xl, right: spacing.xl, bottom: insets.bottom + spacing.xl, gap: spacing.sm }}>
          <Text style={{ color: "rgba(255,255,255,0.75)", fontSize: font.sm, textAlign: "center" }}>
            {t("imagePicker.cropHint")}
          </Text>
          <Button title={t("common.save")} icon="checkmark" full onPress={confirm} />
        </View>
      </View>
    </Modal>
  );
}

/**
 * A circle showing exactly the region a crop selected, before any upload has
 * happened. Plain cover-fit would show the picture's centre and quietly ignore
 * the member's choice.
 */
export function CroppedCirclePreview({
  uri,
  crop,
  size,
}: {
  uri: string;
  crop: AvatarCrop;
  size: number;
}) {
  const scale = size / crop.w;
  return (
    <View style={{ width: size, height: size, borderRadius: size / 2, overflow: "hidden" }}>
      <Image
        source={{ uri }}
        contentFit="fill"
        style={{
          width: crop.srcW * scale,
          height: crop.srcH * scale,
          transform: [{ translateX: -crop.x * scale }, { translateY: -crop.y * scale }],
        }}
      />
    </View>
  );
}
