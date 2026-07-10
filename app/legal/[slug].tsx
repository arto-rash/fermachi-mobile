import { useQuery } from "@tanstack/react-query";
import { Stack, useLocalSearchParams } from "expo-router";
import { View } from "react-native";
import { WebView } from "react-native-webview";
import { ErrorView, LoadingView } from "@/components/ui";
import { useLocale, useT } from "@/lib/locale";
import { LegalApi } from "@/lib/services";
import { colors } from "@/theme";

/**
 * Terms / Privacy shown inside the app (#10): fetches the admin-editable legal
 * doc and renders its HTML body for the current locale in a WebView.
 */
export default function LegalScreen() {
  const { slug } = useLocalSearchParams<{ slug: string }>();
  const { locale } = useLocale();
  const t = useT();
  const q = useQuery({ queryKey: ["legal", slug], queryFn: () => LegalApi.get(slug!), enabled: !!slug });

  const fallbackTitle = slug === "privacy" ? t("legal.privacy") : t("legal.terms");

  if (q.isLoading) {
    return (
      <>
        <Stack.Screen options={{ title: fallbackTitle }} />
        <LoadingView />
      </>
    );
  }
  if (q.isError || !q.data?.length) {
    return (
      <>
        <Stack.Screen options={{ title: fallbackTitle }} />
        <ErrorView message={q.error instanceof Error ? q.error.message : t("common.error")} onRetry={() => q.refetch()} />
      </>
    );
  }

  const doc = q.data.find((d) => d.locale === locale) ?? q.data.find((d) => d.locale === "az") ?? q.data[0];
  const html = `<!DOCTYPE html><html><head>
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1" />
    <style>
      body { font-family: -apple-system, Roboto, system-ui, sans-serif; color: #14211b; padding: 18px 16px 48px; line-height: 1.55; font-size: 16px; -webkit-text-size-adjust: 100%; }
      h1 { font-size: 22px; margin: 0 0 14px; }
      h2 { font-size: 17px; margin: 22px 0 8px; }
      p { margin: 0 0 12px; }
      a { color: ${colors.primary}; }
      ul, ol { padding-left: 20px; }
    </style></head>
    <body><h1>${doc?.title ?? fallbackTitle}</h1>${doc?.body ?? ""}</body></html>`;

  return (
    <View style={{ flex: 1, backgroundColor: "#fff" }}>
      <Stack.Screen options={{ title: doc?.title ?? fallbackTitle }} />
      <WebView originWhitelist={["*"]} source={{ html }} style={{ flex: 1, backgroundColor: "#fff" }} />
    </View>
  );
}
