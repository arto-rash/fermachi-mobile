import { Ionicons } from "@expo/vector-icons";
import { Image } from "expo-image";
import * as ImagePicker from "expo-image-picker";
import { useState } from "react";
import { ActivityIndicator, Alert, Pressable, Text, View } from "react-native";
import { useT } from "@/lib/locale";
import { UploadApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

/**
 * Image picker + uploader for a listing photo.
 *
 * Lets the user pick from the photo library or take a photo, uploads it via
 * `UploadApi.image()` and reports the hosted URL back through `onChange`.
 * `value` is the current `photo_url` (hosted URL) or null. Supports clearing
 * and replacing. Expo-Go compatible (expo-image-picker, no custom native code).
 */
export function ImagePickerField({
  value,
  onChange,
}: {
  value: string | null;
  onChange: (url: string | null) => void;
}) {
  const t = useT();
  const [uploading, setUploading] = useState(false);

  async function upload(uri: string) {
    setUploading(true);
    try {
      const { url } = await UploadApi.image(uri);
      onChange(url);
    } catch (e) {
      Alert.alert(t("imagePicker.uploadFailed"), e instanceof Error ? e.message : t("common.failed"));
    } finally {
      setUploading(false);
    }
  }

  async function pickFromLibrary() {
    const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.libraryPermission"));
      return;
    }
    const result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: "images",
      allowsEditing: true,
      quality: 0.7,
    });
    if (!result.canceled && result.assets[0]) await upload(result.assets[0].uri);
  }

  async function takePhoto() {
    const perm = await ImagePicker.requestCameraPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.cameraPermission"));
      return;
    }
    const result = await ImagePicker.launchCameraAsync({
      allowsEditing: true,
      quality: 0.7,
    });
    if (!result.canceled && result.assets[0]) await upload(result.assets[0].uri);
  }

  function choose() {
    Alert.alert(t("imagePicker.addPhoto"), undefined, [
      { text: t("imagePicker.chooseFromLibrary"), onPress: pickFromLibrary },
      { text: t("imagePicker.takePhoto"), onPress: takePhoto },
      { text: t("common.cancel"), style: "cancel" },
    ]);
  }

  function confirmRemove() {
    Alert.alert(t("imagePicker.removePhoto"), undefined, [
      { text: t("common.cancel"), style: "cancel" },
      { text: t("imagePicker.remove"), style: "destructive", onPress: () => onChange(null) },
    ]);
  }

  if (value) {
    return (
      <View style={{ gap: spacing.sm }}>
        <View style={{ borderRadius: radius.lg, overflow: "hidden", backgroundColor: colors.borderSoft }}>
          <Image source={value} style={{ width: "100%", height: 180 }} contentFit="cover" />
          {uploading && (
            <View
              style={{
                position: "absolute",
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                alignItems: "center",
                justifyContent: "center",
                backgroundColor: "rgba(0,0,0,0.35)",
              }}
            >
              <ActivityIndicator color="#fff" />
            </View>
          )}
        </View>
        <View style={{ flexDirection: "row", gap: spacing.sm }}>
          <Pressable
            onPress={choose}
            disabled={uploading}
            style={{
              flex: 1,
              flexDirection: "row",
              alignItems: "center",
              justifyContent: "center",
              gap: 6,
              borderWidth: 1,
              borderColor: colors.border,
              borderRadius: radius.md,
              paddingVertical: 10,
              backgroundColor: colors.card,
            }}
          >
            <Ionicons name="swap-horizontal" size={16} color={colors.foreground} />
            <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.foreground }}>{t("imagePicker.replace")}</Text>
          </Pressable>
          <Pressable
            onPress={confirmRemove}
            disabled={uploading}
            style={{
              flex: 1,
              flexDirection: "row",
              alignItems: "center",
              justifyContent: "center",
              gap: 6,
              borderWidth: 1,
              borderColor: colors.border,
              borderRadius: radius.md,
              paddingVertical: 10,
              backgroundColor: colors.card,
            }}
          >
            <Ionicons name="trash-outline" size={16} color={colors.danger} />
            <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.danger }}>{t("imagePicker.remove")}</Text>
          </Pressable>
        </View>
      </View>
    );
  }

  return (
    <Pressable
      onPress={choose}
      disabled={uploading}
      style={{
        height: 140,
        borderWidth: 1.5,
        borderColor: colors.border,
        borderStyle: "dashed",
        borderRadius: radius.lg,
        alignItems: "center",
        justifyContent: "center",
        gap: 6,
        backgroundColor: colors.borderSoft,
      }}
    >
      {uploading ? (
        <ActivityIndicator color={colors.primary} />
      ) : (
        <>
          <Ionicons name="camera-outline" size={28} color={colors.muted} />
          <Text style={{ fontSize: font.sm, fontWeight: "600", color: colors.muted }}>{t("imagePicker.addPhoto")}</Text>
          <Text style={{ fontSize: font.xs, color: colors.mutedSoft }}>{t("imagePicker.optionalHint")}</Text>
        </>
      )}
    </Pressable>
  );
}
