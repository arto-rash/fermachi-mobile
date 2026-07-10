import { type NativeSyntheticEvent, Platform, type TextInputKeyPressEventData } from "react-native";

/**
 * A TextInput `onKeyPress` handler that sends on Enter (Shift+Enter keeps a
 * newline) — the desktop chat convention the admin support view expects (#27).
 * Web only; returns undefined on native so the on-screen return key stays a
 * newline on phones.
 */
export function enterToSend(submit: () => void) {
  if (Platform.OS !== "web") return undefined;
  return (e: NativeSyntheticEvent<TextInputKeyPressEventData>) => {
    const ne = e.nativeEvent as TextInputKeyPressEventData & { shiftKey?: boolean };
    if (ne.key === "Enter" && !ne.shiftKey) {
      (e as unknown as { preventDefault?: () => void }).preventDefault?.();
      submit();
    }
  };
}
