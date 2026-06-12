import Constants from "expo-constants";
import * as Device from "expo-device";
import * as Notifications from "expo-notifications";
import { Platform } from "react-native";
import { NotificationApi } from "./services";

/**
 * Background push via Expo Notifications.
 *
 * IMPORTANT: remote push was removed from Expo Go in SDK 53+. This whole module
 * is a no-op in Expo Go (so it never crashes the demo) and only does real work
 * in a development/production build. See the run notes for how to make a build.
 */

/** True only in Expo Go, where remote push tokens can't be obtained. */
export function isExpoGo(): boolean {
  return Constants.executionEnvironment === "storeClient";
}

/** Foreground display: still show a banner while the app is open. */
export function configurePushHandler(): void {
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
 * Ask permission, fetch the Expo push token, and register it with the backend.
 * Safe to call unconditionally — returns null (no-op) in Expo Go, on a
 * simulator, or if permission is denied.
 */
export async function registerForPush(): Promise<string | null> {
  if (isExpoGo() || !Device.isDevice) return null;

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
    // Never let push setup break the app — polling/WebSocket still work.
    return null;
  }
}
