import 'dart:convert';

/// Shared query keys (the RN `qk`), so invalidation stays consistent.
/// Param maps are encoded canonically (sorted keys) so equal filters share a
/// cache entry.
abstract final class Qk {
  static String _p(Map<String, Object?> m) {
    final keys = m.keys.where((k) => m[k] != null).toList()..sort();
    return jsonEncode({for (final k in keys) k: m[k]});
  }

  static const me = ['me'];
  static const banners = ['banners'];
  static List<Object?> categories([String? type]) => ['categories', type ?? 'all'];
  static const cities = ['cities'];
  static List<Object?> category(int id) => ['category', id];
  static List<Object?> listings(Map<String, Object?> params) => ['listings', _p(params)];
  static List<Object?> listing(int id) => ['listing', id];
  static List<Object?> auctions(Map<String, Object?> params) => ['auctions', _p(params)];
  static List<Object?> auction(int id) => ['auction', id];
  static List<Object?> auctionBids(int id) => ['auction-bids', id];
  static List<Object?> myAuctions(String role) => ['my-auctions', role];
  static List<Object?> auctionEvents(Map<String, Object?> params) => ['auction-events', _p(params)];
  static List<Object?> auctionEvent(String slug) => ['auction-event', slug];
  static List<Object?> auctionEventLots(String slug, Map<String, Object?> params) => ['auction-event-lots', slug, _p(params)];
  static List<Object?> weather([Map<String, Object?>? at]) => ['weather', at == null ? 'account' : _p(at)];
  static const farms = ['farms'];
  static List<Object?> farm(int id) => ['farm', id];
  static const equipment = ['equipment'];
  static const crew = ['crew'];
  static List<Object?> equipmentItem(int id) => ['equipment', id];
  static List<Object?> bookings(Map<String, Object?> filters) => ['bookings', _p(filters)];
  static List<Object?> booking(int id) => ['booking', id];
  static List<Object?> openRequests(Map<String, Object?> params) => ['open-requests', _p(params)];
  static const providerListings = ['provider-listings'];
  static List<Object?> providerListing(int id) => ['provider-listing', id];
  static const conversations = ['conversations'];
  static const news = ['news'];
  static List<Object?> conversation(int id) => ['conversation', id];
  static List<Object?> messages(int id) => ['messages', id];
  static const notifications = ['notifications'];
  static const aiConversations = ['ai-conversations'];
  static List<Object?> aiConversation(int id) => ['ai-conversation', id];
  static const contact = ['contact'];
  static const support = ['support'];
}
