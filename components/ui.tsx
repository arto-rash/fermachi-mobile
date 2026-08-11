import { Ionicons } from "@expo/vector-icons";
import { Image } from "expo-image";
import React from "react";
import {
  ActivityIndicator,
  Pressable,
  PressableProps,
  StyleSheet,
  Text,
  TextInput,
  TextInputProps,
  TextProps,
  View,
  ViewProps,
} from "react-native";
import {
  colors,
  font,
  radius,
  shadow,
  spacing,
  StatusTone,
  toneStyles,
} from "@/theme";
import { useT } from "@/lib/locale";

// ---------------------------------------------------------------- Text
export function Title({ style, ...p }: TextProps) {
  return <Text {...p} style={[styles.title, style]} />;
}
export function Subtitle({ style, ...p }: TextProps) {
  return <Text {...p} style={[styles.subtitle, style]} />;
}
export function Body({ style, ...p }: TextProps) {
  return <Text {...p} style={[styles.body, style]} />;
}
export function Muted({ style, ...p }: TextProps) {
  return <Text {...p} style={[styles.muted, style]} />;
}
export function SectionHeader({ children, action }: { children: React.ReactNode; action?: React.ReactNode }) {
  return (
    <View style={styles.sectionHeader}>
      <Text style={styles.sectionTitle}>{children}</Text>
      {action}
    </View>
  );
}

// ---------------------------------------------------------------- Card
/**
 * A tappable text link ("Şifrəni unutmusunuz?", "Hesab yaradın").
 *
 * Plain <Pressable><Text> around one line of 13px text gives a ~18pt tall
 * target, which people miss over and over. This pads to the 44pt minimum and
 * adds hitSlop on top, so the words are the label but the target is a button.
 * Use it for every inline link; never wrap bare Text in a Pressable.
 */
export function TextLink({
  children,
  style,
  bold = true,
  align = "center",
  ...rest
}: PressableProps & {
  children: React.ReactNode;
  style?: TextProps["style"];
  bold?: boolean;
  align?: "auto" | "left" | "center" | "right";
}) {
  return (
    <Pressable
      // `<Link asChild>` clones this element with the props that make the
      // navigation work (onPress, and href/onClick on web). Spreading them is
      // what keeps the link a link — picking only onPress silently breaks it.
      {...rest}
      accessibilityRole="link"
      hitSlop={{ top: 12, bottom: 12, left: 16, right: 16 }}
      style={({ pressed }) => ({
        minHeight: 44,
        justifyContent: "center",
        paddingVertical: 10,
        paddingHorizontal: 6,
        opacity: pressed ? 0.6 : 1,
      })}
    >
      <Text
        style={[
          { color: colors.primary, fontWeight: bold ? "700" : "600", fontSize: font.sm, textAlign: align },
          style,
        ]}
      >
        {children}
      </Text>
    </Pressable>
  );
}

export function Card({ style, ...p }: ViewProps) {
  return <View {...p} style={[styles.card, style]} />;
}

// ---------------------------------------------------------------- Button
type ButtonVariant = "primary" | "outline" | "ghost" | "danger";
interface ButtonProps extends Omit<PressableProps, "children"> {
  title: string;
  variant?: ButtonVariant;
  loading?: boolean;
  icon?: keyof typeof Ionicons.glyphMap;
  size?: "md" | "sm";
  full?: boolean;
}
export function Button({
  title,
  variant = "primary",
  loading,
  icon,
  size = "md",
  full,
  disabled,
  style,
  ...rest
}: ButtonProps) {
  const v = btnVariants[variant];
  const isDisabled = disabled || loading;
  return (
    <Pressable
      accessibilityRole="button"
      disabled={isDisabled}
      style={({ pressed }) => [
        styles.btn,
        size === "sm" && styles.btnSm,
        full && { alignSelf: "stretch" },
        { backgroundColor: v.bg, borderColor: v.border },
        variant === "primary" && !isDisabled && shadow.primary,
        pressed && !isDisabled && { opacity: 0.85, transform: [{ translateY: 1 }] },
        isDisabled && { opacity: 0.5 },
        style as object,
      ]}
      {...rest}
    >
      {loading ? (
        <ActivityIndicator color={v.fg} size="small" />
      ) : (
        <>
          {icon && <Ionicons name={icon} size={size === "sm" ? 15 : 17} color={v.fg} />}
          <Text style={[styles.btnText, size === "sm" && { fontSize: font.sm }, { color: v.fg }]}>
            {title}
          </Text>
        </>
      )}
    </Pressable>
  );
}

