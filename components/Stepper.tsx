import { Ionicons } from "@expo/vector-icons";
import type { ReactNode } from "react";
import { Pressable, Text, View } from "react-native";
import Animated, { FadeInDown } from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { Button } from "@/components/ui";
import { useT } from "@/lib/locale";
import { useKeyboardHeight } from "@/lib/useKeyboardHeight";
import { colors, font, spacing } from "@/theme";

// Wizard chrome shared by the order and create-listing flows: one decision per
// screen, a friendly dot progress line on top and a big Continue bar below —
// the pattern low-tech users know from government/banking apps.

export function StepDots({
  step,
  total,
  onJump,
}: {
  /** 1-based current step. */
  step: number;
  total: number;
  /** When set (edit mode), completed/any dots are tappable to jump. */
  onJump?: (step: number) => void;
}) {
  return (
    <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "center", paddingVertical: spacing.sm }}>
      {Array.from({ length: total }, (_, i) => {
        const n = i + 1;
        const done = n < step;
        const current = n === step;
        return (
          <View key={n} style={{ flexDirection: "row", alignItems: "center" }}>
            {i > 0 && (
              <View style={{ width: 26, height: 3, borderRadius: 2, backgroundColor: done || current ? colors.primary : colors.border }} />
            )}
            <Pressable
              disabled={!onJump}
              onPress={() => onJump?.(n)}
              style={{
                width: 30,
                height: 30,
                borderRadius: 15,
                alignItems: "center",
                justifyContent: "center",
                backgroundColor: done ? colors.primary : current ? colors.primarySoft : colors.borderSoft,
                borderWidth: current ? 2 : 0,
                borderColor: colors.primary,
              }}
            >
              {done ? (
                <Ionicons name="checkmark" size={16} color="#fff" />
              ) : (
                <Text style={{ fontSize: font.sm, fontWeight: "800", color: current ? colors.primary : colors.muted }}>
                  {n}
                </Text>
              )}
            </Pressable>
          </View>
        );
      })}
    </View>
  );
}

/** Big step heading under the dots. */
export function StepTitle({ children }: { children: ReactNode }) {
  return (
    <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground, letterSpacing: -0.3 }}>
      {children}
    </Text>
  );
}

/** Animated wrapper so each step slides in gently when it appears. */
export function StepPane({ children }: { children: ReactNode }) {
  return (
    <Animated.View entering={FadeInDown.duration(280)} style={{ gap: spacing.lg }}>
      {children}
    </Animated.View>
  );
}

/** Fixed bottom bar: Back (when possible) + one big primary action. */
export function WizardBar({
  onBack,
  nextLabel,
  nextIcon,
  onNext,
  nextDisabled,
  nextLoading,
}: {
  onBack?: () => void;
  nextLabel: string;
  nextIcon?: keyof typeof Ionicons.glyphMap;
  onNext: () => void;
  nextDisabled?: boolean;
  nextLoading?: boolean;
}) {
  const t = useT();
  const insets = useSafeAreaInsets();
  // This bar owns keyboard avoidance for the whole wizard: it lifts itself to sit
  // exactly above the keyboard on both platforms (SDK 54 Android is edge-to-edge
  // and doesn't resize the window). Screens must NOT also wrap it in a
  // keyboard-adjusting view, or the two fight and the button ends up half-covered.
  const keyboard = useKeyboardHeight();
  return (
    <View
      style={{
        position: "absolute",
        left: 0,
        right: 0,
        bottom: keyboard,
        flexDirection: "row",
        gap: spacing.sm,
        padding: spacing.lg,
        paddingBottom: keyboard > 0 ? spacing.md : insets.bottom + spacing.md,
        backgroundColor: colors.card,
        borderTopWidth: 1,
        borderTopColor: colors.border,
      }}
    >
      {onBack && (
        <Button title={t("common.back")} icon="chevron-back" variant="outline" onPress={onBack} />
      )}
      <View style={{ flex: 1 }}>
        <Button
          title={nextLabel}
          icon={nextIcon}
          full
          disabled={nextDisabled}
          loading={nextLoading}
          onPress={onNext}
        />
      </View>
    </View>
  );
}

/** One line of the confirmation summary: icon, label, value. */
export function SummaryRow({
  icon,
  label,
  value,
}: {
  icon: keyof typeof Ionicons.glyphMap;
  label: string;
  value: string;
}) {
  return (
    <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, paddingVertical: 6 }}>
      <View
        style={{
          width: 34,
          height: 34,
          borderRadius: 12,
          backgroundColor: colors.primarySoft,
          alignItems: "center",
          justifyContent: "center",
        }}
      >
        <Ionicons name={icon} size={16} color={colors.primary} />
      </View>
      <Text style={{ fontSize: font.sm, color: colors.muted, width: 92 }}>{label}</Text>
      <Text style={{ flex: 1, fontSize: font.base, fontWeight: "600", color: colors.foreground }} numberOfLines={2}>
        {value}
      </Text>
    </View>
  );
}
