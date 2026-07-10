import * as ImagePicker from "expo-image-picker";
import { useState } from "react";
import { Alert } from "react-native";
import { useT } from "@/lib/locale";
import { UploadApi } from "@/lib/services";

/**
 * Pick a photo from the library, upload it, and hold the hosted URL so a chat
 * message can attach it (#30). Mirrors the FermachiAI composer flow.
 */
export function useImageAttachment() {
  const t = useT();
  const [attachment, setAttachment] = useState<string | null>(null);
  const [uploading, setUploading] = useState(false);

  async function pick() {
    const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.libraryPermission"));
      return;
    }
    const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: "images", quality: 0.7 });
    if (result.canceled || !result.assets[0]) return;
    setUploading(true);
    try {
      const { url } = await UploadApi.image(result.assets[0].uri);
      setAttachment(url);
    } catch (e) {
      Alert.alert(t("imagePicker.uploadFailed"), e instanceof Error ? e.message : t("common.failed"));
    } finally {
      setUploading(false);
    }
  }

  return { attachment, uploading, pick, clear: () => setAttachment(null) };
}
