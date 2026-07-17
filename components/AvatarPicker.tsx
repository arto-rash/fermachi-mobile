import { Ionicons } from "@expo/vector-icons";
import * as ImagePicker from "expo-image-picker";
import { useState } from "react";
import { ActivityIndicator, Alert, Pressable, View } from "react-native";
import { type AvatarCrop, AvatarCropModal, CroppedCirclePreview } from "@/components/AvatarCropModal";
import { Avatar } from "@/components/ui";
import { useT } from "@/lib/locale";
import { colors } from "@/theme";

/**
 * Tappable circular avatar with a camera badge. Opens the photo library or
 * camera, then a circular crop step (AvatarCropModal), and hands the picked
 * LOCAL uri + crop back via onPick — the caller decides when to upload
 * (immediately on the profile screen; after the account exists during
 * registration). Falls back to initials with no photo.
 */
export function AvatarPicker({
  uri,
  crop,
  name,
  size = 96,
  uploading = false,
  onPick,
}: {
  uri?: string | null;
  /** The pending crop for a not-yet-uploaded local uri, for a true preview. */
  crop?: AvatarCrop | null;
  name?: string | null;
  size?: number;
  uploading?: boolean;
  onPick: (localUri: string, crop?: AvatarCrop) => void;
}) {
  const t = useT();
  const [cropping, setCropping] = useState<{ uri: string; width: number; height: number } | null>(null);

  function toCrop(asset: ImagePicker.ImagePickerAsset) {
    // Zero/absent dimensions (some Android pickers) would break the crop math;
    // fall back to handing the image over uncropped.
    if (asset.width > 0 && asset.height > 0) {
      setCropping({ uri: asset.uri, width: asset.width, height: asset.height });
    } else {
      onPick(asset.uri);
    }
  }

  async function pickFromLibrary() {
    const perm = await ImagePicker.requestMediaLibraryPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.libraryPermission"));
      return;
    }
    // No allowsEditing: the OS editor only offers a square. The circular crop
    // happens in AvatarCropModal instead.
    const result = await ImagePicker.launchImageLibraryAsync({
      mediaTypes: "images",
      quality: 0.8,
    });
    if (!result.canceled && result.assets[0]) toCrop(result.assets[0]);
  }

  async function takePhoto() {
    const perm = await ImagePicker.requestCameraPermissionsAsync();
    if (!perm.granted) {
      Alert.alert(t("imagePicker.permissionNeeded"), t("imagePicker.cameraPermission"));
      return;
    }
    const result = await ImagePicker.launchCameraAsync({ quality: 0.8 });
    if (!result.canceled && result.assets[0]) toCrop(result.assets[0]);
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
  const inner = size - 12;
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
        {uri && crop ? (
          <CroppedCirclePreview uri={uri} crop={crop} size={inner} />
        ) : (
          <Avatar uri={uri ?? undefined} name={name} size={inner} />
        )}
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

      <AvatarCropModal
        asset={cropping}
        onCancel={() => setCropping(null)}
        onConfirm={(c) => {
          const picked = cropping;
          setCropping(null);
          if (picked) onPick(picked.uri, c);
        }}
      />
    </Pressable>
  );
}
