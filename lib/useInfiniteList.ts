import { useInfiniteQuery, type QueryKey } from "@tanstack/react-query";
import type { Paginated } from "./types";

type Options = {
  refetchInterval?: number;
  enabled?: boolean;
};

/**
 * Infinite list over our `{ data, meta }` envelope. `fetchPage` is given a
 * 1-based page number; we keep asking for the next page while
 * `meta.current_page < meta.last_page`. Wire it to a FlatList with
 * `onEndReached` + `loadMore()` below.
 */
export function useInfiniteList<T>(
  queryKey: QueryKey,
  fetchPage: (page: number) => Promise<Paginated<T>>,
  options: Options = {},
) {
  const query = useInfiniteQuery({
    queryKey,
    queryFn: ({ pageParam }) => fetchPage(pageParam as number),
    initialPageParam: 1,
    getNextPageParam: (last: Paginated<T>) => {
      const m = last.meta;
      return m && m.current_page < m.last_page ? m.current_page + 1 : undefined;
    },
    ...options,
  });

  // Flattened items across every loaded page.
  const items = query.data?.pages.flatMap((p) => p.data) ?? [];
  // Total from the most recent page's meta (handy for headers/counts).
  const total = query.data?.pages.at(-1)?.meta?.total;

  const loadMore = () => {
    if (query.hasNextPage && !query.isFetchingNextPage) query.fetchNextPage();
  };

  return { query, items, total, loadMore };
}
