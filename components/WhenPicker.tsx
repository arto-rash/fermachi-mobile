import { Ionicons } from "@expo/vector-icons";
import { useMemo, useState } from "react";
import { Pressable, Text, View } from "react-native";
import { fmtMonthYear, fmtWhenSummary, weekdayLabels } from "@/lib/format";
import { useT } from "@/lib/locale";
import { colors, font, radius, spacing } from "@/theme";

const MINUTE_STEP = 5;
const QUICK_HOURS = [8, 10, 12, 14, 16];

const pad = (n: number) => String(n).padStart(2, "0");
const sameDay = (a: Date, b: Date) =>
  a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
const dateOnly = (d: Date) => new Date(d.getFullYear(), d.getMonth(), d.getDate());

/**
 * Tap-to-expand date + time picker – works identically on native and
 * react-native-web. The booking screen is itself presented as a modal, so this
 * deliberately avoids a nested RN <Modal> (which renders unreliably on web in
 * that case). Tapping the field reveals an inline month calendar (any day, past
 * disabled) and a custom time row, so any date/time can be picked.
 */
export function WhenPicker({ value, onChange }: { value: Date; onChange: (next: Date) => void }) {
  const [open, setOpen] = useState(false);

  return (
    <View>
      <Pressable
        onPress={() => setOpen((o) => !o)}
        style={{
          flexDirection: "row",
          alignItems: "center",
          gap: spacing.sm,
          backgroundColor: colors.card,
          borderWidth: 1.5,
          borderColor: open ? colors.primary : colors.border,
          borderRadius: radius.md,
          paddingVertical: spacing.md,
          paddingHorizontal: spacing.md,
        }}
      >
        <Ionicons name="calendar-outline" size={20} color={colors.primary} />
        <Text style={{ flex: 1, fontSize: font.base, fontWeight: "700", color: colors.foreground }}>
          {fmtWhenSummary(value)}
        </Text>
        <Ionicons name={open ? "chevron-up" : "chevron-down"} size={18} color={colors.muted} />
      </Pressable>

      {open && (
        <View style={{ marginTop: spacing.sm }}>
          <PickerBody value={value} onChange={onChange} />
        </View>
      )}
    </View>
  );
}

