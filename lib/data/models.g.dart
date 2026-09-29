// GENERATED from mobile/lib/types.ts by tool/gen_models.cjs. Do not edit by hand.
// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars

import 'json.dart';

class User {
  const User({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.avatarUrl,
    required this.roles,
    this.country,
    this.region,
    this.locale,
    this.homeLat,
    this.homeLng,
    required this.ratingAvg,
    this.ratingCount,
    this.isActive,
    this.phoneVerified,
    this.simaVerified,
    this.simaName,
    this.isFarmer,
    this.isSeller,
    this.canSellGoods,
    this.sellerProfile,
    this.aiPremiumActive,
    this.aiFreeRemaining,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final String name;
  /// Optional contact detail since the phone-first switch; often null.
  final String? email;
  /// E.164. The sign-in identity. Null only on a closed/anonymized account.
  final String? phone;
  final String? avatarUrl;
  final List<String> roles;
  final String? country;
  final String? region;
  /// App language synced from the client; drives notification/push language.
  final String? locale;
  final double? homeLat;
  final double? homeLng;
  final double ratingAvg;
  final int? ratingCount;
  final bool? isActive;
  /// Whether the member has proven their phone by SMS. Gates ordering/selling.
  final bool? phoneVerified;
  /// Identity proven with SIMA; required to bid at auction.
  final bool? simaVerified;
  final String? simaName;
  /// How the member self-identified at signup (fermer / təchizatçı).
  final bool? isFarmer;
  final bool? isSeller;
  /// True once they may publish a Goods listing (a VÖEN on the seller profile).
  final bool? canSellGoods;
  /// The supplier business identity, present when eager-loaded (e.g. /me).
  final SellerProfile? sellerProfile;
  /// FermachiAI subscription state (only present for the current user, on /me).
  final bool? aiPremiumActive;
  /// Free FermachiAI messages left this month (self only).
  final int? aiFreeRemaining;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        email: j['email'] == null ? null : J.str(j['email']),
        phone: j['phone'] == null ? null : J.str(j['phone']),
        avatarUrl: j['avatar_url'] == null ? null : J.str(j['avatar_url']),
        roles: J.list(j['roles'], (x) => J.str(x)),
        country: j['country'] == null ? null : J.str(j['country']),
        region: j['region'] == null ? null : J.str(j['region']),
        locale: j['locale'] == null ? null : J.str(j['locale']),
        homeLat: j['home_lat'] == null ? null : J.dbl(j['home_lat']),
        homeLng: j['home_lng'] == null ? null : J.dbl(j['home_lng']),
        ratingAvg: J.dbl(j['rating_avg']),
        ratingCount: j['rating_count'] == null ? null : J.int_(j['rating_count']),
        isActive: j['is_active'] == null ? null : J.boolean(j['is_active']),
        phoneVerified: j['phone_verified'] == null ? null : J.boolean(j['phone_verified']),
        simaVerified: j['sima_verified'] == null ? null : J.boolean(j['sima_verified']),
        simaName: j['sima_name'] == null ? null : J.str(j['sima_name']),
        isFarmer: j['is_farmer'] == null ? null : J.boolean(j['is_farmer']),
        isSeller: j['is_seller'] == null ? null : J.boolean(j['is_seller']),
        canSellGoods: j['can_sell_goods'] == null ? null : J.boolean(j['can_sell_goods']),
        sellerProfile: j['seller_profile'] == null ? null : SellerProfile.fromJson(J.map(j['seller_profile'])),
        aiPremiumActive: j['ai_premium_active'] == null ? null : J.boolean(j['ai_premium_active']),
        aiFreeRemaining: j['ai_free_remaining'] == null ? null : J.int_(j['ai_free_remaining']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class SellerProfile {
  const SellerProfile({
    required this.businessName,
    this.voen,
    required this.hasVoen,
    required this.categories,
    this.raw = const {},
  });

  final String businessName;
  final String? voen;
  final bool hasVoen;
  /// Top-level Goods categories they sell in.
  final List<SellerProfileCategories> categories;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory SellerProfile.fromJson(Map<String, dynamic> j) => SellerProfile(
        businessName: J.str(j['business_name']),
        voen: j['voen'] == null ? null : J.str(j['voen']),
        hasVoen: J.boolean(j['has_voen']),
        categories: J.list(j['categories'], (x) => SellerProfileCategories.fromJson(J.map(x))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class ListingContact {
  const ListingContact({
    this.seller,
    required this.phones,
    this.email,
    this.website,
    this.address,
    required this.deliveryCities,
    this.raw = const {},
  });

  final String? seller;
  final List<ListingContactPhones> phones;
  final String? email;
  final String? website;
  final String? address;
  final List<String> deliveryCities;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory ListingContact.fromJson(Map<String, dynamic> j) => ListingContact(
        seller: j['seller'] == null ? null : J.str(j['seller']),
        phones: J.list(j['phones'], (x) => ListingContactPhones.fromJson(J.map(x))),
        email: j['email'] == null ? null : J.str(j['email']),
        website: j['website'] == null ? null : J.str(j['website']),
        address: j['address'] == null ? null : J.str(j['address']),
        deliveryCities: J.list(j['delivery_cities'], (x) => J.str(x)),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Category {
  const Category({
    required this.id,
    this.parentId,
    required this.type,
    required this.name,
    required this.slug,
    this.defaultPriceUnit,
    this.icon,
    this.description,
    required this.isActive,
    this.children,
    this.raw = const {},
  });

  final int id;
  final int? parentId;
  final String type;
  final String name;
  final String slug;
  final String? defaultPriceUnit;
  final String? icon;
  final String? description;
  final bool isActive;
  /// Nested subtree (three levels max); present on the categories index.
  final List<Category>? children;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: J.int_(j['id']),
        parentId: j['parent_id'] == null ? null : J.int_(j['parent_id']),
        type: J.str(j['type']),
        name: J.str(j['name']),
        slug: J.str(j['slug']),
        defaultPriceUnit: j['default_price_unit'] == null ? null : J.str(j['default_price_unit']),
        icon: j['icon'] == null ? null : J.str(j['icon']),
        description: j['description'] == null ? null : J.str(j['description']),
        isActive: J.boolean(j['is_active']),
        children: j['children'] == null ? null : J.list(j['children'], (x) => Category.fromJson(J.map(x))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class CategoryPathNode {
  const CategoryPathNode({
    required this.id,
    required this.name,
    required this.slug,
    this.raw = const {},
  });

  final int id;
  final String name;
  final String slug;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory CategoryPathNode.fromJson(Map<String, dynamic> j) => CategoryPathNode(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        slug: J.str(j['slug']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    this.serialNumber,
    this.categoryId,
    this.typeOther,
    required this.typeSlug,
    required this.typeName,
    this.category,
    required this.functions,
    required this.functionIds,
    required this.trackingStatus,
    this.lastLat,
    this.lastLng,
    this.lastLocationAt,
    required this.isActive,
    this.notes,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final String name;
  final String? serialNumber;
  final int? categoryId;
  final String? typeOther;
  /// Slug of the equipment type category, or "other".
  final String typeSlug;
  /// Display name of the type (category name, or the free-text "Other" label).
  final String typeName;
  final Category? category;
  final List<Category> functions;
  final List<int> functionIds;
  final String trackingStatus;
  final double? lastLat;
  final double? lastLng;
  final String? lastLocationAt;
  final bool isActive;
  final String? notes;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Equipment.fromJson(Map<String, dynamic> j) => Equipment(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        serialNumber: j['serial_number'] == null ? null : J.str(j['serial_number']),
        categoryId: j['category_id'] == null ? null : J.int_(j['category_id']),
        typeOther: j['type_other'] == null ? null : J.str(j['type_other']),
        typeSlug: J.str(j['type_slug']),
        typeName: J.str(j['type_name']),
        category: j['category'] == null ? null : Category.fromJson(J.map(j['category'])),
        functions: J.list(j['functions'], (x) => Category.fromJson(J.map(x))),
        functionIds: J.list(j['function_ids'], (x) => J.int_(x)),
        trackingStatus: J.str(j['tracking_status']),
        lastLat: j['last_lat'] == null ? null : J.dbl(j['last_lat']),
        lastLng: j['last_lng'] == null ? null : J.dbl(j['last_lng']),
        lastLocationAt: j['last_location_at'] == null ? null : J.str(j['last_location_at']),
        isActive: J.boolean(j['is_active']),
        notes: j['notes'] == null ? null : J.str(j['notes']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class GeoJsonPolygon {
  const GeoJsonPolygon({
    required this.type,
    required this.coordinates,
    this.raw = const {},
  });

  final String type;
  final List<List<List<double>>> coordinates;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory GeoJsonPolygon.fromJson(Map<String, dynamic> j) => GeoJsonPolygon(
        type: J.str(j['type']),
        coordinates: J.list(j['coordinates'], (x) => J.list(x, (x) => J.list(x, (x) => J.dbl(x)))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Farm {
  const Farm({
    required this.id,
    required this.name,
    this.address,
    this.region,
    this.country,
    required this.latitude,
    required this.longitude,
    this.sizeHectares,
    this.primaryCrop,
    this.soilType,
    this.notes,
    this.boundary,
    this.sectors,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final String name;
  final String? address;
  final String? region;
  final String? country;
  final double latitude;
  final double longitude;
  final double? sizeHectares;
  final String? primaryCrop;
  final String? soilType;
  final String? notes;
  final GeoJsonPolygon? boundary;
  final List<Sector>? sectors;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Farm.fromJson(Map<String, dynamic> j) => Farm(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        address: j['address'] == null ? null : J.str(j['address']),
        region: j['region'] == null ? null : J.str(j['region']),
        country: j['country'] == null ? null : J.str(j['country']),
        latitude: J.dbl(j['latitude']),
        longitude: J.dbl(j['longitude']),
        sizeHectares: j['size_hectares'] == null ? null : J.dbl(j['size_hectares']),
        primaryCrop: j['primary_crop'] == null ? null : J.str(j['primary_crop']),
        soilType: j['soil_type'] == null ? null : J.str(j['soil_type']),
        notes: j['notes'] == null ? null : J.str(j['notes']),
        boundary: j['boundary'] == null ? null : GeoJsonPolygon.fromJson(J.map(j['boundary'])),
        sectors: j['sectors'] == null ? null : J.list(j['sectors'], (x) => Sector.fromJson(J.map(x))),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Sector {
  const Sector({
    required this.id,
    required this.slug,
    required this.name,
    this.icon,
    this.raw = const {},
  });

  final int id;
  final String slug;
  final String name;
  final String? icon;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Sector.fromJson(Map<String, dynamic> j) => Sector(
        id: J.int_(j['id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        icon: j['icon'] == null ? null : J.str(j['icon']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Listing {
  const Listing({
    required this.id,
    required this.type,
    required this.categoryId,
    this.category,
    this.categoryPath,
    required this.title,
    this.description,
    required this.status,
    this.price,
    this.priceUnit,
    required this.currency,
    this.unit,
    this.quantityAvailable,
    required this.location,
    this.distanceKm,
    required this.attributes,
    required this.ratingAvg,
    required this.ratingCount,
    this.photoUrl,
    required this.photos,
    this.videoUrl,
    this.approvalStatus,
    this.approvedAt,
    this.rejectionReason,
    this.isPremium,
    this.premiumUntil,
    this.saleMode,
    this.lotGrade,
    this.auction,
    this.source,
    this.isExternal,
    this.externalUrl,
    this.externalStoreName,
    this.provider,
    this.raw = const {},
  });

  final int id;
  final String type;
  final int categoryId;
  final Category? category;
  /// Breadcrumb root -> leaf, e.g. Gübrə › Kaliumlu gübrələr › Kalium sulfat.
  final List<CategoryPathNode>? categoryPath;
  final String title;
  final String? description;
  final String status;
  final double? price;
  final String? priceUnit;
  final String currency;
  final String? unit;
  final double? quantityAvailable;
  final ListingLocation location;
  final double? distanceKm;
  final Map<String, dynamic> attributes;
  final double ratingAvg;
  final int ratingCount;
  final String? photoUrl;
  /// All listing images (falls back to [photo_url] from older data).
  final List<String> photos;
  /// Optional short product video (hosted URL), one per listing.
  final String? videoUrl;
  /// Moderation state: hidden from public discovery until "approved".
  final String? approvalStatus;
  final String? approvedAt;
  final String? rejectionReason;
  /// Paid promotion: true while the promotion window is active (floats to top).
  final bool? isPremium;
  /// ISO timestamp the premium promotion runs until, or null when not promoted.
  final String? premiumUntil;
  /// fixed (default) or auction. Auction lots live under the Hərrac screens.
  final String? saleMode;
  /// reparable | parts | scrap, on an auction lot.
  final String? lotGrade;
  /// The lot's current auction run, when the endpoint eager-loads it.
  final AuctionSummary? auction;
  /// Where the listing came from. Our own members post "fermachi" listings.
  final String? source;
  /// Imported from a partner catalogue. Renders as a normal card but cannot be
  /// ordered: the detail screen reveals the seller's contact details instead,
  /// and the server rejects any booking against it.
  final bool? isExternal;
  /// The partner's product page. Null for sources that do not link out.
  final String? externalUrl;
  /// The partner shop's name, shown where a provider name normally goes.
  final String? externalStoreName;
  /// Null on imported listings: no Fermachi member stands behind them.
  final User? provider;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
        id: J.int_(j['id']),
        type: J.str(j['type']),
        categoryId: J.int_(j['category_id']),
        category: j['category'] == null ? null : Category.fromJson(J.map(j['category'])),
        categoryPath: j['category_path'] == null ? null : J.list(j['category_path'], (x) => CategoryPathNode.fromJson(J.map(x))),
        title: J.str(j['title']),
        description: j['description'] == null ? null : J.str(j['description']),
        status: J.str(j['status']),
        price: j['price'] == null ? null : J.dbl(j['price']),
        priceUnit: j['price_unit'] == null ? null : J.str(j['price_unit']),
        currency: J.str(j['currency']),
        unit: j['unit'] == null ? null : J.str(j['unit']),
        quantityAvailable: j['quantity_available'] == null ? null : J.dbl(j['quantity_available']),
        location: ListingLocation.fromJson(J.map(j['location'])),
        distanceKm: j['distance_km'] == null ? null : J.dbl(j['distance_km']),
        attributes: J.map(j['attributes']),
        ratingAvg: J.dbl(j['rating_avg']),
        ratingCount: J.int_(j['rating_count']),
        photoUrl: j['photo_url'] == null ? null : J.str(j['photo_url']),
        photos: J.list(j['photos'], (x) => J.str(x)),
        videoUrl: j['video_url'] == null ? null : J.str(j['video_url']),
        approvalStatus: j['approval_status'] == null ? null : J.str(j['approval_status']),
        approvedAt: j['approved_at'] == null ? null : J.str(j['approved_at']),
        rejectionReason: j['rejection_reason'] == null ? null : J.str(j['rejection_reason']),
        isPremium: j['is_premium'] == null ? null : J.boolean(j['is_premium']),
        premiumUntil: j['premium_until'] == null ? null : J.str(j['premium_until']),
        saleMode: j['sale_mode'] == null ? null : J.str(j['sale_mode']),
        lotGrade: j['lot_grade'] == null ? null : J.str(j['lot_grade']),
        auction: j['auction'] == null ? null : AuctionSummary.fromJson(J.map(j['auction'])),
        source: j['source'] == null ? null : J.str(j['source']),
        isExternal: j['is_external'] == null ? null : J.boolean(j['is_external']),
        externalUrl: j['external_url'] == null ? null : J.str(j['external_url']),
        externalStoreName: j['external_store_name'] == null ? null : J.str(j['external_store_name']),
        provider: j['provider'] == null ? null : User.fromJson(J.map(j['provider'])),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AuctionEvent {
  const AuctionEvent({
    required this.id,
    required this.slug,
    required this.title,
    this.description,
    this.location,
    this.lat,
    this.lng,
    this.photoUrl,
    required this.status,
    this.startsAt,
    this.endsAt,
    required this.secondsUntilStart,
    required this.secondsUntilEnd,
    required this.lotIntervalSeconds,
    this.inspectionNote,
    this.lotCount,
    this.lots,
    required this.serverTime,
    this.raw = const {},
  });

  final int id;
  final String slug;
  final String title;
  final String? description;
  final String? location;
  final double? lat;
  final double? lng;
  final String? photoUrl;
  final String status;
  final String? startsAt;
  final String? endsAt;
  final int secondsUntilStart;
  final int secondsUntilEnd;
  final int lotIntervalSeconds;
  final String? inspectionNote;
  final int? lotCount;
  final List<Auction>? lots;
  final String serverTime;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AuctionEvent.fromJson(Map<String, dynamic> j) => AuctionEvent(
        id: J.int_(j['id']),
        slug: J.str(j['slug']),
        title: J.str(j['title']),
        description: j['description'] == null ? null : J.str(j['description']),
        location: j['location'] == null ? null : J.str(j['location']),
        lat: j['lat'] == null ? null : J.dbl(j['lat']),
        lng: j['lng'] == null ? null : J.dbl(j['lng']),
        photoUrl: j['photo_url'] == null ? null : J.str(j['photo_url']),
        status: J.str(j['status']),
        startsAt: j['starts_at'] == null ? null : J.str(j['starts_at']),
        endsAt: j['ends_at'] == null ? null : J.str(j['ends_at']),
        secondsUntilStart: J.int_(j['seconds_until_start']),
        secondsUntilEnd: J.int_(j['seconds_until_end']),
        lotIntervalSeconds: J.int_(j['lot_interval_seconds']),
        inspectionNote: j['inspection_note'] == null ? null : J.str(j['inspection_note']),
        lotCount: j['lot_count'] == null ? null : J.int_(j['lot_count']),
        lots: j['lots'] == null ? null : J.list(j['lots'], (x) => Auction.fromJson(J.map(x))),
        serverTime: J.str(j['server_time']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AuctionSummary {
  const AuctionSummary({
    required this.id,
    required this.status,
    required this.startingPrice,
    this.currentPrice,
    required this.minNextBid,
    this.buyNowPrice,
    required this.canBuyNow,
    required this.bidCount,
    this.endsAt,
    this.reserveMet,
    required this.hasReserve,
    required this.durationDays,
    this.scheduledStartAt,
    this.reservePrice,
    this.raw = const {},
  });

  final int id;
  final String status;
  final double startingPrice;
  final double? currentPrice;
  final double minNextBid;
  final double? buyNowPrice;
  final bool canBuyNow;
  final int bidCount;
  final String? endsAt;
  final bool? reserveMet;
  final bool hasReserve;
  final int durationDays;
  final String? scheduledStartAt;
  /// Only the seller and admins receive the reserve itself.
  final double? reservePrice;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AuctionSummary.fromJson(Map<String, dynamic> j) => AuctionSummary(
        id: J.int_(j['id']),
        status: J.str(j['status']),
        startingPrice: J.dbl(j['starting_price']),
        currentPrice: j['current_price'] == null ? null : J.dbl(j['current_price']),
        minNextBid: J.dbl(j['min_next_bid']),
        buyNowPrice: j['buy_now_price'] == null ? null : J.dbl(j['buy_now_price']),
        canBuyNow: J.boolean(j['can_buy_now']),
        bidCount: J.int_(j['bid_count']),
        endsAt: j['ends_at'] == null ? null : J.str(j['ends_at']),
        reserveMet: j['reserve_met'] == null ? null : J.boolean(j['reserve_met']),
        hasReserve: J.boolean(j['has_reserve']),
        durationDays: J.int_(j['duration_days']),
        scheduledStartAt: j['scheduled_start_at'] == null ? null : J.str(j['scheduled_start_at']),
        reservePrice: j['reserve_price'] == null ? null : J.dbl(j['reserve_price']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AuctionBid {
  const AuctionBid({
    required this.id,
    required this.aliasNo,
    required this.amount,
    required this.kind,
    required this.createdAt,
    required this.isMe,
    this.raw = const {},
  });

  final int id;
  final int aliasNo;
  final double amount;
  final String kind;
  final String createdAt;
  final bool isMe;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AuctionBid.fromJson(Map<String, dynamic> j) => AuctionBid(
        id: J.int_(j['id']),
        aliasNo: J.int_(j['alias_no']),
        amount: J.dbl(j['amount']),
        kind: J.str(j['kind']),
        createdAt: J.str(j['created_at']),
        isMe: J.boolean(j['is_me']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Auction {
  const Auction({
    required this.id,
    required this.status,
    required this.currency,
    required this.listingId,
    this.listing,
    required this.sellerId,
    this.eventId,
    this.event,
    this.lotNumber,
    required this.startingPrice,
    this.currentPrice,
    required this.minNextBid,
    required this.increment,
    required this.bidCount,
    required this.bidderCount,
    this.buyNowPrice,
    required this.canBuyNow,
    this.boughtNowAt,
    required this.hasReserve,
    this.reserveMet,
    this.durationDays,
    this.scheduledStartAt,
    this.startsAt,
    this.endsAt,
    this.originalEndsAt,
    required this.extensionCount,
    required this.isExtended,
    required this.secondsLeft,
    this.closedAt,
    this.reserveDecisionDueAt,
    this.paymentDueAt,
    this.leadingAliasNo,
    this.winnerAliasNo,
    this.hammerPrice,
    this.watchersCount,
    required this.serverTime,
    this.myAliasNo,
    this.myMaxBid,
    this.amLeading,
    this.iWon,
    this.isWatching,
    this.isSeller,
    this.canBid,
    this.needsSima,
    this.canBuyNowNow,
    this.canCancel,
    this.canAcceptReserve,
    this.canRelist,
    this.reservePrice,
    this.runNo,
    this.runsUsed,
    this.runsAllowed,
    this.order,
    this.raw = const {},
  });

  final int id;
  final String status;
  final String currency;
  final int listingId;
  final Listing? listing;
  final int sellerId;
  /// The sale this lot belongs to, and its turn in the closing order.
  final int? eventId;
  final AuctionEvent? event;
  final int? lotNumber;
  final double startingPrice;
  final double? currentPrice;
  final double minNextBid;
  final double increment;
  final int bidCount;
  final int bidderCount;
  /// Take it outright instead of waiting; `can_buy_now` says if it is still on.
  final double? buyNowPrice;
  final bool canBuyNow;
  final String? boughtNowAt;
  final bool hasReserve;
  final bool? reserveMet;
  final int? durationDays;
  final String? scheduledStartAt;
  final String? startsAt;
  final String? endsAt;
  final String? originalEndsAt;
  final int extensionCount;
  final bool isExtended;
  final int secondsLeft;
  final String? closedAt;
  final String? reserveDecisionDueAt;
  final String? paymentDueAt;
  final int? leadingAliasNo;
  final int? winnerAliasNo;
  final double? hammerPrice;
  final int? watchersCount;
  /// The API's clock at response time; the countdown corrects against it.
  final String serverTime;
  final int? myAliasNo;
  final double? myMaxBid;
  final bool? amLeading;
  final bool? iWon;
  final bool? isWatching;
  final bool? isSeller;
  final bool? canBid;
  /// The viewer must verify with SIMA before they can bid or buy.
  final bool? needsSima;
  final bool? canBuyNowNow;
  final bool? canCancel;
  final bool? canAcceptReserve;
  final bool? canRelist;
  final double? reservePrice;
  /// Which attempt this run is, and the lot's total. Seller and admin only.
  final int? runNo;
  final int? runsUsed;
  final int? runsAllowed;
  final AuctionOrder? order;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Auction.fromJson(Map<String, dynamic> j) => Auction(
        id: J.int_(j['id']),
        status: J.str(j['status']),
        currency: J.str(j['currency']),
        listingId: J.int_(j['listing_id']),
        listing: j['listing'] == null ? null : Listing.fromJson(J.map(j['listing'])),
        sellerId: J.int_(j['seller_id']),
        eventId: j['event_id'] == null ? null : J.int_(j['event_id']),
        event: j['event'] == null ? null : AuctionEvent.fromJson(J.map(j['event'])),
        lotNumber: j['lot_number'] == null ? null : J.int_(j['lot_number']),
        startingPrice: J.dbl(j['starting_price']),
        currentPrice: j['current_price'] == null ? null : J.dbl(j['current_price']),
        minNextBid: J.dbl(j['min_next_bid']),
        increment: J.dbl(j['increment']),
        bidCount: J.int_(j['bid_count']),
        bidderCount: J.int_(j['bidder_count']),
        buyNowPrice: j['buy_now_price'] == null ? null : J.dbl(j['buy_now_price']),
        canBuyNow: J.boolean(j['can_buy_now']),
        boughtNowAt: j['bought_now_at'] == null ? null : J.str(j['bought_now_at']),
        hasReserve: J.boolean(j['has_reserve']),
        reserveMet: j['reserve_met'] == null ? null : J.boolean(j['reserve_met']),
        durationDays: j['duration_days'] == null ? null : J.int_(j['duration_days']),
        scheduledStartAt: j['scheduled_start_at'] == null ? null : J.str(j['scheduled_start_at']),
        startsAt: j['starts_at'] == null ? null : J.str(j['starts_at']),
        endsAt: j['ends_at'] == null ? null : J.str(j['ends_at']),
        originalEndsAt: j['original_ends_at'] == null ? null : J.str(j['original_ends_at']),
        extensionCount: J.int_(j['extension_count']),
        isExtended: J.boolean(j['is_extended']),
        secondsLeft: J.int_(j['seconds_left']),
        closedAt: j['closed_at'] == null ? null : J.str(j['closed_at']),
        reserveDecisionDueAt: j['reserve_decision_due_at'] == null ? null : J.str(j['reserve_decision_due_at']),
        paymentDueAt: j['payment_due_at'] == null ? null : J.str(j['payment_due_at']),
        leadingAliasNo: j['leading_alias_no'] == null ? null : J.int_(j['leading_alias_no']),
        winnerAliasNo: j['winner_alias_no'] == null ? null : J.int_(j['winner_alias_no']),
        hammerPrice: j['hammer_price'] == null ? null : J.dbl(j['hammer_price']),
        watchersCount: j['watchers_count'] == null ? null : J.int_(j['watchers_count']),
        serverTime: J.str(j['server_time']),
        myAliasNo: j['my_alias_no'] == null ? null : J.int_(j['my_alias_no']),
        myMaxBid: j['my_max_bid'] == null ? null : J.dbl(j['my_max_bid']),
        amLeading: j['am_leading'] == null ? null : J.boolean(j['am_leading']),
        iWon: j['i_won'] == null ? null : J.boolean(j['i_won']),
        isWatching: j['is_watching'] == null ? null : J.boolean(j['is_watching']),
        isSeller: j['is_seller'] == null ? null : J.boolean(j['is_seller']),
        canBid: j['can_bid'] == null ? null : J.boolean(j['can_bid']),
        needsSima: j['needs_sima'] == null ? null : J.boolean(j['needs_sima']),
        canBuyNowNow: j['can_buy_now_now'] == null ? null : J.boolean(j['can_buy_now_now']),
        canCancel: j['can_cancel'] == null ? null : J.boolean(j['can_cancel']),
        canAcceptReserve: j['can_accept_reserve'] == null ? null : J.boolean(j['can_accept_reserve']),
        canRelist: j['can_relist'] == null ? null : J.boolean(j['can_relist']),
        reservePrice: j['reserve_price'] == null ? null : J.dbl(j['reserve_price']),
        runNo: j['run_no'] == null ? null : J.int_(j['run_no']),
        runsUsed: j['runs_used'] == null ? null : J.int_(j['runs_used']),
        runsAllowed: j['runs_allowed'] == null ? null : J.int_(j['runs_allowed']),
        order: j['order'] == null ? null : AuctionOrder.fromJson(J.map(j['order'])),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class BidOutcome {
  const BidOutcome({
    required this.amLeading,
    required this.reason,
    required this.extended,
    this.raw = const {},
  });

  final bool amLeading;
  final String reason;
  final bool extended;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory BidOutcome.fromJson(Map<String, dynamic> j) => BidOutcome(
        amLeading: J.boolean(j['am_leading']),
        reason: J.str(j['reason']),
        extended: J.boolean(j['extended']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class BidPlacedPayload {
  const BidPlacedPayload({
    required this.auctionId,
    required this.status,
    this.currentPrice,
    required this.minNextBid,
    required this.increment,
    required this.bidCount,
    required this.bidderCount,
    this.endsAt,
    required this.extensionCount,
    required this.extended,
    this.reserveMet,
    this.leadingAliasNo,
    required this.serverTime,
    required this.lastBid,
    this.raw = const {},
  });

  final int auctionId;
  final String status;
  final double? currentPrice;
  final double minNextBid;
  final double increment;
  final int bidCount;
  final int bidderCount;
  final String? endsAt;
  final int extensionCount;
  final bool extended;
  final bool? reserveMet;
  final int? leadingAliasNo;
  final String serverTime;
  final AuctionBid lastBid;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory BidPlacedPayload.fromJson(Map<String, dynamic> j) => BidPlacedPayload(
        auctionId: J.int_(j['auction_id']),
        status: J.str(j['status']),
        currentPrice: j['current_price'] == null ? null : J.dbl(j['current_price']),
        minNextBid: J.dbl(j['min_next_bid']),
        increment: J.dbl(j['increment']),
        bidCount: J.int_(j['bid_count']),
        bidderCount: J.int_(j['bidder_count']),
        endsAt: j['ends_at'] == null ? null : J.str(j['ends_at']),
        extensionCount: J.int_(j['extension_count']),
        extended: J.boolean(j['extended']),
        reserveMet: j['reserve_met'] == null ? null : J.boolean(j['reserve_met']),
        leadingAliasNo: j['leading_alias_no'] == null ? null : J.int_(j['leading_alias_no']),
        serverTime: J.str(j['server_time']),
        lastBid: AuctionBid.fromJson(J.map(j['last_bid'])),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class WeatherDay {
  const WeatherDay({
    required this.date,
    required this.minC,
    required this.maxC,
    required this.windKmh,
    required this.rainChance,
    required this.condition,
    this.raw = const {},
  });

  /// ISO date; the client formats it in its own locale.
  final String date;
  final double minC;
  final double maxC;
  final double windKmh;
  final int rainChance;
  final String condition;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory WeatherDay.fromJson(Map<String, dynamic> j) => WeatherDay(
        date: J.str(j['date']),
        minC: J.dbl(j['min_c']),
        maxC: J.dbl(j['max_c']),
        windKmh: J.dbl(j['wind_kmh']),
        rainChance: J.int_(j['rain_chance']),
        condition: J.str(j['condition']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Weather {
  const Weather({
    this.place,
    required this.source,
    required this.lat,
    required this.lng,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.windKmh,
    required this.humidity,
    required this.condition,
    required this.advice,
    required this.days,
    this.raw = const {},
  });

  /// The farm's name when there is one, else the nearest settlement.
  final String? place;
  final String source;
  final double lat;
  final double lng;
  final double temperatureC;
  final double feelsLikeC;
  final double windKmh;
  final int humidity;
  final String condition;
  /// The one line worth reading, already localized by the API.
  final WeatherAdvice advice;
  final List<WeatherDay> days;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Weather.fromJson(Map<String, dynamic> j) => Weather(
        place: j['place'] == null ? null : J.str(j['place']),
        source: J.str(j['source']),
        lat: J.dbl(j['lat']),
        lng: J.dbl(j['lng']),
        temperatureC: J.dbl(j['temperature_c']),
        feelsLikeC: J.dbl(j['feels_like_c']),
        windKmh: J.dbl(j['wind_kmh']),
        humidity: J.int_(j['humidity']),
        condition: J.str(j['condition']),
        advice: WeatherAdvice.fromJson(J.map(j['advice'])),
        days: J.list(j['days'], (x) => WeatherDay.fromJson(J.map(x))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class PromoBanner {
  const PromoBanner({
    required this.id,
    this.title,
    required this.showTitle,
    required this.imageUrl,
    this.imageWidth,
    this.imageHeight,
    this.crop,
    this.linkUrl,
    required this.isActive,
    required this.sortOrder,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final String? title;
  /// False when the artwork carries its own headline: the title is then alt text only.
  final bool showTitle;
  final String imageUrl;
  /// The picture's own proportions; the slot follows them, within limits.
  final int? imageWidth;
  final int? imageHeight;
  /// The visible rectangle, in fractions of the original. Null shows all of it.
  final BannerCrop? crop;
  /// Where a tap navigates: an in-app path (e.g. "/discover") or a full URL.
  final String? linkUrl;
  final bool isActive;
  final int sortOrder;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory PromoBanner.fromJson(Map<String, dynamic> j) => PromoBanner(
        id: J.int_(j['id']),
        title: j['title'] == null ? null : J.str(j['title']),
        showTitle: J.boolean(j['show_title']),
        imageUrl: J.str(j['image_url']),
        imageWidth: j['image_width'] == null ? null : J.int_(j['image_width']),
        imageHeight: j['image_height'] == null ? null : J.int_(j['image_height']),
        crop: j['crop'] == null ? null : BannerCrop.fromJson(J.map(j['crop'])),
        linkUrl: j['link_url'] == null ? null : J.str(j['link_url']),
        isActive: J.boolean(j['is_active']),
        sortOrder: J.int_(j['sort_order']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Booking {
  const Booking({
    required this.id,
    required this.reference,
    this.conversationId,
    required this.kind,
    required this.status,
    this.auctionId,
    this.auctionPaymentDueAt,
    this.isOpen,
    this.distanceKm,
    this.currency,
    this.quantity,
    this.unitPrice,
    this.estimatedHectares,
    this.actualHectares,
    this.estimatedHours,
    this.actualHours,
    this.quotedPrice,
    this.agreedPrice,
    this.priceProposedBy,
    this.priceAgreedAt,
    this.finalPrice,
    this.cancellationFee,
    this.deliveryMethod,
    this.deliveryFee,
    this.totalDue,
    this.buyerCommissionRate,
    this.buyerFee,
    this.commissionRate,
    this.providerNet,
    this.cancellableUntil,
    this.isPaid,
    this.isFunded,
    this.providerDoneAt,
    this.customerDoneAt,
    this.hasMyReview,
    this.notes,
    this.completionNotes,
    this.cancellationReason,
    this.requestedAt,
    this.scheduledFor,
    this.proposedScheduledFor,
    this.isExpired,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.location,
    this.customer,
    this.provider,
    this.farm,
    this.category,
    this.listing,
    this.raw = const {},
  });

  final int id;
  final String reference;
  /// The shared user-to-user conversation for this booking's chat, if started.
  final int? conversationId;
  final String kind;
  final String status;
  /// Set when the order settles a won auction (5% commission, pay-by deadline).
  final int? auctionId;
  final String? auctionPaymentDueAt;
  /// True when this is an open request not yet tied to a listing/provider.
  final bool? isOpen;
  /// Distance in km from the query point (set by /requests/open).
  final double? distanceKm;
  final String? currency;
  final double? quantity;
  final double? unitPrice;
  final double? estimatedHectares;
  final double? actualHectares;
  final double? estimatedHours;
  final double? actualHours;
  final double? quotedPrice;
  /// Price both sides locked in; the job can't start (and the bill is fixed) once set.
  final double? agreedPrice;
  /// User id of whoever made the current `quoted_price` proposal.
  final int? priceProposedBy;
  final String? priceAgreedAt;
  final double? finalPrice;
  /// Late-cancellation fee owed (set when cancelling inside the free window).
  final double? cancellationFee;
  /// Goods orders: pickup (free) | seller_delivery (fee) | platform (soon).
  final String? deliveryMethod;
  final double? deliveryFee;
  /// What the customer owes right now (price + delivery + buyer fee, or the cancel fee).
  final double? totalDue;
  /// Buyer-side commission (0 today; the buyer pays no service fee), and its rate.
  final double? buyerCommissionRate;
  final double? buyerFee;
  /// Seller-side commission rate (e.g. 0.20) and the provider's net after it.
  final double? commissionRate;
  final double? providerNet;
  /// FREE cancellation deadline; later cancellations incur the fee.
  final String? cancellableUntil;
  /// The escrow has been RELEASED to the provider (held → completed).
  final bool? isPaid;
  /// The buyer has funded escrow (money held or released).
  final bool? isFunded;
  /// The provider has confirmed their side is done.
  final String? providerDoneAt;
  /// The customer has confirmed the job is done (releases the escrow).
  final String? customerDoneAt;
  /// The current user already left a review – hide the review action.
  final bool? hasMyReview;
  final String? notes;
  final String? completionNotes;
  final String? cancellationReason;
  final String? requestedAt;
  final String? scheduledFor;
  /// A schedule-change proposal awaiting the other side's consent.
  final String? proposedScheduledFor;
  /// Pending + scheduled time already passed → can no longer be accepted.
  final bool? isExpired;
  final String? startedAt;
  final String? completedAt;
  final String? cancelledAt;
  final BookingLocation? location;
  final User? customer;
  final User? provider;
  final Farm? farm;
  final Category? category;
  final Listing? listing;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        conversationId: j['conversation_id'] == null ? null : J.int_(j['conversation_id']),
        kind: J.str(j['kind']),
        status: J.str(j['status']),
        auctionId: j['auction_id'] == null ? null : J.int_(j['auction_id']),
        auctionPaymentDueAt: j['auction_payment_due_at'] == null ? null : J.str(j['auction_payment_due_at']),
        isOpen: j['is_open'] == null ? null : J.boolean(j['is_open']),
        distanceKm: j['distance_km'] == null ? null : J.dbl(j['distance_km']),
        currency: j['currency'] == null ? null : J.str(j['currency']),
        quantity: j['quantity'] == null ? null : J.dbl(j['quantity']),
        unitPrice: j['unit_price'] == null ? null : J.dbl(j['unit_price']),
        estimatedHectares: j['estimated_hectares'] == null ? null : J.dbl(j['estimated_hectares']),
        actualHectares: j['actual_hectares'] == null ? null : J.dbl(j['actual_hectares']),
        estimatedHours: j['estimated_hours'] == null ? null : J.dbl(j['estimated_hours']),
        actualHours: j['actual_hours'] == null ? null : J.dbl(j['actual_hours']),
        quotedPrice: j['quoted_price'] == null ? null : J.dbl(j['quoted_price']),
        agreedPrice: j['agreed_price'] == null ? null : J.dbl(j['agreed_price']),
        priceProposedBy: j['price_proposed_by'] == null ? null : J.int_(j['price_proposed_by']),
        priceAgreedAt: j['price_agreed_at'] == null ? null : J.str(j['price_agreed_at']),
        finalPrice: j['final_price'] == null ? null : J.dbl(j['final_price']),
        cancellationFee: j['cancellation_fee'] == null ? null : J.dbl(j['cancellation_fee']),
        deliveryMethod: j['delivery_method'] == null ? null : J.str(j['delivery_method']),
        deliveryFee: j['delivery_fee'] == null ? null : J.dbl(j['delivery_fee']),
        totalDue: j['total_due'] == null ? null : J.dbl(j['total_due']),
        buyerCommissionRate: j['buyer_commission_rate'] == null ? null : J.dbl(j['buyer_commission_rate']),
        buyerFee: j['buyer_fee'] == null ? null : J.dbl(j['buyer_fee']),
        commissionRate: j['commission_rate'] == null ? null : J.dbl(j['commission_rate']),
        providerNet: j['provider_net'] == null ? null : J.dbl(j['provider_net']),
        cancellableUntil: j['cancellable_until'] == null ? null : J.str(j['cancellable_until']),
        isPaid: j['is_paid'] == null ? null : J.boolean(j['is_paid']),
        isFunded: j['is_funded'] == null ? null : J.boolean(j['is_funded']),
        providerDoneAt: j['provider_done_at'] == null ? null : J.str(j['provider_done_at']),
        customerDoneAt: j['customer_done_at'] == null ? null : J.str(j['customer_done_at']),
        hasMyReview: j['has_my_review'] == null ? null : J.boolean(j['has_my_review']),
        notes: j['notes'] == null ? null : J.str(j['notes']),
        completionNotes: j['completion_notes'] == null ? null : J.str(j['completion_notes']),
        cancellationReason: j['cancellation_reason'] == null ? null : J.str(j['cancellation_reason']),
        requestedAt: j['requested_at'] == null ? null : J.str(j['requested_at']),
        scheduledFor: j['scheduled_for'] == null ? null : J.str(j['scheduled_for']),
        proposedScheduledFor: j['proposed_scheduled_for'] == null ? null : J.str(j['proposed_scheduled_for']),
        isExpired: j['is_expired'] == null ? null : J.boolean(j['is_expired']),
        startedAt: j['started_at'] == null ? null : J.str(j['started_at']),
        completedAt: j['completed_at'] == null ? null : J.str(j['completed_at']),
        cancelledAt: j['cancelled_at'] == null ? null : J.str(j['cancelled_at']),
        location: j['location'] == null ? null : BookingLocation.fromJson(J.map(j['location'])),
        customer: j['customer'] == null ? null : User.fromJson(J.map(j['customer'])),
        provider: j['provider'] == null ? null : User.fromJson(J.map(j['provider'])),
        farm: j['farm'] == null ? null : Farm.fromJson(J.map(j['farm'])),
        category: j['category'] == null ? null : Category.fromJson(J.map(j['category'])),
        listing: j['listing'] == null ? null : Listing.fromJson(J.map(j['listing'])),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Payment {
  const Payment({
    required this.id,
    required this.reference,
    required this.bookingId,
    required this.amount,
    required this.currency,
    required this.method,
    this.provider,
    this.checkoutUrl,
    this.providerReference,
    required this.status,
    this.purpose,
    this.processedAt,
    this.createdAt,
    this.refundedAt,
    this.refundedAmount,
    this.raw = const {},
  });

  final int id;
  final String reference;
  final int bookingId;
  final double amount;
  final String currency;
  final String method;
  final String? provider;
  /// Redirect providers (United Payment): the hosted page to send the buyer to.
  final String? checkoutUrl;
  final String? providerReference;
  final String status;
  /// What the charge was for (booking_payment | listing_premium | ai_subscription …).
  final String? purpose;
  final String? processedAt;
  final String? createdAt;
  final String? refundedAt;
  final double? refundedAmount;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        bookingId: J.int_(j['booking_id']),
        amount: J.dbl(j['amount']),
        currency: J.str(j['currency']),
        method: J.str(j['method']),
        provider: j['provider'] == null ? null : J.str(j['provider']),
        checkoutUrl: j['checkout_url'] == null ? null : J.str(j['checkout_url']),
        providerReference: j['provider_reference'] == null ? null : J.str(j['provider_reference']),
        status: J.str(j['status']),
        purpose: j['purpose'] == null ? null : J.str(j['purpose']),
        processedAt: j['processed_at'] == null ? null : J.str(j['processed_at']),
        createdAt: j['created_at'] == null ? null : J.str(j['created_at']),
        refundedAt: j['refunded_at'] == null ? null : J.str(j['refunded_at']),
        refundedAmount: j['refunded_amount'] == null ? null : J.dbl(j['refunded_amount']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Review {
  const Review({
    required this.id,
    required this.bookingId,
    required this.rating,
    this.comment,
    required this.direction,
    this.reviewer,
    this.reviewee,
    this.listingId,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final int bookingId;
  final int rating;
  final String? comment;
  final String direction;
  final User? reviewer;
  final User? reviewee;
  final int? listingId;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Review.fromJson(Map<String, dynamic> j) => Review(
        id: J.int_(j['id']),
        bookingId: J.int_(j['booking_id']),
        rating: J.int_(j['rating']),
        comment: j['comment'] == null ? null : J.str(j['comment']),
        direction: J.str(j['direction']),
        reviewer: j['reviewer'] == null ? null : User.fromJson(J.map(j['reviewer'])),
        reviewee: j['reviewee'] == null ? null : User.fromJson(J.map(j['reviewee'])),
        listingId: j['listing_id'] == null ? null : J.int_(j['listing_id']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Message {
  const Message({
    required this.id,
    required this.conversationId,
    this.sender,
    required this.senderId,
    required this.body,
    this.attachmentUrl,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final int conversationId;
  final User? sender;
  final int senderId;
  final String body;
  final String? attachmentUrl;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: J.int_(j['id']),
        conversationId: J.int_(j['conversation_id']),
        sender: j['sender'] == null ? null : User.fromJson(J.map(j['sender'])),
        senderId: J.int_(j['sender_id']),
        body: J.str(j['body']),
        attachmentUrl: j['attachment_url'] == null ? null : J.str(j['attachment_url']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class Conversation {
  const Conversation({
    required this.id,
    this.bookingId,
    this.subject,
    this.lastMessageAt,
    this.unreadCount,
    this.participants,
    this.messages,
    this.raw = const {},
  });

  final int id;
  final int? bookingId;
  final String? subject;
  final String? lastMessageAt;
  /// Messages from others since my last read (list endpoint only).
  final int? unreadCount;
  final List<User>? participants;
  final List<Message>? messages;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory Conversation.fromJson(Map<String, dynamic> j) => Conversation(
        id: J.int_(j['id']),
        bookingId: j['booking_id'] == null ? null : J.int_(j['booking_id']),
        subject: j['subject'] == null ? null : J.str(j['subject']),
        lastMessageAt: j['last_message_at'] == null ? null : J.str(j['last_message_at']),
        unreadCount: j['unread_count'] == null ? null : J.int_(j['unread_count']),
        participants: j['participants'] == null ? null : J.list(j['participants'], (x) => User.fromJson(J.map(x))),
        messages: j['messages'] == null ? null : J.list(j['messages'], (x) => Message.fromJson(J.map(x))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.supportThreadId,
    this.sender,
    required this.senderId,
    this.body,
    this.attachmentUrl,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final int supportThreadId;
  final User? sender;
  final int senderId;
  final String? body;
  final String? attachmentUrl;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory SupportMessage.fromJson(Map<String, dynamic> j) => SupportMessage(
        id: J.int_(j['id']),
        supportThreadId: J.int_(j['support_thread_id']),
        sender: j['sender'] == null ? null : User.fromJson(J.map(j['sender'])),
        senderId: J.int_(j['sender_id']),
        body: j['body'] == null ? null : J.str(j['body']),
        attachmentUrl: j['attachment_url'] == null ? null : J.str(j['attachment_url']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class SupportThread {
  const SupportThread({
    required this.id,
    this.user,
    required this.status,
    this.resolvedAt,
    this.rating,
    this.feedback,
    this.lastMessageAt,
    required this.unreadCount,
    this.latestMessage,
    this.messages,
    this.raw = const {},
  });

  final int id;
  final User? user;
  final String status;
  final String? resolvedAt;
  /// Member's 1–5 rating of a resolved session (null until rated).
  final int? rating;
  final String? feedback;
  final String? lastMessageAt;
  final int unreadCount;
  final SupportMessage? latestMessage;
  final List<SupportMessage>? messages;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory SupportThread.fromJson(Map<String, dynamic> j) => SupportThread(
        id: J.int_(j['id']),
        user: j['user'] == null ? null : User.fromJson(J.map(j['user'])),
        status: J.str(j['status']),
        resolvedAt: j['resolved_at'] == null ? null : J.str(j['resolved_at']),
        rating: j['rating'] == null ? null : J.int_(j['rating']),
        feedback: j['feedback'] == null ? null : J.str(j['feedback']),
        lastMessageAt: j['last_message_at'] == null ? null : J.str(j['last_message_at']),
        unreadCount: J.int_(j['unread_count']),
        latestMessage: j['latest_message'] == null ? null : SupportMessage.fromJson(J.map(j['latest_message'])),
        messages: j['messages'] == null ? null : J.list(j['messages'], (x) => SupportMessage.fromJson(J.map(x))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.data,
    this.readAt,
    required this.createdAt,
    this.raw = const {},
  });

  final String id;
  final String type;
  final Map<String, dynamic> data;
  final String? readAt;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: J.str(j['id']),
        type: J.str(j['type']),
        data: J.map(j['data']),
        readAt: j['read_at'] == null ? null : J.str(j['read_at']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AiMessage {
  const AiMessage({
    required this.id,
    required this.role,
    required this.content,
    this.attachmentUrl,
    required this.createdAt,
    this.raw = const {},
  });

  final int id;
  final String role;
  final String content;
  /// Image the farmer attached to ask about (hosted URL), user messages only.
  final String? attachmentUrl;
  final String createdAt;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AiMessage.fromJson(Map<String, dynamic> j) => AiMessage(
        id: J.int_(j['id']),
        role: J.str(j['role']),
        content: J.str(j['content']),
        attachmentUrl: j['attachment_url'] == null ? null : J.str(j['attachment_url']),
        createdAt: J.str(j['created_at']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AiConversation {
  const AiConversation({
    required this.id,
    this.title,
    this.lastMessageAt,
    required this.createdAt,
    required this.messageCount,
    this.messages,
    this.raw = const {},
  });

  final int id;
  final String? title;
  final String? lastMessageAt;
  final String createdAt;
  final int messageCount;
  /// Present on the show endpoint (GET /ai/conversations/{id}).
  final List<AiMessage>? messages;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AiConversation.fromJson(Map<String, dynamic> j) => AiConversation(
        id: J.int_(j['id']),
        title: j['title'] == null ? null : J.str(j['title']),
        lastMessageAt: j['last_message_at'] == null ? null : J.str(j['last_message_at']),
        createdAt: J.str(j['created_at']),
        messageCount: J.int_(j['message_count']),
        messages: j['messages'] == null ? null : J.list(j['messages'], (x) => AiMessage.fromJson(J.map(x))),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.user,
    this.raw = const {},
  });

  final String token;
  final User user;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        token: J.str(j['token']),
        user: User.fromJson(J.map(j['user'])),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class City {
  const City({
    required this.slug,
    required this.name,
    required this.lat,
    required this.lng,
    this.raw = const {},
  });

  final String slug;
  final CityName name;
  /// Town centre.
  final double lat;
  final double lng;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory City.fromJson(Map<String, dynamic> j) => City(
        slug: J.str(j['slug']),
        name: CityName.fromJson(J.map(j['name'])),
        lat: J.dbl(j['lat']),
        lng: J.dbl(j['lng']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class SellerProfileCategories {
  const SellerProfileCategories({
    required this.id,
    required this.slug,
    required this.name,
    this.icon,
    this.raw = const {},
  });

  final int id;
  final String slug;
  final String name;
  final String? icon;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory SellerProfileCategories.fromJson(Map<String, dynamic> j) => SellerProfileCategories(
        id: J.int_(j['id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        icon: j['icon'] == null ? null : J.str(j['icon']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class ListingContactPhones {
  const ListingContactPhones({
    required this.display,
    this.tel,
    this.raw = const {},
  });

  final String display;
  final String? tel;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory ListingContactPhones.fromJson(Map<String, dynamic> j) => ListingContactPhones(
        display: J.str(j['display']),
        tel: j['tel'] == null ? null : J.str(j['tel']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class ListingLocation {
  const ListingLocation({
    this.city,
    this.cityName,
    this.lat,
    this.lng,
    this.serviceRadiusKm,
    this.raw = const {},
  });

  /// City/district slug (see City) and its name in the caller's locale.
  final String? city;
  final String? cityName;
  final double? lat;
  final double? lng;
  final double? serviceRadiusKm;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory ListingLocation.fromJson(Map<String, dynamic> j) => ListingLocation(
        city: j['city'] == null ? null : J.str(j['city']),
        cityName: j['city_name'] == null ? null : J.str(j['city_name']),
        lat: j['lat'] == null ? null : J.dbl(j['lat']),
        lng: j['lng'] == null ? null : J.dbl(j['lng']),
        serviceRadiusKm: j['service_radius_km'] == null ? null : J.dbl(j['service_radius_km']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class AuctionOrder {
  const AuctionOrder({
    required this.id,
    required this.reference,
    required this.status,
    this.isFunded,
    required this.isCompleted,
    this.raw = const {},
  });

  final int id;
  final String reference;
  final String status;
  final bool? isFunded;
  final bool isCompleted;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory AuctionOrder.fromJson(Map<String, dynamic> j) => AuctionOrder(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        status: J.str(j['status']),
        isFunded: j['is_funded'] == null ? null : J.boolean(j['is_funded']),
        isCompleted: J.boolean(j['is_completed']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class WeatherAdvice {
  const WeatherAdvice({
    required this.key,
    required this.message,
    this.raw = const {},
  });

  final String key;
  final String message;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory WeatherAdvice.fromJson(Map<String, dynamic> j) => WeatherAdvice(
        key: J.str(j['key']),
        message: J.str(j['message']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class BannerCrop {
  const BannerCrop({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.raw = const {},
  });

  final double x;
  final double y;
  final double w;
  final double h;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory BannerCrop.fromJson(Map<String, dynamic> j) => BannerCrop(
        x: J.dbl(j['x']),
        y: J.dbl(j['y']),
        w: J.dbl(j['w']),
        h: J.dbl(j['h']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class BookingLocation {
  const BookingLocation({
    this.lat,
    this.lng,
    this.address,
    this.raw = const {},
  });

  final double? lat;
  final double? lng;
  final String? address;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory BookingLocation.fromJson(Map<String, dynamic> j) => BookingLocation(
        lat: j['lat'] == null ? null : J.dbl(j['lat']),
        lng: j['lng'] == null ? null : J.dbl(j['lng']),
        address: j['address'] == null ? null : J.str(j['address']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

class CityName {
  const CityName({
    required this.az,
    required this.en,
    required this.ru,
    this.raw = const {},
  });

  final String az;
  final String en;
  final String ru;

  /// The JSON this was parsed from; re-parse with a patch to "copy with".
  final Map<String, dynamic> raw;

  factory CityName.fromJson(Map<String, dynamic> j) => CityName(
        az: J.str(j['az']),
        en: J.str(j['en']),
        ru: J.str(j['ru']),
        raw: j,
      );

  Map<String, dynamic> toJson() => raw;
}

