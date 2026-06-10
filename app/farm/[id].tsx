import { useQuery } from "@tanstack/react-query";
import { useLocalSearchParams } from "expo-router";
import { FarmForm } from "@/components/FarmForm";
import { ErrorView, LoadingView } from "@/components/ui";
import { useT } from "@/lib/locale";
import { qk } from "@/lib/query";
import { FarmApi } from "@/lib/services";

export default function EditFarmScreen() {
  const t = useT();
  const params = useLocalSearchParams<{ id: string }>();
  const id = Number(params.id);

  const query = useQuery({
    queryKey: qk.farm(id),
    queryFn: () => FarmApi.get(id),
    enabled: Number.isFinite(id),
  });

  if (query.isLoading) return <LoadingView />;
  if (query.isError || !query.data) {
    return <ErrorView message={query.error instanceof Error ? query.error.message : t("common.notFound")} onRetry={() => query.refetch()} />;
  }

  return <FarmForm farm={query.data} />;
}
