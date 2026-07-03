import { Ionicons } from "@expo/vector-icons";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack, useLocalSearchParams, useRouter } from "expo-router";
import { useEffect, useRef } from "react";
import { Alert, FlatList, Pressable, Text, View } from "react-native";
import { Divider, EmptyState, ErrorView, InfiniteFooter, LoadingView } from "@/components/ui";
import { relative } from "@/lib/format";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { AiApi } from "@/lib/services";
import { useInfiniteList } from "@/lib/useInfiniteList";
import type { AiConversation } from "@/lib/types";
import { colors, font, radius, spacing } from "@/theme";

export default function AiListScreen() {
  const router = useRouter();
  const t = useT();
  const qc = useQueryClient();

  const { query, items, loadMore } = useInfiniteList(
    [...qk.aiConversations, "feed"],
    (page) => AiApi.page(page),
  );

  // Total account usage for the unobtrusive progress bar. Failures stay silent
  // (the bar simply hides when there's no numeric percent).
  const usage = useQuery({
    queryKey: qk.aiUsage,
    queryFn: AiApi.usage,
    retry: false,
  });
  const percent = typeof usage.data?.percent === "number" ? usage.data.percent : null;

  const create = useMutation({
    mutationFn: () => AiApi.create(),
    onSuccess: (conv) => {
      qc.invalidateQueries({ queryKey: qk.aiConversations });
      router.push(`/ai/${conv.id}`);
    },
    onError: (e) => Alert.alert(t("common.error"), (e as Error).message),
  });

  // FermachiAI entry points deep-link here with ?new=1: skip the list and drop
  // the user straight into a fresh chat. `replace` keeps back = the previous
  // screen, not this transient list.
  const params = useLocalSearchParams<{ new?: string }>();
  const autoStarted = useRef(false);
  useEffect(() => {
    if (params.new === "1" && !autoStarted.current) {
      autoStarted.current = true;
      AiApi.create()
        .then((conv) => {
          qc.invalidateQueries({ queryKey: qk.aiConversations });
          router.replace(`/ai/${conv.id}`);
        })
        .catch(() => undefined); // fall back to the visible list on failure
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [params.new]);

  const remove = useMutation({
    mutationFn: (id: number) => AiApi.remove(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: qk.aiConversations }),
    onError: (e) => Alert.alert(t("common.error"), (e as Error).message),
  });

  function confirmDelete(conv: AiConversation) {
    Alert.alert(t("ai.delete"), t("ai.deleteConfirm"), [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("common.delete"), style: "destructive", onPress: () => remove.mutate(conv.id) },
    ]);
  }

  const newChatButton = (
    <Pressable
      onPress={() => create.mutate()}
      disabled={create.isPending}
      hitSlop={10}
      style={{ marginRight: 16, flexDirection: "row", alignItems: "center", gap: 5, opacity: create.isPending ? 0.5 : 1 }}
    >
      <Ionicons name="add" size={20} color={colors.primary} />
      <Text style={{ color: colors.primary, fontWeight: "700", fontSize: font.sm }}>{t("ai.newChat")}</Text>
    </Pressable>
  );

  if (query.isLoading) {
    return (
      <>
        <Stack.Screen options={{ title: t("ai.title"), headerRight: () => newChatButton }} />
        <LoadingView />
      </>
    );
  }
  if (query.isError) {
    return (
      <>
        <Stack.Screen options={{ title: t("ai.title"), headerRight: () => newChatButton }} />
        <ErrorView message={(query.error as Error).message} onRetry={() => query.refetch()} />
      </>
    );
  }

  return (
    <>
      <Stack.Screen options={{ title: t("ai.title"), headerRight: () => newChatButton }} />
      {percent != null ? <UsageBar percent={percent} /> : null}
      <FlatList
        data={items}
        keyExtractor={(c) => String(c.id)}
        contentContainerStyle={{ paddingHorizontal: spacing.lg, flexGrow: 1 }}
        ItemSeparatorComponent={Divider}
        onEndReached={loadMore}
        onEndReachedThreshold={0.4}
        ListFooterComponent={<InfiniteFooter loading={query.isFetchingNextPage} />}
        renderItem={({ item }) => (
          <AiConversationRow
            conversation={item}
            onPress={() => router.push(`/ai/${item.id}`)}
            onDelete={() => confirmDelete(item)}
          />
        )}
        ListEmptyComponent={
          <View style={{ height: 460 }}>
            <EmptyState
              icon="sparkles-outline"
              title={t("ai.noChats")}
              message={t("ai.noChatsHint")}
            />
          </View>
        }
      />
    </>
  );
}

/** Thin total-account-usage progress bar shown under the header. */
function UsageBar({ percent }: { percent: number }) {
  const t = useT();
  const clamped = Math.max(0, Math.min(100, percent));
  return (
    <View
      style={{
        paddingHorizontal: spacing.lg,
        paddingTop: spacing.md,
        paddingBottom: spacing.sm,
        gap: spacing.xs,
      }}
    >
      <Text style={{ fontSize: font.xs, color: colors.muted }}>
        {t("ai.usage")} {clamped}%
      </Text>
      <View
        style={{
          height: 6,
          borderRadius: radius.pill,
          backgroundColor: colors.border,
          overflow: "hidden",
        }}
      >
        <View
          style={{
            width: `${clamped}%`,
            height: "100%",
            borderRadius: radius.pill,
            backgroundColor: colors.primary,
          }}
        />
      </View>
    </View>
  );
}

function AiConversationRow({
  conversation,
  onPress,
  onDelete,
}: {
  conversation: AiConversation;
  onPress: () => void;
  onDelete: () => void;
}) {
  const t = useT();
  const title = conversation.title || t("ai.untitled");
  const count = conversation.message_count ?? 0;
  const countLabel = t(count === 1 ? "ai.messageCountOne" : "ai.messageCountMany", { count });
  return (
    <Pressable onPress={onPress} onLongPress={onDelete} delayLongPress={350}>
      <View style={{ flexDirection: "row", alignItems: "center", gap: spacing.md, paddingVertical: spacing.md }}>
        <View
          style={{
            width: 46,
            height: 46,
            borderRadius: radius.md,
            backgroundColor: colors.primarySoft,
            alignItems: "center",
            justifyContent: "center",
          }}
        >
          <Ionicons name="sparkles" size={22} color={colors.primary} />
        </View>
        <View style={{ flex: 1, gap: 2 }}>
          <Text style={{ fontSize: font.base, fontWeight: "700", color: colors.foreground }} numberOfLines={1}>
            {title}
          </Text>
          <Text style={{ fontSize: font.sm, color: colors.muted }} numberOfLines={1}>
            {countLabel}
          </Text>
        </View>
        <Text style={{ fontSize: font.xs, color: colors.muted }}>
          {relative(conversation.last_message_at ?? conversation.created_at)}
        </Text>
        <Pressable onPress={onDelete} hitSlop={10} style={{ paddingLeft: spacing.sm }}>
          <Ionicons name="trash-outline" size={18} color={colors.mutedSoft} />
        </Pressable>
      </View>
    </Pressable>
  );
}
