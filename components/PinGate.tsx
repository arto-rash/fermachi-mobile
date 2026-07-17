import { Ionicons } from "@expo/vector-icons";
import { useEffect, useState } from "react";
import { Alert, Pressable, StyleSheet, Text, View } from "react-native";
import Animated, {
  useAnimatedStyle,
  useSharedValue,
  withSequence,
  withTiming,
} from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { LogoMark } from "@/components/LogoMark";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { PIN_LENGTH, usePin } from "@/lib/pin";
import { colors, font, spacing } from "@/theme";

/**
 * The full-screen overlay standing between a stored session and the app:
 * forced PIN setup right after signing in, and the PIN prompt on cold start /
 * after time in the background. Mounted last in the root layout so it covers
 * every other overlay.
 */
export function PinGate() {
  const { status } = usePin();
  const { user } = useAuth();

  // While the SecureStore read is in flight, cover the signed-in UI instead of
  // flashing it to whoever is holding the phone.
  if (status === "loading") {
    return user ? <View style={[StyleSheet.absoluteFillObject, { backgroundColor: colors.primary }]} /> : null;
  }
  if (status === "unlocked" || !user) return null;

  return status === "setup" ? <SetupScreen /> : <LockScreen />;
}

function SetupScreen() {
  const t = useT();
  const { setPin } = usePin();
  const [first, setFirst] = useState<string | null>(null);
  const [entry, setEntry] = useState("");
  const [error, setError] = useState<string | null>(null);
  const repeating = first !== null;

  async function onFull(pin: string) {
    if (!repeating) {
      setFirst(pin);
      setEntry("");
      return;
    }
    if (pin === first) {
      await setPin(pin);
      return;
    }
    // Mismatch: start over from the first entry, like every bank app.
    setError(t("pin.mismatch"));
    setFirst(null);
    setEntry("");
  }

  return (
    <PinScreen
      title={repeating ? t("pin.repeatTitle") : t("pin.createTitle")}
      subtitle={repeating ? t("pin.repeatHint") : t("pin.createHint")}
      entry={entry}
      error={error}
      onChange={(v) => {
        setError(null);
        setEntry(v);
        if (v.length === PIN_LENGTH) void onFull(v);
      }}
    />
  );
}

function LockScreen() {
  const t = useT();
  const { user } = useAuth();
  const { unlock, reset, attempts, maxAttempts } = usePin();
  const [entry, setEntry] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function onFull(pin: string) {
    setBusy(true);
    const ok = await unlock(pin);
    setBusy(false);
    setEntry("");
    if (!ok) setError(t("pin.wrong"));
  }

  function confirmForgot() {
    Alert.alert(t("pin.forgot"), t("pin.forgotBody"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("pin.signOutCta"), style: "destructive", onPress: () => void reset() },
    ]);
  }

  const left = maxAttempts - attempts;
  return (
    <PinScreen
      title={t("pin.enterTitle", { name: user?.name?.split(" ")[0] ?? "" })}
      subtitle={t("pin.enterHint")}
      entry={entry}
      error={error ? `${error}${attempts >= 2 ? ` ${t("pin.attemptsLeft", { n: String(left) })}` : ""}` : null}
      disabled={busy}
      onChange={(v) => {
        setError(null);
        setEntry(v);
        if (v.length === PIN_LENGTH) void onFull(v);
      }}
      footer={
        <Pressable onPress={confirmForgot} hitSlop={10}>
          <Text style={{ color: "rgba(255,255,255,0.85)", fontSize: font.sm, fontWeight: "600", textAlign: "center" }}>
            {t("pin.forgot")}
          </Text>
        </Pressable>
      }
    />
  );
}

// ---------------------------------------------------------------- visuals

