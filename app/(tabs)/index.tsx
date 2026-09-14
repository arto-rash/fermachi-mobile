import { Redirect, useRouter } from "expo-router";
import { View } from "react-native";
import { AiBanner } from "@/components/AiBanner";
import { AuctionBanner } from "@/components/AuctionBanner";
import { BannerCarousel } from "@/components/BannerCarousel";
import { WeatherBanner } from "@/components/WeatherBanner";
import { MarketBrowser } from "@/components/MarketBrowser";
import { useAuth } from "@/lib/auth";
import { colors } from "@/theme";

/**
 * Home is the marketplace: FermachiAI on top, then everything for sale.
 * A farmer opens the app to find machinery or to ask a question, so the first
 * screen answers both instead of being a dashboard they scroll past. The
 * services that used to live here are one tap away in the "+" sheet.
 */
export default function HomeScreen() {
  const { hasRole } = useAuth();
  const router = useRouter();

  if (hasRole("admin")) return <Redirect href="/admin" />;

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <MarketBrowser
        headerTop={
          <View style={{ gap: 12 }}>
            <BannerCarousel />
            <AiBanner onPress={() => router.push({ pathname: "/ai", params: { new: "1" } })} />
            <WeatherBanner onPress={() => router.push("/weather")} />
            <AuctionBanner onPress={() => router.push("/auctions")} />
          </View>
        }
      />
    </View>
  );
}
