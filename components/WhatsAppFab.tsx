import { Ionicons } from "@expo/vector-icons";
import { useQuery } from "@tanstack/react-query";
import { Linking, Pressable } from "react-native";
import { SettingsApi } from "@/lib/services";


/** WhatsApp brand green. */
const WHATSAPP_GREEN = "#25D366";

/** Digits-only, for wa.me links. */
function digits(v: string): string {
  return v.replace(/[^\d]/g, "");
}

/**
 * WhatsApp contact, as a header action rather than a floating button.
 *
 * It used to float bottom-right on every tab screen, which put a second circular
 * button next to the tab bar's raised "+". Two FABs on one screen is an
 * anti-pattern (a FAB is *the* primary action of a screen), and here they also
 * physically collided. Reaching support is not the primary action of a list of
 * farms; creating something is. So it lives in the header of the screen people
 * land on, and stays listed on the Dəstək screen with the other channels.
 *
 * The number comes from admin-managed site settings; renders nothing if unset.
 */
export function WhatsAppHeaderButton() {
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
      hitSlop={10}
      style={({ pressed }) => ({ marginRight: 18, opacity: pressed ? 0.6 : 1 })}
    >
      <Ionicons name="logo-whatsapp" size={23} color={WHATSAPP_GREEN} />
    </Pressable>
  );
}
