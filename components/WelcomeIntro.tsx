import { StyleSheet, View } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { IntroSlides } from "@/components/IntroSlides";
import { useAuth } from "@/lib/auth";
import { useTour } from "@/lib/tour";
import { colors } from "@/theme";

/**
 * The first-run intro slides, replayed once right after a new account is created
 * (#12). Mounted at the root above the navigator so it covers the home tab the
 * auth gate just landed on; dismissing it lets the coach-mark tour begin. A user
 * who saw the intro on the pre-login onboarding screen this launch skips it
 * (registration passes `showIntro: false` to `beginWelcome`).
 */
export function WelcomeIntro() {
  const { user } = useAuth();
  const { welcomePending, endWelcome } = useTour();

  if (!user || !welcomePending) return null;

  return (
    <View style={[StyleSheet.absoluteFill, { backgroundColor: colors.background, zIndex: 50 }]}>
      <SafeAreaView style={{ flex: 1 }}>
        <IntroSlides onSkip={endWelcome} onFinish={endWelcome} finishLabelKey="tour.welcomeStart" />
      </SafeAreaView>
    </View>
  );
}
