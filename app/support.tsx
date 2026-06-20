import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Stack } from "expo-router";
import { SupportChat } from "@/components/SupportChat";
import { ErrorView, LoadingView } from "@/components/ui";
import { useAuth } from "@/lib/auth";
import { useT } from "@/lib/locale";
import { SupportApi } from "@/lib/services";

export default function SupportScreen() {
  const t = useT();
  const qc = useQueryClient();
  const { user } = useAuth();

  const q = useQuery({ queryKey: ["support", "thread"], queryFn: SupportApi.thread, refetchInterval: 20_000 });
  const send = useMutation({
    mutationFn: (body: string) => SupportApi.send(body),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["support", "thread"] }),
  });

  return (
    <>
      <Stack.Screen options={{ title: t("support.title") }} />
      {q.isLoading ? (
        <LoadingView />
      ) : q.isError || !q.data ? (
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      ) : (
        <SupportChat
          messages={q.data.messages ?? []}
          currentUserId={user?.id ?? 0}
          onSend={(b) => send.mutate(b)}
          sending={send.isPending}
          emptyHint={t("support.emptyHint")}
        />
      )}
    </>
  );
}
