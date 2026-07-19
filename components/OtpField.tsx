import { useEffect, useRef, useState } from "react";
import { Pressable, Text, TextInput, View } from "react-native";
import { useT } from "@/lib/locale";
import { colors, font, radius, spacing } from "@/theme";

/**
 * The 6-digit code from the confirmation SMS.
 *
 * The boxes are painted from `value`; a single real TextInput sits ON TOP,
 * covering the whole row, transparent text and caret. It is a genuine
 * interactive input (not opacity:0, which the OS skips), so:
 *   - long-press offers Paste (whole code goes in, non-digits stripped);
 *   - iOS shows the code above the keyboard (`textContentType="oneTimeCode"`);
 *   - Android autofills it from the SMS (`autoComplete="sms-otp"`).
 * One input, not six, keeps all three working.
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
      <View style={{ position: "relative" }}>
        <View style={{ flexDirection: "row", gap: spacing.sm, justifyContent: "center" }}>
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
        </View>

        <TextInput
          ref={inputRef}
          value={value}
          onChangeText={(v) => onChange(v.replace(/\D/g, "").slice(0, length))}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          autoFocus={autoFocus}
          keyboardType="number-pad"
          inputMode="numeric"
          textContentType="oneTimeCode"
          autoComplete="sms-otp"
          importantForAutofill="yes"
          autoCapitalize="none"
          caretHidden
          selectionColor="transparent"
          // No maxLength on purpose: it would truncate a pasted SMS body to its
          // first N characters BEFORE the digit-strip runs, losing the code.
          // onChangeText strips non-digits then slices to `length` instead.
          // A real, full-cover input (not opacity:0, which the OS skips for
          // paste + autofill): text and caret are transparent, so the boxes
          // behind show the value while every touch — tap, long-press-to-paste,
          // the SMS-code suggestion — lands here.
          style={{ position: "absolute", top: 0, left: 0, right: 0, bottom: 0, color: "transparent", textAlign: "center", fontSize: font.xl }}
        />
      </View>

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