const btnVariants: Record<ButtonVariant, { bg: string; fg: string; border: string }> = {
  primary: { bg: colors.primary, fg: colors.primaryForeground, border: colors.primary },
  outline: { bg: "transparent", fg: colors.foreground, border: colors.border },
  ghost: { bg: "transparent", fg: colors.foreground, border: "transparent" },
  danger: { bg: colors.danger, fg: "#fff", border: colors.danger },
};

// ---------------------------------------------------------------- Badge
export function Badge({ label, tone = "gray" }: { label: string; tone?: StatusTone }) {
  const t = toneStyles[tone];
  return (
    <View style={[styles.badge, { backgroundColor: t.bg }]}>
      <Text style={[styles.badgeText, { color: t.fg }]}>{label}</Text>
    </View>
  );
}

// ---------------------------------------------------------------- Input
interface FieldProps extends TextInputProps {
  label?: string;
  error?: string;
  hint?: string;
  required?: boolean;
}
export function Field({ label, error, hint, required, style, secureTextEntry, ...rest }: FieldProps) {
  const [reveal, setReveal] = React.useState(false);
  const isPassword = !!secureTextEntry;
  return (
    <View style={{ gap: 6 }}>
      {label && (
        <Text style={styles.label}>
          {label}
          {required && <Text style={{ color: colors.danger }}> *</Text>}
        </Text>
      )}
      <View style={{ justifyContent: "center" }}>
        <TextInput
          placeholderTextColor={colors.mutedSoft}
          secureTextEntry={isPassword && !reveal}
          style={[
            styles.input,
            error ? { borderColor: colors.danger } : null,
            isPassword ? { paddingRight: 46 } : null,
            style,
          ]}
          {...rest}
        />
        {isPassword && (
          <Pressable
            onPress={() => setReveal((v) => !v)}
            hitSlop={8}
            style={{ position: "absolute", right: 12, top: 0, bottom: 0, justifyContent: "center" }}
          >
            <Ionicons name={reveal ? "eye-off-outline" : "eye-outline"} size={20} color={colors.muted} />
          </Pressable>
        )}
      </View>
      {hint && !error && <Text style={styles.hint}>{hint}</Text>}
      {error && <Text style={styles.errorText}>{error}</Text>}
    </View>
  );
}

// ---------------------------------------------------------------- Avatar
export function Avatar({
  name,
  size = 40,
  uri,
}: {
  name?: string | null;
  size?: number;
  /** Profile photo URL (local or hosted); falls back to a drawn figure. */
  uri?: string | null;
}) {
  if (uri) {
    return (
      <Image
        source={uri}
        style={{ width: size, height: size, borderRadius: size / 2, backgroundColor: colors.primarySoft }}
        contentFit="cover"
      />
    );
  }
  // Initials fall apart on company names: '"Toxumçuluq və tingçilik" MMC'
  // opens with a quote mark and its second word is a conjunction, so the avatar
  // read '"V'. A drawn figure says "no photo" without inventing letters, on a
  // tint derived from the name so it stays the same between renders.
  const tint = AVATAR_TINTS[Math.abs(hashString(name ?? "")) % AVATAR_TINTS.length];

  return (
    <View
      style={{
        width: size,
        height: size,
        borderRadius: size / 2,
        backgroundColor: tint.bg,
        alignItems: "center",
        justifyContent: "center",
        overflow: "hidden",
      }}
      accessibilityRole="image"
      accessibilityLabel={name ?? undefined}
    >
      {/* The same farmer artwork the web avatars use, tinted to match. Drawn
          from an asset rather than an icon font so both platforms show exactly
          the same mark. */}
      <Image
        source={require("@/assets/farmer.png")}
        style={{ width: Math.round(size * 0.62), height: Math.round(size * 0.62) }}
        tintColor={tint.fg}
        contentFit="contain"
      />
    </View>
  );
}

