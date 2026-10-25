/// Every app location, built in one place. Screens navigate with
/// `context.push(Routes.listing(id))` instead of assembling path strings, so a
/// route's shape (and its parameters) can only be got right once. The path
/// patterns these produce are declared in router.dart.
/// [path] with the non-null [query] values; no trailing "?" when none.
String _q(String path, Map<String, String?> query) {
  final q = {for (final e in query.entries) if (e.value != null) e.key: e.value!};
  return q.isEmpty ? path : Uri(path: path, queryParameters: q).toString();
}

abstract final class Routes {
  // Tabs.
  static const home = '/';

  /// Home for an admin (who otherwise lands on the console).
  static const browse = '/?browse=1';
  static const bazar = '/bazar';
  static String bazarShelf(String? type) => _q('/bazar', {'type': type});
  static String bazarSearch(String q) => _q('/bazar', {'q': q.trim().isEmpty ? null : q.trim()});
  static const myListings = '/listings';
  static const bookings = '/bookings';
  static const profile = '/profile';

  // Auth.
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';

  // Marketplace and orders.
  static String listing(int id) => '/listing/$id';
  static String book({int? listingId, String? mode}) => _q('/book', {'listing_id': listingId?.toString(), 'mode': mode});
  static final postRequest = book(mode: 'request');
  static String booking(int id) => '/booking/$id';
  static const requests = '/requests';

  // Selling.
  static String newListing({int? editId, String? mode}) => _q('/listings/new', {'id': editId?.toString(), 'mode': mode});
  static String myListing(int id) => '/listings/$id';

  // Auctions.
  static const auctions = '/auctions';
  static const myAuctions = '/auctions/mine';
  static String auction(int id) => '/auction/$id';
  static String sale(String slug) => '/auctions/sale/${Uri.encodeComponent(slug)}';

  // Farm and equipment.
  static const farms = '/farms';
  static const newFarm = '/farm/new';
  static String farm(int id) => '/farm/$id';
  static const equipment = '/equipment';
  static const newEquipment = '/equipment/new';
  static String equipmentItem(int id) => '/equipment/$id';

  // Messages, AI, support.
  static const messages = '/messages';
  static String conversation(int id) => '/conversation/$id';
  static const aiList = '/ai';
  /// A fresh, empty chat; the conversation is created on the first send.
  static const newAiChat = '/ai/new';
  static String aiChat(int id) => '/ai/$id';
  static const support = '/support';
  static const notifications = '/notifications';

  // Other.
  static const weather = '/weather';
  static const news = '/news';
  static String newsArticle(String slug) => '/news/${Uri.encodeComponent(slug)}';
  static const billing = '/billing';
  static const legalTerms = '/legal/terms';
  static const legalPrivacy = '/legal/privacy';
  static const demoWalkthrough = '/demo-walkthrough';

  // Tractor side: an owner's company and an operator's profile.
  static const ownerSetup = '/tractor/owner';
  static const operatorSetup = '/tractor/operator';
  static const tractorOrder = '/tractor/new';
  /// The order with a work (or a group of works) chosen, from the request form.
  static String tractorOrderFor(int categoryId) => '/tractor/new?work=$categoryId';
  static const tractorNearby = '/tractor/jobs';
  static const tractorInvites = '/tractor/invites';
  static const tractorPlanning = '/tractor/planning';

  // Admin (its own tab shell: inbox, listings, support, lookup, more).
  static const admin = '/admin';
  static const adminListings = '/admin/listings';
  static String adminListing(int id) => '/admin/listings/$id';
  static const adminSupport = '/admin/support';
  static String adminSupportThread(int id) => '/admin/support/$id';
  static String adminLookup({String? tab, bool attention = false}) => _q('/admin/lookup', {'tab': tab, 'attention': attention ? '1' : null});
  static const adminMore = '/admin/more';
  static const adminActivity = '/admin/activity';
  static const adminContact = '/admin/settings/contact';
  static String adminUser(int id) => '/admin/users/$id';
  static const adminApprovals = '/admin/approvals';
  static String adminBooking(int id) => '/admin/bookings/$id';
  static const adminConversations = '/admin/conversations';
  static String adminConversation(int id) => '/admin/conversations/$id';
}
