import { Ionicons } from "@expo/vector-icons";
import { useMemo, useState } from "react";
import { Pressable, Text, View } from "react-native";
import { Field, Muted } from "@/components/ui";
import { categoryName } from "@/lib/format";
import { useT } from "@/lib/locale";
import type { Category } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

/**
 * Category chooser for the taxonomy tree (Gübrə › Kaliumlu › Kalium sulfat).
 *
 * The shape follows what big marketplaces converged on, because farmers
 * already know it from them:
 * - Search first: typing filters EVERY node and shows the full path, so
 *   "kalium" jumps straight to the leaf with zero taps.
 * - Otherwise drill one level at a time - one decision per screen, big rows,
 *   a chevron promising more, and a breadcrumb header to step back.
 * - A branch is itself pickable via the "Hamısı: X" row: a seller of mixed
 *   fertilizers should not be forced to lie with a leaf.
 */
export function CategoryPicker({
  categories,
  selectedId,
  onPick,
}: {
  /** Root categories of the active type, with `children` nested. */
  categories: Category[];
  selectedId: number | null;
  /** Fired with the picked node and its full path (root first). */
  onPick: (category: Category, path: Category[]) => void;
}) {
  const t = useT();
  const [query, setQuery] = useState("");
  // Drill trail, root first. Empty = the root level.
  const [trail, setTrail] = useState<Category[]>([]);

  // Flat index of every node with its path, for search and selection display.
  const allNodes = useMemo(() => {
    const out: { node: Category; path: Category[] }[] = [];
    const walk = (nodes: Category[], path: Category[]) => {
      for (const n of nodes) {
        out.push({ node: n, path: [...path, n] });
        if (n.children?.length) walk(n.children, [...path, n]);
      }
    };
    walk(categories, []);
    return out;
  }, [categories]);

  const q = query.trim().toLowerCase();
  const results = useMemo(() => {
    if (!q) return null;
    return allNodes
      .filter(({ node }) =>
        categoryName(node.name, node.slug).toLowerCase().includes(q) || node.name.toLowerCase().includes(q))
      .slice(0, 12);
  }, [allNodes, q]);

  const level = trail.length ? (trail[trail.length - 1].children ?? []) : categories;
  const current = trail[trail.length - 1] ?? null;

  function pick(node: Category, path: Category[]) {
    setQuery("");
    onPick(node, path);
  }

  return (
    <View style={{ gap: spacing.sm }}>
      <Field
        placeholder={t("newListing.categorySearch")}
        value={query}
        onChangeText={setQuery}
        autoCapitalize="none"
      />

      {results ? (
        // Search mode: full-path rows, tap = done regardless of depth.
        results.length === 0 ? (
          <Muted style={{ textAlign: "center", paddingVertical: spacing.md }}>{t("newListing.categoryNoMatch")}</Muted>
        ) : (
          <View style={{ gap: spacing.xs }}>
            {results.map(({ node, path }) => (
              <Row
                key={node.id}
                active={selectedId === node.id}
                onPress={() => pick(node, path)}
                title={categoryName(node.name, node.slug)}
                subtitle={path.length > 1 ? path.slice(0, -1).map((p) => categoryName(p.name, p.slug)).join(" › ") : undefined}
              />
            ))}
          </View>
        )
      ) : (
        <View style={{ gap: spacing.xs }}>
          {/* Breadcrumb back row while drilled in. */}
          {current && (
            <Pressable
              onPress={() => setTrail((tr) => tr.slice(0, -1))}
              style={{ flexDirection: "row", alignItems: "center", gap: 6, paddingVertical: spacing.sm }}
            >
              <Ionicons name="chevron-back" size={16} color={colors.primary} />
              <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>
                {trail.map((c) => categoryName(c.name, c.slug)).join(" › ")}
              </Text>
            </Pressable>
          )}

          {/* The branch itself, pickable ("Hamısı: Gübrə"). */}
          {current && (
            <Row
              active={selectedId === current.id}
              onPress={() => pick(current, trail)}
              title={t("newListing.categoryAll", { name: categoryName(current.name, current.slug) })}
              emphasized
            />
          )}

          {level.map((c) => {
            const hasKids = !!c.children?.length;
            return (
              <Row
                key={c.id}
                active={selectedId === c.id}
                onPress={() => (hasKids ? setTrail((tr) => [...tr, c]) : pick(c, [...trail, c]))}
                title={categoryName(c.name, c.slug)}
                chevron={hasKids}
              />
            );
          })}
        </View>
      )}
    </View>
  );
}

function Row({
  title,
  subtitle,
  active,
  emphasized = false,
  chevron = false,
  onPress,
}: {
  title: string;
  subtitle?: string;
  active: boolean;
  emphasized?: boolean;
  chevron?: boolean;
  onPress: () => void;
}) {
  return (
    <Pressable
      onPress={onPress}
      style={{
        flexDirection: "row",
        alignItems: "center",
        gap: spacing.sm,
        backgroundColor: active ? colors.primarySoft : colors.card,
        borderWidth: 1.5,
        borderColor: active ? colors.primary : colors.border,
        borderRadius: radius.lg,
        paddingVertical: 13,
        paddingHorizontal: spacing.md,
      }}
    >
      <View style={{ flex: 1, gap: 1 }}>
        <Text
          style={{
            fontSize: font.base,
            fontWeight: emphasized || active ? "700" : "600",
            color: active || emphasized ? colors.primary : colors.foreground,
          }}
          numberOfLines={1}
        >
          {title}
        </Text>
        {subtitle && (
          <Text style={{ fontSize: font.xs, color: colors.muted }} numberOfLines={1}>
            {subtitle}
          </Text>
        )}
      </View>
      {chevron ? (
        <Ionicons name="chevron-forward" size={18} color={colors.muted} />
      ) : active ? (
        <Ionicons name="checkmark-circle" size={20} color={colors.primary} />
      ) : null}
    </Pressable>
  );
}
