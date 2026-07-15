import { useEffect, useRef, useState } from "react";
import { Pressable, Text, TextInput, View } from "react-native";
import { useT } from "@/lib/locale";
import { colors, font, radius, spacing } from "@/theme";

/**
 * The 6-digit code from the confirmation SMS.
 *
 * One real TextInput behind a row of boxes: the boxes are just painted from the
 * value, which keeps OS autofill working. That matters more than it looks —
 * `textContentType="oneTimeCode"` lets iOS offer the code straight from the SMS,
 * and `autoComplete="sms-otp"` does the same on Android, so most members never
 * type it. Six separate inputs would break both.
 */
export function OtpField({
  value,
  onChange,
  length = 6,
  error,
  onComplete,
  autoFocus = true,
}: {
  value: string;
  onChange: (v: string) => void;
  length?: number;
  error?: string;
  /** Fired once the last digit lands, so the member need not press Continue. */
  onComplete?: (code: string) => void;
  autoFocus?: boolean;
}) {
  const inputRef = useRef<TextInput>(null);
  const [focused, setFocused] = useState(false);

  useEffect(() => {
    if (value.length === length) onComplete?.(value);
    // onComplete is intentionally out of the deps: it is usually an inline
    // closure, and re-firing on every parent render would submit twice.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [value, length]);

  const digits = Array.from({ length }, (_, i) => value[i] ?? "");

  return (
    <View style={{ gap: 6 }}>
      <Pressable
        onPress={() => inputRef.current?.focus()}
        style={{ flexDirection: "row", gap: spacing.sm, justifyContent: "center" }}
      >
        {digits.map((d, i) => {
          // Highlight the box the next digit will land in.
          const active = focused && (i === value.length || (i === length - 1 && value.length === length));
          return (
            <View
              key={i}
              style={{
                width: 46,
                height: 56,
                borderRadius: radius.md,
                borderWidth: active ? 2 : 1,
                borderColor: error ? colors.danger : active ? colors.primary : colors.border,
                backgroundColor: colors.card,
                alignItems: "center",
                justifyContent: "center",
              }}
            >
              <Text style={{ fontSize: font.xl, fontWeight: "800", color: colors.foreground }}>{d}</Text>
            </View>
          );
        })}
      </Pressable>

      <TextInput
        ref={inputRef}
        value={value}
        onChangeText={(v) => onChange(v.replace(/\D/g, "").slice(0, length))}
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        autoFocus={autoFocus}
        keyboardType="number-pad"
        textContentType="oneTimeCode"
        autoComplete="sms-otp"
        maxLength={length}
        // Invisible but focusable and on-screen: RN will not open the keyboard
        // for an input that is display:none or moved off the layout.
        style={{ position: "absolute", opacity: 0, height: 56, width: "100%" }}
      />

      {error && <Text style={{ color: colors.danger, fontSize: font.sm, textAlign: "center" }}>{error}</Text>}
    </View>
  );
}

/**
 * "Resend in 42 s" / "Resend". The countdown is the client mirroring a limit the
 * API enforces anyway; it exists so a member does not spend attempts finding out.
 */
export function ResendTimer({ seconds, onResend }: { seconds: number; onResend: () => void }) {
  const t = useT();
  const [left, setLeft] = useState(seconds);

  useEffect(() => setLeft(seconds), [seconds]);

  useEffect(() => {
    if (left <= 0) return;
    const id = setInterval(() => setLeft((s) => Math.max(0, s - 1)), 1000);
    return () => clearInterval(id);
  }, [left]);

  if (left > 0) {
    return (
      <Text style={{ textAlign: "center", color: colors.muted, fontSize: font.sm }}>
        {t("auth.otpResendIn", { seconds: String(left) })}
      </Text>
    );
  }

  return (
    <Pressable onPress={onResend} hitSlop={8}>
      <Text style={{ textAlign: "center", color: colors.primary, fontWeight: "700", fontSize: font.sm }}>
        {t("auth.otpResend")}
      </Text>
    </Pressable>
  );
}