/** Muted tones, same family as the listing placeholder tints. */
const AVATAR_TINTS: { bg: string; fg: string }[] = [
  { bg: "#e3f3e7", fg: "#1f6b3a" },
  { bg: "#dfeaf8", fg: "#215a91" },
  { bg: "#fbedd2", fg: "#96631a" },
  { bg: "#efe6f7", fg: "#63438c" },
  { bg: "#fbe1de", fg: "#96301f" },
  { bg: "#dcf1ef", fg: "#186a63" },
];

/** Stable so the same name always lands on the same tint. */
function hashString(s: string): number {
  let h = 0;
  for (let i = 0; i < s.length; i++) h = (h << 5) - h + s.charCodeAt(i);

  return h;
}

// ---------------------------------------------------------------- Stars
export function Stars({ value, count, size = 14 }: { value: number; count?: number | null; size?: number }) {
  const full = Math.round(value);
  return (
    <View style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
      {[1, 2, 3, 4, 5].map((i) => (
        <Ionicons
          key={i}
          name={i <= full ? "star" : "star-outline"}
          size={size}
          color={colors.star}
        />
      ))}
      {value > 0 && <Text style={styles.starText}>{value.toFixed(1)}</Text>}
      {count != null && count > 0 && <Text style={styles.muted}>({count})</Text>}
    </View>
  );
}

// ---------------------------------------------------------------- Rows / pills
export function Row({ style, ...p }: ViewProps) {
  return <View {...p} style={[styles.row, style]} />;
}
export function InfoRow({ icon, label, value }: { icon: keyof typeof Ionicons.glyphMap; label: string; value?: React.ReactNode }) {
  return (
    <View style={styles.infoRow}>
      <Ionicons name={icon} size={16} color={colors.muted} />
      <Text style={styles.infoLabel}>{label}</Text>
      <View style={{ flex: 1 }} />
      {typeof value === "string" || typeof value === "number" ? (
        <Text style={styles.infoValue}>{value}</Text>
      ) : (
        value
      )}
    </View>
  );
}
export function Divider() {
  return <View style={styles.divider} />;
}

// ---------------------------------------------------------------- States
export function LoadingView({ label }: { label?: string }) {
  return (
    <View style={styles.center}>
      <ActivityIndicator color={colors.primary} size="large" />
      {label && <Text style={[styles.muted, { marginTop: spacing.md }]}>{label}</Text>}
    </View>
  );
}

/** Spinner shown at the bottom of an infinite list while the next page loads. */
export function InfiniteFooter({ loading }: { loading: boolean }) {
  if (!loading) return null;
  return (
    <View style={{ paddingVertical: spacing.lg, alignItems: "center" }}>
      <ActivityIndicator color={colors.primary} />
    </View>
  );
}

/**
 * The create button on list screens: bottom-right, above the tab bar.
 *
 * This was copy-pasted identically into three screens (listings, farms,
 * equipment), each hand-rolling a shadow the theme already defines and none
 * carrying an accessibility label. One FAB per screen, and it is that screen's
 * primary action; the tab bar's raised "+" remains the general services menu.
 */
export function Fab({
  onPress,
  icon = "add",
  accessibilityLabel,
}: {
  onPress: () => void;
  icon?: keyof typeof Ionicons.glyphMap;
  accessibilityLabel: string;
}) {
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={accessibilityLabel}
      style={({ pressed }) => [
        {
          position: "absolute",
          right: spacing.lg,
          bottom: spacing.xl,
          width: 56,
          height: 56,
          borderRadius: 28,
          backgroundColor: colors.primary,
          alignItems: "center",
          justifyContent: "center",
        },
        // The same tinted glow the tab bar's raised "+" uses, so the two create
        // affordances read as one family.
        shadow.primary,
        pressed && { opacity: 0.85, transform: [{ scale: 0.96 }] },
      ]}
    >
      <Ionicons name={icon} size={30} color="#fff" />
    </Pressable>
  );
}