function PinScreen({
  title,
  subtitle,
  entry,
  error,
  disabled = false,
  onChange,
  footer,
}: {
  title: string;
  subtitle: string;
  entry: string;
  error: string | null;
  disabled?: boolean;
  onChange: (next: string) => void;
  footer?: React.ReactNode;
}) {
  const insets = useSafeAreaInsets();
  const shake = useSharedValue(0);

  useEffect(() => {
    if (!error) return;
    shake.value = withSequence(
      withTiming(-10, { duration: 45 }),
      withTiming(10, { duration: 45 }),
      withTiming(-6, { duration: 45 }),
      withTiming(6, { duration: 45 }),
      withTiming(0, { duration: 45 }),
    );
  }, [error, shake]);

  const dotsStyle = useAnimatedStyle(() => ({ transform: [{ translateX: shake.value }] }));

  return (
    <View
      style={[
        StyleSheet.absoluteFillObject,
        {
          backgroundColor: colors.primary,
          paddingTop: insets.top + spacing.xxl,
          paddingBottom: insets.bottom + spacing.xl,
          paddingHorizontal: spacing.xl,
          alignItems: "center",
          justifyContent: "space-between",
        },
      ]}
    >
      <View style={{ alignItems: "center", gap: spacing.sm }}>
        <LogoMark size={44} reversed />
        <Text style={{ marginTop: spacing.md, fontSize: font.xl, fontWeight: "800", color: "#fff", textAlign: "center" }}>
          {title}
        </Text>
        <Text style={{ fontSize: font.sm, color: "rgba(255,255,255,0.8)", textAlign: "center" }}>{subtitle}</Text>
      </View>

      <View style={{ alignItems: "center", gap: spacing.md }}>
        <Animated.View style={[{ flexDirection: "row", gap: spacing.lg }, dotsStyle]}>
          {Array.from({ length: PIN_LENGTH }, (_, i) => (
            <View
              key={i}
              style={{
                width: 16,
                height: 16,
                borderRadius: 8,
                borderWidth: 2,
                borderColor: "#fff",
                backgroundColor: i < entry.length ? "#fff" : "transparent",
              }}
            />
          ))}
        </Animated.View>
        {/* Fixed-height slot so the pad never jumps when an error appears. */}
        <Text style={{ minHeight: 20, color: "#ffd7d0", fontSize: font.sm, fontWeight: "600", textAlign: "center" }}>
          {error ?? ""}
        </Text>
      </View>

      <View style={{ gap: spacing.md, alignItems: "center" }}>
        <PinPad
          disabled={disabled}
          onDigit={(d) => entry.length < PIN_LENGTH && onChange(entry + d)}
          onBackspace={() => onChange(entry.slice(0, -1))}
        />
        <View style={{ minHeight: 24, justifyContent: "center" }}>{footer}</View>
      </View>
    </View>
  );
}

function PinPad({
  onDigit,
  onBackspace,
  disabled,
}: {
  onDigit: (d: string) => void;
  onBackspace: () => void;
  disabled: boolean;
}) {
  const rows: (string | "back" | null)[][] = [
    ["1", "2", "3"],
    ["4", "5", "6"],
    ["7", "8", "9"],
    [null, "0", "back"],
  ];

  return (
    <View style={{ gap: spacing.sm }}>
      {rows.map((row, ri) => (
        <View key={ri} style={{ flexDirection: "row", gap: spacing.sm, justifyContent: "center" }}>
          {row.map((key, ki) => {
            if (key === null) return <View key={ki} style={{ width: 72, height: 72 }} />;
            const isBack = key === "back";
            return (
              <Pressable
                key={ki}
                disabled={disabled}
                onPress={() => (isBack ? onBackspace() : onDigit(key))}
                style={({ pressed }) => ({
                  width: 72,
                  height: 72,
                  borderRadius: 36,
                  alignItems: "center",
                  justifyContent: "center",
                  backgroundColor: pressed ? "rgba(255,255,255,0.28)" : "rgba(255,255,255,0.14)",
                })}
              >
                {isBack ? (
                  <Ionicons name="backspace-outline" size={26} color="#fff" />
                ) : (
                  <Text style={{ fontSize: 26, fontWeight: "700", color: "#fff" }}>{key}</Text>
                )}
              </Pressable>
            );
          })}
        </View>
      ))}
    </View>
  );
}
