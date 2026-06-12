import { useLocalSearchParams } from "expo-router";
import { EquipmentForm } from "@/components/EquipmentForm";

export default function EditEquipmentScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  return <EquipmentForm id={Number(id)} />;
}
