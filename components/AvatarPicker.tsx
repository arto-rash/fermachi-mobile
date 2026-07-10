import { Ionicons } from "@expo/vector-icons";
import * as ImagePicker from "expo-image-picker";
import { ActivityIndicator, Alert, Pressable, View } from "react-native";
import { Avatar } from "@/components/ui";
import { useT } from "@/lib/locale";
import { colors } from "@/theme";

/**
 * Tappable circular avatar with a camera badge. Opens the photo library or
 * camera (square crop) and hands the picked LOCAL uri back via onPick — the
 * caller decides when to upload (immediately on the profile screen; after the
 * account exists during registration). Falls back to initials with no photo.
 */
export function AvatarPicker({
  uri,
  name,
  size = 96,
  uploading = false,
  onPick,
}: {
  uri?: string | null;
  name?: string | null;
  size?: number;
  uploading?: boolean;
  onPick: (localUri: string) => void;
}) {
  const t = useT();

  async function pickFromLibrary() {
    const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.libraryPermission"));
      return;
    }
    const result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: "images",
      allowsEditing: true,
      aspect: [1, 1],
      quality: 0.7,
    });
    if (!result.canceled && result.assets[0]) onPick(result.assets[0].uri);
  }

  async function takePhoto() {
    const perm = await ImagePicker.requestCameraPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.cameraPermission"));
      return;
    }
    const result = await ImagePicker.launchCameraAsync({
      allowsEditing: true,
      aspect: [1, 1],
      quality: 0.7,
    });
    if (!result.canceled && result.assets[0]) onPick(result.assets[0].uri);
  }

  function choose() {
    if (uploading) return;
    Alert.alert(t("imagePicker.addPhoto"), undefined, [
      { text: t("imagePicker.chooseFromLibrary"), onPress: pickFromLibrary },
      { text: t("imagePicker.takePhoto"), onPress: takePhoto },
      { text: t("common.cancel"), style: "cancel" },
    ]);
  }

  const badge = Math.max(24, Math.round(size * 0.28));
  return (
    <Pressable onPress={choose} style={{ width: size, height: size }}>
      <View
        style={{
          width: size,
          height: size,
          borderRadius: size / 2,
          borderWidth: 3,
          borderColor: colors.primary,
          padding: 3,
          backgroundColor: colors.card,
        }}
      >
        <Avatar uri={uri ?? undefined} name={name} size={size - 12} />
      </View>
      {uploading && (
        <View
          style={{
            position: "absolute",
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            borderRadius: size / 2,
            alignItems: "center",
            justifyContent: "center",
            backgroundColor: "rgba(0,0,0,0.35)",
          }}
        >
          <ActivityIndicator color="#fff" />
        </View>
      )}
      <View
        style={{
          position: "absolute",
          right: 0,
          bottom: 0,
          width: badge,
          height: badge,
          borderRadius: badge / 2,
          backgroundColor: colors.primary,
          alignItems: "center",
          justifyContent: "center",
          borderWidth: 2,
          borderColor: colors.card,
        }}
      >
        <Ionicons name="camera" size={badge * 0.5} color="#fff" />
      </View>
    </Pressable>
  );
}
