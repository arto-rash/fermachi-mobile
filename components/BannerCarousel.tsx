import { useQuery } from "@tanstack/react-query";
import { Image } from "expo-image";
import { useRouter } from "expo-router";
import { useEffect, useRef, useState } from "react";
import { Linking, Pressable, ScrollView, Text, View, useWindowDimensions } from "react-native";
import { qk } from "@/lib/query";
import { BannersApi } from "@/lib/services";
import type { Banner } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

const AUTO_ADVANCE_MS = 5000;
// The slot follows the picture, between these limits, so a banner that is
// already a sensible shape is shown whole instead of being centre-cropped.
// Mirrors web/lib/banner.ts; keep the two in step.
const MIN_ASPECT = 1.7;
const MAX_ASPECT = 4;
const FALLBACK_ASPECT = 2.6;
// Enforced by limiting the width, not the height: capping the height would make
// the slot stop matching the picture wherever the screen is widest, so the same
// banner showed whole on a phone and cropped on a tablet. Mirrors web.
const MAX_HEIGHT = 260;

function aspectOf(b: Banner): number {
  const w = b.image_width ?? 0;
  const h = b.image_height ?? 0;
  if (w <= 0 || h <= 0) return FALLBACK_ASPECT;
  const c = b.crop;
  const a = c && c.w > 0 && c.h > 0 ? (c.w * w) / (c.h * h) : w / h;
  return Math.min(MAX_ASPECT, Math.max(MIN_ASPECT, a));
}

/**
 * Show only the stored rectangle: blow the picture up to 1/crop of the slot
 * and slide it so the rectangle's corner lands on the slot's corner. The whole
 * picture is still there, which is what makes the crop re-editable.
 */
function cropLayout(b: Banner, slotW: number, slotH: number) {
  const c = b.crop;
  if (!c || c.w <= 0 || c.h <= 0) return { width: "100%" as const, height: "100%" as const };
  // The slot only has the crop's proportions while MAX_HEIGHT is not clamping
  // it; contentFit="cover" on the Image keeps a clamped slot from squashing.
  return {
    position: "absolute" as const,
    width: slotW / c.w,
    height: slotH / c.h,
    left: -(c.x / c.w) * slotW,
    top: -(c.y / c.h) * slotH,
  };
}

/**
 * Promo banner carousel for the top of the home dashboard. Slides are
 * swipeable AND auto-advance every 5s; a tap opens the banner's link (an
 * external URL via Linking, or an in-app path via the router). Renders nothing
 * when the admin has published no active banners.
 */
export function BannerCarousel() {
  const router = useRouter();
  const { width: screenW } = useWindowDimensions();
  const { data: banners } = useQuery({
    queryKey: qk.banners,
    queryFn: BannersApi.list,
    staleTime: 5 * 60_000,
  });
  const scrollRef = useRef<ScrollView>(null);
  const [index, setIndex] = useState(0);

  // The home ScrollView pads its content by spacing.lg on each side, so a
  // full-bleed slide is the screen width minus that padding.
  const count = banners?.length ?? 0;
  // One shape for the strip, set by the tallest banner in it, so the page does
  // not jump as the slides rotate. A lone banner gets its own shape.
  const aspect = count > 0 ? Math.min(...banners!.map(aspectOf)) : FALLBACK_ASPECT;
  // The home ScrollView pads its content by spacing.lg on each side, and the
  // banner never grows past the height ceiling, so on a wide screen it narrows
  // rather than being cropped.
  const slideW = Math.min(screenW - spacing.lg * 2, Math.round(MAX_HEIGHT * aspect));
  const height = Math.round(slideW / aspect);

  // Auto-advance every 5s, wrapping back to the first slide.
  useEffect(() => {
    if (count <= 1) return;
    const id = setInterval(() => {
      setIndex((prev) => {
        const next = (prev + 1) % count;
        scrollRef.current?.scrollTo({ x: next * slideW, animated: true });
        return next;
      });
    }, AUTO_ADVANCE_MS);
    return () => clearInterval(id);
  }, [count, slideW]);

  if (!banners || banners.length === 0) return null;

  function openBanner(b: Banner) {
    const link = b.link_url?.trim();
    if (!link) return;
    if (/^https?:\/\//i.test(link)) {
      Linking.openURL(link).catch(() => undefined);
    } else {
      // In-app deep link / path, e.g. "/discover" or "/listing/42".
      router.push(link as never);
    }
  }

  return (
    <View style={{ marginBottom: spacing.lg, alignItems: "center" }}>
      <ScrollView
        ref={scrollRef}
        horizontal
        // Snapping by the slide rather than pagingEnabled, which pages by the
        // viewport: now that a wide screen narrows the banner instead of
        // cropping it, the two are no longer the same width.
        snapToInterval={slideW}
        snapToAlignment="start"
        decelerationRate="fast"
        style={{ width: slideW }}
        showsHorizontalScrollIndicator={false}
        scrollEventThrottle={16}
        onMomentumScrollEnd={(e) => {
          const i = Math.round(e.nativeEvent.contentOffset.x / Math.max(slideW, 1));
          if (i !== index) setIndex(i);
        }}
      >
        {banners.map((b) => (
          <Pressable key={b.id} onPress={() => openBanner(b)} style={{ width: slideW, height }}>
            <View style={{ flex: 1, borderRadius: radius.xl, overflow: "hidden", backgroundColor: colors.borderSoft }}>
              <Image source={b.image_url} style={cropLayout(b, slideW, height)} contentFit="cover" />
              {!!b.title && (
                // Dark scrim behind the title keeps it legible over any photo
                // (no gradient dependency on SDK 54).
                <View
                  style={{
                    position: "absolute",
                    left: 0,
                    right: 0,
                    bottom: 0,
                    paddingHorizontal: spacing.lg,
                    paddingTop: spacing.xl,
                    paddingBottom: spacing.md,
                    backgroundColor: "rgba(15,26,20,0.45)",
                  }}
                >
                  <Text style={{ color: "#fff", fontWeight: "800", fontSize: font.lg }} numberOfLines={2}>
                    {b.title}
                  </Text>
                </View>
              )}
            </View>
          </Pressable>
        ))}
      </ScrollView>
      {count > 1 && (
        <View style={{ flexDirection: "row", justifyContent: "center", gap: 6, marginTop: spacing.sm }}>
          {banners.map((_, i) => (
            <View
              key={i}
              style={{
                width: i === index ? 18 : 6,
                height: 6,
                borderRadius: 3,
                backgroundColor: i === index ? colors.primary : colors.border,
              }}
            />
          ))}
        </View>
      )}
    </View>
  );
}
