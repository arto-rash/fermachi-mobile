import { Ionicons } from "@expo/vector-icons";
import * as ImagePicker from "expo-image-picker";
import { useState } from "react";
import { ActivityIndicator, Alert, Pressable, Text, View } from "react-native";
import { useT } from "@/lib/locale";
import { UploadApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

/**
 * Optional single product video for a listing. Picks a clip from the library,
 * uploads it (hosted URL), and lets the seller remove it. One video per listing;
 * playback happens on the listing detail screen.
 */
export function VideoField({
  value,
  onChange,
}: {
  value: string | null;
  onChange: (url: string | null) => void;
}) {
  const t = useT();
  const [uploading, setUploading] = useState(false);

  async function pick() {
    const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.libraryPermission"));
      return;
    }
    const result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: "videos",
      quality: 0.7,
      videoMaxDuration: 60,
    });
    if (result.canceled || !result.assets[0]) return;
    setUploading(true);
    try {
      const { url } = await UploadApi.video(result.assets[0].uri);
      onChange(url);
    } catch (e) {
      Alert.alert(t("video.uploadFailed"), e instanceof Error ? e.message : t("common.failed"));
    } finally {
      setUploading(false);
    }
  }

  return (
    <View style={{ gap: spacing.sm }}>
      {value ? (
        <View
          style={{
            flexDirection: "row",
            alignItems: "center",
            gap: spacing.sm,
            backgroundColor: colors.card,
            borderWidth: 1,
            borderColor: colors.border,
            borderRadius: radius.lg,
            paddingVertical: spacing.md,
            paddingHorizontal: spacing.md,
          }}
        >
          <Ionicons name="videocam" size={22} color={colors.primary} />
          <Text style={{ flex: 1, fontSize: font.sm, color: colors.foreground }}>{t("video.attached")}</Text>
          <Pressable onPress={() => onChange(null)} hitSlop={8} accessibilityRole="button" accessibilityLabel={t("video.remove")}>
            <Ionicons name="trash-outline" size={20} color={colors.danger} />
          </Pressable>
        </View>
      ) : (
        <Pressable
          onPress={pick}
          disabled={uploading}
          accessibilityRole="button"
          style={{
            flexDirection: "row",
            alignItems: "center",
            justifyContent: "center",
            gap: spacing.sm,
            borderWidth: 1,
            borderColor: colors.border,
            borderStyle: "dashed",
            borderRadius: radius.lg,
            paddingVertical: spacing.md,
            opacity: uploading ? 0.6 : 1,
          }}
        >
          {uploading ? (
            <ActivityIndicator size="small" color={colors.primary} />
          ) : (
            <Ionicons name="videocam-outline" size={20} color={colors.primary} />
          )}
          <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.primary }}>
            {uploading ? t("video.uploading") : t("video.add")}
          </Text>
        </Pressable>
      )}
      <Text style={{ fontSize: font.xs, color: colors.mutedSoft }}>{t("video.hint")}</Text>
    </View>
  );
}
