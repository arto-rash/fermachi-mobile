import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Linking, Pressable } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import { SettingsApi } from "@/lib/services";
import { shadow } from "@/theme";

/** Digits-only, for wa.me links. */
function digits(v: string): string {
  return v.replace(/[^\d]/g, "");
}

/**
 * Floating WhatsApp button, bottom-right above the tab bar. Shows on the main
 * customer tab screens so reaching us over WhatsApp is always one tap away. The
 * number comes from admin-managed site settings (same as the Support screen);
 * hidden entirely if none is set.
 */
export function WhatsAppFab() {
  const insets = useSafeAreaInsets();
  const { data } = useQuery({
    queryKey: ["contact"],
    queryFn: SettingsApi.contact,
    staleTime: 1000 * 60 * 30,
  });

  const number = data?.whatsapp || data?.phone;
  const d = number ? digits(number) : "";
  if (!d) return null;

  return (
    <Pressable
      onPress={() => Linking.openURL(`https://wa.me/${d}`).catch(() => undefined)}
      accessibilityRole="button"
      accessibilityLabel="WhatsApp"
      style={{
        position: "absolute",
        right: 16,
        bottom: insets.bottom + 66,
        width: 52,
        height: 52,
        borderRadius: 26,
        backgroundColor: "#25D366",
        alignItems: "center",
        justifyContent: "center",
        ...shadow.raised,
      }}
    >
      <Ionicons name="logo-whatsapp" size={28} color="#fff" />
    </Pressable>
  );
}
