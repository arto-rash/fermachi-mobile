import { useRouter } from "expo-router";
import { SafeAreaView } from "react-native-safe-area-context";
import { IntroSlides } from "@/components/IntroSlides";
import { markIntroSeen, useOnboarding } from "@/lib/onboarding";
import { colors } from "@/theme";

export default function Onboarding() {
  const router = useRouter();
  const { complete } = useOnboarding();

  async function finish() {
    markIntroSeen();
    await complete();
    // New users go to sign-up; the register screen links to sign-in for returners.
    router.replace("/(auth)/register");
  }

  return (
    <SafeAreaView style={{ flex: 1, backgroundColor: colors.background }}>
      <IntroSlides onSkip={finish} onFinish={finish} />
    </SafeAreaView>
  );
}
