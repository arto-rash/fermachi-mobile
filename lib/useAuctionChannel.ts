import { useQueryClient } from "@tanstack/react-query";
import { useEffect } from "react";
import { qk } from "./query";
import { getRealtime } from "./realtime";
import type { Auction, BidPlacedPayload } from "./types";

/**
 * Live updates for one lot, over the connection the app already holds. The
 * channel is public (guests on the web see the same stream), so this only
 * needs the socket to exist, not a subscription of its own.
 *
 * The cached auction is patched in place rather than refetched, so the price
 * and the clock move the instant a bid lands; the bid list is invalidated
 * because the new row belongs at its top. The screen's poll is the fallback
 * whenever Reverb is unreachable.
 */
export function useAuctionChannel(auctionId: number) {
  const qc = useQueryClient();

  useEffect(() => {
    if (!Number.isFinite(auctionId)) return;
    const echo = getRealtime();
    if (!echo) return;

    const name = `auction.${auctionId}`;
    const channel = echo.channel(name);

    channel.listen(".bid.placed", (e: BidPlacedPayload) => {
      qc.setQueryData(qk.auction(auctionId), (prev: Auction | undefined) =>
        prev
          ? {
              ...prev,
              status: e.status,
              current_price: e.current_price,
              min_next_bid: e.min_next_bid,
              increment: e.increment,
              bid_count: e.bid_count,
              bidder_count: e.bidder_count,
              ends_at: e.ends_at,
              extension_count: e.extension_count,
              is_extended: e.extension_count > 0,
              reserve_met: e.reserve_met,
              leading_alias_no: e.leading_alias_no,
              server_time: e.server_time,
              // Whoever leads now, it is us only if the alias is ours.
              am_leading: prev.my_alias_no != null && prev.my_alias_no === e.leading_alias_no,
            }
          : prev,
      );
      qc.invalidateQueries({ queryKey: qk.auctionBids(auctionId) });
    });

    // The outcome (who won, the order behind it) is server state, so re-read.
    channel.listen(".auction.closed", () => {
      qc.invalidateQueries({ queryKey: qk.auction(auctionId) });
      qc.invalidateQueries({ queryKey: qk.auctionBids(auctionId) });
    });

    return () => {
      try {
        echo.leave(name);
      } catch {
        // ignore teardown errors
      }
    };
  }, [auctionId, qc]);
}