function PickerBody({ value, onChange }: { value: Date; onChange: (next: Date) => void }) {
  const t = useT();
  const [view, setView] = useState({ y: value.getFullYear(), m: value.getMonth() });
  const min = useMemo(() => dateOnly(new Date()), []);
  const weekdays = useMemo(() => weekdayLabels(), []);

  // Calendar grid: leading blanks (Mon-first) + the month's days, chunked into weeks.
  const firstWeekday = (new Date(view.y, view.m, 1).getDay() + 6) % 7;
  const daysInMonth = new Date(view.y, view.m + 1, 0).getDate();
  const cells: (number | null)[] = [
    ...Array.from({ length: firstWeekday }, () => null),
    ...Array.from({ length: daysInMonth }, (_, i) => i + 1),
  ];
  while (cells.length % 7 !== 0) cells.push(null);
  const weeks: (number | null)[][] = [];
  for (let i = 0; i < cells.length; i += 7) weeks.push(cells.slice(i, i + 7));

  const commit = (d: Date) => onChange(d);
  const pickDay = (day: number) => {
    const next = new Date(view.y, view.m, day, value.getHours(), value.getMinutes());
    if (dateOnly(next) < min) return;
    commit(next);
  };
  const stepMonth = (delta: number) =>
    setView((v) => {
      const d = new Date(v.y, v.m + delta, 1);
      return { y: d.getFullYear(), m: d.getMonth() };
    });
  const setTime = (h: number, mnt: number) =>
    commit(new Date(value.getFullYear(), value.getMonth(), value.getDate(), h, mnt));
  const stepHour = (d: number) => setTime((value.getHours() + d + 24) % 24, value.getMinutes());
  const stepMinute = (d: number) => setTime(value.getHours(), (value.getMinutes() + d * MINUTE_STEP + 60) % 60);
  const goToday = () => {
    const now = new Date();
    setView({ y: now.getFullYear(), m: now.getMonth() });
    commit(new Date(now.getFullYear(), now.getMonth(), now.getDate(), value.getHours(), value.getMinutes()));
  };

  return (
    <View style={{ gap: spacing.md }}>
      {/* Calendar */}
      <View style={{ backgroundColor: colors.card, borderWidth: 1, borderColor: colors.border, borderRadius: radius.lg, padding: spacing.md }}>
        <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between", marginBottom: spacing.sm }}>
          <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground, textTransform: "capitalize" }}>
            {fmtMonthYear(new Date(view.y, view.m, 1))}
          </Text>
          <View style={{ flexDirection: "row", gap: spacing.sm }}>
            <NavBtn icon="chevron-back" onPress={() => stepMonth(-1)} />
            <NavBtn icon="chevron-forward" onPress={() => stepMonth(1)} />
          </View>
        </View>

        <View style={{ flexDirection: "row", marginBottom: 4 }}>
          {weekdays.map((w, i) => (
            <Text key={i} style={{ flex: 1, textAlign: "center", fontSize: font.xs, color: colors.mutedSoft }}>
              {w}
            </Text>
          ))}
        </View>

        {weeks.map((week, wi) => (
          <View key={wi} style={{ flexDirection: "row" }}>
            {week.map((day, di) => {
              if (day == null) return <View key={di} style={{ flex: 1, aspectRatio: 1 }} />;
              const d = new Date(view.y, view.m, day);
              const disabled = dateOnly(d) < min;
              const isSel = sameDay(d, value);
              const isToday = sameDay(d, new Date());
              return (
                <View key={di} style={{ flex: 1, aspectRatio: 1, padding: 2 }}>
                  <Pressable
                    disabled={disabled}
                    onPress={() => pickDay(day)}
                    style={{
                      flex: 1,
                      alignItems: "center",
                      justifyContent: "center",
                      borderRadius: radius.sm,
                      backgroundColor: isSel ? colors.primary : "transparent",
                      borderWidth: !isSel && isToday ? 1.5 : 0,
                      borderColor: colors.primary,
                    }}
                  >
                    <Text
                      style={{
                        fontSize: font.sm,
                        fontWeight: isSel || isToday ? "700" : "500",
                        color: isSel ? "#fff" : disabled ? colors.borderSoft : isToday ? colors.primary : colors.foreground,
                      }}
                    >
                      {day}
                    </Text>
                  </Pressable>
                </View>
              );
            })}
          </View>
        ))}
      </View>

      {/* Time */}
      <View style={{ backgroundColor: colors.card, borderWidth: 1, borderColor: colors.border, borderRadius: radius.lg, padding: spacing.md, gap: spacing.sm }}>
        <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "space-between" }}>
          <Text style={{ fontSize: font.xs, fontWeight: "600", color: colors.muted, textTransform: "uppercase", letterSpacing: 0.5 }}>
            {t("book.time")}
          </Text>
          <Text style={{ fontSize: font.xxl, fontWeight: "800", color: colors.foreground, letterSpacing: 1 }}>
            {pad(value.getHours())}:{pad(value.getMinutes())}
          </Text>
        </View>

        <View style={{ flexDirection: "row", gap: spacing.sm }}>
          {QUICK_HOURS.map((h) => {
            const active = value.getHours() === h && value.getMinutes() === 0;
            return (
              <Pressable
                key={h}
                onPress={() => setTime(h, 0)}
                style={{
                  flex: 1,
                  alignItems: "center",
                  paddingVertical: 9,
                  borderRadius: radius.sm,
                  backgroundColor: active ? colors.primary : colors.card,
                  borderWidth: active ? 0 : 1,
                  borderColor: colors.border,
                }}
              >
                <Text style={{ fontSize: font.xs, fontWeight: "600", color: active ? "#fff" : colors.foreground }}>
                  {pad(h)}:00
                </Text>
              </Pressable>
            );
          })}
        </View>

        <View style={{ flexDirection: "row", alignItems: "center", justifyContent: "center", gap: spacing.sm, marginTop: 2 }}>
          <NavBtn icon="remove" onPress={() => stepHour(-1)} />
          <Text style={timeNum}>{pad(value.getHours())}</Text>
          <NavBtn icon="add" onPress={() => stepHour(1)} />
          <Text style={{ fontSize: font.lg, fontWeight: "800", color: colors.foreground, marginHorizontal: 2 }}>:</Text>
          <NavBtn icon="remove" onPress={() => stepMinute(-1)} />
          <Text style={timeNum}>{pad(value.getMinutes())}</Text>
          <NavBtn icon="add" onPress={() => stepMinute(1)} />
        </View>
      </View>

      <Pressable onPress={goToday} style={{ alignSelf: "center", paddingVertical: spacing.xs }}>
        <Text style={{ fontSize: font.sm, fontWeight: "700", color: colors.primary }}>{t("book.today")}</Text>
      </Pressable>
    </View>
  );
}

function NavBtn({ icon, onPress }: { icon: keyof typeof Ionicons.glyphMap; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      hitSlop={6}
      style={{
        width: 34,
        height: 32,
        alignItems: "center",
        justifyContent: "center",
        borderRadius: radius.sm,
        borderWidth: 1,
        borderColor: colors.border,
        backgroundColor: colors.card,
      }}
    >
      <Ionicons name={icon} size={18} color={colors.primary} />
    </Pressable>
  );
}

const timeNum = {
  width: 36,
  textAlign: "center" as const,
  fontSize: font.lg,
  fontWeight: "800" as const,
  color: colors.foreground,
};
