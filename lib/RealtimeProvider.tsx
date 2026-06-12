import { useQueryClient } from "@tanstack/react-query";
import * as Notifications from "expo-notifications";
import { useRouter } from "expo-router";
import { useEffect } from "react";
import { useAuth } from "./auth";
import { configurePushHandler, registerForPush } from "./push";
import { qk } from "./query";
import { connectRealtime, disconnectRealtime } from "./realtime";

// Foreground push display config — set once at module load.
configurePushHandler();

/**
 * Opens the realtime connection for the signed-in user and keeps the
 * notification + conversation caches live. Mounted once under the auth gate;
 * per-thread message subscriptions live in the conversation screen.
 *
 * No-op (and harmless) until a token exists. If Reverb is unreachable, the
 * app's polling fallback still delivers updates, just slower.
 */
export function RealtimeProvider({ children }: { children: React.ReactNode }) {
  const { token, user } = useAuth();
  const qc = useQueryClient();
  const router = useRouter();

  // Register this device for background push once signed in (no-op in Expo Go).
  useEffect(() => {
    if (token && user) registerForPush();
  }, [token, user]);

  // Tapping a push/system notification deep-links to the right screen.
  useEffect(() => {
    const sub = Notifications.addNotificationResponseReceivedListener((response) => {
      const data = response.notification.request.content.data as {
        type?: string;
        booking_id?: number;
      };
      if (data?.type === "open_request") router.push("/requests");
      else if (data?.booking_id) router.push(`/booking/${data.booking_id}`);
    });
    return () => sub.remove();
  }, [router]);

  useEffect(() => {
    if (!token || !user) {
      disconnectRealtime();
      return;
    }

    const echo = connectRealtime(token);
    const channel = echo.private(`App.Models.User.${user.id}`);

    // A new notification arrived → refresh the bell badge + list.
    channel.listen(".notification.created", () => {
      qc.invalidateQueries({ queryKey: qk.notifications });
    });

    // A message landed in one of my threads → refresh the unread badge and,
    // if that thread is open, its messages.
    channel.listen(".message.sent", (e: { conversation_id?: number }) => {
      qc.invalidateQueries({ queryKey: qk.conversations });
      if (e?.conversation_id) {
        qc.invalidateQueries({ queryKey: qk.messages(e.conversation_id) });
      }
    });

    return () => {
      try {
        echo.leave(`App.Models.User.${user.id}`);
      } catch {
        // ignore
      }
    };
  }, [token, user, qc]);

  return <>{children}</>;
}
