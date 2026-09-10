import { useQueryClient } from "@tanstack/react-query";
import { useRouter } from "expo-router";
import { useEffect } from "react";
import { useAuth } from "./auth";
import { useLocale } from "./locale";
import { addNotificationTapListener, configurePushHandler, registerForPush } from "./push";
import { qk } from "./query";
import { connectRealtime, disconnectRealtime } from "./realtime";
import { AuthApi } from "./services";

// Foreground push display config – set once at module load.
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
  const { locale } = useLocale();
  const qc = useQueryClient();
  const router = useRouter();

  // Register this device for background push once signed in (no-op in Expo Go).
  useEffect(() => {
    if (token && user) registerForPush();
  }, [token, user]);

  // Keep the server's stored locale in sync with the app language, so
  // notifications + push arrive in the language the user actually uses.
  useEffect(() => {
    if (token && user && user.locale !== locale) {
      AuthApi.updateProfile({ locale }).catch(() => undefined);
    }
  }, [token, user, locale]);

  // Tapping a push/system notification deep-links to the right screen.
  // No-op in Expo Go (expo-notifications isn't loaded there).
  useEffect(() => {
    return addNotificationTapListener((data) => {
      if (data?.type === "open_request") router.push("/requests");
      else if (data?.booking_id) router.push(`/booking/${data.booking_id}`);
      else if (data?.auction_id) router.push(`/auction/${data.auction_id}`);
    });
  }, [router]);

  useEffect(() => {
    if (!token || !user) {
      disconnectRealtime();
      return;
    }

    const echo = connectRealtime(token);
    const channel = echo.private(`App.Models.User.${user.id}`);

    // A new notification arrived → refresh the bell badge + list. Support replies
    // ride on notifications, so refresh the support caches too — that turns the
    // support chat from a ~15s poll into an instant update (#28). Cheap: only the
    // mounted support query actually refetches.
    channel.listen(".notification.created", () => {
      qc.invalidateQueries({ queryKey: qk.notifications });
      qc.invalidateQueries({ queryKey: ["support"] });
      qc.invalidateQueries({ queryKey: ["admin", "support"] });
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