export function EmptyState({
  icon = "leaf-outline",
  title,
  message,
  action,
}: {
  icon?: keyof typeof Ionicons.glyphMap;
  title: string;
  message?: string;
  action?: React.ReactNode;
}) {
  return (
    <View style={styles.center}>
      <View style={styles.emptyIcon}>
        <Ionicons name={icon} size={30} color={colors.primary} />
      </View>
      <Text style={styles.emptyTitle}>{title}</Text>
      {message && <Text style={[styles.muted, { textAlign: "center", marginTop: 4, maxWidth: 280 }]}>{message}</Text>}
      {action && <View style={{ marginTop: spacing.lg }}>{action}</View>}
    </View>
  );
}

export function ErrorView({ message, onRetry }: { message: string; onRetry?: () => void }) {
  const t = useT();
  return (
    <View style={styles.center}>
      <View style={[styles.emptyIcon, { backgroundColor: colors.dangerSoft }]}>
        <Ionicons name="cloud-offline-outline" size={30} color={colors.danger} />
      </View>
      <Text style={styles.emptyTitle}>{t("common.somethingWentWrong")}</Text>
      <Text style={[styles.muted, { textAlign: "center", marginTop: 4, maxWidth: 300 }]}>{message}</Text>
      {onRetry && (
        <View style={{ marginTop: spacing.lg }}>
          <Button title={t("common.tryAgain")} variant="outline" icon="refresh" onPress={onRetry} />
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  title: { fontSize: font.xl, fontWeight: "700", color: colors.foreground },
  subtitle: { fontSize: font.lg, fontWeight: "600", color: colors.foreground },
  body: { fontSize: font.base, color: colors.foreground, lineHeight: 21 },
  muted: { fontSize: font.sm, color: colors.muted },
  sectionHeader: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-between",
    marginBottom: spacing.sm,
  },
  sectionTitle: { fontSize: font.md, fontWeight: "700", color: colors.foreground },
  card: {
    backgroundColor: colors.card,
    borderWidth: 1,
    borderColor: colors.border,
    // Chunky corners to match the redesigned home/wizard surfaces.
    borderRadius: radius.xl,
    padding: spacing.lg,
    ...shadow.card,
  },
  btn: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "center",
    gap: spacing.sm,
    borderRadius: radius.lg,
    paddingVertical: 12,
    paddingHorizontal: 16,
    borderWidth: 1,
  },
  btnSm: { paddingVertical: 7, paddingHorizontal: 12 },
  btnText: { fontWeight: "600", fontSize: font.base },
  badge: {
    alignSelf: "flex-start",
    borderRadius: radius.pill,
    paddingVertical: 3,
    paddingHorizontal: 10,
  },
  badgeText: { fontSize: font.xs, fontWeight: "700", letterSpacing: 0.2 },
  label: { fontSize: font.sm, fontWeight: "600", color: colors.foreground },
  input: {
    backgroundColor: "#fff",
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.md,
    paddingVertical: 12,
    paddingHorizontal: 14,
    fontSize: font.base,
    color: colors.foreground,
  },
  hint: { fontSize: font.xs, color: colors.muted },
  errorText: { fontSize: font.xs, color: colors.danger },
  avatar: {
    backgroundColor: colors.primarySoft,
    alignItems: "center",
    justifyContent: "center",
  },
  avatarText: { color: colors.primary, fontWeight: "700" },
  starText: { fontSize: font.sm, fontWeight: "600", color: colors.foreground, marginLeft: 2 },
  row: { flexDirection: "row", alignItems: "center", gap: spacing.sm },
  infoRow: { flexDirection: "row", alignItems: "center", gap: spacing.sm, paddingVertical: 7 },
  infoLabel: { fontSize: font.sm, color: colors.muted },
  infoValue: { fontSize: font.sm, fontWeight: "600", color: colors.foreground },
  divider: { height: 1, backgroundColor: colors.border, marginVertical: spacing.md },
  center: { flex: 1, alignItems: "center", justifyContent: "center", padding: spacing.xl, gap: 2 },
  emptyIcon: {
    width: 64,
    height: 64,
    borderRadius: 32,
    backgroundColor: colors.primarySoft,
    alignItems: "center",
    justifyContent: "center",
    marginBottom: spacing.md,
  },
  emptyTitle: { fontSize: font.md, fontWeight: "700", color: colors.foreground },
});
