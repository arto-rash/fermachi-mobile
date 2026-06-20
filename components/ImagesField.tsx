import { Ionicons } from "@expo/vector-icons";
import { Image } from "expo-image";
import * as ImagePicker from "expo-image-picker";
import { useState } from "react";
import { ActivityIndicator, Alert, Pressable, Text, View } from "react-native";
import { useT } from "@/lib/locale";
import { UploadApi } from "@/lib/services";
import { colors, font, radius, spacing } from "@/theme";

const MAX = 8;

/**
 * Multi-image picker + uploader for a listing. Holds an array of hosted URLs
 * (`value`) and reports changes via `onChange`. Pick several from the library or
 * snap one with the camera; each is uploaded and added to the grid; tap × to
 * remove. The first image is the cover.
 */
export function ImagesField({
  value,
  onChange,
}: {
  value: string[];
  onChange: (urls: string[]) => void;
}) {
  const t = useT();
  const [uploading, setUploading] = useState(false);

  async function addUris(uris: string[]) {
    const slice = uris.slice(0, Math.max(0, MAX - value.length));
    if (!slice.length) return;
    setUploading(true);
    try {
      const urls = await UploadApi.images(slice);
      onChange([...value, ...urls]);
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
      allowsMultipleSelection: true,
      selectionLimit: Math.max(1, MAX - value.length),
      quality: 0.7,
    });
    if (!result.canceled) await addUris(result.assets.map((a) => a.uri));
  }

  async function takePhoto() {
    const perm = await ImagePicker.requestCameraPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.cameraPermission"));
      return;
    }
    const result = await ImagePicker.launchCameraAsync({ allowsEditing: true, quality: 0.7 });
    if (!result.canceled && result.assets[0]) await addUris([result.assets[0].uri]);
  }

  function choose() {
    if (value.length >= MAX) {
      Alert.alert(t("imagePicker.maxReached", { count: MAX }));
      return;
    }
    Alert.alert(t("imagePicker.addPhoto"), undefined, [
      { text: t("imagePicker.chooseFromLibrary"), onPress: pickFromLibrary },
      { text: t("imagePicker.takePhoto"), onPress: takePhoto },
      { text: t("common.cancel"), style: "cancel" },
    ]);
  }

  return (
    <View style={{ gap: spacing.sm }}>
      <View style={{ flexDirection: "row", flexWrap: "wrap", gap: spacing.sm }}>
        {value.map((url, i) => (
          <View
            key={`${url}-${i}`}
            style={{ width: 96, height: 96, borderRadius: radius.md, overflow: "hidden", backgroundColor: colors.borderSoft }}
          >
            <Image source={url} style={{ width: "100%", height: "100%" }} contentFit="cover" />
            {i === 0 && (
              <View style={{ position: "absolute", bottom: 0, left: 0, right: 0, backgroundColor: "rgba(0,0,0,0.5)", paddingVertical: 2 }}>
                <Text style={{ color: "#fff", fontSize: 9, fontWeight: "700", textAlign: "center" }}>{t("imagePicker.cover")}</Text>
              </View>
            )}
            <Pressable
              onPress={() => onChange(value.filter((_, idx) => idx !== i))}
              hitSlop={6}
              style={{ position: "absolute", top: 4, right: 4, backgroundColor: "rgba(0,0,0,0.55)", borderRadius: 11, width: 22, height: 22, alignItems: "center", justifyContent: "center" }}
            >
              <Ionicons name="close" size={14} color="#fff" />
            </Pressable>
          </View>
        ))}
        {value.length < MAX && (
          <Pressable
            onPress={choose}
            disabled={uploading}
            style={{
              width: 96,
              height: 96,
              borderRadius: radius.md,
              borderWidth: 1.5,
              borderColor: colors.border,
              borderStyle: "dashed",
              alignItems: "center",
              justifyContent: "center",
              backgroundColor: colors.borderSoft,
            }}
          >
            {uploading ? (
              <ActivityIndicator color={colors.primary} />
            ) : (
              <>
                <Ionicons name="camera-outline" size={24} color={colors.muted} />
                <Text style={{ fontSize: font.xs, color: colors.muted, marginTop: 2 }}>{t("imagePicker.addPhoto")}</Text>
              </>
            )}
          </Pressable>
        )}
      </View>
      <Text style={{ fontSize: font.xs, color: colors.mutedSoft }}>{t("imagePicker.photosHint", { count: MAX })}</Text>
    </View>
  );
}
