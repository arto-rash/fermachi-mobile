import { QueryClient } from "@tanstack/react-query";
import { ApiError } from "./api";

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30_000,
      retry: (failureCount, error) => {
        // Don't retry auth/permission/validation failures.
        if (error instanceof ApiError && error.status >= 400 && error.status < 500) {
          return false;
        }
        return failureCount < 2;
      },
      refetchOnWindowFocus: false,
    },
  },
});

/** Shared query keys so invalidation stays consistent across screens. */
export const qk = {
  me: ["me"] as const,
  banners: ["banners"] as const,
  categories: (type?: string) => ["categories", type ?? "all"] as const,
  cities: ["cities"] as const,
  category: (id: number) => ["category", id] as const,
  listings: (params: object) => ["listings", params] as const,
  listing: (id: number) => ["listing", id] as const,
  auctions: (params: object) => ["auctions", params] as const,
  auction: (id: number) => ["auction", id] as const,
  auctionBids: (id: number) => ["auction-bids", id] as const,
  myAuctions: (role: string) => ["my-auctions", role] as const,
  auctionEvents: (params: object) => ["auction-events", params] as const,
  auctionEvent: (slug: string) => ["auction-event", slug] as const,
  auctionEventLots: (slug: string, params: object) => ["auction-event-lots", slug, params] as const,
  weather: (at?: object) => ["weather", at ?? "account"] as const,
  farms: ["farms"] as const,
  farm: (id: number) => ["farm", id] as const,
  equipment: ["equipment"] as const,
  equipmentItem: (id: number) => ["equipment", id] as const,
  bookings: (filters: object) => ["bookings", filters] as const,
  booking: (id: number) => ["booking", id] as const,
  openRequests: (params: object) => ["open-requests", params] as const,
  providerListings: ["provider-listings"] as const,
  providerListing: (id: number) => ["provider-listing", id] as const,
  conversations: ["conversations"] as const,
  conversation: (id: number) => ["conversation", id] as const,
  messages: (id: number) => ["messages", id] as const,
  notifications: ["notifications"] as const,
  aiConversations: ["ai-conversations"] as const,
  aiConversation: (id: number) => ["ai-conversation", id] as const,
};
