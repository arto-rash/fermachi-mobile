import { MarketBrowser } from "@/components/MarketBrowser";

// Kept as a route (deep links and the home service cards still point here with
// ?type=…), but it is no longer in the tab bar: Home is the marketplace now.
export default function DiscoverScreen() {
  return <MarketBrowser />;
}
