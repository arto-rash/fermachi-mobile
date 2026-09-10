import Constants from "expo-constants";
import * as Device from "expo-device";
import { Platform } from "react-native";
import { NotificationApi } from "./services";

/**
 * Background push via Expo Notifications.
 *
 * IMPORTANT: remote push was removed from Expo Go in SDK 53+, and merely
 * *importing* `expo-notifications` there throws at startup. So this module never
 * imports it statically – it lazy-`require`s it only outside Expo Go. In Expo
 * Go every function below is a safe no-op (realtime still works over WebSocket);
 * a development/production build is needed for real background push.
 */

type NotificationsModule = typeof import("expo-notifications");

/** True only in Expo Go, where remote push isn't available. */
export function isExpoGo(): boolean {
  return Constants.executionEnvironment === "storeClient";
}

/** Lazily load expo-notifications, but never in Expo Go (its import throws there). */
function loadNotifications(): NotificationsModule | null {
  if (isExpoGo()) return null;
  // eslint-disable-next-line @typescript-eslint/no-require-imports
  return require("expo-notifications") as NotificationsModule;
}

/** Foreground display: still show a banner while the app is open. */
export function configurePushHandler(): void {
  const Notifications = loadNotifications();
  if (!Notifications) return;
  Notifications.setNotificationHandler({
    handleNotification: async () => ({
      shouldShowBanner: true,
      shouldShowList: true,
      shouldPlaySound: true,
      shouldSetBadge: true,
    }),
  });
}

/**
 * Subscribe to notification taps (deep-link routing). Returns an unsubscribe
 * function; a no-op in Expo Go.
 */
export function addNotificationTapListener(
  onTap: (data: { type?: string; booking_id?: number; auction_id?: number }) => void,
): () => void {
  const Notifications = loadNotifications();
  if (!Notifications) return () => undefined;
  const sub = Notifications.addNotificationResponseReceivedListener((response) => {
    onTap(
      (response.notification.request.content.data ?? {}) as {
        type?: string;
        booking_id?: number;
        auction_id?: number;
      },
    );
  });
  return () => sub.remove();
}

/**
 * Ask permission, fetch the Expo push token, and register it with the backend.
 * Safe to call unconditionally – returns null (no-op) in Expo Go, on a
 * simulator, or if permission is denied.
 */
export async function registerForPush(): Promise<string | null> {
  const Notifications = loadNotifications();
  if (!Notifications || !Device.isDevice) return null;

  try {
    if (Platform.OS === "android") {
      await Notifications.setNotificationChannelAsync("default", {
        name: "Default",
        importance: Notifications.AndroidImportance.HIGH,
        vibrationPattern: [0, 250, 250, 250],
      });
    }

    const existing = await Notifications.getPermissionsAsync();
    let status = existing.status;
    if (status !== "granted") {
      status = (await Notifications.requestPermissionsAsync()).status;
    }
    if (status !== "granted") return null;

    const projectId =
      Constants.expoConfig?.extra?.eas?.projectId ??
      (Constants as { easConfig?: { projectId?: string } }).easConfig?.projectId;

    const { data: token } = await Notifications.getExpoPushTokenAsync(
      projectId ? { projectId } : undefined,
    );

    await NotificationApi.registerDevice(token, Platform.OS as "ios" | "android", Device.deviceName ?? undefined);
    return token;
  } catch {
    // Never let push setup break the app – polling/WebSocket still work.
    return null;
  }
}
