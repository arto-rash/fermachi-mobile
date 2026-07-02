import { useQuery } from "@tanstack/react-query";
import { qk } from "@/lib/query";
import { MessagingApi, NotificationApi } from "@/lib/services";

// Realtime (Reverb/Echo) pushes updates instantly; this poll is just a fallback
// for when the WebSocket is down, so it can be slow.
export const BADGE_POLL_MS = 25_000;

/** Total unread chat messages across all conversations (badge count). */
export function useUnreadMessages(): number {
  const { data } = useQuery({
    queryKey: qk.conversations,
    queryFn: MessagingApi.conversations,
    refetchInterval: BADGE_POLL_MS,
  });
  return (data ?? []).reduce((sum, c) => sum + (c.unread_count ?? 0), 0);
}

/** Unread notification count (badge count). */
export function useUnreadNotifications(): number {
  const { data } = useQuery({
    queryKey: qk.notifications,
    queryFn: () => NotificationApi.list(),
    refetchInterval: BADGE_POLL_MS,
  });
  return data?.unread_count ?? 0;
}
