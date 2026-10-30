// GENERATED from tool/wire_types.ts by tool/gen_models.cjs. Do not edit by hand.
// ignore_for_file: prefer_const_constructors, lines_longer_than_80_chars

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'json.dart';

const _deep = DeepCollectionEquality();
const Object _unset = Object();

@immutable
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
    this.regionLabel,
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
    this.isTractorOwner,
    this.isOperator,
    this.ownerStatus,
    this.operatorStatus,
    this.ownerRejectionReason,
    this.operatorRejectionReason,
    this.canSellGoods,
    this.sellerProfile,
    this.ownerProfile,
    required this.createdAt,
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
  /// A config/cities.php slug (Azerbaijan's places).
  final String? region;
  /// The region's name in the request language.
  final String? regionLabel;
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
  /// Tractor side (FLOWS.md "Traktor işi"); owner/operator need admin approval.
  final bool? isTractorOwner;
  final bool? isOperator;
  final String? ownerStatus;
  final String? operatorStatus;
  final String? ownerRejectionReason;
  final String? operatorRejectionReason;
  /// True once they may publish a Goods listing (a VÖEN on the seller profile).
  final bool? canSellGoods;
  /// The supplier business identity, present when eager-loaded (e.g. /me).
  final SellerProfile? sellerProfile;
  /// A tractor owner's identity (themselves and admins only).
  final OwnerProfile? ownerProfile;
  final String createdAt;

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        email: j['email'] == null ? null : J.str(j['email']),
        phone: j['phone'] == null ? null : J.str(j['phone']),
        avatarUrl: j['avatar_url'] == null ? null : J.str(j['avatar_url']),
        roles: J.list(j['roles'], (x) => J.str(x)),
        country: j['country'] == null ? null : J.str(j['country']),
        region: j['region'] == null ? null : J.str(j['region']),
        regionLabel: j['region_label'] == null ? null : J.str(j['region_label']),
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
        isTractorOwner: j['is_tractor_owner'] == null ? null : J.boolean(j['is_tractor_owner']),
        isOperator: j['is_operator'] == null ? null : J.boolean(j['is_operator']),
        ownerStatus: j['owner_status'] == null ? null : J.str(j['owner_status']),
        operatorStatus: j['operator_status'] == null ? null : J.str(j['operator_status']),
        ownerRejectionReason: j['owner_rejection_reason'] == null ? null : J.str(j['owner_rejection_reason']),
        operatorRejectionReason: j['operator_rejection_reason'] == null ? null : J.str(j['operator_rejection_reason']),
        canSellGoods: j['can_sell_goods'] == null ? null : J.boolean(j['can_sell_goods']),
        sellerProfile: j['seller_profile'] == null ? null : SellerProfile.fromJson(J.map(j['seller_profile'])),
        ownerProfile: j['owner_profile'] == null ? null : OwnerProfile.fromJson(J.map(j['owner_profile'])),
        createdAt: J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'avatar_url': avatarUrl,
        'roles': roles,
        'country': country,
        'region': region,
        'region_label': regionLabel,
        'locale': locale,
        'home_lat': homeLat,
        'home_lng': homeLng,
        'rating_avg': ratingAvg,
        'rating_count': ratingCount,
        'is_active': isActive,
        'phone_verified': phoneVerified,
        'sima_verified': simaVerified,
        'sima_name': simaName,
        'is_farmer': isFarmer,
        'is_seller': isSeller,
        'is_tractor_owner': isTractorOwner,
        'is_operator': isOperator,
        'owner_status': ownerStatus,
        'operator_status': operatorStatus,
        'owner_rejection_reason': ownerRejectionReason,
        'operator_rejection_reason': operatorRejectionReason,
        'can_sell_goods': canSellGoods,
        'seller_profile': sellerProfile?.toJson(),
        'owner_profile': ownerProfile?.toJson(),
        'created_at': createdAt,
      };

  User copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? email = _unset,
    Object? phone = _unset,
    Object? avatarUrl = _unset,
    Object? roles = _unset,
    Object? country = _unset,
    Object? region = _unset,
    Object? regionLabel = _unset,
    Object? locale = _unset,
    Object? homeLat = _unset,
    Object? homeLng = _unset,
    Object? ratingAvg = _unset,
    Object? ratingCount = _unset,
    Object? isActive = _unset,
    Object? phoneVerified = _unset,
    Object? simaVerified = _unset,
    Object? simaName = _unset,
    Object? isFarmer = _unset,
    Object? isSeller = _unset,
    Object? isTractorOwner = _unset,
    Object? isOperator = _unset,
    Object? ownerStatus = _unset,
    Object? operatorStatus = _unset,
    Object? ownerRejectionReason = _unset,
    Object? operatorRejectionReason = _unset,
    Object? canSellGoods = _unset,
    Object? sellerProfile = _unset,
    Object? ownerProfile = _unset,
    Object? createdAt = _unset,
  }) =>
      User(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        email: identical(email, _unset) ? this.email : email as String?,
        phone: identical(phone, _unset) ? this.phone : phone as String?,
        avatarUrl: identical(avatarUrl, _unset) ? this.avatarUrl : avatarUrl as String?,
        roles: identical(roles, _unset) ? this.roles : roles as List<String>,
        country: identical(country, _unset) ? this.country : country as String?,
        region: identical(region, _unset) ? this.region : region as String?,
        regionLabel: identical(regionLabel, _unset) ? this.regionLabel : regionLabel as String?,
        locale: identical(locale, _unset) ? this.locale : locale as String?,
        homeLat: identical(homeLat, _unset) ? this.homeLat : homeLat as double?,
        homeLng: identical(homeLng, _unset) ? this.homeLng : homeLng as double?,
        ratingAvg: identical(ratingAvg, _unset) ? this.ratingAvg : ratingAvg as double,
        ratingCount: identical(ratingCount, _unset) ? this.ratingCount : ratingCount as int?,
        isActive: identical(isActive, _unset) ? this.isActive : isActive as bool?,
        phoneVerified: identical(phoneVerified, _unset) ? this.phoneVerified : phoneVerified as bool?,
        simaVerified: identical(simaVerified, _unset) ? this.simaVerified : simaVerified as bool?,
        simaName: identical(simaName, _unset) ? this.simaName : simaName as String?,
        isFarmer: identical(isFarmer, _unset) ? this.isFarmer : isFarmer as bool?,
        isSeller: identical(isSeller, _unset) ? this.isSeller : isSeller as bool?,
        isTractorOwner: identical(isTractorOwner, _unset) ? this.isTractorOwner : isTractorOwner as bool?,
        isOperator: identical(isOperator, _unset) ? this.isOperator : isOperator as bool?,
        ownerStatus: identical(ownerStatus, _unset) ? this.ownerStatus : ownerStatus as String?,
        operatorStatus: identical(operatorStatus, _unset) ? this.operatorStatus : operatorStatus as String?,
        ownerRejectionReason: identical(ownerRejectionReason, _unset) ? this.ownerRejectionReason : ownerRejectionReason as String?,
        operatorRejectionReason: identical(operatorRejectionReason, _unset) ? this.operatorRejectionReason : operatorRejectionReason as String?,
        canSellGoods: identical(canSellGoods, _unset) ? this.canSellGoods : canSellGoods as bool?,
        sellerProfile: identical(sellerProfile, _unset) ? this.sellerProfile : sellerProfile as SellerProfile?,
        ownerProfile: identical(ownerProfile, _unset) ? this.ownerProfile : ownerProfile as OwnerProfile?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          id == other.id &&
          name == other.name &&
          email == other.email &&
          phone == other.phone &&
          avatarUrl == other.avatarUrl &&
          _deep.equals(roles, other.roles) &&
          country == other.country &&
          region == other.region &&
          regionLabel == other.regionLabel &&
          locale == other.locale &&
          homeLat == other.homeLat &&
          homeLng == other.homeLng &&
          ratingAvg == other.ratingAvg &&
          ratingCount == other.ratingCount &&
          isActive == other.isActive &&
          phoneVerified == other.phoneVerified &&
          simaVerified == other.simaVerified &&
          simaName == other.simaName &&
          isFarmer == other.isFarmer &&
          isSeller == other.isSeller &&
          isTractorOwner == other.isTractorOwner &&
          isOperator == other.isOperator &&
          ownerStatus == other.ownerStatus &&
          operatorStatus == other.operatorStatus &&
          ownerRejectionReason == other.ownerRejectionReason &&
          operatorRejectionReason == other.operatorRejectionReason &&
          canSellGoods == other.canSellGoods &&
          sellerProfile == other.sellerProfile &&
          ownerProfile == other.ownerProfile &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        email,
        phone,
        avatarUrl,
        _deep.hash(roles),
        country,
        region,
        regionLabel,
        locale,
        homeLat,
        homeLng,
        ratingAvg,
        ratingCount,
        isActive,
        phoneVerified,
        simaVerified,
        simaName,
        isFarmer,
        isSeller,
        isTractorOwner,
        isOperator,
        ownerStatus,
        operatorStatus,
        ownerRejectionReason,
        operatorRejectionReason,
        canSellGoods,
        sellerProfile,
        ownerProfile,
        createdAt,
      ]);
}

@immutable
class OwnerProfile {
  const OwnerProfile({
    required this.kind,
    this.businessName,
    this.voen,
    this.fin,
    required this.hasIdDocument,
    required this.drivesSelf,
  });

  /// company | person
  final String kind;
  final String? businessName;
  final String? voen;
  /// Masked (•••••7P) on the member's own view.
  final String? fin;
  final bool hasIdDocument;
  final bool drivesSelf;

  factory OwnerProfile.fromJson(Map<String, dynamic> j) => OwnerProfile(
        kind: J.str(j['kind']),
        businessName: j['business_name'] == null ? null : J.str(j['business_name']),
        voen: j['voen'] == null ? null : J.str(j['voen']),
        fin: j['fin'] == null ? null : J.str(j['fin']),
        hasIdDocument: J.boolean(j['has_id_document']),
        drivesSelf: J.boolean(j['drives_self']),
      );

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'business_name': businessName,
        'voen': voen,
        'fin': fin,
        'has_id_document': hasIdDocument,
        'drives_self': drivesSelf,
      };

  OwnerProfile copyWith({
    Object? kind = _unset,
    Object? businessName = _unset,
    Object? voen = _unset,
    Object? fin = _unset,
    Object? hasIdDocument = _unset,
    Object? drivesSelf = _unset,
  }) =>
      OwnerProfile(
        kind: identical(kind, _unset) ? this.kind : kind as String,
        businessName: identical(businessName, _unset) ? this.businessName : businessName as String?,
        voen: identical(voen, _unset) ? this.voen : voen as String?,
        fin: identical(fin, _unset) ? this.fin : fin as String?,
        hasIdDocument: identical(hasIdDocument, _unset) ? this.hasIdDocument : hasIdDocument as bool,
        drivesSelf: identical(drivesSelf, _unset) ? this.drivesSelf : drivesSelf as bool,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OwnerProfile &&
          kind == other.kind &&
          businessName == other.businessName &&
          voen == other.voen &&
          fin == other.fin &&
          hasIdDocument == other.hasIdDocument &&
          drivesSelf == other.drivesSelf;

  @override
  int get hashCode => Object.hashAll([
        kind,
        businessName,
        voen,
        fin,
        hasIdDocument,
        drivesSelf,
      ]);
}

@immutable
class SellerProfile {
  const SellerProfile({
    required this.businessName,
    this.voen,
    required this.hasVoen,
    required this.categories,
  });

  final String businessName;
  final String? voen;
  final bool hasVoen;
  /// Top-level Goods categories they sell in.
  final List<SellerProfileCategories> categories;

  factory SellerProfile.fromJson(Map<String, dynamic> j) => SellerProfile(
        businessName: J.str(j['business_name']),
        voen: j['voen'] == null ? null : J.str(j['voen']),
        hasVoen: J.boolean(j['has_voen']),
        categories: J.list(j['categories'], (x) => SellerProfileCategories.fromJson(J.map(x))),
      );

  Map<String, dynamic> toJson() => {
        'business_name': businessName,
        'voen': voen,
        'has_voen': hasVoen,
        'categories': categories.map((e) => e.toJson()).toList(),
      };

  SellerProfile copyWith({
    Object? businessName = _unset,
    Object? voen = _unset,
    Object? hasVoen = _unset,
    Object? categories = _unset,
  }) =>
      SellerProfile(
        businessName: identical(businessName, _unset) ? this.businessName : businessName as String,
        voen: identical(voen, _unset) ? this.voen : voen as String?,
        hasVoen: identical(hasVoen, _unset) ? this.hasVoen : hasVoen as bool,
        categories: identical(categories, _unset) ? this.categories : categories as List<SellerProfileCategories>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SellerProfile &&
          businessName == other.businessName &&
          voen == other.voen &&
          hasVoen == other.hasVoen &&
          _deep.equals(categories, other.categories);

  @override
  int get hashCode => Object.hashAll([
        businessName,
        voen,
        hasVoen,
        _deep.hash(categories),
      ]);
}

@immutable
class ListingContact {
  const ListingContact({
    this.seller,
    required this.phones,
    this.email,
    this.website,
    this.address,
    required this.deliveryCities,
  });

  final String? seller;
  final List<ListingContactPhones> phones;
  final String? email;
  final String? website;
  final String? address;
  final List<String> deliveryCities;

  factory ListingContact.fromJson(Map<String, dynamic> j) => ListingContact(
        seller: j['seller'] == null ? null : J.str(j['seller']),
        phones: J.list(j['phones'], (x) => ListingContactPhones.fromJson(J.map(x))),
        email: j['email'] == null ? null : J.str(j['email']),
        website: j['website'] == null ? null : J.str(j['website']),
        address: j['address'] == null ? null : J.str(j['address']),
        deliveryCities: J.list(j['delivery_cities'], (x) => J.str(x)),
      );

  Map<String, dynamic> toJson() => {
        'seller': seller,
        'phones': phones.map((e) => e.toJson()).toList(),
        'email': email,
        'website': website,
        'address': address,
        'delivery_cities': deliveryCities,
      };

  ListingContact copyWith({
    Object? seller = _unset,
    Object? phones = _unset,
    Object? email = _unset,
    Object? website = _unset,
    Object? address = _unset,
    Object? deliveryCities = _unset,
  }) =>
      ListingContact(
        seller: identical(seller, _unset) ? this.seller : seller as String?,
        phones: identical(phones, _unset) ? this.phones : phones as List<ListingContactPhones>,
        email: identical(email, _unset) ? this.email : email as String?,
        website: identical(website, _unset) ? this.website : website as String?,
        address: identical(address, _unset) ? this.address : address as String?,
        deliveryCities: identical(deliveryCities, _unset) ? this.deliveryCities : deliveryCities as List<String>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListingContact &&
          seller == other.seller &&
          _deep.equals(phones, other.phones) &&
          email == other.email &&
          website == other.website &&
          address == other.address &&
          _deep.equals(deliveryCities, other.deliveryCities);

  @override
  int get hashCode => Object.hashAll([
        seller,
        _deep.hash(phones),
        email,
        website,
        address,
        _deep.hash(deliveryCities),
      ]);
}

@immutable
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
    this.tractorWork,
    this.children,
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
  /// Ordered through the tractor-job flow, not as an open request (once it's open).
  final bool? tractorWork;
  /// Nested subtree (three levels max); present on the categories index.
  final List<Category>? children;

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
        tractorWork: j['tractor_work'] == null ? null : J.boolean(j['tractor_work']),
        children: j['children'] == null ? null : J.list(j['children'], (x) => Category.fromJson(J.map(x))),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'parent_id': parentId,
        'type': type,
        'name': name,
        'slug': slug,
        'default_price_unit': defaultPriceUnit,
        'icon': icon,
        'description': description,
        'is_active': isActive,
        'tractor_work': tractorWork,
        'children': children?.map((e) => e.toJson()).toList(),
      };

  Category copyWith({
    Object? id = _unset,
    Object? parentId = _unset,
    Object? type = _unset,
    Object? name = _unset,
    Object? slug = _unset,
    Object? defaultPriceUnit = _unset,
    Object? icon = _unset,
    Object? description = _unset,
    Object? isActive = _unset,
    Object? tractorWork = _unset,
    Object? children = _unset,
  }) =>
      Category(
        id: identical(id, _unset) ? this.id : id as int,
        parentId: identical(parentId, _unset) ? this.parentId : parentId as int?,
        type: identical(type, _unset) ? this.type : type as String,
        name: identical(name, _unset) ? this.name : name as String,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        defaultPriceUnit: identical(defaultPriceUnit, _unset) ? this.defaultPriceUnit : defaultPriceUnit as String?,
        icon: identical(icon, _unset) ? this.icon : icon as String?,
        description: identical(description, _unset) ? this.description : description as String?,
        isActive: identical(isActive, _unset) ? this.isActive : isActive as bool,
        tractorWork: identical(tractorWork, _unset) ? this.tractorWork : tractorWork as bool?,
        children: identical(children, _unset) ? this.children : children as List<Category>?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          id == other.id &&
          parentId == other.parentId &&
          type == other.type &&
          name == other.name &&
          slug == other.slug &&
          defaultPriceUnit == other.defaultPriceUnit &&
          icon == other.icon &&
          description == other.description &&
          isActive == other.isActive &&
          tractorWork == other.tractorWork &&
          _deep.equals(children, other.children);

  @override
  int get hashCode => Object.hashAll([
        id,
        parentId,
        type,
        name,
        slug,
        defaultPriceUnit,
        icon,
        description,
        isActive,
        tractorWork,
        _deep.hash(children),
      ]);
}

@immutable
class CategoryPathNode {
  const CategoryPathNode({
    required this.id,
    required this.name,
    required this.slug,
  });

  final int id;
  final String name;
  final String slug;

  factory CategoryPathNode.fromJson(Map<String, dynamic> j) => CategoryPathNode(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        slug: J.str(j['slug']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
      };

  CategoryPathNode copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? slug = _unset,
  }) =>
      CategoryPathNode(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        slug: identical(slug, _unset) ? this.slug : slug as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryPathNode &&
          id == other.id &&
          name == other.name &&
          slug == other.slug;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        slug,
      ]);
}

@immutable
class Equipment {
  const Equipment({
    required this.id,
    required this.name,
    this.isMine,
    this.owner,
    this.operators,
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
    this.hasTexpasport,
    this.hasTexpasportBack,
    this.approvalStatus,
    this.approvalReason,
    this.reviewedAt,
    this.notes,
    required this.createdAt,
    this.services,
    this.make,
    this.model,
    this.year,
    this.horsepower,
    this.plateNumber,
    this.photos,
    this.baseLat,
    this.baseLng,
    this.serviceRadiusKm,
    this.haPerDay,
  });

  final int id;
  final String name;
  /// False for a company tractor I'm assigned to drive (Şirkət operatorları).
  final bool? isMine;
  /// The company, only when the tractor isn't mine.
  final PersonRef? owner;
  /// Who may drive it (the owner's view only).
  final List<PersonRef>? operators;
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
  /// The admin's check (tractors; other types come approved).
  final bool? hasTexpasport;
  final bool? hasTexpasportBack;
  final String? approvalStatus;
  final String? approvalReason;
  final String? reviewedAt;
  final String? notes;
  final String createdAt;
  /// Tractor details and per-work rates.
  final List<EquipmentService>? services;
  final String? make;
  final String? model;
  final int? year;
  final int? horsepower;
  final String? plateNumber;
  final List<String>? photos;
  final double? baseLat;
  final double? baseLng;
  final int? serviceRadiusKm;
  final double? haPerDay;

  factory Equipment.fromJson(Map<String, dynamic> j) => Equipment(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        isMine: j['is_mine'] == null ? null : J.boolean(j['is_mine']),
        owner: j['owner'] == null ? null : PersonRef.fromJson(J.map(j['owner'])),
        operators: j['operators'] == null ? null : J.list(j['operators'], (x) => PersonRef.fromJson(J.map(x))),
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
        hasTexpasport: j['has_texpasport'] == null ? null : J.boolean(j['has_texpasport']),
        hasTexpasportBack: j['has_texpasport_back'] == null ? null : J.boolean(j['has_texpasport_back']),
        approvalStatus: j['approval_status'] == null ? null : J.str(j['approval_status']),
        approvalReason: j['approval_reason'] == null ? null : J.str(j['approval_reason']),
        reviewedAt: j['reviewed_at'] == null ? null : J.str(j['reviewed_at']),
        notes: j['notes'] == null ? null : J.str(j['notes']),
        createdAt: J.str(j['created_at']),
        services: j['services'] == null ? null : J.list(j['services'], (x) => EquipmentService.fromJson(J.map(x))),
        make: j['make'] == null ? null : J.str(j['make']),
        model: j['model'] == null ? null : J.str(j['model']),
        year: j['year'] == null ? null : J.int_(j['year']),
        horsepower: j['horsepower'] == null ? null : J.int_(j['horsepower']),
        plateNumber: j['plate_number'] == null ? null : J.str(j['plate_number']),
        photos: j['photos'] == null ? null : J.list(j['photos'], (x) => J.str(x)),
        baseLat: j['base_lat'] == null ? null : J.dbl(j['base_lat']),
        baseLng: j['base_lng'] == null ? null : J.dbl(j['base_lng']),
        serviceRadiusKm: j['service_radius_km'] == null ? null : J.int_(j['service_radius_km']),
        haPerDay: j['ha_per_day'] == null ? null : J.dbl(j['ha_per_day']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'is_mine': isMine,
        'owner': owner?.toJson(),
        'operators': operators?.map((e) => e.toJson()).toList(),
        'serial_number': serialNumber,
        'category_id': categoryId,
        'type_other': typeOther,
        'type_slug': typeSlug,
        'type_name': typeName,
        'category': category?.toJson(),
        'functions': functions.map((e) => e.toJson()).toList(),
        'function_ids': functionIds,
        'tracking_status': trackingStatus,
        'last_lat': lastLat,
        'last_lng': lastLng,
        'last_location_at': lastLocationAt,
        'is_active': isActive,
        'has_texpasport': hasTexpasport,
        'has_texpasport_back': hasTexpasportBack,
        'approval_status': approvalStatus,
        'approval_reason': approvalReason,
        'reviewed_at': reviewedAt,
        'notes': notes,
        'created_at': createdAt,
        'services': services?.map((e) => e.toJson()).toList(),
        'make': make,
        'model': model,
        'year': year,
        'horsepower': horsepower,
        'plate_number': plateNumber,
        'photos': photos,
        'base_lat': baseLat,
        'base_lng': baseLng,
        'service_radius_km': serviceRadiusKm,
        'ha_per_day': haPerDay,
      };

  Equipment copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? isMine = _unset,
    Object? owner = _unset,
    Object? operators = _unset,
    Object? serialNumber = _unset,
    Object? categoryId = _unset,
    Object? typeOther = _unset,
    Object? typeSlug = _unset,
    Object? typeName = _unset,
    Object? category = _unset,
    Object? functions = _unset,
    Object? functionIds = _unset,
    Object? trackingStatus = _unset,
    Object? lastLat = _unset,
    Object? lastLng = _unset,
    Object? lastLocationAt = _unset,
    Object? isActive = _unset,
    Object? hasTexpasport = _unset,
    Object? hasTexpasportBack = _unset,
    Object? approvalStatus = _unset,
    Object? approvalReason = _unset,
    Object? reviewedAt = _unset,
    Object? notes = _unset,
    Object? createdAt = _unset,
    Object? services = _unset,
    Object? make = _unset,
    Object? model = _unset,
    Object? year = _unset,
    Object? horsepower = _unset,
    Object? plateNumber = _unset,
    Object? photos = _unset,
    Object? baseLat = _unset,
    Object? baseLng = _unset,
    Object? serviceRadiusKm = _unset,
    Object? haPerDay = _unset,
  }) =>
      Equipment(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        isMine: identical(isMine, _unset) ? this.isMine : isMine as bool?,
        owner: identical(owner, _unset) ? this.owner : owner as PersonRef?,
        operators: identical(operators, _unset) ? this.operators : operators as List<PersonRef>?,
        serialNumber: identical(serialNumber, _unset) ? this.serialNumber : serialNumber as String?,
        categoryId: identical(categoryId, _unset) ? this.categoryId : categoryId as int?,
        typeOther: identical(typeOther, _unset) ? this.typeOther : typeOther as String?,
        typeSlug: identical(typeSlug, _unset) ? this.typeSlug : typeSlug as String,
        typeName: identical(typeName, _unset) ? this.typeName : typeName as String,
        category: identical(category, _unset) ? this.category : category as Category?,
        functions: identical(functions, _unset) ? this.functions : functions as List<Category>,
        functionIds: identical(functionIds, _unset) ? this.functionIds : functionIds as List<int>,
        trackingStatus: identical(trackingStatus, _unset) ? this.trackingStatus : trackingStatus as String,
        lastLat: identical(lastLat, _unset) ? this.lastLat : lastLat as double?,
        lastLng: identical(lastLng, _unset) ? this.lastLng : lastLng as double?,
        lastLocationAt: identical(lastLocationAt, _unset) ? this.lastLocationAt : lastLocationAt as String?,
        isActive: identical(isActive, _unset) ? this.isActive : isActive as bool,
        hasTexpasport: identical(hasTexpasport, _unset) ? this.hasTexpasport : hasTexpasport as bool?,
        hasTexpasportBack: identical(hasTexpasportBack, _unset) ? this.hasTexpasportBack : hasTexpasportBack as bool?,
        approvalStatus: identical(approvalStatus, _unset) ? this.approvalStatus : approvalStatus as String?,
        approvalReason: identical(approvalReason, _unset) ? this.approvalReason : approvalReason as String?,
        reviewedAt: identical(reviewedAt, _unset) ? this.reviewedAt : reviewedAt as String?,
        notes: identical(notes, _unset) ? this.notes : notes as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
        services: identical(services, _unset) ? this.services : services as List<EquipmentService>?,
        make: identical(make, _unset) ? this.make : make as String?,
        model: identical(model, _unset) ? this.model : model as String?,
        year: identical(year, _unset) ? this.year : year as int?,
        horsepower: identical(horsepower, _unset) ? this.horsepower : horsepower as int?,
        plateNumber: identical(plateNumber, _unset) ? this.plateNumber : plateNumber as String?,
        photos: identical(photos, _unset) ? this.photos : photos as List<String>?,
        baseLat: identical(baseLat, _unset) ? this.baseLat : baseLat as double?,
        baseLng: identical(baseLng, _unset) ? this.baseLng : baseLng as double?,
        serviceRadiusKm: identical(serviceRadiusKm, _unset) ? this.serviceRadiusKm : serviceRadiusKm as int?,
        haPerDay: identical(haPerDay, _unset) ? this.haPerDay : haPerDay as double?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Equipment &&
          id == other.id &&
          name == other.name &&
          isMine == other.isMine &&
          owner == other.owner &&
          _deep.equals(operators, other.operators) &&
          serialNumber == other.serialNumber &&
          categoryId == other.categoryId &&
          typeOther == other.typeOther &&
          typeSlug == other.typeSlug &&
          typeName == other.typeName &&
          category == other.category &&
          _deep.equals(functions, other.functions) &&
          _deep.equals(functionIds, other.functionIds) &&
          trackingStatus == other.trackingStatus &&
          lastLat == other.lastLat &&
          lastLng == other.lastLng &&
          lastLocationAt == other.lastLocationAt &&
          isActive == other.isActive &&
          hasTexpasport == other.hasTexpasport &&
          hasTexpasportBack == other.hasTexpasportBack &&
          approvalStatus == other.approvalStatus &&
          approvalReason == other.approvalReason &&
          reviewedAt == other.reviewedAt &&
          notes == other.notes &&
          createdAt == other.createdAt &&
          _deep.equals(services, other.services) &&
          make == other.make &&
          model == other.model &&
          year == other.year &&
          horsepower == other.horsepower &&
          plateNumber == other.plateNumber &&
          _deep.equals(photos, other.photos) &&
          baseLat == other.baseLat &&
          baseLng == other.baseLng &&
          serviceRadiusKm == other.serviceRadiusKm &&
          haPerDay == other.haPerDay;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        isMine,
        owner,
        _deep.hash(operators),
        serialNumber,
        categoryId,
        typeOther,
        typeSlug,
        typeName,
        category,
        _deep.hash(functions),
        _deep.hash(functionIds),
        trackingStatus,
        lastLat,
        lastLng,
        lastLocationAt,
        isActive,
        hasTexpasport,
        hasTexpasportBack,
        approvalStatus,
        approvalReason,
        reviewedAt,
        notes,
        createdAt,
        _deep.hash(services),
        make,
        model,
        year,
        horsepower,
        plateNumber,
        _deep.hash(photos),
        baseLat,
        baseLng,
        serviceRadiusKm,
        haPerDay,
      ]);
}

@immutable
class EquipmentService {
  const EquipmentService({
    required this.categoryId,
    required this.slug,
    required this.name,
    this.pricePerHa,
    this.haPerDay,
  });

  final int categoryId;
  final String slug;
  final String name;
  final double? pricePerHa;
  final double? haPerDay;

  factory EquipmentService.fromJson(Map<String, dynamic> j) => EquipmentService(
        categoryId: J.int_(j['category_id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        pricePerHa: j['price_per_ha'] == null ? null : J.dbl(j['price_per_ha']),
        haPerDay: j['ha_per_day'] == null ? null : J.dbl(j['ha_per_day']),
      );

  Map<String, dynamic> toJson() => {
        'category_id': categoryId,
        'slug': slug,
        'name': name,
        'price_per_ha': pricePerHa,
        'ha_per_day': haPerDay,
      };

  EquipmentService copyWith({
    Object? categoryId = _unset,
    Object? slug = _unset,
    Object? name = _unset,
    Object? pricePerHa = _unset,
    Object? haPerDay = _unset,
  }) =>
      EquipmentService(
        categoryId: identical(categoryId, _unset) ? this.categoryId : categoryId as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as String,
        pricePerHa: identical(pricePerHa, _unset) ? this.pricePerHa : pricePerHa as double?,
        haPerDay: identical(haPerDay, _unset) ? this.haPerDay : haPerDay as double?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EquipmentService &&
          categoryId == other.categoryId &&
          slug == other.slug &&
          name == other.name &&
          pricePerHa == other.pricePerHa &&
          haPerDay == other.haPerDay;

  @override
  int get hashCode => Object.hashAll([
        categoryId,
        slug,
        name,
        pricePerHa,
        haPerDay,
      ]);
}

@immutable
class GeoJsonPolygon {
  const GeoJsonPolygon({
    required this.type,
    required this.coordinates,
  });

  final String type;
  final List<List<List<double>>> coordinates;

  factory GeoJsonPolygon.fromJson(Map<String, dynamic> j) => GeoJsonPolygon(
        type: J.str(j['type']),
        coordinates: J.list(j['coordinates'], (x) => J.list(x, (x) => J.list(x, (x) => J.dbl(x)))),
      );

  Map<String, dynamic> toJson() => {
        'type': type,
        'coordinates': coordinates,
      };

  GeoJsonPolygon copyWith({
    Object? type = _unset,
    Object? coordinates = _unset,
  }) =>
      GeoJsonPolygon(
        type: identical(type, _unset) ? this.type : type as String,
        coordinates: identical(coordinates, _unset) ? this.coordinates : coordinates as List<List<List<double>>>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoJsonPolygon &&
          type == other.type &&
          _deep.equals(coordinates, other.coordinates);

  @override
  int get hashCode => Object.hashAll([
        type,
        _deep.hash(coordinates),
      ]);
}

@immutable
class Farm {
  const Farm({
    required this.id,
    required this.name,
    this.address,
    this.region,
    this.regionLabel,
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
  });

  final int id;
  final String name;
  final String? address;
  /// A config/cities.php slug (Azerbaijan's places).
  final String? region;
  /// The region's name in the request language.
  final String? regionLabel;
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

  factory Farm.fromJson(Map<String, dynamic> j) => Farm(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        address: j['address'] == null ? null : J.str(j['address']),
        region: j['region'] == null ? null : J.str(j['region']),
        regionLabel: j['region_label'] == null ? null : J.str(j['region_label']),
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'region': region,
        'region_label': regionLabel,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'size_hectares': sizeHectares,
        'primary_crop': primaryCrop,
        'soil_type': soilType,
        'notes': notes,
        'boundary': boundary?.toJson(),
        'sectors': sectors?.map((e) => e.toJson()).toList(),
        'created_at': createdAt,
      };

  Farm copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? address = _unset,
    Object? region = _unset,
    Object? regionLabel = _unset,
    Object? country = _unset,
    Object? latitude = _unset,
    Object? longitude = _unset,
    Object? sizeHectares = _unset,
    Object? primaryCrop = _unset,
    Object? soilType = _unset,
    Object? notes = _unset,
    Object? boundary = _unset,
    Object? sectors = _unset,
    Object? createdAt = _unset,
  }) =>
      Farm(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        address: identical(address, _unset) ? this.address : address as String?,
        region: identical(region, _unset) ? this.region : region as String?,
        regionLabel: identical(regionLabel, _unset) ? this.regionLabel : regionLabel as String?,
        country: identical(country, _unset) ? this.country : country as String?,
        latitude: identical(latitude, _unset) ? this.latitude : latitude as double,
        longitude: identical(longitude, _unset) ? this.longitude : longitude as double,
        sizeHectares: identical(sizeHectares, _unset) ? this.sizeHectares : sizeHectares as double?,
        primaryCrop: identical(primaryCrop, _unset) ? this.primaryCrop : primaryCrop as String?,
        soilType: identical(soilType, _unset) ? this.soilType : soilType as String?,
        notes: identical(notes, _unset) ? this.notes : notes as String?,
        boundary: identical(boundary, _unset) ? this.boundary : boundary as GeoJsonPolygon?,
        sectors: identical(sectors, _unset) ? this.sectors : sectors as List<Sector>?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Farm &&
          id == other.id &&
          name == other.name &&
          address == other.address &&
          region == other.region &&
          regionLabel == other.regionLabel &&
          country == other.country &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          sizeHectares == other.sizeHectares &&
          primaryCrop == other.primaryCrop &&
          soilType == other.soilType &&
          notes == other.notes &&
          boundary == other.boundary &&
          _deep.equals(sectors, other.sectors) &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        address,
        region,
        regionLabel,
        country,
        latitude,
        longitude,
        sizeHectares,
        primaryCrop,
        soilType,
        notes,
        boundary,
        _deep.hash(sectors),
        createdAt,
      ]);
}

@immutable
class Sector {
  const Sector({
    required this.id,
    required this.slug,
    required this.name,
    this.icon,
  });

  final int id;
  final String slug;
  final String name;
  final String? icon;

  factory Sector.fromJson(Map<String, dynamic> j) => Sector(
        id: J.int_(j['id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        icon: j['icon'] == null ? null : J.str(j['icon']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'icon': icon,
      };

  Sector copyWith({
    Object? id = _unset,
    Object? slug = _unset,
    Object? name = _unset,
    Object? icon = _unset,
  }) =>
      Sector(
        id: identical(id, _unset) ? this.id : id as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as String,
        icon: identical(icon, _unset) ? this.icon : icon as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Sector &&
          id == other.id &&
          slug == other.slug &&
          name == other.name &&
          icon == other.icon;

  @override
  int get hashCode => Object.hashAll([
        id,
        slug,
        name,
        icon,
      ]);
}

@immutable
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
    this.submittedAt,
    this.createdAt,
    this.queue,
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
  /// When it last went to the moderation queue (admin lists).
  final String? submittedAt;
  final String? createdAt;
  /// Admin review of a pending listing: its place in the queue.
  final ModerationQueue? queue;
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
        submittedAt: j['submitted_at'] == null ? null : J.str(j['submitted_at']),
        createdAt: j['created_at'] == null ? null : J.str(j['created_at']),
        queue: j['queue'] == null ? null : ModerationQueue.fromJson(J.map(j['queue'])),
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'category_id': categoryId,
        'category': category?.toJson(),
        'category_path': categoryPath?.map((e) => e.toJson()).toList(),
        'title': title,
        'description': description,
        'status': status,
        'price': price,
        'price_unit': priceUnit,
        'currency': currency,
        'unit': unit,
        'quantity_available': quantityAvailable,
        'location': location.toJson(),
        'distance_km': distanceKm,
        'attributes': attributes,
        'rating_avg': ratingAvg,
        'rating_count': ratingCount,
        'photo_url': photoUrl,
        'photos': photos,
        'video_url': videoUrl,
        'approval_status': approvalStatus,
        'approved_at': approvedAt,
        'submitted_at': submittedAt,
        'created_at': createdAt,
        'queue': queue?.toJson(),
        'rejection_reason': rejectionReason,
        'is_premium': isPremium,
        'premium_until': premiumUntil,
        'sale_mode': saleMode,
        'lot_grade': lotGrade,
        'auction': auction?.toJson(),
        'source': source,
        'is_external': isExternal,
        'external_url': externalUrl,
        'external_store_name': externalStoreName,
        'provider': provider?.toJson(),
      };

  Listing copyWith({
    Object? id = _unset,
    Object? type = _unset,
    Object? categoryId = _unset,
    Object? category = _unset,
    Object? categoryPath = _unset,
    Object? title = _unset,
    Object? description = _unset,
    Object? status = _unset,
    Object? price = _unset,
    Object? priceUnit = _unset,
    Object? currency = _unset,
    Object? unit = _unset,
    Object? quantityAvailable = _unset,
    Object? location = _unset,
    Object? distanceKm = _unset,
    Object? attributes = _unset,
    Object? ratingAvg = _unset,
    Object? ratingCount = _unset,
    Object? photoUrl = _unset,
    Object? photos = _unset,
    Object? videoUrl = _unset,
    Object? approvalStatus = _unset,
    Object? approvedAt = _unset,
    Object? submittedAt = _unset,
    Object? createdAt = _unset,
    Object? queue = _unset,
    Object? rejectionReason = _unset,
    Object? isPremium = _unset,
    Object? premiumUntil = _unset,
    Object? saleMode = _unset,
    Object? lotGrade = _unset,
    Object? auction = _unset,
    Object? source = _unset,
    Object? isExternal = _unset,
    Object? externalUrl = _unset,
    Object? externalStoreName = _unset,
    Object? provider = _unset,
  }) =>
      Listing(
        id: identical(id, _unset) ? this.id : id as int,
        type: identical(type, _unset) ? this.type : type as String,
        categoryId: identical(categoryId, _unset) ? this.categoryId : categoryId as int,
        category: identical(category, _unset) ? this.category : category as Category?,
        categoryPath: identical(categoryPath, _unset) ? this.categoryPath : categoryPath as List<CategoryPathNode>?,
        title: identical(title, _unset) ? this.title : title as String,
        description: identical(description, _unset) ? this.description : description as String?,
        status: identical(status, _unset) ? this.status : status as String,
        price: identical(price, _unset) ? this.price : price as double?,
        priceUnit: identical(priceUnit, _unset) ? this.priceUnit : priceUnit as String?,
        currency: identical(currency, _unset) ? this.currency : currency as String,
        unit: identical(unit, _unset) ? this.unit : unit as String?,
        quantityAvailable: identical(quantityAvailable, _unset) ? this.quantityAvailable : quantityAvailable as double?,
        location: identical(location, _unset) ? this.location : location as ListingLocation,
        distanceKm: identical(distanceKm, _unset) ? this.distanceKm : distanceKm as double?,
        attributes: identical(attributes, _unset) ? this.attributes : attributes as Map<String, dynamic>,
        ratingAvg: identical(ratingAvg, _unset) ? this.ratingAvg : ratingAvg as double,
        ratingCount: identical(ratingCount, _unset) ? this.ratingCount : ratingCount as int,
        photoUrl: identical(photoUrl, _unset) ? this.photoUrl : photoUrl as String?,
        photos: identical(photos, _unset) ? this.photos : photos as List<String>,
        videoUrl: identical(videoUrl, _unset) ? this.videoUrl : videoUrl as String?,
        approvalStatus: identical(approvalStatus, _unset) ? this.approvalStatus : approvalStatus as String?,
        approvedAt: identical(approvedAt, _unset) ? this.approvedAt : approvedAt as String?,
        submittedAt: identical(submittedAt, _unset) ? this.submittedAt : submittedAt as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String?,
        queue: identical(queue, _unset) ? this.queue : queue as ModerationQueue?,
        rejectionReason: identical(rejectionReason, _unset) ? this.rejectionReason : rejectionReason as String?,
        isPremium: identical(isPremium, _unset) ? this.isPremium : isPremium as bool?,
        premiumUntil: identical(premiumUntil, _unset) ? this.premiumUntil : premiumUntil as String?,
        saleMode: identical(saleMode, _unset) ? this.saleMode : saleMode as String?,
        lotGrade: identical(lotGrade, _unset) ? this.lotGrade : lotGrade as String?,
        auction: identical(auction, _unset) ? this.auction : auction as AuctionSummary?,
        source: identical(source, _unset) ? this.source : source as String?,
        isExternal: identical(isExternal, _unset) ? this.isExternal : isExternal as bool?,
        externalUrl: identical(externalUrl, _unset) ? this.externalUrl : externalUrl as String?,
        externalStoreName: identical(externalStoreName, _unset) ? this.externalStoreName : externalStoreName as String?,
        provider: identical(provider, _unset) ? this.provider : provider as User?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Listing &&
          id == other.id &&
          type == other.type &&
          categoryId == other.categoryId &&
          category == other.category &&
          _deep.equals(categoryPath, other.categoryPath) &&
          title == other.title &&
          description == other.description &&
          status == other.status &&
          price == other.price &&
          priceUnit == other.priceUnit &&
          currency == other.currency &&
          unit == other.unit &&
          quantityAvailable == other.quantityAvailable &&
          location == other.location &&
          distanceKm == other.distanceKm &&
          _deep.equals(attributes, other.attributes) &&
          ratingAvg == other.ratingAvg &&
          ratingCount == other.ratingCount &&
          photoUrl == other.photoUrl &&
          _deep.equals(photos, other.photos) &&
          videoUrl == other.videoUrl &&
          approvalStatus == other.approvalStatus &&
          approvedAt == other.approvedAt &&
          submittedAt == other.submittedAt &&
          createdAt == other.createdAt &&
          queue == other.queue &&
          rejectionReason == other.rejectionReason &&
          isPremium == other.isPremium &&
          premiumUntil == other.premiumUntil &&
          saleMode == other.saleMode &&
          lotGrade == other.lotGrade &&
          auction == other.auction &&
          source == other.source &&
          isExternal == other.isExternal &&
          externalUrl == other.externalUrl &&
          externalStoreName == other.externalStoreName &&
          provider == other.provider;

  @override
  int get hashCode => Object.hashAll([
        id,
        type,
        categoryId,
        category,
        _deep.hash(categoryPath),
        title,
        description,
        status,
        price,
        priceUnit,
        currency,
        unit,
        quantityAvailable,
        location,
        distanceKm,
        _deep.hash(attributes),
        ratingAvg,
        ratingCount,
        photoUrl,
        _deep.hash(photos),
        videoUrl,
        approvalStatus,
        approvedAt,
        submittedAt,
        createdAt,
        queue,
        rejectionReason,
        isPremium,
        premiumUntil,
        saleMode,
        lotGrade,
        auction,
        source,
        isExternal,
        externalUrl,
        externalStoreName,
        provider,
      ]);
}

@immutable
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'description': description,
        'location': location,
        'lat': lat,
        'lng': lng,
        'photo_url': photoUrl,
        'status': status,
        'starts_at': startsAt,
        'ends_at': endsAt,
        'seconds_until_start': secondsUntilStart,
        'seconds_until_end': secondsUntilEnd,
        'lot_interval_seconds': lotIntervalSeconds,
        'inspection_note': inspectionNote,
        'lot_count': lotCount,
        'lots': lots?.map((e) => e.toJson()).toList(),
        'server_time': serverTime,
      };

  AuctionEvent copyWith({
    Object? id = _unset,
    Object? slug = _unset,
    Object? title = _unset,
    Object? description = _unset,
    Object? location = _unset,
    Object? lat = _unset,
    Object? lng = _unset,
    Object? photoUrl = _unset,
    Object? status = _unset,
    Object? startsAt = _unset,
    Object? endsAt = _unset,
    Object? secondsUntilStart = _unset,
    Object? secondsUntilEnd = _unset,
    Object? lotIntervalSeconds = _unset,
    Object? inspectionNote = _unset,
    Object? lotCount = _unset,
    Object? lots = _unset,
    Object? serverTime = _unset,
  }) =>
      AuctionEvent(
        id: identical(id, _unset) ? this.id : id as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        title: identical(title, _unset) ? this.title : title as String,
        description: identical(description, _unset) ? this.description : description as String?,
        location: identical(location, _unset) ? this.location : location as String?,
        lat: identical(lat, _unset) ? this.lat : lat as double?,
        lng: identical(lng, _unset) ? this.lng : lng as double?,
        photoUrl: identical(photoUrl, _unset) ? this.photoUrl : photoUrl as String?,
        status: identical(status, _unset) ? this.status : status as String,
        startsAt: identical(startsAt, _unset) ? this.startsAt : startsAt as String?,
        endsAt: identical(endsAt, _unset) ? this.endsAt : endsAt as String?,
        secondsUntilStart: identical(secondsUntilStart, _unset) ? this.secondsUntilStart : secondsUntilStart as int,
        secondsUntilEnd: identical(secondsUntilEnd, _unset) ? this.secondsUntilEnd : secondsUntilEnd as int,
        lotIntervalSeconds: identical(lotIntervalSeconds, _unset) ? this.lotIntervalSeconds : lotIntervalSeconds as int,
        inspectionNote: identical(inspectionNote, _unset) ? this.inspectionNote : inspectionNote as String?,
        lotCount: identical(lotCount, _unset) ? this.lotCount : lotCount as int?,
        lots: identical(lots, _unset) ? this.lots : lots as List<Auction>?,
        serverTime: identical(serverTime, _unset) ? this.serverTime : serverTime as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuctionEvent &&
          id == other.id &&
          slug == other.slug &&
          title == other.title &&
          description == other.description &&
          location == other.location &&
          lat == other.lat &&
          lng == other.lng &&
          photoUrl == other.photoUrl &&
          status == other.status &&
          startsAt == other.startsAt &&
          endsAt == other.endsAt &&
          secondsUntilStart == other.secondsUntilStart &&
          secondsUntilEnd == other.secondsUntilEnd &&
          lotIntervalSeconds == other.lotIntervalSeconds &&
          inspectionNote == other.inspectionNote &&
          lotCount == other.lotCount &&
          _deep.equals(lots, other.lots) &&
          serverTime == other.serverTime;

  @override
  int get hashCode => Object.hashAll([
        id,
        slug,
        title,
        description,
        location,
        lat,
        lng,
        photoUrl,
        status,
        startsAt,
        endsAt,
        secondsUntilStart,
        secondsUntilEnd,
        lotIntervalSeconds,
        inspectionNote,
        lotCount,
        _deep.hash(lots),
        serverTime,
      ]);
}

@immutable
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'starting_price': startingPrice,
        'current_price': currentPrice,
        'min_next_bid': minNextBid,
        'buy_now_price': buyNowPrice,
        'can_buy_now': canBuyNow,
        'bid_count': bidCount,
        'ends_at': endsAt,
        'reserve_met': reserveMet,
        'has_reserve': hasReserve,
        'duration_days': durationDays,
        'scheduled_start_at': scheduledStartAt,
        'reserve_price': reservePrice,
      };

  AuctionSummary copyWith({
    Object? id = _unset,
    Object? status = _unset,
    Object? startingPrice = _unset,
    Object? currentPrice = _unset,
    Object? minNextBid = _unset,
    Object? buyNowPrice = _unset,
    Object? canBuyNow = _unset,
    Object? bidCount = _unset,
    Object? endsAt = _unset,
    Object? reserveMet = _unset,
    Object? hasReserve = _unset,
    Object? durationDays = _unset,
    Object? scheduledStartAt = _unset,
    Object? reservePrice = _unset,
  }) =>
      AuctionSummary(
        id: identical(id, _unset) ? this.id : id as int,
        status: identical(status, _unset) ? this.status : status as String,
        startingPrice: identical(startingPrice, _unset) ? this.startingPrice : startingPrice as double,
        currentPrice: identical(currentPrice, _unset) ? this.currentPrice : currentPrice as double?,
        minNextBid: identical(minNextBid, _unset) ? this.minNextBid : minNextBid as double,
        buyNowPrice: identical(buyNowPrice, _unset) ? this.buyNowPrice : buyNowPrice as double?,
        canBuyNow: identical(canBuyNow, _unset) ? this.canBuyNow : canBuyNow as bool,
        bidCount: identical(bidCount, _unset) ? this.bidCount : bidCount as int,
        endsAt: identical(endsAt, _unset) ? this.endsAt : endsAt as String?,
        reserveMet: identical(reserveMet, _unset) ? this.reserveMet : reserveMet as bool?,
        hasReserve: identical(hasReserve, _unset) ? this.hasReserve : hasReserve as bool,
        durationDays: identical(durationDays, _unset) ? this.durationDays : durationDays as int,
        scheduledStartAt: identical(scheduledStartAt, _unset) ? this.scheduledStartAt : scheduledStartAt as String?,
        reservePrice: identical(reservePrice, _unset) ? this.reservePrice : reservePrice as double?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuctionSummary &&
          id == other.id &&
          status == other.status &&
          startingPrice == other.startingPrice &&
          currentPrice == other.currentPrice &&
          minNextBid == other.minNextBid &&
          buyNowPrice == other.buyNowPrice &&
          canBuyNow == other.canBuyNow &&
          bidCount == other.bidCount &&
          endsAt == other.endsAt &&
          reserveMet == other.reserveMet &&
          hasReserve == other.hasReserve &&
          durationDays == other.durationDays &&
          scheduledStartAt == other.scheduledStartAt &&
          reservePrice == other.reservePrice;

  @override
  int get hashCode => Object.hashAll([
        id,
        status,
        startingPrice,
        currentPrice,
        minNextBid,
        buyNowPrice,
        canBuyNow,
        bidCount,
        endsAt,
        reserveMet,
        hasReserve,
        durationDays,
        scheduledStartAt,
        reservePrice,
      ]);
}

@immutable
class AuctionBid {
  const AuctionBid({
    required this.id,
    required this.aliasNo,
    required this.amount,
    required this.kind,
    required this.createdAt,
    required this.isMe,
  });

  final int id;
  final int aliasNo;
  final double amount;
  final String kind;
  final String createdAt;
  final bool isMe;

  factory AuctionBid.fromJson(Map<String, dynamic> j) => AuctionBid(
        id: J.int_(j['id']),
        aliasNo: J.int_(j['alias_no']),
        amount: J.dbl(j['amount']),
        kind: J.str(j['kind']),
        createdAt: J.str(j['created_at']),
        isMe: J.boolean(j['is_me']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'alias_no': aliasNo,
        'amount': amount,
        'kind': kind,
        'created_at': createdAt,
        'is_me': isMe,
      };

  AuctionBid copyWith({
    Object? id = _unset,
    Object? aliasNo = _unset,
    Object? amount = _unset,
    Object? kind = _unset,
    Object? createdAt = _unset,
    Object? isMe = _unset,
  }) =>
      AuctionBid(
        id: identical(id, _unset) ? this.id : id as int,
        aliasNo: identical(aliasNo, _unset) ? this.aliasNo : aliasNo as int,
        amount: identical(amount, _unset) ? this.amount : amount as double,
        kind: identical(kind, _unset) ? this.kind : kind as String,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
        isMe: identical(isMe, _unset) ? this.isMe : isMe as bool,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuctionBid &&
          id == other.id &&
          aliasNo == other.aliasNo &&
          amount == other.amount &&
          kind == other.kind &&
          createdAt == other.createdAt &&
          isMe == other.isMe;

  @override
  int get hashCode => Object.hashAll([
        id,
        aliasNo,
        amount,
        kind,
        createdAt,
        isMe,
      ]);
}

@immutable
class Auction {
  const Auction({
    required this.id,
    required this.status,
    this.attentionReason,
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
  });

  final int id;
  final String status;
  /// Admin lists: why the work inbox flagged it.
  final String? attentionReason;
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

  factory Auction.fromJson(Map<String, dynamic> j) => Auction(
        id: J.int_(j['id']),
        status: J.str(j['status']),
        attentionReason: j['attention_reason'] == null ? null : J.str(j['attention_reason']),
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'attention_reason': attentionReason,
        'currency': currency,
        'listing_id': listingId,
        'listing': listing?.toJson(),
        'seller_id': sellerId,
        'event_id': eventId,
        'event': event?.toJson(),
        'lot_number': lotNumber,
        'starting_price': startingPrice,
        'current_price': currentPrice,
        'min_next_bid': minNextBid,
        'increment': increment,
        'bid_count': bidCount,
        'bidder_count': bidderCount,
        'buy_now_price': buyNowPrice,
        'can_buy_now': canBuyNow,
        'bought_now_at': boughtNowAt,
        'has_reserve': hasReserve,
        'reserve_met': reserveMet,
        'duration_days': durationDays,
        'scheduled_start_at': scheduledStartAt,
        'starts_at': startsAt,
        'ends_at': endsAt,
        'original_ends_at': originalEndsAt,
        'extension_count': extensionCount,
        'is_extended': isExtended,
        'seconds_left': secondsLeft,
        'closed_at': closedAt,
        'reserve_decision_due_at': reserveDecisionDueAt,
        'payment_due_at': paymentDueAt,
        'leading_alias_no': leadingAliasNo,
        'winner_alias_no': winnerAliasNo,
        'hammer_price': hammerPrice,
        'watchers_count': watchersCount,
        'server_time': serverTime,
        'my_alias_no': myAliasNo,
        'my_max_bid': myMaxBid,
        'am_leading': amLeading,
        'i_won': iWon,
        'is_watching': isWatching,
        'is_seller': isSeller,
        'can_bid': canBid,
        'needs_sima': needsSima,
        'can_buy_now_now': canBuyNowNow,
        'can_cancel': canCancel,
        'can_accept_reserve': canAcceptReserve,
        'can_relist': canRelist,
        'reserve_price': reservePrice,
        'run_no': runNo,
        'runs_used': runsUsed,
        'runs_allowed': runsAllowed,
        'order': order?.toJson(),
      };

  Auction copyWith({
    Object? id = _unset,
    Object? status = _unset,
    Object? attentionReason = _unset,
    Object? currency = _unset,
    Object? listingId = _unset,
    Object? listing = _unset,
    Object? sellerId = _unset,
    Object? eventId = _unset,
    Object? event = _unset,
    Object? lotNumber = _unset,
    Object? startingPrice = _unset,
    Object? currentPrice = _unset,
    Object? minNextBid = _unset,
    Object? increment = _unset,
    Object? bidCount = _unset,
    Object? bidderCount = _unset,
    Object? buyNowPrice = _unset,
    Object? canBuyNow = _unset,
    Object? boughtNowAt = _unset,
    Object? hasReserve = _unset,
    Object? reserveMet = _unset,
    Object? durationDays = _unset,
    Object? scheduledStartAt = _unset,
    Object? startsAt = _unset,
    Object? endsAt = _unset,
    Object? originalEndsAt = _unset,
    Object? extensionCount = _unset,
    Object? isExtended = _unset,
    Object? secondsLeft = _unset,
    Object? closedAt = _unset,
    Object? reserveDecisionDueAt = _unset,
    Object? paymentDueAt = _unset,
    Object? leadingAliasNo = _unset,
    Object? winnerAliasNo = _unset,
    Object? hammerPrice = _unset,
    Object? watchersCount = _unset,
    Object? serverTime = _unset,
    Object? myAliasNo = _unset,
    Object? myMaxBid = _unset,
    Object? amLeading = _unset,
    Object? iWon = _unset,
    Object? isWatching = _unset,
    Object? isSeller = _unset,
    Object? canBid = _unset,
    Object? needsSima = _unset,
    Object? canBuyNowNow = _unset,
    Object? canCancel = _unset,
    Object? canAcceptReserve = _unset,
    Object? canRelist = _unset,
    Object? reservePrice = _unset,
    Object? runNo = _unset,
    Object? runsUsed = _unset,
    Object? runsAllowed = _unset,
    Object? order = _unset,
  }) =>
      Auction(
        id: identical(id, _unset) ? this.id : id as int,
        status: identical(status, _unset) ? this.status : status as String,
        attentionReason: identical(attentionReason, _unset) ? this.attentionReason : attentionReason as String?,
        currency: identical(currency, _unset) ? this.currency : currency as String,
        listingId: identical(listingId, _unset) ? this.listingId : listingId as int,
        listing: identical(listing, _unset) ? this.listing : listing as Listing?,
        sellerId: identical(sellerId, _unset) ? this.sellerId : sellerId as int,
        eventId: identical(eventId, _unset) ? this.eventId : eventId as int?,
        event: identical(event, _unset) ? this.event : event as AuctionEvent?,
        lotNumber: identical(lotNumber, _unset) ? this.lotNumber : lotNumber as int?,
        startingPrice: identical(startingPrice, _unset) ? this.startingPrice : startingPrice as double,
        currentPrice: identical(currentPrice, _unset) ? this.currentPrice : currentPrice as double?,
        minNextBid: identical(minNextBid, _unset) ? this.minNextBid : minNextBid as double,
        increment: identical(increment, _unset) ? this.increment : increment as double,
        bidCount: identical(bidCount, _unset) ? this.bidCount : bidCount as int,
        bidderCount: identical(bidderCount, _unset) ? this.bidderCount : bidderCount as int,
        buyNowPrice: identical(buyNowPrice, _unset) ? this.buyNowPrice : buyNowPrice as double?,
        canBuyNow: identical(canBuyNow, _unset) ? this.canBuyNow : canBuyNow as bool,
        boughtNowAt: identical(boughtNowAt, _unset) ? this.boughtNowAt : boughtNowAt as String?,
        hasReserve: identical(hasReserve, _unset) ? this.hasReserve : hasReserve as bool,
        reserveMet: identical(reserveMet, _unset) ? this.reserveMet : reserveMet as bool?,
        durationDays: identical(durationDays, _unset) ? this.durationDays : durationDays as int?,
        scheduledStartAt: identical(scheduledStartAt, _unset) ? this.scheduledStartAt : scheduledStartAt as String?,
        startsAt: identical(startsAt, _unset) ? this.startsAt : startsAt as String?,
        endsAt: identical(endsAt, _unset) ? this.endsAt : endsAt as String?,
        originalEndsAt: identical(originalEndsAt, _unset) ? this.originalEndsAt : originalEndsAt as String?,
        extensionCount: identical(extensionCount, _unset) ? this.extensionCount : extensionCount as int,
        isExtended: identical(isExtended, _unset) ? this.isExtended : isExtended as bool,
        secondsLeft: identical(secondsLeft, _unset) ? this.secondsLeft : secondsLeft as int,
        closedAt: identical(closedAt, _unset) ? this.closedAt : closedAt as String?,
        reserveDecisionDueAt: identical(reserveDecisionDueAt, _unset) ? this.reserveDecisionDueAt : reserveDecisionDueAt as String?,
        paymentDueAt: identical(paymentDueAt, _unset) ? this.paymentDueAt : paymentDueAt as String?,
        leadingAliasNo: identical(leadingAliasNo, _unset) ? this.leadingAliasNo : leadingAliasNo as int?,
        winnerAliasNo: identical(winnerAliasNo, _unset) ? this.winnerAliasNo : winnerAliasNo as int?,
        hammerPrice: identical(hammerPrice, _unset) ? this.hammerPrice : hammerPrice as double?,
        watchersCount: identical(watchersCount, _unset) ? this.watchersCount : watchersCount as int?,
        serverTime: identical(serverTime, _unset) ? this.serverTime : serverTime as String,
        myAliasNo: identical(myAliasNo, _unset) ? this.myAliasNo : myAliasNo as int?,
        myMaxBid: identical(myMaxBid, _unset) ? this.myMaxBid : myMaxBid as double?,
        amLeading: identical(amLeading, _unset) ? this.amLeading : amLeading as bool?,
        iWon: identical(iWon, _unset) ? this.iWon : iWon as bool?,
        isWatching: identical(isWatching, _unset) ? this.isWatching : isWatching as bool?,
        isSeller: identical(isSeller, _unset) ? this.isSeller : isSeller as bool?,
        canBid: identical(canBid, _unset) ? this.canBid : canBid as bool?,
        needsSima: identical(needsSima, _unset) ? this.needsSima : needsSima as bool?,
        canBuyNowNow: identical(canBuyNowNow, _unset) ? this.canBuyNowNow : canBuyNowNow as bool?,
        canCancel: identical(canCancel, _unset) ? this.canCancel : canCancel as bool?,
        canAcceptReserve: identical(canAcceptReserve, _unset) ? this.canAcceptReserve : canAcceptReserve as bool?,
        canRelist: identical(canRelist, _unset) ? this.canRelist : canRelist as bool?,
        reservePrice: identical(reservePrice, _unset) ? this.reservePrice : reservePrice as double?,
        runNo: identical(runNo, _unset) ? this.runNo : runNo as int?,
        runsUsed: identical(runsUsed, _unset) ? this.runsUsed : runsUsed as int?,
        runsAllowed: identical(runsAllowed, _unset) ? this.runsAllowed : runsAllowed as int?,
        order: identical(order, _unset) ? this.order : order as AuctionOrder?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Auction &&
          id == other.id &&
          status == other.status &&
          attentionReason == other.attentionReason &&
          currency == other.currency &&
          listingId == other.listingId &&
          listing == other.listing &&
          sellerId == other.sellerId &&
          eventId == other.eventId &&
          event == other.event &&
          lotNumber == other.lotNumber &&
          startingPrice == other.startingPrice &&
          currentPrice == other.currentPrice &&
          minNextBid == other.minNextBid &&
          increment == other.increment &&
          bidCount == other.bidCount &&
          bidderCount == other.bidderCount &&
          buyNowPrice == other.buyNowPrice &&
          canBuyNow == other.canBuyNow &&
          boughtNowAt == other.boughtNowAt &&
          hasReserve == other.hasReserve &&
          reserveMet == other.reserveMet &&
          durationDays == other.durationDays &&
          scheduledStartAt == other.scheduledStartAt &&
          startsAt == other.startsAt &&
          endsAt == other.endsAt &&
          originalEndsAt == other.originalEndsAt &&
          extensionCount == other.extensionCount &&
          isExtended == other.isExtended &&
          secondsLeft == other.secondsLeft &&
          closedAt == other.closedAt &&
          reserveDecisionDueAt == other.reserveDecisionDueAt &&
          paymentDueAt == other.paymentDueAt &&
          leadingAliasNo == other.leadingAliasNo &&
          winnerAliasNo == other.winnerAliasNo &&
          hammerPrice == other.hammerPrice &&
          watchersCount == other.watchersCount &&
          serverTime == other.serverTime &&
          myAliasNo == other.myAliasNo &&
          myMaxBid == other.myMaxBid &&
          amLeading == other.amLeading &&
          iWon == other.iWon &&
          isWatching == other.isWatching &&
          isSeller == other.isSeller &&
          canBid == other.canBid &&
          needsSima == other.needsSima &&
          canBuyNowNow == other.canBuyNowNow &&
          canCancel == other.canCancel &&
          canAcceptReserve == other.canAcceptReserve &&
          canRelist == other.canRelist &&
          reservePrice == other.reservePrice &&
          runNo == other.runNo &&
          runsUsed == other.runsUsed &&
          runsAllowed == other.runsAllowed &&
          order == other.order;

  @override
  int get hashCode => Object.hashAll([
        id,
        status,
        attentionReason,
        currency,
        listingId,
        listing,
        sellerId,
        eventId,
        event,
        lotNumber,
        startingPrice,
        currentPrice,
        minNextBid,
        increment,
        bidCount,
        bidderCount,
        buyNowPrice,
        canBuyNow,
        boughtNowAt,
        hasReserve,
        reserveMet,
        durationDays,
        scheduledStartAt,
        startsAt,
        endsAt,
        originalEndsAt,
        extensionCount,
        isExtended,
        secondsLeft,
        closedAt,
        reserveDecisionDueAt,
        paymentDueAt,
        leadingAliasNo,
        winnerAliasNo,
        hammerPrice,
        watchersCount,
        serverTime,
        myAliasNo,
        myMaxBid,
        amLeading,
        iWon,
        isWatching,
        isSeller,
        canBid,
        needsSima,
        canBuyNowNow,
        canCancel,
        canAcceptReserve,
        canRelist,
        reservePrice,
        runNo,
        runsUsed,
        runsAllowed,
        order,
      ]);
}

@immutable
class BidOutcome {
  const BidOutcome({
    required this.amLeading,
    required this.reason,
    required this.extended,
  });

  final bool amLeading;
  final String reason;
  final bool extended;

  factory BidOutcome.fromJson(Map<String, dynamic> j) => BidOutcome(
        amLeading: J.boolean(j['am_leading']),
        reason: J.str(j['reason']),
        extended: J.boolean(j['extended']),
      );

  Map<String, dynamic> toJson() => {
        'am_leading': amLeading,
        'reason': reason,
        'extended': extended,
      };

  BidOutcome copyWith({
    Object? amLeading = _unset,
    Object? reason = _unset,
    Object? extended = _unset,
  }) =>
      BidOutcome(
        amLeading: identical(amLeading, _unset) ? this.amLeading : amLeading as bool,
        reason: identical(reason, _unset) ? this.reason : reason as String,
        extended: identical(extended, _unset) ? this.extended : extended as bool,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BidOutcome &&
          amLeading == other.amLeading &&
          reason == other.reason &&
          extended == other.extended;

  @override
  int get hashCode => Object.hashAll([
        amLeading,
        reason,
        extended,
      ]);
}

@immutable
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
      );

  Map<String, dynamic> toJson() => {
        'auction_id': auctionId,
        'status': status,
        'current_price': currentPrice,
        'min_next_bid': minNextBid,
        'increment': increment,
        'bid_count': bidCount,
        'bidder_count': bidderCount,
        'ends_at': endsAt,
        'extension_count': extensionCount,
        'extended': extended,
        'reserve_met': reserveMet,
        'leading_alias_no': leadingAliasNo,
        'server_time': serverTime,
        'last_bid': lastBid.toJson(),
      };

  BidPlacedPayload copyWith({
    Object? auctionId = _unset,
    Object? status = _unset,
    Object? currentPrice = _unset,
    Object? minNextBid = _unset,
    Object? increment = _unset,
    Object? bidCount = _unset,
    Object? bidderCount = _unset,
    Object? endsAt = _unset,
    Object? extensionCount = _unset,
    Object? extended = _unset,
    Object? reserveMet = _unset,
    Object? leadingAliasNo = _unset,
    Object? serverTime = _unset,
    Object? lastBid = _unset,
  }) =>
      BidPlacedPayload(
        auctionId: identical(auctionId, _unset) ? this.auctionId : auctionId as int,
        status: identical(status, _unset) ? this.status : status as String,
        currentPrice: identical(currentPrice, _unset) ? this.currentPrice : currentPrice as double?,
        minNextBid: identical(minNextBid, _unset) ? this.minNextBid : minNextBid as double,
        increment: identical(increment, _unset) ? this.increment : increment as double,
        bidCount: identical(bidCount, _unset) ? this.bidCount : bidCount as int,
        bidderCount: identical(bidderCount, _unset) ? this.bidderCount : bidderCount as int,
        endsAt: identical(endsAt, _unset) ? this.endsAt : endsAt as String?,
        extensionCount: identical(extensionCount, _unset) ? this.extensionCount : extensionCount as int,
        extended: identical(extended, _unset) ? this.extended : extended as bool,
        reserveMet: identical(reserveMet, _unset) ? this.reserveMet : reserveMet as bool?,
        leadingAliasNo: identical(leadingAliasNo, _unset) ? this.leadingAliasNo : leadingAliasNo as int?,
        serverTime: identical(serverTime, _unset) ? this.serverTime : serverTime as String,
        lastBid: identical(lastBid, _unset) ? this.lastBid : lastBid as AuctionBid,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BidPlacedPayload &&
          auctionId == other.auctionId &&
          status == other.status &&
          currentPrice == other.currentPrice &&
          minNextBid == other.minNextBid &&
          increment == other.increment &&
          bidCount == other.bidCount &&
          bidderCount == other.bidderCount &&
          endsAt == other.endsAt &&
          extensionCount == other.extensionCount &&
          extended == other.extended &&
          reserveMet == other.reserveMet &&
          leadingAliasNo == other.leadingAliasNo &&
          serverTime == other.serverTime &&
          lastBid == other.lastBid;

  @override
  int get hashCode => Object.hashAll([
        auctionId,
        status,
        currentPrice,
        minNextBid,
        increment,
        bidCount,
        bidderCount,
        endsAt,
        extensionCount,
        extended,
        reserveMet,
        leadingAliasNo,
        serverTime,
        lastBid,
      ]);
}

@immutable
class WeatherDay {
  const WeatherDay({
    required this.date,
    required this.minC,
    required this.maxC,
    required this.windKmh,
    required this.rainChance,
    required this.condition,
  });

  /// ISO date; the client formats it in its own locale.
  final String date;
  final double minC;
  final double maxC;
  final double windKmh;
  final int rainChance;
  final String condition;

  factory WeatherDay.fromJson(Map<String, dynamic> j) => WeatherDay(
        date: J.str(j['date']),
        minC: J.dbl(j['min_c']),
        maxC: J.dbl(j['max_c']),
        windKmh: J.dbl(j['wind_kmh']),
        rainChance: J.int_(j['rain_chance']),
        condition: J.str(j['condition']),
      );

  Map<String, dynamic> toJson() => {
        'date': date,
        'min_c': minC,
        'max_c': maxC,
        'wind_kmh': windKmh,
        'rain_chance': rainChance,
        'condition': condition,
      };

  WeatherDay copyWith({
    Object? date = _unset,
    Object? minC = _unset,
    Object? maxC = _unset,
    Object? windKmh = _unset,
    Object? rainChance = _unset,
    Object? condition = _unset,
  }) =>
      WeatherDay(
        date: identical(date, _unset) ? this.date : date as String,
        minC: identical(minC, _unset) ? this.minC : minC as double,
        maxC: identical(maxC, _unset) ? this.maxC : maxC as double,
        windKmh: identical(windKmh, _unset) ? this.windKmh : windKmh as double,
        rainChance: identical(rainChance, _unset) ? this.rainChance : rainChance as int,
        condition: identical(condition, _unset) ? this.condition : condition as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherDay &&
          date == other.date &&
          minC == other.minC &&
          maxC == other.maxC &&
          windKmh == other.windKmh &&
          rainChance == other.rainChance &&
          condition == other.condition;

  @override
  int get hashCode => Object.hashAll([
        date,
        minC,
        maxC,
        windKmh,
        rainChance,
        condition,
      ]);
}

@immutable
class Weather {
  const Weather({
    this.place,
    this.town,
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
  });

  /// The farm's name when there is one, else the nearest settlement.
  final String? place;
  /// The settlement, never the farm's name (the home chip).
  final String? town;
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

  factory Weather.fromJson(Map<String, dynamic> j) => Weather(
        place: j['place'] == null ? null : J.str(j['place']),
        town: j['town'] == null ? null : J.str(j['town']),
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
      );

  Map<String, dynamic> toJson() => {
        'place': place,
        'town': town,
        'source': source,
        'lat': lat,
        'lng': lng,
        'temperature_c': temperatureC,
        'feels_like_c': feelsLikeC,
        'wind_kmh': windKmh,
        'humidity': humidity,
        'condition': condition,
        'advice': advice.toJson(),
        'days': days.map((e) => e.toJson()).toList(),
      };

  Weather copyWith({
    Object? place = _unset,
    Object? town = _unset,
    Object? source = _unset,
    Object? lat = _unset,
    Object? lng = _unset,
    Object? temperatureC = _unset,
    Object? feelsLikeC = _unset,
    Object? windKmh = _unset,
    Object? humidity = _unset,
    Object? condition = _unset,
    Object? advice = _unset,
    Object? days = _unset,
  }) =>
      Weather(
        place: identical(place, _unset) ? this.place : place as String?,
        town: identical(town, _unset) ? this.town : town as String?,
        source: identical(source, _unset) ? this.source : source as String,
        lat: identical(lat, _unset) ? this.lat : lat as double,
        lng: identical(lng, _unset) ? this.lng : lng as double,
        temperatureC: identical(temperatureC, _unset) ? this.temperatureC : temperatureC as double,
        feelsLikeC: identical(feelsLikeC, _unset) ? this.feelsLikeC : feelsLikeC as double,
        windKmh: identical(windKmh, _unset) ? this.windKmh : windKmh as double,
        humidity: identical(humidity, _unset) ? this.humidity : humidity as int,
        condition: identical(condition, _unset) ? this.condition : condition as String,
        advice: identical(advice, _unset) ? this.advice : advice as WeatherAdvice,
        days: identical(days, _unset) ? this.days : days as List<WeatherDay>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Weather &&
          place == other.place &&
          town == other.town &&
          source == other.source &&
          lat == other.lat &&
          lng == other.lng &&
          temperatureC == other.temperatureC &&
          feelsLikeC == other.feelsLikeC &&
          windKmh == other.windKmh &&
          humidity == other.humidity &&
          condition == other.condition &&
          advice == other.advice &&
          _deep.equals(days, other.days);

  @override
  int get hashCode => Object.hashAll([
        place,
        town,
        source,
        lat,
        lng,
        temperatureC,
        feelsLikeC,
        windKmh,
        humidity,
        condition,
        advice,
        _deep.hash(days),
      ]);
}

@immutable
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'show_title': showTitle,
        'image_url': imageUrl,
        'image_width': imageWidth,
        'image_height': imageHeight,
        'crop': crop?.toJson(),
        'link_url': linkUrl,
        'is_active': isActive,
        'sort_order': sortOrder,
        'created_at': createdAt,
      };

  PromoBanner copyWith({
    Object? id = _unset,
    Object? title = _unset,
    Object? showTitle = _unset,
    Object? imageUrl = _unset,
    Object? imageWidth = _unset,
    Object? imageHeight = _unset,
    Object? crop = _unset,
    Object? linkUrl = _unset,
    Object? isActive = _unset,
    Object? sortOrder = _unset,
    Object? createdAt = _unset,
  }) =>
      PromoBanner(
        id: identical(id, _unset) ? this.id : id as int,
        title: identical(title, _unset) ? this.title : title as String?,
        showTitle: identical(showTitle, _unset) ? this.showTitle : showTitle as bool,
        imageUrl: identical(imageUrl, _unset) ? this.imageUrl : imageUrl as String,
        imageWidth: identical(imageWidth, _unset) ? this.imageWidth : imageWidth as int?,
        imageHeight: identical(imageHeight, _unset) ? this.imageHeight : imageHeight as int?,
        crop: identical(crop, _unset) ? this.crop : crop as BannerCrop?,
        linkUrl: identical(linkUrl, _unset) ? this.linkUrl : linkUrl as String?,
        isActive: identical(isActive, _unset) ? this.isActive : isActive as bool,
        sortOrder: identical(sortOrder, _unset) ? this.sortOrder : sortOrder as int,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PromoBanner &&
          id == other.id &&
          title == other.title &&
          showTitle == other.showTitle &&
          imageUrl == other.imageUrl &&
          imageWidth == other.imageWidth &&
          imageHeight == other.imageHeight &&
          crop == other.crop &&
          linkUrl == other.linkUrl &&
          isActive == other.isActive &&
          sortOrder == other.sortOrder &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        title,
        showTitle,
        imageUrl,
        imageWidth,
        imageHeight,
        crop,
        linkUrl,
        isActive,
        sortOrder,
        createdAt,
      ]);
}

@immutable
class Booking {
  const Booking({
    required this.id,
    required this.reference,
    this.attentionReason,
    this.stage,
    this.paymentMethod,
    this.windowStart,
    this.windowEnd,
    this.priceMinPerHa,
    this.priceMaxPerHa,
    this.pricePerHa,
    this.startDate,
    this.endDate,
    this.proposedStartDate,
    this.proposedEndDate,
    this.datesProposedBy,
    this.fundingDueAt,
    this.operatorRatePerHa,
    this.operatorPay,
    this.offersCount,
    this.referencePricePerHa,
    this.offeredPricePerHa,
    this.offeredTotal,
    this.canTake,
    this.cannotTakeReason,
    this.reachKm,
    this.myRole,
    this.tractor,
    this.operator,
    this.matchingEquipment,
    this.myOffer,
    this.startableAt,
    this.billedHectares,
    this.ownerNet,
    this.commissionAmount,
    this.refundedAmount,
    this.reviewTargets,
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
  });

  final int id;
  final String reference;
  /// Admin lists: why the work inbox flagged it.
  final String? attentionReason;
  final String? stage;
  /// How the farmer pays: cash | bank_transfer | card, null before paying.
  final String? paymentMethod;
  final String? windowStart;
  final String? windowEnd;
  final double? priceMinPerHa;
  final double? priceMaxPerHa;
  final double? pricePerHa;
  final String? startDate;
  final String? endDate;
  final String? proposedStartDate;
  final String? proposedEndDate;
  final int? datesProposedBy;
  final String? fundingDueAt;
  final double? operatorRatePerHa;
  final double? operatorPay;
  final int? offersCount;
  final double? referencePricePerHa;
  /// First come, first served: the price the farmer ordered at, and its total.
  final double? offeredPricePerHa;
  final double? offeredTotal;
  /// Open-jobs feed: whether I can take it, else why (not_approved, no_tractor, too_far, work_not_done).
  final bool? canTake;
  final String? cannotTakeReason;
  /// My widest tractor radius (open-jobs feed).
  final double? reachKm;
  final String? myRole;
  final JobTractor? tractor;
  final User? operator;
  final List<MatchingTractor>? matchingEquipment;
  final JobOffer? myOffer;
  /// Earliest the work may start (tractor jobs: the first work day).
  final String? startableAt;
  final double? billedHectares;
  final double? ownerNet;
  final double? commissionAmount;
  final double? refundedAmount;
  final List<ReviewTarget>? reviewTargets;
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

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        attentionReason: j['attention_reason'] == null ? null : J.str(j['attention_reason']),
        stage: j['stage'] == null ? null : J.str(j['stage']),
        paymentMethod: j['payment_method'] == null ? null : J.str(j['payment_method']),
        windowStart: j['window_start'] == null ? null : J.str(j['window_start']),
        windowEnd: j['window_end'] == null ? null : J.str(j['window_end']),
        priceMinPerHa: j['price_min_per_ha'] == null ? null : J.dbl(j['price_min_per_ha']),
        priceMaxPerHa: j['price_max_per_ha'] == null ? null : J.dbl(j['price_max_per_ha']),
        pricePerHa: j['price_per_ha'] == null ? null : J.dbl(j['price_per_ha']),
        startDate: j['start_date'] == null ? null : J.str(j['start_date']),
        endDate: j['end_date'] == null ? null : J.str(j['end_date']),
        proposedStartDate: j['proposed_start_date'] == null ? null : J.str(j['proposed_start_date']),
        proposedEndDate: j['proposed_end_date'] == null ? null : J.str(j['proposed_end_date']),
        datesProposedBy: j['dates_proposed_by'] == null ? null : J.int_(j['dates_proposed_by']),
        fundingDueAt: j['funding_due_at'] == null ? null : J.str(j['funding_due_at']),
        operatorRatePerHa: j['operator_rate_per_ha'] == null ? null : J.dbl(j['operator_rate_per_ha']),
        operatorPay: j['operator_pay'] == null ? null : J.dbl(j['operator_pay']),
        offersCount: j['offers_count'] == null ? null : J.int_(j['offers_count']),
        referencePricePerHa: j['reference_price_per_ha'] == null ? null : J.dbl(j['reference_price_per_ha']),
        offeredPricePerHa: j['offered_price_per_ha'] == null ? null : J.dbl(j['offered_price_per_ha']),
        offeredTotal: j['offered_total'] == null ? null : J.dbl(j['offered_total']),
        canTake: j['can_take'] == null ? null : J.boolean(j['can_take']),
        cannotTakeReason: j['cannot_take_reason'] == null ? null : J.str(j['cannot_take_reason']),
        reachKm: j['reach_km'] == null ? null : J.dbl(j['reach_km']),
        myRole: j['my_role'] == null ? null : J.str(j['my_role']),
        tractor: j['tractor'] == null ? null : JobTractor.fromJson(J.map(j['tractor'])),
        operator: j['operator'] == null ? null : User.fromJson(J.map(j['operator'])),
        matchingEquipment: j['matching_equipment'] == null ? null : J.list(j['matching_equipment'], (x) => MatchingTractor.fromJson(J.map(x))),
        myOffer: j['my_offer'] == null ? null : JobOffer.fromJson(J.map(j['my_offer'])),
        startableAt: j['startable_at'] == null ? null : J.str(j['startable_at']),
        billedHectares: j['billed_hectares'] == null ? null : J.dbl(j['billed_hectares']),
        ownerNet: j['owner_net'] == null ? null : J.dbl(j['owner_net']),
        commissionAmount: j['commission_amount'] == null ? null : J.dbl(j['commission_amount']),
        refundedAmount: j['refunded_amount'] == null ? null : J.dbl(j['refunded_amount']),
        reviewTargets: j['review_targets'] == null ? null : J.list(j['review_targets'], (x) => ReviewTarget.fromJson(J.map(x))),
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'attention_reason': attentionReason,
        'stage': stage,
        'payment_method': paymentMethod,
        'window_start': windowStart,
        'window_end': windowEnd,
        'price_min_per_ha': priceMinPerHa,
        'price_max_per_ha': priceMaxPerHa,
        'price_per_ha': pricePerHa,
        'start_date': startDate,
        'end_date': endDate,
        'proposed_start_date': proposedStartDate,
        'proposed_end_date': proposedEndDate,
        'dates_proposed_by': datesProposedBy,
        'funding_due_at': fundingDueAt,
        'operator_rate_per_ha': operatorRatePerHa,
        'operator_pay': operatorPay,
        'offers_count': offersCount,
        'reference_price_per_ha': referencePricePerHa,
        'offered_price_per_ha': offeredPricePerHa,
        'offered_total': offeredTotal,
        'can_take': canTake,
        'cannot_take_reason': cannotTakeReason,
        'reach_km': reachKm,
        'my_role': myRole,
        'tractor': tractor?.toJson(),
        'operator': operator?.toJson(),
        'matching_equipment': matchingEquipment?.map((e) => e.toJson()).toList(),
        'my_offer': myOffer?.toJson(),
        'startable_at': startableAt,
        'billed_hectares': billedHectares,
        'owner_net': ownerNet,
        'commission_amount': commissionAmount,
        'refunded_amount': refundedAmount,
        'review_targets': reviewTargets?.map((e) => e.toJson()).toList(),
        'conversation_id': conversationId,
        'kind': kind,
        'status': status,
        'auction_id': auctionId,
        'auction_payment_due_at': auctionPaymentDueAt,
        'is_open': isOpen,
        'distance_km': distanceKm,
        'currency': currency,
        'quantity': quantity,
        'unit_price': unitPrice,
        'estimated_hectares': estimatedHectares,
        'actual_hectares': actualHectares,
        'estimated_hours': estimatedHours,
        'actual_hours': actualHours,
        'quoted_price': quotedPrice,
        'agreed_price': agreedPrice,
        'price_proposed_by': priceProposedBy,
        'price_agreed_at': priceAgreedAt,
        'final_price': finalPrice,
        'cancellation_fee': cancellationFee,
        'delivery_method': deliveryMethod,
        'delivery_fee': deliveryFee,
        'total_due': totalDue,
        'buyer_commission_rate': buyerCommissionRate,
        'buyer_fee': buyerFee,
        'commission_rate': commissionRate,
        'provider_net': providerNet,
        'cancellable_until': cancellableUntil,
        'is_paid': isPaid,
        'is_funded': isFunded,
        'provider_done_at': providerDoneAt,
        'customer_done_at': customerDoneAt,
        'has_my_review': hasMyReview,
        'notes': notes,
        'completion_notes': completionNotes,
        'cancellation_reason': cancellationReason,
        'requested_at': requestedAt,
        'scheduled_for': scheduledFor,
        'proposed_scheduled_for': proposedScheduledFor,
        'is_expired': isExpired,
        'started_at': startedAt,
        'completed_at': completedAt,
        'cancelled_at': cancelledAt,
        'location': location?.toJson(),
        'customer': customer?.toJson(),
        'provider': provider?.toJson(),
        'farm': farm?.toJson(),
        'category': category?.toJson(),
        'listing': listing?.toJson(),
      };

  Booking copyWith({
    Object? id = _unset,
    Object? reference = _unset,
    Object? attentionReason = _unset,
    Object? stage = _unset,
    Object? paymentMethod = _unset,
    Object? windowStart = _unset,
    Object? windowEnd = _unset,
    Object? priceMinPerHa = _unset,
    Object? priceMaxPerHa = _unset,
    Object? pricePerHa = _unset,
    Object? startDate = _unset,
    Object? endDate = _unset,
    Object? proposedStartDate = _unset,
    Object? proposedEndDate = _unset,
    Object? datesProposedBy = _unset,
    Object? fundingDueAt = _unset,
    Object? operatorRatePerHa = _unset,
    Object? operatorPay = _unset,
    Object? offersCount = _unset,
    Object? referencePricePerHa = _unset,
    Object? offeredPricePerHa = _unset,
    Object? offeredTotal = _unset,
    Object? canTake = _unset,
    Object? cannotTakeReason = _unset,
    Object? reachKm = _unset,
    Object? myRole = _unset,
    Object? tractor = _unset,
    Object? operator = _unset,
    Object? matchingEquipment = _unset,
    Object? myOffer = _unset,
    Object? startableAt = _unset,
    Object? billedHectares = _unset,
    Object? ownerNet = _unset,
    Object? commissionAmount = _unset,
    Object? refundedAmount = _unset,
    Object? reviewTargets = _unset,
    Object? conversationId = _unset,
    Object? kind = _unset,
    Object? status = _unset,
    Object? auctionId = _unset,
    Object? auctionPaymentDueAt = _unset,
    Object? isOpen = _unset,
    Object? distanceKm = _unset,
    Object? currency = _unset,
    Object? quantity = _unset,
    Object? unitPrice = _unset,
    Object? estimatedHectares = _unset,
    Object? actualHectares = _unset,
    Object? estimatedHours = _unset,
    Object? actualHours = _unset,
    Object? quotedPrice = _unset,
    Object? agreedPrice = _unset,
    Object? priceProposedBy = _unset,
    Object? priceAgreedAt = _unset,
    Object? finalPrice = _unset,
    Object? cancellationFee = _unset,
    Object? deliveryMethod = _unset,
    Object? deliveryFee = _unset,
    Object? totalDue = _unset,
    Object? buyerCommissionRate = _unset,
    Object? buyerFee = _unset,
    Object? commissionRate = _unset,
    Object? providerNet = _unset,
    Object? cancellableUntil = _unset,
    Object? isPaid = _unset,
    Object? isFunded = _unset,
    Object? providerDoneAt = _unset,
    Object? customerDoneAt = _unset,
    Object? hasMyReview = _unset,
    Object? notes = _unset,
    Object? completionNotes = _unset,
    Object? cancellationReason = _unset,
    Object? requestedAt = _unset,
    Object? scheduledFor = _unset,
    Object? proposedScheduledFor = _unset,
    Object? isExpired = _unset,
    Object? startedAt = _unset,
    Object? completedAt = _unset,
    Object? cancelledAt = _unset,
    Object? location = _unset,
    Object? customer = _unset,
    Object? provider = _unset,
    Object? farm = _unset,
    Object? category = _unset,
    Object? listing = _unset,
  }) =>
      Booking(
        id: identical(id, _unset) ? this.id : id as int,
        reference: identical(reference, _unset) ? this.reference : reference as String,
        attentionReason: identical(attentionReason, _unset) ? this.attentionReason : attentionReason as String?,
        stage: identical(stage, _unset) ? this.stage : stage as String?,
        paymentMethod: identical(paymentMethod, _unset) ? this.paymentMethod : paymentMethod as String?,
        windowStart: identical(windowStart, _unset) ? this.windowStart : windowStart as String?,
        windowEnd: identical(windowEnd, _unset) ? this.windowEnd : windowEnd as String?,
        priceMinPerHa: identical(priceMinPerHa, _unset) ? this.priceMinPerHa : priceMinPerHa as double?,
        priceMaxPerHa: identical(priceMaxPerHa, _unset) ? this.priceMaxPerHa : priceMaxPerHa as double?,
        pricePerHa: identical(pricePerHa, _unset) ? this.pricePerHa : pricePerHa as double?,
        startDate: identical(startDate, _unset) ? this.startDate : startDate as String?,
        endDate: identical(endDate, _unset) ? this.endDate : endDate as String?,
        proposedStartDate: identical(proposedStartDate, _unset) ? this.proposedStartDate : proposedStartDate as String?,
        proposedEndDate: identical(proposedEndDate, _unset) ? this.proposedEndDate : proposedEndDate as String?,
        datesProposedBy: identical(datesProposedBy, _unset) ? this.datesProposedBy : datesProposedBy as int?,
        fundingDueAt: identical(fundingDueAt, _unset) ? this.fundingDueAt : fundingDueAt as String?,
        operatorRatePerHa: identical(operatorRatePerHa, _unset) ? this.operatorRatePerHa : operatorRatePerHa as double?,
        operatorPay: identical(operatorPay, _unset) ? this.operatorPay : operatorPay as double?,
        offersCount: identical(offersCount, _unset) ? this.offersCount : offersCount as int?,
        referencePricePerHa: identical(referencePricePerHa, _unset) ? this.referencePricePerHa : referencePricePerHa as double?,
        offeredPricePerHa: identical(offeredPricePerHa, _unset) ? this.offeredPricePerHa : offeredPricePerHa as double?,
        offeredTotal: identical(offeredTotal, _unset) ? this.offeredTotal : offeredTotal as double?,
        canTake: identical(canTake, _unset) ? this.canTake : canTake as bool?,
        cannotTakeReason: identical(cannotTakeReason, _unset) ? this.cannotTakeReason : cannotTakeReason as String?,
        reachKm: identical(reachKm, _unset) ? this.reachKm : reachKm as double?,
        myRole: identical(myRole, _unset) ? this.myRole : myRole as String?,
        tractor: identical(tractor, _unset) ? this.tractor : tractor as JobTractor?,
        operator: identical(operator, _unset) ? this.operator : operator as User?,
        matchingEquipment: identical(matchingEquipment, _unset) ? this.matchingEquipment : matchingEquipment as List<MatchingTractor>?,
        myOffer: identical(myOffer, _unset) ? this.myOffer : myOffer as JobOffer?,
        startableAt: identical(startableAt, _unset) ? this.startableAt : startableAt as String?,
        billedHectares: identical(billedHectares, _unset) ? this.billedHectares : billedHectares as double?,
        ownerNet: identical(ownerNet, _unset) ? this.ownerNet : ownerNet as double?,
        commissionAmount: identical(commissionAmount, _unset) ? this.commissionAmount : commissionAmount as double?,
        refundedAmount: identical(refundedAmount, _unset) ? this.refundedAmount : refundedAmount as double?,
        reviewTargets: identical(reviewTargets, _unset) ? this.reviewTargets : reviewTargets as List<ReviewTarget>?,
        conversationId: identical(conversationId, _unset) ? this.conversationId : conversationId as int?,
        kind: identical(kind, _unset) ? this.kind : kind as String,
        status: identical(status, _unset) ? this.status : status as String,
        auctionId: identical(auctionId, _unset) ? this.auctionId : auctionId as int?,
        auctionPaymentDueAt: identical(auctionPaymentDueAt, _unset) ? this.auctionPaymentDueAt : auctionPaymentDueAt as String?,
        isOpen: identical(isOpen, _unset) ? this.isOpen : isOpen as bool?,
        distanceKm: identical(distanceKm, _unset) ? this.distanceKm : distanceKm as double?,
        currency: identical(currency, _unset) ? this.currency : currency as String?,
        quantity: identical(quantity, _unset) ? this.quantity : quantity as double?,
        unitPrice: identical(unitPrice, _unset) ? this.unitPrice : unitPrice as double?,
        estimatedHectares: identical(estimatedHectares, _unset) ? this.estimatedHectares : estimatedHectares as double?,
        actualHectares: identical(actualHectares, _unset) ? this.actualHectares : actualHectares as double?,
        estimatedHours: identical(estimatedHours, _unset) ? this.estimatedHours : estimatedHours as double?,
        actualHours: identical(actualHours, _unset) ? this.actualHours : actualHours as double?,
        quotedPrice: identical(quotedPrice, _unset) ? this.quotedPrice : quotedPrice as double?,
        agreedPrice: identical(agreedPrice, _unset) ? this.agreedPrice : agreedPrice as double?,
        priceProposedBy: identical(priceProposedBy, _unset) ? this.priceProposedBy : priceProposedBy as int?,
        priceAgreedAt: identical(priceAgreedAt, _unset) ? this.priceAgreedAt : priceAgreedAt as String?,
        finalPrice: identical(finalPrice, _unset) ? this.finalPrice : finalPrice as double?,
        cancellationFee: identical(cancellationFee, _unset) ? this.cancellationFee : cancellationFee as double?,
        deliveryMethod: identical(deliveryMethod, _unset) ? this.deliveryMethod : deliveryMethod as String?,
        deliveryFee: identical(deliveryFee, _unset) ? this.deliveryFee : deliveryFee as double?,
        totalDue: identical(totalDue, _unset) ? this.totalDue : totalDue as double?,
        buyerCommissionRate: identical(buyerCommissionRate, _unset) ? this.buyerCommissionRate : buyerCommissionRate as double?,
        buyerFee: identical(buyerFee, _unset) ? this.buyerFee : buyerFee as double?,
        commissionRate: identical(commissionRate, _unset) ? this.commissionRate : commissionRate as double?,
        providerNet: identical(providerNet, _unset) ? this.providerNet : providerNet as double?,
        cancellableUntil: identical(cancellableUntil, _unset) ? this.cancellableUntil : cancellableUntil as String?,
        isPaid: identical(isPaid, _unset) ? this.isPaid : isPaid as bool?,
        isFunded: identical(isFunded, _unset) ? this.isFunded : isFunded as bool?,
        providerDoneAt: identical(providerDoneAt, _unset) ? this.providerDoneAt : providerDoneAt as String?,
        customerDoneAt: identical(customerDoneAt, _unset) ? this.customerDoneAt : customerDoneAt as String?,
        hasMyReview: identical(hasMyReview, _unset) ? this.hasMyReview : hasMyReview as bool?,
        notes: identical(notes, _unset) ? this.notes : notes as String?,
        completionNotes: identical(completionNotes, _unset) ? this.completionNotes : completionNotes as String?,
        cancellationReason: identical(cancellationReason, _unset) ? this.cancellationReason : cancellationReason as String?,
        requestedAt: identical(requestedAt, _unset) ? this.requestedAt : requestedAt as String?,
        scheduledFor: identical(scheduledFor, _unset) ? this.scheduledFor : scheduledFor as String?,
        proposedScheduledFor: identical(proposedScheduledFor, _unset) ? this.proposedScheduledFor : proposedScheduledFor as String?,
        isExpired: identical(isExpired, _unset) ? this.isExpired : isExpired as bool?,
        startedAt: identical(startedAt, _unset) ? this.startedAt : startedAt as String?,
        completedAt: identical(completedAt, _unset) ? this.completedAt : completedAt as String?,
        cancelledAt: identical(cancelledAt, _unset) ? this.cancelledAt : cancelledAt as String?,
        location: identical(location, _unset) ? this.location : location as BookingLocation?,
        customer: identical(customer, _unset) ? this.customer : customer as User?,
        provider: identical(provider, _unset) ? this.provider : provider as User?,
        farm: identical(farm, _unset) ? this.farm : farm as Farm?,
        category: identical(category, _unset) ? this.category : category as Category?,
        listing: identical(listing, _unset) ? this.listing : listing as Listing?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Booking &&
          id == other.id &&
          reference == other.reference &&
          attentionReason == other.attentionReason &&
          stage == other.stage &&
          paymentMethod == other.paymentMethod &&
          windowStart == other.windowStart &&
          windowEnd == other.windowEnd &&
          priceMinPerHa == other.priceMinPerHa &&
          priceMaxPerHa == other.priceMaxPerHa &&
          pricePerHa == other.pricePerHa &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          proposedStartDate == other.proposedStartDate &&
          proposedEndDate == other.proposedEndDate &&
          datesProposedBy == other.datesProposedBy &&
          fundingDueAt == other.fundingDueAt &&
          operatorRatePerHa == other.operatorRatePerHa &&
          operatorPay == other.operatorPay &&
          offersCount == other.offersCount &&
          referencePricePerHa == other.referencePricePerHa &&
          offeredPricePerHa == other.offeredPricePerHa &&
          offeredTotal == other.offeredTotal &&
          canTake == other.canTake &&
          cannotTakeReason == other.cannotTakeReason &&
          reachKm == other.reachKm &&
          myRole == other.myRole &&
          tractor == other.tractor &&
          operator == other.operator &&
          _deep.equals(matchingEquipment, other.matchingEquipment) &&
          myOffer == other.myOffer &&
          startableAt == other.startableAt &&
          billedHectares == other.billedHectares &&
          ownerNet == other.ownerNet &&
          commissionAmount == other.commissionAmount &&
          refundedAmount == other.refundedAmount &&
          _deep.equals(reviewTargets, other.reviewTargets) &&
          conversationId == other.conversationId &&
          kind == other.kind &&
          status == other.status &&
          auctionId == other.auctionId &&
          auctionPaymentDueAt == other.auctionPaymentDueAt &&
          isOpen == other.isOpen &&
          distanceKm == other.distanceKm &&
          currency == other.currency &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice &&
          estimatedHectares == other.estimatedHectares &&
          actualHectares == other.actualHectares &&
          estimatedHours == other.estimatedHours &&
          actualHours == other.actualHours &&
          quotedPrice == other.quotedPrice &&
          agreedPrice == other.agreedPrice &&
          priceProposedBy == other.priceProposedBy &&
          priceAgreedAt == other.priceAgreedAt &&
          finalPrice == other.finalPrice &&
          cancellationFee == other.cancellationFee &&
          deliveryMethod == other.deliveryMethod &&
          deliveryFee == other.deliveryFee &&
          totalDue == other.totalDue &&
          buyerCommissionRate == other.buyerCommissionRate &&
          buyerFee == other.buyerFee &&
          commissionRate == other.commissionRate &&
          providerNet == other.providerNet &&
          cancellableUntil == other.cancellableUntil &&
          isPaid == other.isPaid &&
          isFunded == other.isFunded &&
          providerDoneAt == other.providerDoneAt &&
          customerDoneAt == other.customerDoneAt &&
          hasMyReview == other.hasMyReview &&
          notes == other.notes &&
          completionNotes == other.completionNotes &&
          cancellationReason == other.cancellationReason &&
          requestedAt == other.requestedAt &&
          scheduledFor == other.scheduledFor &&
          proposedScheduledFor == other.proposedScheduledFor &&
          isExpired == other.isExpired &&
          startedAt == other.startedAt &&
          completedAt == other.completedAt &&
          cancelledAt == other.cancelledAt &&
          location == other.location &&
          customer == other.customer &&
          provider == other.provider &&
          farm == other.farm &&
          category == other.category &&
          listing == other.listing;

  @override
  int get hashCode => Object.hashAll([
        id,
        reference,
        attentionReason,
        stage,
        paymentMethod,
        windowStart,
        windowEnd,
        priceMinPerHa,
        priceMaxPerHa,
        pricePerHa,
        startDate,
        endDate,
        proposedStartDate,
        proposedEndDate,
        datesProposedBy,
        fundingDueAt,
        operatorRatePerHa,
        operatorPay,
        offersCount,
        referencePricePerHa,
        offeredPricePerHa,
        offeredTotal,
        canTake,
        cannotTakeReason,
        reachKm,
        myRole,
        tractor,
        operator,
        _deep.hash(matchingEquipment),
        myOffer,
        startableAt,
        billedHectares,
        ownerNet,
        commissionAmount,
        refundedAmount,
        _deep.hash(reviewTargets),
        conversationId,
        kind,
        status,
        auctionId,
        auctionPaymentDueAt,
        isOpen,
        distanceKm,
        currency,
        quantity,
        unitPrice,
        estimatedHectares,
        actualHectares,
        estimatedHours,
        actualHours,
        quotedPrice,
        agreedPrice,
        priceProposedBy,
        priceAgreedAt,
        finalPrice,
        cancellationFee,
        deliveryMethod,
        deliveryFee,
        totalDue,
        buyerCommissionRate,
        buyerFee,
        commissionRate,
        providerNet,
        cancellableUntil,
        isPaid,
        isFunded,
        providerDoneAt,
        customerDoneAt,
        hasMyReview,
        notes,
        completionNotes,
        cancellationReason,
        requestedAt,
        scheduledFor,
        proposedScheduledFor,
        isExpired,
        startedAt,
        completedAt,
        cancelledAt,
        location,
        customer,
        provider,
        farm,
        category,
        listing,
      ]);
}

@immutable
class Payment {
  const Payment({
    required this.id,
    required this.reference,
    required this.bookingId,
    this.booking,
    this.payer,
    this.payee,
    required this.amount,
    required this.currency,
    this.commissionAmount,
    this.commissionOwed,
    this.bankDetails,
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
  });

  final int id;
  final String reference;
  final int bookingId;
  /// Admin lists: the order and the people behind the payment.
  final PaymentBookingRef? booking;
  final PersonRef? payer;
  final PersonRef? payee;
  final double amount;
  final String currency;
  /// Cash tractor jobs: the owner owes us commission_amount.
  final double? commissionAmount;
  final bool? commissionOwed;
  /// A bank transfer: our account to send it to.
  final BankDetails? bankDetails;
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

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        bookingId: J.int_(j['booking_id']),
        booking: j['booking'] == null ? null : PaymentBookingRef.fromJson(J.map(j['booking'])),
        payer: j['payer'] == null ? null : PersonRef.fromJson(J.map(j['payer'])),
        payee: j['payee'] == null ? null : PersonRef.fromJson(J.map(j['payee'])),
        amount: J.dbl(j['amount']),
        currency: J.str(j['currency']),
        commissionAmount: j['commission_amount'] == null ? null : J.dbl(j['commission_amount']),
        commissionOwed: j['commission_owed'] == null ? null : J.boolean(j['commission_owed']),
        bankDetails: j['bank_details'] == null ? null : BankDetails.fromJson(J.map(j['bank_details'])),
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'booking_id': bookingId,
        'booking': booking?.toJson(),
        'payer': payer?.toJson(),
        'payee': payee?.toJson(),
        'amount': amount,
        'currency': currency,
        'commission_amount': commissionAmount,
        'commission_owed': commissionOwed,
        'bank_details': bankDetails?.toJson(),
        'method': method,
        'provider': provider,
        'checkout_url': checkoutUrl,
        'provider_reference': providerReference,
        'status': status,
        'purpose': purpose,
        'processed_at': processedAt,
        'created_at': createdAt,
        'refunded_at': refundedAt,
        'refunded_amount': refundedAmount,
      };

  Payment copyWith({
    Object? id = _unset,
    Object? reference = _unset,
    Object? bookingId = _unset,
    Object? booking = _unset,
    Object? payer = _unset,
    Object? payee = _unset,
    Object? amount = _unset,
    Object? currency = _unset,
    Object? commissionAmount = _unset,
    Object? commissionOwed = _unset,
    Object? bankDetails = _unset,
    Object? method = _unset,
    Object? provider = _unset,
    Object? checkoutUrl = _unset,
    Object? providerReference = _unset,
    Object? status = _unset,
    Object? purpose = _unset,
    Object? processedAt = _unset,
    Object? createdAt = _unset,
    Object? refundedAt = _unset,
    Object? refundedAmount = _unset,
  }) =>
      Payment(
        id: identical(id, _unset) ? this.id : id as int,
        reference: identical(reference, _unset) ? this.reference : reference as String,
        bookingId: identical(bookingId, _unset) ? this.bookingId : bookingId as int,
        booking: identical(booking, _unset) ? this.booking : booking as PaymentBookingRef?,
        payer: identical(payer, _unset) ? this.payer : payer as PersonRef?,
        payee: identical(payee, _unset) ? this.payee : payee as PersonRef?,
        amount: identical(amount, _unset) ? this.amount : amount as double,
        currency: identical(currency, _unset) ? this.currency : currency as String,
        commissionAmount: identical(commissionAmount, _unset) ? this.commissionAmount : commissionAmount as double?,
        commissionOwed: identical(commissionOwed, _unset) ? this.commissionOwed : commissionOwed as bool?,
        bankDetails: identical(bankDetails, _unset) ? this.bankDetails : bankDetails as BankDetails?,
        method: identical(method, _unset) ? this.method : method as String,
        provider: identical(provider, _unset) ? this.provider : provider as String?,
        checkoutUrl: identical(checkoutUrl, _unset) ? this.checkoutUrl : checkoutUrl as String?,
        providerReference: identical(providerReference, _unset) ? this.providerReference : providerReference as String?,
        status: identical(status, _unset) ? this.status : status as String,
        purpose: identical(purpose, _unset) ? this.purpose : purpose as String?,
        processedAt: identical(processedAt, _unset) ? this.processedAt : processedAt as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String?,
        refundedAt: identical(refundedAt, _unset) ? this.refundedAt : refundedAt as String?,
        refundedAmount: identical(refundedAmount, _unset) ? this.refundedAmount : refundedAmount as double?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Payment &&
          id == other.id &&
          reference == other.reference &&
          bookingId == other.bookingId &&
          booking == other.booking &&
          payer == other.payer &&
          payee == other.payee &&
          amount == other.amount &&
          currency == other.currency &&
          commissionAmount == other.commissionAmount &&
          commissionOwed == other.commissionOwed &&
          bankDetails == other.bankDetails &&
          method == other.method &&
          provider == other.provider &&
          checkoutUrl == other.checkoutUrl &&
          providerReference == other.providerReference &&
          status == other.status &&
          purpose == other.purpose &&
          processedAt == other.processedAt &&
          createdAt == other.createdAt &&
          refundedAt == other.refundedAt &&
          refundedAmount == other.refundedAmount;

  @override
  int get hashCode => Object.hashAll([
        id,
        reference,
        bookingId,
        booking,
        payer,
        payee,
        amount,
        currency,
        commissionAmount,
        commissionOwed,
        bankDetails,
        method,
        provider,
        checkoutUrl,
        providerReference,
        status,
        purpose,
        processedAt,
        createdAt,
        refundedAt,
        refundedAmount,
      ]);
}

@immutable
class BankDetails {
  const BankDetails({
    this.bankName,
    this.bankIban,
    this.bankRecipient,
    this.bankVoen,
  });

  final String? bankName;
  final String? bankIban;
  final String? bankRecipient;
  final String? bankVoen;

  factory BankDetails.fromJson(Map<String, dynamic> j) => BankDetails(
        bankName: j['bank_name'] == null ? null : J.str(j['bank_name']),
        bankIban: j['bank_iban'] == null ? null : J.str(j['bank_iban']),
        bankRecipient: j['bank_recipient'] == null ? null : J.str(j['bank_recipient']),
        bankVoen: j['bank_voen'] == null ? null : J.str(j['bank_voen']),
      );

  Map<String, dynamic> toJson() => {
        'bank_name': bankName,
        'bank_iban': bankIban,
        'bank_recipient': bankRecipient,
        'bank_voen': bankVoen,
      };

  BankDetails copyWith({
    Object? bankName = _unset,
    Object? bankIban = _unset,
    Object? bankRecipient = _unset,
    Object? bankVoen = _unset,
  }) =>
      BankDetails(
        bankName: identical(bankName, _unset) ? this.bankName : bankName as String?,
        bankIban: identical(bankIban, _unset) ? this.bankIban : bankIban as String?,
        bankRecipient: identical(bankRecipient, _unset) ? this.bankRecipient : bankRecipient as String?,
        bankVoen: identical(bankVoen, _unset) ? this.bankVoen : bankVoen as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankDetails &&
          bankName == other.bankName &&
          bankIban == other.bankIban &&
          bankRecipient == other.bankRecipient &&
          bankVoen == other.bankVoen;

  @override
  int get hashCode => Object.hashAll([
        bankName,
        bankIban,
        bankRecipient,
        bankVoen,
      ]);
}

@immutable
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'rating': rating,
        'comment': comment,
        'direction': direction,
        'reviewer': reviewer?.toJson(),
        'reviewee': reviewee?.toJson(),
        'listing_id': listingId,
        'created_at': createdAt,
      };

  Review copyWith({
    Object? id = _unset,
    Object? bookingId = _unset,
    Object? rating = _unset,
    Object? comment = _unset,
    Object? direction = _unset,
    Object? reviewer = _unset,
    Object? reviewee = _unset,
    Object? listingId = _unset,
    Object? createdAt = _unset,
  }) =>
      Review(
        id: identical(id, _unset) ? this.id : id as int,
        bookingId: identical(bookingId, _unset) ? this.bookingId : bookingId as int,
        rating: identical(rating, _unset) ? this.rating : rating as int,
        comment: identical(comment, _unset) ? this.comment : comment as String?,
        direction: identical(direction, _unset) ? this.direction : direction as String,
        reviewer: identical(reviewer, _unset) ? this.reviewer : reviewer as User?,
        reviewee: identical(reviewee, _unset) ? this.reviewee : reviewee as User?,
        listingId: identical(listingId, _unset) ? this.listingId : listingId as int?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Review &&
          id == other.id &&
          bookingId == other.bookingId &&
          rating == other.rating &&
          comment == other.comment &&
          direction == other.direction &&
          reviewer == other.reviewer &&
          reviewee == other.reviewee &&
          listingId == other.listingId &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        bookingId,
        rating,
        comment,
        direction,
        reviewer,
        reviewee,
        listingId,
        createdAt,
      ]);
}

@immutable
class Message {
  const Message({
    required this.id,
    required this.conversationId,
    this.sender,
    required this.senderId,
    required this.body,
    this.attachmentUrl,
    required this.createdAt,
  });

  final int id;
  final int conversationId;
  final User? sender;
  final int senderId;
  final String body;
  final String? attachmentUrl;
  final String createdAt;

  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: J.int_(j['id']),
        conversationId: J.int_(j['conversation_id']),
        sender: j['sender'] == null ? null : User.fromJson(J.map(j['sender'])),
        senderId: J.int_(j['sender_id']),
        body: J.str(j['body']),
        attachmentUrl: j['attachment_url'] == null ? null : J.str(j['attachment_url']),
        createdAt: J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversation_id': conversationId,
        'sender': sender?.toJson(),
        'sender_id': senderId,
        'body': body,
        'attachment_url': attachmentUrl,
        'created_at': createdAt,
      };

  Message copyWith({
    Object? id = _unset,
    Object? conversationId = _unset,
    Object? sender = _unset,
    Object? senderId = _unset,
    Object? body = _unset,
    Object? attachmentUrl = _unset,
    Object? createdAt = _unset,
  }) =>
      Message(
        id: identical(id, _unset) ? this.id : id as int,
        conversationId: identical(conversationId, _unset) ? this.conversationId : conversationId as int,
        sender: identical(sender, _unset) ? this.sender : sender as User?,
        senderId: identical(senderId, _unset) ? this.senderId : senderId as int,
        body: identical(body, _unset) ? this.body : body as String,
        attachmentUrl: identical(attachmentUrl, _unset) ? this.attachmentUrl : attachmentUrl as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Message &&
          id == other.id &&
          conversationId == other.conversationId &&
          sender == other.sender &&
          senderId == other.senderId &&
          body == other.body &&
          attachmentUrl == other.attachmentUrl &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        conversationId,
        sender,
        senderId,
        body,
        attachmentUrl,
        createdAt,
      ]);
}

@immutable
class Conversation {
  const Conversation({
    required this.id,
    this.bookingId,
    this.subject,
    this.lastMessageAt,
    this.unreadCount,
    this.participants,
    this.messages,
    this.lastMessage,
  });

  final int id;
  final int? bookingId;
  final String? subject;
  final String? lastMessageAt;
  /// Messages from others since my last read (list endpoint only).
  final int? unreadCount;
  final List<User>? participants;
  final List<Message>? messages;
  /// The newest message, for the list's preview line (list endpoint only).
  final ConversationLastMessage? lastMessage;

  factory Conversation.fromJson(Map<String, dynamic> j) => Conversation(
        id: J.int_(j['id']),
        bookingId: j['booking_id'] == null ? null : J.int_(j['booking_id']),
        subject: j['subject'] == null ? null : J.str(j['subject']),
        lastMessageAt: j['last_message_at'] == null ? null : J.str(j['last_message_at']),
        unreadCount: j['unread_count'] == null ? null : J.int_(j['unread_count']),
        participants: j['participants'] == null ? null : J.list(j['participants'], (x) => User.fromJson(J.map(x))),
        messages: j['messages'] == null ? null : J.list(j['messages'], (x) => Message.fromJson(J.map(x))),
        lastMessage: j['last_message'] == null ? null : ConversationLastMessage.fromJson(J.map(j['last_message'])),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'subject': subject,
        'last_message_at': lastMessageAt,
        'unread_count': unreadCount,
        'participants': participants?.map((e) => e.toJson()).toList(),
        'messages': messages?.map((e) => e.toJson()).toList(),
        'last_message': lastMessage?.toJson(),
      };

  Conversation copyWith({
    Object? id = _unset,
    Object? bookingId = _unset,
    Object? subject = _unset,
    Object? lastMessageAt = _unset,
    Object? unreadCount = _unset,
    Object? participants = _unset,
    Object? messages = _unset,
    Object? lastMessage = _unset,
  }) =>
      Conversation(
        id: identical(id, _unset) ? this.id : id as int,
        bookingId: identical(bookingId, _unset) ? this.bookingId : bookingId as int?,
        subject: identical(subject, _unset) ? this.subject : subject as String?,
        lastMessageAt: identical(lastMessageAt, _unset) ? this.lastMessageAt : lastMessageAt as String?,
        unreadCount: identical(unreadCount, _unset) ? this.unreadCount : unreadCount as int?,
        participants: identical(participants, _unset) ? this.participants : participants as List<User>?,
        messages: identical(messages, _unset) ? this.messages : messages as List<Message>?,
        lastMessage: identical(lastMessage, _unset) ? this.lastMessage : lastMessage as ConversationLastMessage?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Conversation &&
          id == other.id &&
          bookingId == other.bookingId &&
          subject == other.subject &&
          lastMessageAt == other.lastMessageAt &&
          unreadCount == other.unreadCount &&
          _deep.equals(participants, other.participants) &&
          _deep.equals(messages, other.messages) &&
          lastMessage == other.lastMessage;

  @override
  int get hashCode => Object.hashAll([
        id,
        bookingId,
        subject,
        lastMessageAt,
        unreadCount,
        _deep.hash(participants),
        _deep.hash(messages),
        lastMessage,
      ]);
}

@immutable
class ConversationLastMessage {
  const ConversationLastMessage({
    this.body,
    required this.hasAttachment,
    required this.senderId,
    this.createdAt,
  });

  final String? body;
  final bool hasAttachment;
  final int senderId;
  final String? createdAt;

  factory ConversationLastMessage.fromJson(Map<String, dynamic> j) => ConversationLastMessage(
        body: j['body'] == null ? null : J.str(j['body']),
        hasAttachment: J.boolean(j['has_attachment']),
        senderId: J.int_(j['sender_id']),
        createdAt: j['created_at'] == null ? null : J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'body': body,
        'has_attachment': hasAttachment,
        'sender_id': senderId,
        'created_at': createdAt,
      };

  ConversationLastMessage copyWith({
    Object? body = _unset,
    Object? hasAttachment = _unset,
    Object? senderId = _unset,
    Object? createdAt = _unset,
  }) =>
      ConversationLastMessage(
        body: identical(body, _unset) ? this.body : body as String?,
        hasAttachment: identical(hasAttachment, _unset) ? this.hasAttachment : hasAttachment as bool,
        senderId: identical(senderId, _unset) ? this.senderId : senderId as int,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConversationLastMessage &&
          body == other.body &&
          hasAttachment == other.hasAttachment &&
          senderId == other.senderId &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        body,
        hasAttachment,
        senderId,
        createdAt,
      ]);
}

@immutable
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.supportThreadId,
    this.sender,
    required this.senderId,
    this.body,
    this.attachmentUrl,
    required this.createdAt,
  });

  final int id;
  final int supportThreadId;
  final User? sender;
  final int senderId;
  final String? body;
  final String? attachmentUrl;
  final String createdAt;

  factory SupportMessage.fromJson(Map<String, dynamic> j) => SupportMessage(
        id: J.int_(j['id']),
        supportThreadId: J.int_(j['support_thread_id']),
        sender: j['sender'] == null ? null : User.fromJson(J.map(j['sender'])),
        senderId: J.int_(j['sender_id']),
        body: j['body'] == null ? null : J.str(j['body']),
        attachmentUrl: j['attachment_url'] == null ? null : J.str(j['attachment_url']),
        createdAt: J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'support_thread_id': supportThreadId,
        'sender': sender?.toJson(),
        'sender_id': senderId,
        'body': body,
        'attachment_url': attachmentUrl,
        'created_at': createdAt,
      };

  SupportMessage copyWith({
    Object? id = _unset,
    Object? supportThreadId = _unset,
    Object? sender = _unset,
    Object? senderId = _unset,
    Object? body = _unset,
    Object? attachmentUrl = _unset,
    Object? createdAt = _unset,
  }) =>
      SupportMessage(
        id: identical(id, _unset) ? this.id : id as int,
        supportThreadId: identical(supportThreadId, _unset) ? this.supportThreadId : supportThreadId as int,
        sender: identical(sender, _unset) ? this.sender : sender as User?,
        senderId: identical(senderId, _unset) ? this.senderId : senderId as int,
        body: identical(body, _unset) ? this.body : body as String?,
        attachmentUrl: identical(attachmentUrl, _unset) ? this.attachmentUrl : attachmentUrl as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SupportMessage &&
          id == other.id &&
          supportThreadId == other.supportThreadId &&
          sender == other.sender &&
          senderId == other.senderId &&
          body == other.body &&
          attachmentUrl == other.attachmentUrl &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        supportThreadId,
        sender,
        senderId,
        body,
        attachmentUrl,
        createdAt,
      ]);
}

@immutable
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
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'user': user?.toJson(),
        'status': status,
        'resolved_at': resolvedAt,
        'rating': rating,
        'feedback': feedback,
        'last_message_at': lastMessageAt,
        'unread_count': unreadCount,
        'latest_message': latestMessage?.toJson(),
        'messages': messages?.map((e) => e.toJson()).toList(),
      };

  SupportThread copyWith({
    Object? id = _unset,
    Object? user = _unset,
    Object? status = _unset,
    Object? resolvedAt = _unset,
    Object? rating = _unset,
    Object? feedback = _unset,
    Object? lastMessageAt = _unset,
    Object? unreadCount = _unset,
    Object? latestMessage = _unset,
    Object? messages = _unset,
  }) =>
      SupportThread(
        id: identical(id, _unset) ? this.id : id as int,
        user: identical(user, _unset) ? this.user : user as User?,
        status: identical(status, _unset) ? this.status : status as String,
        resolvedAt: identical(resolvedAt, _unset) ? this.resolvedAt : resolvedAt as String?,
        rating: identical(rating, _unset) ? this.rating : rating as int?,
        feedback: identical(feedback, _unset) ? this.feedback : feedback as String?,
        lastMessageAt: identical(lastMessageAt, _unset) ? this.lastMessageAt : lastMessageAt as String?,
        unreadCount: identical(unreadCount, _unset) ? this.unreadCount : unreadCount as int,
        latestMessage: identical(latestMessage, _unset) ? this.latestMessage : latestMessage as SupportMessage?,
        messages: identical(messages, _unset) ? this.messages : messages as List<SupportMessage>?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SupportThread &&
          id == other.id &&
          user == other.user &&
          status == other.status &&
          resolvedAt == other.resolvedAt &&
          rating == other.rating &&
          feedback == other.feedback &&
          lastMessageAt == other.lastMessageAt &&
          unreadCount == other.unreadCount &&
          latestMessage == other.latestMessage &&
          _deep.equals(messages, other.messages);

  @override
  int get hashCode => Object.hashAll([
        id,
        user,
        status,
        resolvedAt,
        rating,
        feedback,
        lastMessageAt,
        unreadCount,
        latestMessage,
        _deep.hash(messages),
      ]);
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.data,
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String type;
  final Map<String, dynamic> data;
  final String? readAt;
  final String createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: J.str(j['id']),
        type: J.str(j['type']),
        data: J.map(j['data']),
        readAt: j['read_at'] == null ? null : J.str(j['read_at']),
        createdAt: J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'data': data,
        'read_at': readAt,
        'created_at': createdAt,
      };

  AppNotification copyWith({
    Object? id = _unset,
    Object? type = _unset,
    Object? data = _unset,
    Object? readAt = _unset,
    Object? createdAt = _unset,
  }) =>
      AppNotification(
        id: identical(id, _unset) ? this.id : id as String,
        type: identical(type, _unset) ? this.type : type as String,
        data: identical(data, _unset) ? this.data : data as Map<String, dynamic>,
        readAt: identical(readAt, _unset) ? this.readAt : readAt as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppNotification &&
          id == other.id &&
          type == other.type &&
          _deep.equals(data, other.data) &&
          readAt == other.readAt &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        type,
        _deep.hash(data),
        readAt,
        createdAt,
      ]);
}

@immutable
class AiMessage {
  const AiMessage({
    required this.id,
    required this.role,
    required this.content,
    this.attachmentUrl,
    required this.createdAt,
  });

  final int id;
  final String role;
  final String content;
  /// Image the farmer attached to ask about (hosted URL), user messages only.
  final String? attachmentUrl;
  final String createdAt;

  factory AiMessage.fromJson(Map<String, dynamic> j) => AiMessage(
        id: J.int_(j['id']),
        role: J.str(j['role']),
        content: J.str(j['content']),
        attachmentUrl: j['attachment_url'] == null ? null : J.str(j['attachment_url']),
        createdAt: J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'content': content,
        'attachment_url': attachmentUrl,
        'created_at': createdAt,
      };

  AiMessage copyWith({
    Object? id = _unset,
    Object? role = _unset,
    Object? content = _unset,
    Object? attachmentUrl = _unset,
    Object? createdAt = _unset,
  }) =>
      AiMessage(
        id: identical(id, _unset) ? this.id : id as int,
        role: identical(role, _unset) ? this.role : role as String,
        content: identical(content, _unset) ? this.content : content as String,
        attachmentUrl: identical(attachmentUrl, _unset) ? this.attachmentUrl : attachmentUrl as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiMessage &&
          id == other.id &&
          role == other.role &&
          content == other.content &&
          attachmentUrl == other.attachmentUrl &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        role,
        content,
        attachmentUrl,
        createdAt,
      ]);
}

@immutable
class AiConversation {
  const AiConversation({
    required this.id,
    this.title,
    this.lastMessageAt,
    required this.createdAt,
    required this.messageCount,
    this.messages,
  });

  final int id;
  final String? title;
  final String? lastMessageAt;
  final String createdAt;
  final int messageCount;
  /// Present on the show endpoint (GET /ai/conversations/{id}).
  final List<AiMessage>? messages;

  factory AiConversation.fromJson(Map<String, dynamic> j) => AiConversation(
        id: J.int_(j['id']),
        title: j['title'] == null ? null : J.str(j['title']),
        lastMessageAt: j['last_message_at'] == null ? null : J.str(j['last_message_at']),
        createdAt: J.str(j['created_at']),
        messageCount: J.int_(j['message_count']),
        messages: j['messages'] == null ? null : J.list(j['messages'], (x) => AiMessage.fromJson(J.map(x))),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'last_message_at': lastMessageAt,
        'created_at': createdAt,
        'message_count': messageCount,
        'messages': messages?.map((e) => e.toJson()).toList(),
      };

  AiConversation copyWith({
    Object? id = _unset,
    Object? title = _unset,
    Object? lastMessageAt = _unset,
    Object? createdAt = _unset,
    Object? messageCount = _unset,
    Object? messages = _unset,
  }) =>
      AiConversation(
        id: identical(id, _unset) ? this.id : id as int,
        title: identical(title, _unset) ? this.title : title as String?,
        lastMessageAt: identical(lastMessageAt, _unset) ? this.lastMessageAt : lastMessageAt as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
        messageCount: identical(messageCount, _unset) ? this.messageCount : messageCount as int,
        messages: identical(messages, _unset) ? this.messages : messages as List<AiMessage>?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AiConversation &&
          id == other.id &&
          title == other.title &&
          lastMessageAt == other.lastMessageAt &&
          createdAt == other.createdAt &&
          messageCount == other.messageCount &&
          _deep.equals(messages, other.messages);

  @override
  int get hashCode => Object.hashAll([
        id,
        title,
        lastMessageAt,
        createdAt,
        messageCount,
        _deep.hash(messages),
      ]);
}

@immutable
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.user,
  });

  final String token;
  final User user;

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        token: J.str(j['token']),
        user: User.fromJson(J.map(j['user'])),
      );

  Map<String, dynamic> toJson() => {
        'token': token,
        'user': user.toJson(),
      };

  AuthResponse copyWith({
    Object? token = _unset,
    Object? user = _unset,
  }) =>
      AuthResponse(
        token: identical(token, _unset) ? this.token : token as String,
        user: identical(user, _unset) ? this.user : user as User,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthResponse &&
          token == other.token &&
          user == other.user;

  @override
  int get hashCode => Object.hashAll([
        token,
        user,
      ]);
}

@immutable
class City {
  const City({
    required this.slug,
    required this.name,
    required this.lat,
    required this.lng,
  });

  final String slug;
  final CityName name;
  /// Town centre.
  final double lat;
  final double lng;

  factory City.fromJson(Map<String, dynamic> j) => City(
        slug: J.str(j['slug']),
        name: CityName.fromJson(J.map(j['name'])),
        lat: J.dbl(j['lat']),
        lng: J.dbl(j['lng']),
      );

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'name': name.toJson(),
        'lat': lat,
        'lng': lng,
      };

  City copyWith({
    Object? slug = _unset,
    Object? name = _unset,
    Object? lat = _unset,
    Object? lng = _unset,
  }) =>
      City(
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as CityName,
        lat: identical(lat, _unset) ? this.lat : lat as double,
        lng: identical(lng, _unset) ? this.lng : lng as double,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is City &&
          slug == other.slug &&
          name == other.name &&
          lat == other.lat &&
          lng == other.lng;

  @override
  int get hashCode => Object.hashAll([
        slug,
        name,
        lat,
        lng,
      ]);
}

@immutable
class ModerationQueue {
  const ModerationQueue({
    required this.position,
    required this.total,
    this.prevId,
    this.nextId,
  });

  final int position;
  final int total;
  final int? prevId;
  final int? nextId;

  factory ModerationQueue.fromJson(Map<String, dynamic> j) => ModerationQueue(
        position: J.int_(j['position']),
        total: J.int_(j['total']),
        prevId: j['prev_id'] == null ? null : J.int_(j['prev_id']),
        nextId: j['next_id'] == null ? null : J.int_(j['next_id']),
      );

  Map<String, dynamic> toJson() => {
        'position': position,
        'total': total,
        'prev_id': prevId,
        'next_id': nextId,
      };

  ModerationQueue copyWith({
    Object? position = _unset,
    Object? total = _unset,
    Object? prevId = _unset,
    Object? nextId = _unset,
  }) =>
      ModerationQueue(
        position: identical(position, _unset) ? this.position : position as int,
        total: identical(total, _unset) ? this.total : total as int,
        prevId: identical(prevId, _unset) ? this.prevId : prevId as int?,
        nextId: identical(nextId, _unset) ? this.nextId : nextId as int?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModerationQueue &&
          position == other.position &&
          total == other.total &&
          prevId == other.prevId &&
          nextId == other.nextId;

  @override
  int get hashCode => Object.hashAll([
        position,
        total,
        prevId,
        nextId,
      ]);
}

@immutable
class PaymentBookingRef {
  const PaymentBookingRef({
    required this.id,
    required this.reference,
    required this.status,
  });

  final int id;
  final String reference;
  final String status;

  factory PaymentBookingRef.fromJson(Map<String, dynamic> j) => PaymentBookingRef(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        status: J.str(j['status']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'status': status,
      };

  PaymentBookingRef copyWith({
    Object? id = _unset,
    Object? reference = _unset,
    Object? status = _unset,
  }) =>
      PaymentBookingRef(
        id: identical(id, _unset) ? this.id : id as int,
        reference: identical(reference, _unset) ? this.reference : reference as String,
        status: identical(status, _unset) ? this.status : status as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentBookingRef &&
          id == other.id &&
          reference == other.reference &&
          status == other.status;

  @override
  int get hashCode => Object.hashAll([
        id,
        reference,
        status,
      ]);
}

@immutable
class PersonRef {
  const PersonRef({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory PersonRef.fromJson(Map<String, dynamic> j) => PersonRef(
        id: J.int_(j['id']),
        name: J.str(j['name']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  PersonRef copyWith({
    Object? id = _unset,
    Object? name = _unset,
  }) =>
      PersonRef(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonRef &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
      ]);
}

@immutable
class AdminInboxCounts {
  const AdminInboxCounts({
    required this.listingsPending,
    required this.supportAwaiting,
    required this.bookingsAttention,
    required this.auctionsAttention,
    this.approvalsPending,
    required this.total,
  });

  final int listingsPending;
  final int supportAwaiting;
  final int bookingsAttention;
  final int auctionsAttention;
  /// Owners and operators waiting for approval.
  final int? approvalsPending;
  final int total;

  factory AdminInboxCounts.fromJson(Map<String, dynamic> j) => AdminInboxCounts(
        listingsPending: J.int_(j['listings_pending']),
        supportAwaiting: J.int_(j['support_awaiting']),
        bookingsAttention: J.int_(j['bookings_attention']),
        auctionsAttention: J.int_(j['auctions_attention']),
        approvalsPending: j['approvals_pending'] == null ? null : J.int_(j['approvals_pending']),
        total: J.int_(j['total']),
      );

  Map<String, dynamic> toJson() => {
        'listings_pending': listingsPending,
        'support_awaiting': supportAwaiting,
        'bookings_attention': bookingsAttention,
        'auctions_attention': auctionsAttention,
        'approvals_pending': approvalsPending,
        'total': total,
      };

  AdminInboxCounts copyWith({
    Object? listingsPending = _unset,
    Object? supportAwaiting = _unset,
    Object? bookingsAttention = _unset,
    Object? auctionsAttention = _unset,
    Object? approvalsPending = _unset,
    Object? total = _unset,
  }) =>
      AdminInboxCounts(
        listingsPending: identical(listingsPending, _unset) ? this.listingsPending : listingsPending as int,
        supportAwaiting: identical(supportAwaiting, _unset) ? this.supportAwaiting : supportAwaiting as int,
        bookingsAttention: identical(bookingsAttention, _unset) ? this.bookingsAttention : bookingsAttention as int,
        auctionsAttention: identical(auctionsAttention, _unset) ? this.auctionsAttention : auctionsAttention as int,
        approvalsPending: identical(approvalsPending, _unset) ? this.approvalsPending : approvalsPending as int?,
        total: identical(total, _unset) ? this.total : total as int,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminInboxCounts &&
          listingsPending == other.listingsPending &&
          supportAwaiting == other.supportAwaiting &&
          bookingsAttention == other.bookingsAttention &&
          auctionsAttention == other.auctionsAttention &&
          approvalsPending == other.approvalsPending &&
          total == other.total;

  @override
  int get hashCode => Object.hashAll([
        listingsPending,
        supportAwaiting,
        bookingsAttention,
        auctionsAttention,
        approvalsPending,
        total,
      ]);
}

@immutable
class AdminActivityActor {
  const AdminActivityActor({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  final int id;
  final String name;
  final String? avatarUrl;

  factory AdminActivityActor.fromJson(Map<String, dynamic> j) => AdminActivityActor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        avatarUrl: j['avatar_url'] == null ? null : J.str(j['avatar_url']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar_url': avatarUrl,
      };

  AdminActivityActor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? avatarUrl = _unset,
  }) =>
      AdminActivityActor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        avatarUrl: identical(avatarUrl, _unset) ? this.avatarUrl : avatarUrl as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminActivityActor &&
          id == other.id &&
          name == other.name &&
          avatarUrl == other.avatarUrl;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        avatarUrl,
      ]);
}

@immutable
class AdminActivitySubject {
  const AdminActivitySubject({
    required this.type,
    this.id,
    this.label,
  });

  final String type;
  final int? id;
  final String? label;

  factory AdminActivitySubject.fromJson(Map<String, dynamic> j) => AdminActivitySubject(
        type: J.str(j['type']),
        id: j['id'] == null ? null : J.int_(j['id']),
        label: j['label'] == null ? null : J.str(j['label']),
      );

  Map<String, dynamic> toJson() => {
        'type': type,
        'id': id,
        'label': label,
      };

  AdminActivitySubject copyWith({
    Object? type = _unset,
    Object? id = _unset,
    Object? label = _unset,
  }) =>
      AdminActivitySubject(
        type: identical(type, _unset) ? this.type : type as String,
        id: identical(id, _unset) ? this.id : id as int?,
        label: identical(label, _unset) ? this.label : label as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminActivitySubject &&
          type == other.type &&
          id == other.id &&
          label == other.label;

  @override
  int get hashCode => Object.hashAll([
        type,
        id,
        label,
      ]);
}

@immutable
class AdminActivity {
  const AdminActivity({
    required this.id,
    required this.action,
    this.actor,
    required this.subject,
    required this.meta,
    required this.createdAt,
  });

  final int id;
  final String action;
  final AdminActivityActor? actor;
  final AdminActivitySubject subject;
  final Map<String, dynamic> meta;
  final String createdAt;

  factory AdminActivity.fromJson(Map<String, dynamic> j) => AdminActivity(
        id: J.int_(j['id']),
        action: J.str(j['action']),
        actor: j['actor'] == null ? null : AdminActivityActor.fromJson(J.map(j['actor'])),
        subject: AdminActivitySubject.fromJson(J.map(j['subject'])),
        meta: J.map(j['meta']),
        createdAt: J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'actor': actor?.toJson(),
        'subject': subject.toJson(),
        'meta': meta,
        'created_at': createdAt,
      };

  AdminActivity copyWith({
    Object? id = _unset,
    Object? action = _unset,
    Object? actor = _unset,
    Object? subject = _unset,
    Object? meta = _unset,
    Object? createdAt = _unset,
  }) =>
      AdminActivity(
        id: identical(id, _unset) ? this.id : id as int,
        action: identical(action, _unset) ? this.action : action as String,
        actor: identical(actor, _unset) ? this.actor : actor as AdminActivityActor?,
        subject: identical(subject, _unset) ? this.subject : subject as AdminActivitySubject,
        meta: identical(meta, _unset) ? this.meta : meta as Map<String, dynamic>,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminActivity &&
          id == other.id &&
          action == other.action &&
          actor == other.actor &&
          subject == other.subject &&
          _deep.equals(meta, other.meta) &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        action,
        actor,
        subject,
        _deep.hash(meta),
        createdAt,
      ]);
}

@immutable
class TractorService {
  const TractorService({
    required this.id,
    required this.categoryId,
    required this.slug,
    required this.name,
    this.parentSlug,
    required this.referencePricePerHa,
    required this.fuelLPerHa,
    this.operatorRatePerHa,
    this.icon,
    this.imageUrl,
    this.seasonMonths,
    this.inSeason,
    this.parentName,
    this.ordersLast90d,
    required this.sortOrder,
  });

  final int id;
  final int categoryId;
  final String slug;
  final String name;
  final String? parentSlug;
  final double referencePricePerHa;
  final double fuelLPerHa;
  final double? operatorRatePerHa;
  final String? icon;
  /// Admin-uploaded photo; null = the app's bundled one (Photos.forService).
  final String? imageUrl;
  /// Months 1–12 it is in season.
  final List<int>? seasonMonths;
  /// In season this month (Baku).
  final bool? inSeason;
  final String? parentName;
  /// Tractor jobs posted for it in the last 90 days (public catalogue only).
  final int? ordersLast90d;
  final int sortOrder;

  factory TractorService.fromJson(Map<String, dynamic> j) => TractorService(
        id: J.int_(j['id']),
        categoryId: J.int_(j['category_id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        parentSlug: j['parent_slug'] == null ? null : J.str(j['parent_slug']),
        referencePricePerHa: J.dbl(j['reference_price_per_ha']),
        fuelLPerHa: J.dbl(j['fuel_l_per_ha']),
        operatorRatePerHa: j['operator_rate_per_ha'] == null ? null : J.dbl(j['operator_rate_per_ha']),
        icon: j['icon'] == null ? null : J.str(j['icon']),
        imageUrl: j['image_url'] == null ? null : J.str(j['image_url']),
        seasonMonths: j['season_months'] == null ? null : J.list(j['season_months'], (x) => J.int_(x)),
        inSeason: j['in_season'] == null ? null : J.boolean(j['in_season']),
        parentName: j['parent_name'] == null ? null : J.str(j['parent_name']),
        ordersLast90d: j['orders_last_90d'] == null ? null : J.int_(j['orders_last_90d']),
        sortOrder: J.int_(j['sort_order']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category_id': categoryId,
        'slug': slug,
        'name': name,
        'parent_slug': parentSlug,
        'reference_price_per_ha': referencePricePerHa,
        'fuel_l_per_ha': fuelLPerHa,
        'operator_rate_per_ha': operatorRatePerHa,
        'icon': icon,
        'image_url': imageUrl,
        'season_months': seasonMonths,
        'in_season': inSeason,
        'parent_name': parentName,
        'orders_last_90d': ordersLast90d,
        'sort_order': sortOrder,
      };

  TractorService copyWith({
    Object? id = _unset,
    Object? categoryId = _unset,
    Object? slug = _unset,
    Object? name = _unset,
    Object? parentSlug = _unset,
    Object? referencePricePerHa = _unset,
    Object? fuelLPerHa = _unset,
    Object? operatorRatePerHa = _unset,
    Object? icon = _unset,
    Object? imageUrl = _unset,
    Object? seasonMonths = _unset,
    Object? inSeason = _unset,
    Object? parentName = _unset,
    Object? ordersLast90d = _unset,
    Object? sortOrder = _unset,
  }) =>
      TractorService(
        id: identical(id, _unset) ? this.id : id as int,
        categoryId: identical(categoryId, _unset) ? this.categoryId : categoryId as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as String,
        parentSlug: identical(parentSlug, _unset) ? this.parentSlug : parentSlug as String?,
        referencePricePerHa: identical(referencePricePerHa, _unset) ? this.referencePricePerHa : referencePricePerHa as double,
        fuelLPerHa: identical(fuelLPerHa, _unset) ? this.fuelLPerHa : fuelLPerHa as double,
        operatorRatePerHa: identical(operatorRatePerHa, _unset) ? this.operatorRatePerHa : operatorRatePerHa as double?,
        icon: identical(icon, _unset) ? this.icon : icon as String?,
        imageUrl: identical(imageUrl, _unset) ? this.imageUrl : imageUrl as String?,
        seasonMonths: identical(seasonMonths, _unset) ? this.seasonMonths : seasonMonths as List<int>?,
        inSeason: identical(inSeason, _unset) ? this.inSeason : inSeason as bool?,
        parentName: identical(parentName, _unset) ? this.parentName : parentName as String?,
        ordersLast90d: identical(ordersLast90d, _unset) ? this.ordersLast90d : ordersLast90d as int?,
        sortOrder: identical(sortOrder, _unset) ? this.sortOrder : sortOrder as int,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TractorService &&
          id == other.id &&
          categoryId == other.categoryId &&
          slug == other.slug &&
          name == other.name &&
          parentSlug == other.parentSlug &&
          referencePricePerHa == other.referencePricePerHa &&
          fuelLPerHa == other.fuelLPerHa &&
          operatorRatePerHa == other.operatorRatePerHa &&
          icon == other.icon &&
          imageUrl == other.imageUrl &&
          _deep.equals(seasonMonths, other.seasonMonths) &&
          inSeason == other.inSeason &&
          parentName == other.parentName &&
          ordersLast90d == other.ordersLast90d &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hashAll([
        id,
        categoryId,
        slug,
        name,
        parentSlug,
        referencePricePerHa,
        fuelLPerHa,
        operatorRatePerHa,
        icon,
        imageUrl,
        _deep.hash(seasonMonths),
        inSeason,
        parentName,
        ordersLast90d,
        sortOrder,
      ]);
}

@immutable
class OperatorProfile {
  const OperatorProfile({
    this.experienceYears,
    this.licenceNumber,
    this.licencePhotoUrl,
    this.hasLicenceDocument,
    this.bio,
    this.homeLat,
    this.homeLng,
    required this.radiusKm,
    required this.isAvailable,
    this.minRatePerHa,
    this.machineTypeIds,
    this.machineTypes,
  });

  final int? experienceYears;
  final String? licenceNumber;
  final String? licencePhotoUrl;
  /// A private licence upload is on file (admins open it via a short link).
  final bool? hasLicenceDocument;
  final String? bio;
  final double? homeLat;
  final double? homeLng;
  final int radiusKm;
  final bool isAvailable;
  final double? minRatePerHa;
  final List<int>? machineTypeIds;
  final List<Category>? machineTypes;

  factory OperatorProfile.fromJson(Map<String, dynamic> j) => OperatorProfile(
        experienceYears: j['experience_years'] == null ? null : J.int_(j['experience_years']),
        licenceNumber: j['licence_number'] == null ? null : J.str(j['licence_number']),
        licencePhotoUrl: j['licence_photo_url'] == null ? null : J.str(j['licence_photo_url']),
        hasLicenceDocument: j['has_licence_document'] == null ? null : J.boolean(j['has_licence_document']),
        bio: j['bio'] == null ? null : J.str(j['bio']),
        homeLat: j['home_lat'] == null ? null : J.dbl(j['home_lat']),
        homeLng: j['home_lng'] == null ? null : J.dbl(j['home_lng']),
        radiusKm: J.int_(j['radius_km']),
        isAvailable: J.boolean(j['is_available']),
        minRatePerHa: j['min_rate_per_ha'] == null ? null : J.dbl(j['min_rate_per_ha']),
        machineTypeIds: j['machine_type_ids'] == null ? null : J.list(j['machine_type_ids'], (x) => J.int_(x)),
        machineTypes: j['machine_types'] == null ? null : J.list(j['machine_types'], (x) => Category.fromJson(J.map(x))),
      );

  Map<String, dynamic> toJson() => {
        'experience_years': experienceYears,
        'licence_number': licenceNumber,
        'licence_photo_url': licencePhotoUrl,
        'has_licence_document': hasLicenceDocument,
        'bio': bio,
        'home_lat': homeLat,
        'home_lng': homeLng,
        'radius_km': radiusKm,
        'is_available': isAvailable,
        'min_rate_per_ha': minRatePerHa,
        'machine_type_ids': machineTypeIds,
        'machine_types': machineTypes?.map((e) => e.toJson()).toList(),
      };

  OperatorProfile copyWith({
    Object? experienceYears = _unset,
    Object? licenceNumber = _unset,
    Object? licencePhotoUrl = _unset,
    Object? hasLicenceDocument = _unset,
    Object? bio = _unset,
    Object? homeLat = _unset,
    Object? homeLng = _unset,
    Object? radiusKm = _unset,
    Object? isAvailable = _unset,
    Object? minRatePerHa = _unset,
    Object? machineTypeIds = _unset,
    Object? machineTypes = _unset,
  }) =>
      OperatorProfile(
        experienceYears: identical(experienceYears, _unset) ? this.experienceYears : experienceYears as int?,
        licenceNumber: identical(licenceNumber, _unset) ? this.licenceNumber : licenceNumber as String?,
        licencePhotoUrl: identical(licencePhotoUrl, _unset) ? this.licencePhotoUrl : licencePhotoUrl as String?,
        hasLicenceDocument: identical(hasLicenceDocument, _unset) ? this.hasLicenceDocument : hasLicenceDocument as bool?,
        bio: identical(bio, _unset) ? this.bio : bio as String?,
        homeLat: identical(homeLat, _unset) ? this.homeLat : homeLat as double?,
        homeLng: identical(homeLng, _unset) ? this.homeLng : homeLng as double?,
        radiusKm: identical(radiusKm, _unset) ? this.radiusKm : radiusKm as int,
        isAvailable: identical(isAvailable, _unset) ? this.isAvailable : isAvailable as bool,
        minRatePerHa: identical(minRatePerHa, _unset) ? this.minRatePerHa : minRatePerHa as double?,
        machineTypeIds: identical(machineTypeIds, _unset) ? this.machineTypeIds : machineTypeIds as List<int>?,
        machineTypes: identical(machineTypes, _unset) ? this.machineTypes : machineTypes as List<Category>?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OperatorProfile &&
          experienceYears == other.experienceYears &&
          licenceNumber == other.licenceNumber &&
          licencePhotoUrl == other.licencePhotoUrl &&
          hasLicenceDocument == other.hasLicenceDocument &&
          bio == other.bio &&
          homeLat == other.homeLat &&
          homeLng == other.homeLng &&
          radiusKm == other.radiusKm &&
          isAvailable == other.isAvailable &&
          minRatePerHa == other.minRatePerHa &&
          _deep.equals(machineTypeIds, other.machineTypeIds) &&
          _deep.equals(machineTypes, other.machineTypes);

  @override
  int get hashCode => Object.hashAll([
        experienceYears,
        licenceNumber,
        licencePhotoUrl,
        hasLicenceDocument,
        bio,
        homeLat,
        homeLng,
        radiusKm,
        isAvailable,
        minRatePerHa,
        _deep.hash(machineTypeIds),
        _deep.hash(machineTypes),
      ]);
}

@immutable
class JobTractor {
  const JobTractor({
    required this.id,
    required this.name,
    this.make,
    this.model,
    this.year,
    this.horsepower,
    this.plateNumber,
  });

  final int id;
  final String name;
  final String? make;
  final String? model;
  final int? year;
  final int? horsepower;
  final String? plateNumber;

  factory JobTractor.fromJson(Map<String, dynamic> j) => JobTractor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        make: j['make'] == null ? null : J.str(j['make']),
        model: j['model'] == null ? null : J.str(j['model']),
        year: j['year'] == null ? null : J.int_(j['year']),
        horsepower: j['horsepower'] == null ? null : J.int_(j['horsepower']),
        plateNumber: j['plate_number'] == null ? null : J.str(j['plate_number']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'make': make,
        'model': model,
        'year': year,
        'horsepower': horsepower,
        'plate_number': plateNumber,
      };

  JobTractor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? make = _unset,
    Object? model = _unset,
    Object? year = _unset,
    Object? horsepower = _unset,
    Object? plateNumber = _unset,
  }) =>
      JobTractor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        make: identical(make, _unset) ? this.make : make as String?,
        model: identical(model, _unset) ? this.model : model as String?,
        year: identical(year, _unset) ? this.year : year as int?,
        horsepower: identical(horsepower, _unset) ? this.horsepower : horsepower as int?,
        plateNumber: identical(plateNumber, _unset) ? this.plateNumber : plateNumber as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobTractor &&
          id == other.id &&
          name == other.name &&
          make == other.make &&
          model == other.model &&
          year == other.year &&
          horsepower == other.horsepower &&
          plateNumber == other.plateNumber;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        make,
        model,
        year,
        horsepower,
        plateNumber,
      ]);
}

@immutable
class MatchingTractor {
  const MatchingTractor({
    required this.id,
    required this.name,
    this.rate,
    required this.distanceKm,
    required this.free,
    this.busy,
    this.daysNeeded,
    this.suggestedStart,
    this.suggestedEnd,
  });

  final int id;
  final String name;
  final double? rate;
  final double distanceKm;
  final bool free;
  final List<BusyRange>? busy;
  /// Whole days the tractor needs for the area (at least one).
  final double? daysNeeded;
  /// The first run of free days in the window (Y-m-d), prefilled in the offer.
  final String? suggestedStart;
  final String? suggestedEnd;

  factory MatchingTractor.fromJson(Map<String, dynamic> j) => MatchingTractor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        rate: j['rate'] == null ? null : J.dbl(j['rate']),
        distanceKm: J.dbl(j['distance_km']),
        free: J.boolean(j['free']),
        busy: j['busy'] == null ? null : J.list(j['busy'], (x) => BusyRange.fromJson(J.map(x))),
        daysNeeded: j['days_needed'] == null ? null : J.dbl(j['days_needed']),
        suggestedStart: j['suggested_start'] == null ? null : J.str(j['suggested_start']),
        suggestedEnd: j['suggested_end'] == null ? null : J.str(j['suggested_end']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rate': rate,
        'distance_km': distanceKm,
        'free': free,
        'busy': busy?.map((e) => e.toJson()).toList(),
        'days_needed': daysNeeded,
        'suggested_start': suggestedStart,
        'suggested_end': suggestedEnd,
      };

  MatchingTractor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? rate = _unset,
    Object? distanceKm = _unset,
    Object? free = _unset,
    Object? busy = _unset,
    Object? daysNeeded = _unset,
    Object? suggestedStart = _unset,
    Object? suggestedEnd = _unset,
  }) =>
      MatchingTractor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        rate: identical(rate, _unset) ? this.rate : rate as double?,
        distanceKm: identical(distanceKm, _unset) ? this.distanceKm : distanceKm as double,
        free: identical(free, _unset) ? this.free : free as bool,
        busy: identical(busy, _unset) ? this.busy : busy as List<BusyRange>?,
        daysNeeded: identical(daysNeeded, _unset) ? this.daysNeeded : daysNeeded as double?,
        suggestedStart: identical(suggestedStart, _unset) ? this.suggestedStart : suggestedStart as String?,
        suggestedEnd: identical(suggestedEnd, _unset) ? this.suggestedEnd : suggestedEnd as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchingTractor &&
          id == other.id &&
          name == other.name &&
          rate == other.rate &&
          distanceKm == other.distanceKm &&
          free == other.free &&
          _deep.equals(busy, other.busy) &&
          daysNeeded == other.daysNeeded &&
          suggestedStart == other.suggestedStart &&
          suggestedEnd == other.suggestedEnd;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        rate,
        distanceKm,
        free,
        _deep.hash(busy),
        daysNeeded,
        suggestedStart,
        suggestedEnd,
      ]);
}

@immutable
class JobOfferTractor {
  const JobOfferTractor({
    required this.id,
    required this.name,
    this.make,
    this.model,
    this.year,
    this.horsepower,
    required this.photos,
  });

  final int id;
  final String name;
  final String? make;
  final String? model;
  final int? year;
  final int? horsepower;
  final List<String> photos;

  factory JobOfferTractor.fromJson(Map<String, dynamic> j) => JobOfferTractor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        make: j['make'] == null ? null : J.str(j['make']),
        model: j['model'] == null ? null : J.str(j['model']),
        year: j['year'] == null ? null : J.int_(j['year']),
        horsepower: j['horsepower'] == null ? null : J.int_(j['horsepower']),
        photos: J.list(j['photos'], (x) => J.str(x)),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'make': make,
        'model': model,
        'year': year,
        'horsepower': horsepower,
        'photos': photos,
      };

  JobOfferTractor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? make = _unset,
    Object? model = _unset,
    Object? year = _unset,
    Object? horsepower = _unset,
    Object? photos = _unset,
  }) =>
      JobOfferTractor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        make: identical(make, _unset) ? this.make : make as String?,
        model: identical(model, _unset) ? this.model : model as String?,
        year: identical(year, _unset) ? this.year : year as int?,
        horsepower: identical(horsepower, _unset) ? this.horsepower : horsepower as int?,
        photos: identical(photos, _unset) ? this.photos : photos as List<String>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobOfferTractor &&
          id == other.id &&
          name == other.name &&
          make == other.make &&
          model == other.model &&
          year == other.year &&
          horsepower == other.horsepower &&
          _deep.equals(photos, other.photos);

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        make,
        model,
        year,
        horsepower,
        _deep.hash(photos),
      ]);
}

@immutable
class JobOffer {
  const JobOffer({
    required this.id,
    required this.bookingId,
    required this.status,
    required this.pricePerHa,
    required this.startDate,
    required this.endDate,
    required this.selfOperated,
    this.note,
    this.totalPrice,
    required this.outsideRange,
    this.provider,
    this.equipment,
    this.createdAt,
  });

  final int id;
  final int bookingId;
  final String status;
  final double pricePerHa;
  final String startDate;
  final String endDate;
  final bool selfOperated;
  final String? note;
  final double? totalPrice;
  final bool outsideRange;
  final User? provider;
  final JobOfferTractor? equipment;
  final String? createdAt;

  factory JobOffer.fromJson(Map<String, dynamic> j) => JobOffer(
        id: J.int_(j['id']),
        bookingId: J.int_(j['booking_id']),
        status: J.str(j['status']),
        pricePerHa: J.dbl(j['price_per_ha']),
        startDate: J.str(j['start_date']),
        endDate: J.str(j['end_date']),
        selfOperated: J.boolean(j['self_operated']),
        note: j['note'] == null ? null : J.str(j['note']),
        totalPrice: j['total_price'] == null ? null : J.dbl(j['total_price']),
        outsideRange: J.boolean(j['outside_range']),
        provider: j['provider'] == null ? null : User.fromJson(J.map(j['provider'])),
        equipment: j['equipment'] == null ? null : JobOfferTractor.fromJson(J.map(j['equipment'])),
        createdAt: j['created_at'] == null ? null : J.str(j['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'status': status,
        'price_per_ha': pricePerHa,
        'start_date': startDate,
        'end_date': endDate,
        'self_operated': selfOperated,
        'note': note,
        'total_price': totalPrice,
        'outside_range': outsideRange,
        'provider': provider?.toJson(),
        'equipment': equipment?.toJson(),
        'created_at': createdAt,
      };

  JobOffer copyWith({
    Object? id = _unset,
    Object? bookingId = _unset,
    Object? status = _unset,
    Object? pricePerHa = _unset,
    Object? startDate = _unset,
    Object? endDate = _unset,
    Object? selfOperated = _unset,
    Object? note = _unset,
    Object? totalPrice = _unset,
    Object? outsideRange = _unset,
    Object? provider = _unset,
    Object? equipment = _unset,
    Object? createdAt = _unset,
  }) =>
      JobOffer(
        id: identical(id, _unset) ? this.id : id as int,
        bookingId: identical(bookingId, _unset) ? this.bookingId : bookingId as int,
        status: identical(status, _unset) ? this.status : status as String,
        pricePerHa: identical(pricePerHa, _unset) ? this.pricePerHa : pricePerHa as double,
        startDate: identical(startDate, _unset) ? this.startDate : startDate as String,
        endDate: identical(endDate, _unset) ? this.endDate : endDate as String,
        selfOperated: identical(selfOperated, _unset) ? this.selfOperated : selfOperated as bool,
        note: identical(note, _unset) ? this.note : note as String?,
        totalPrice: identical(totalPrice, _unset) ? this.totalPrice : totalPrice as double?,
        outsideRange: identical(outsideRange, _unset) ? this.outsideRange : outsideRange as bool,
        provider: identical(provider, _unset) ? this.provider : provider as User?,
        equipment: identical(equipment, _unset) ? this.equipment : equipment as JobOfferTractor?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobOffer &&
          id == other.id &&
          bookingId == other.bookingId &&
          status == other.status &&
          pricePerHa == other.pricePerHa &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          selfOperated == other.selfOperated &&
          note == other.note &&
          totalPrice == other.totalPrice &&
          outsideRange == other.outsideRange &&
          provider == other.provider &&
          equipment == other.equipment &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hashAll([
        id,
        bookingId,
        status,
        pricePerHa,
        startDate,
        endDate,
        selfOperated,
        note,
        totalPrice,
        outsideRange,
        provider,
        equipment,
        createdAt,
      ]);
}

@immutable
class InvitePerson {
  const InvitePerson({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.ratingAvg,
    required this.ratingCount,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final double ratingAvg;
  final int ratingCount;

  factory InvitePerson.fromJson(Map<String, dynamic> j) => InvitePerson(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        avatarUrl: j['avatar_url'] == null ? null : J.str(j['avatar_url']),
        ratingAvg: J.dbl(j['rating_avg']),
        ratingCount: J.int_(j['rating_count']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar_url': avatarUrl,
        'rating_avg': ratingAvg,
        'rating_count': ratingCount,
      };

  InvitePerson copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? avatarUrl = _unset,
    Object? ratingAvg = _unset,
    Object? ratingCount = _unset,
  }) =>
      InvitePerson(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        avatarUrl: identical(avatarUrl, _unset) ? this.avatarUrl : avatarUrl as String?,
        ratingAvg: identical(ratingAvg, _unset) ? this.ratingAvg : ratingAvg as double,
        ratingCount: identical(ratingCount, _unset) ? this.ratingCount : ratingCount as int,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvitePerson &&
          id == other.id &&
          name == other.name &&
          avatarUrl == other.avatarUrl &&
          ratingAvg == other.ratingAvg &&
          ratingCount == other.ratingCount;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        avatarUrl,
        ratingAvg,
        ratingCount,
      ]);
}

@immutable
class InviteJob {
  const InviteJob({
    required this.id,
    required this.reference,
    this.category,
    required this.hectares,
    this.startDate,
    this.endDate,
    this.place,
    this.tractor,
  });

  final int id;
  final String reference;
  final InviteJobCategory? category;
  final double hectares;
  final String? startDate;
  final String? endDate;
  final String? place;
  final InviteJobTractor? tractor;

  factory InviteJob.fromJson(Map<String, dynamic> j) => InviteJob(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        category: j['category'] == null ? null : InviteJobCategory.fromJson(J.map(j['category'])),
        hectares: J.dbl(j['hectares']),
        startDate: j['start_date'] == null ? null : J.str(j['start_date']),
        endDate: j['end_date'] == null ? null : J.str(j['end_date']),
        place: j['place'] == null ? null : J.str(j['place']),
        tractor: j['tractor'] == null ? null : InviteJobTractor.fromJson(J.map(j['tractor'])),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'category': category?.toJson(),
        'hectares': hectares,
        'start_date': startDate,
        'end_date': endDate,
        'place': place,
        'tractor': tractor?.toJson(),
      };

  InviteJob copyWith({
    Object? id = _unset,
    Object? reference = _unset,
    Object? category = _unset,
    Object? hectares = _unset,
    Object? startDate = _unset,
    Object? endDate = _unset,
    Object? place = _unset,
    Object? tractor = _unset,
  }) =>
      InviteJob(
        id: identical(id, _unset) ? this.id : id as int,
        reference: identical(reference, _unset) ? this.reference : reference as String,
        category: identical(category, _unset) ? this.category : category as InviteJobCategory?,
        hectares: identical(hectares, _unset) ? this.hectares : hectares as double,
        startDate: identical(startDate, _unset) ? this.startDate : startDate as String?,
        endDate: identical(endDate, _unset) ? this.endDate : endDate as String?,
        place: identical(place, _unset) ? this.place : place as String?,
        tractor: identical(tractor, _unset) ? this.tractor : tractor as InviteJobTractor?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteJob &&
          id == other.id &&
          reference == other.reference &&
          category == other.category &&
          hectares == other.hectares &&
          startDate == other.startDate &&
          endDate == other.endDate &&
          place == other.place &&
          tractor == other.tractor;

  @override
  int get hashCode => Object.hashAll([
        id,
        reference,
        category,
        hectares,
        startDate,
        endDate,
        place,
        tractor,
      ]);
}

@immutable
class OperatorInvite {
  const OperatorInvite({
    required this.id,
    required this.bookingId,
    required this.status,
    required this.ratePerHa,
    required this.totalPay,
    this.expiresAt,
    this.respondedAt,
    this.createdAt,
    this.distanceKm,
    this.owner,
    this.operator,
    required this.job,
  });

  final int id;
  final int bookingId;
  final String status;
  final double ratePerHa;
  final double totalPay;
  final String? expiresAt;
  final String? respondedAt;
  final String? createdAt;
  final double? distanceKm;
  final InvitePerson? owner;
  final InvitePerson? operator;
  final InviteJob job;

  factory OperatorInvite.fromJson(Map<String, dynamic> j) => OperatorInvite(
        id: J.int_(j['id']),
        bookingId: J.int_(j['booking_id']),
        status: J.str(j['status']),
        ratePerHa: J.dbl(j['rate_per_ha']),
        totalPay: J.dbl(j['total_pay']),
        expiresAt: j['expires_at'] == null ? null : J.str(j['expires_at']),
        respondedAt: j['responded_at'] == null ? null : J.str(j['responded_at']),
        createdAt: j['created_at'] == null ? null : J.str(j['created_at']),
        distanceKm: j['distance_km'] == null ? null : J.dbl(j['distance_km']),
        owner: j['owner'] == null ? null : InvitePerson.fromJson(J.map(j['owner'])),
        operator: j['operator'] == null ? null : InvitePerson.fromJson(J.map(j['operator'])),
        job: InviteJob.fromJson(J.map(j['job'])),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_id': bookingId,
        'status': status,
        'rate_per_ha': ratePerHa,
        'total_pay': totalPay,
        'expires_at': expiresAt,
        'responded_at': respondedAt,
        'created_at': createdAt,
        'distance_km': distanceKm,
        'owner': owner?.toJson(),
        'operator': operator?.toJson(),
        'job': job.toJson(),
      };

  OperatorInvite copyWith({
    Object? id = _unset,
    Object? bookingId = _unset,
    Object? status = _unset,
    Object? ratePerHa = _unset,
    Object? totalPay = _unset,
    Object? expiresAt = _unset,
    Object? respondedAt = _unset,
    Object? createdAt = _unset,
    Object? distanceKm = _unset,
    Object? owner = _unset,
    Object? operator = _unset,
    Object? job = _unset,
  }) =>
      OperatorInvite(
        id: identical(id, _unset) ? this.id : id as int,
        bookingId: identical(bookingId, _unset) ? this.bookingId : bookingId as int,
        status: identical(status, _unset) ? this.status : status as String,
        ratePerHa: identical(ratePerHa, _unset) ? this.ratePerHa : ratePerHa as double,
        totalPay: identical(totalPay, _unset) ? this.totalPay : totalPay as double,
        expiresAt: identical(expiresAt, _unset) ? this.expiresAt : expiresAt as String?,
        respondedAt: identical(respondedAt, _unset) ? this.respondedAt : respondedAt as String?,
        createdAt: identical(createdAt, _unset) ? this.createdAt : createdAt as String?,
        distanceKm: identical(distanceKm, _unset) ? this.distanceKm : distanceKm as double?,
        owner: identical(owner, _unset) ? this.owner : owner as InvitePerson?,
        operator: identical(operator, _unset) ? this.operator : operator as InvitePerson?,
        job: identical(job, _unset) ? this.job : job as InviteJob,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OperatorInvite &&
          id == other.id &&
          bookingId == other.bookingId &&
          status == other.status &&
          ratePerHa == other.ratePerHa &&
          totalPay == other.totalPay &&
          expiresAt == other.expiresAt &&
          respondedAt == other.respondedAt &&
          createdAt == other.createdAt &&
          distanceKm == other.distanceKm &&
          owner == other.owner &&
          operator == other.operator &&
          job == other.job;

  @override
  int get hashCode => Object.hashAll([
        id,
        bookingId,
        status,
        ratePerHa,
        totalPay,
        expiresAt,
        respondedAt,
        createdAt,
        distanceKm,
        owner,
        operator,
        job,
      ]);
}

@immutable
class OperatorCandidate {
  const OperatorCandidate({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.ratingAvg,
    required this.ratingCount,
    this.experienceYears,
    this.minRatePerHa,
    required this.machineTypes,
    required this.distanceKm,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final double ratingAvg;
  final int ratingCount;
  final int? experienceYears;
  final double? minRatePerHa;
  final List<String> machineTypes;
  final double distanceKm;

  factory OperatorCandidate.fromJson(Map<String, dynamic> j) => OperatorCandidate(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        avatarUrl: j['avatar_url'] == null ? null : J.str(j['avatar_url']),
        ratingAvg: J.dbl(j['rating_avg']),
        ratingCount: J.int_(j['rating_count']),
        experienceYears: j['experience_years'] == null ? null : J.int_(j['experience_years']),
        minRatePerHa: j['min_rate_per_ha'] == null ? null : J.dbl(j['min_rate_per_ha']),
        machineTypes: J.list(j['machine_types'], (x) => J.str(x)),
        distanceKm: J.dbl(j['distance_km']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar_url': avatarUrl,
        'rating_avg': ratingAvg,
        'rating_count': ratingCount,
        'experience_years': experienceYears,
        'min_rate_per_ha': minRatePerHa,
        'machine_types': machineTypes,
        'distance_km': distanceKm,
      };

  OperatorCandidate copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? avatarUrl = _unset,
    Object? ratingAvg = _unset,
    Object? ratingCount = _unset,
    Object? experienceYears = _unset,
    Object? minRatePerHa = _unset,
    Object? machineTypes = _unset,
    Object? distanceKm = _unset,
  }) =>
      OperatorCandidate(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        avatarUrl: identical(avatarUrl, _unset) ? this.avatarUrl : avatarUrl as String?,
        ratingAvg: identical(ratingAvg, _unset) ? this.ratingAvg : ratingAvg as double,
        ratingCount: identical(ratingCount, _unset) ? this.ratingCount : ratingCount as int,
        experienceYears: identical(experienceYears, _unset) ? this.experienceYears : experienceYears as int?,
        minRatePerHa: identical(minRatePerHa, _unset) ? this.minRatePerHa : minRatePerHa as double?,
        machineTypes: identical(machineTypes, _unset) ? this.machineTypes : machineTypes as List<String>,
        distanceKm: identical(distanceKm, _unset) ? this.distanceKm : distanceKm as double,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OperatorCandidate &&
          id == other.id &&
          name == other.name &&
          avatarUrl == other.avatarUrl &&
          ratingAvg == other.ratingAvg &&
          ratingCount == other.ratingCount &&
          experienceYears == other.experienceYears &&
          minRatePerHa == other.minRatePerHa &&
          _deep.equals(machineTypes, other.machineTypes) &&
          distanceKm == other.distanceKm;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        avatarUrl,
        ratingAvg,
        ratingCount,
        experienceYears,
        minRatePerHa,
        _deep.hash(machineTypes),
        distanceKm,
      ]);
}

@immutable
class ReviewTarget {
  const ReviewTarget({
    required this.id,
    required this.name,
    required this.role,
    required this.reviewed,
  });

  final int id;
  final String name;
  final String role;
  final bool reviewed;

  factory ReviewTarget.fromJson(Map<String, dynamic> j) => ReviewTarget(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        role: J.str(j['role']),
        reviewed: J.boolean(j['reviewed']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'reviewed': reviewed,
      };

  ReviewTarget copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? role = _unset,
    Object? reviewed = _unset,
  }) =>
      ReviewTarget(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        role: identical(role, _unset) ? this.role : role as String,
        reviewed: identical(reviewed, _unset) ? this.reviewed : reviewed as bool,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewTarget &&
          id == other.id &&
          name == other.name &&
          role == other.role &&
          reviewed == other.reviewed;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        role,
        reviewed,
      ]);
}

@immutable
class TractorAccountTractor {
  const TractorAccountTractor({
    required this.id,
    required this.name,
    this.make,
    this.model,
    this.year,
    this.horsepower,
    this.plateNumber,
    this.serialNumber,
    this.photoUrl,
    this.notes,
    this.isActive,
    this.approvalStatus,
    this.approvalReason,
    this.hasTexpasport,
    this.hasTexpasportBack,
  });

  final int id;
  final String name;
  final String? make;
  final String? model;
  final int? year;
  final int? horsepower;
  final String? plateNumber;
  final String? serialNumber;
  final String? photoUrl;
  final String? notes;
  final bool? isActive;
  /// The admin's check of this tractor.
  final String? approvalStatus;
  final String? approvalReason;
  final bool? hasTexpasport;
  final bool? hasTexpasportBack;

  factory TractorAccountTractor.fromJson(Map<String, dynamic> j) => TractorAccountTractor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        make: j['make'] == null ? null : J.str(j['make']),
        model: j['model'] == null ? null : J.str(j['model']),
        year: j['year'] == null ? null : J.int_(j['year']),
        horsepower: j['horsepower'] == null ? null : J.int_(j['horsepower']),
        plateNumber: j['plate_number'] == null ? null : J.str(j['plate_number']),
        serialNumber: j['serial_number'] == null ? null : J.str(j['serial_number']),
        photoUrl: j['photo_url'] == null ? null : J.str(j['photo_url']),
        notes: j['notes'] == null ? null : J.str(j['notes']),
        isActive: j['is_active'] == null ? null : J.boolean(j['is_active']),
        approvalStatus: j['approval_status'] == null ? null : J.str(j['approval_status']),
        approvalReason: j['approval_reason'] == null ? null : J.str(j['approval_reason']),
        hasTexpasport: j['has_texpasport'] == null ? null : J.boolean(j['has_texpasport']),
        hasTexpasportBack: j['has_texpasport_back'] == null ? null : J.boolean(j['has_texpasport_back']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'make': make,
        'model': model,
        'year': year,
        'horsepower': horsepower,
        'plate_number': plateNumber,
        'serial_number': serialNumber,
        'photo_url': photoUrl,
        'notes': notes,
        'is_active': isActive,
        'approval_status': approvalStatus,
        'approval_reason': approvalReason,
        'has_texpasport': hasTexpasport,
        'has_texpasport_back': hasTexpasportBack,
      };

  TractorAccountTractor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? make = _unset,
    Object? model = _unset,
    Object? year = _unset,
    Object? horsepower = _unset,
    Object? plateNumber = _unset,
    Object? serialNumber = _unset,
    Object? photoUrl = _unset,
    Object? notes = _unset,
    Object? isActive = _unset,
    Object? approvalStatus = _unset,
    Object? approvalReason = _unset,
    Object? hasTexpasport = _unset,
    Object? hasTexpasportBack = _unset,
  }) =>
      TractorAccountTractor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        make: identical(make, _unset) ? this.make : make as String?,
        model: identical(model, _unset) ? this.model : model as String?,
        year: identical(year, _unset) ? this.year : year as int?,
        horsepower: identical(horsepower, _unset) ? this.horsepower : horsepower as int?,
        plateNumber: identical(plateNumber, _unset) ? this.plateNumber : plateNumber as String?,
        serialNumber: identical(serialNumber, _unset) ? this.serialNumber : serialNumber as String?,
        photoUrl: identical(photoUrl, _unset) ? this.photoUrl : photoUrl as String?,
        notes: identical(notes, _unset) ? this.notes : notes as String?,
        isActive: identical(isActive, _unset) ? this.isActive : isActive as bool?,
        approvalStatus: identical(approvalStatus, _unset) ? this.approvalStatus : approvalStatus as String?,
        approvalReason: identical(approvalReason, _unset) ? this.approvalReason : approvalReason as String?,
        hasTexpasport: identical(hasTexpasport, _unset) ? this.hasTexpasport : hasTexpasport as bool?,
        hasTexpasportBack: identical(hasTexpasportBack, _unset) ? this.hasTexpasportBack : hasTexpasportBack as bool?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TractorAccountTractor &&
          id == other.id &&
          name == other.name &&
          make == other.make &&
          model == other.model &&
          year == other.year &&
          horsepower == other.horsepower &&
          plateNumber == other.plateNumber &&
          serialNumber == other.serialNumber &&
          photoUrl == other.photoUrl &&
          notes == other.notes &&
          isActive == other.isActive &&
          approvalStatus == other.approvalStatus &&
          approvalReason == other.approvalReason &&
          hasTexpasport == other.hasTexpasport &&
          hasTexpasportBack == other.hasTexpasportBack;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        make,
        model,
        year,
        horsepower,
        plateNumber,
        serialNumber,
        photoUrl,
        notes,
        isActive,
        approvalStatus,
        approvalReason,
        hasTexpasport,
        hasTexpasportBack,
      ]);
}

@immutable
class TractorAccountOwner {
  const TractorAccountOwner({
    required this.status,
    this.kind,
    this.businessName,
    this.voen,
    this.fin,
    required this.hasIdDocument,
    required this.drivesSelf,
    required this.tractors,
    this.tractorsPending,
    this.tractorList,
    this.reviewedAt,
    this.rejectionReason,
    this.submittedAt,
  });

  final String status;
  /// company | person
  final String? kind;
  final String? businessName;
  final String? voen;
  final String? fin;
  final bool hasIdDocument;
  final bool drivesSelf;
  final int tractors;
  final double? tractorsPending;
  /// Each tractor as the owner entered it, to check before approving.
  final List<TractorAccountTractor>? tractorList;
  final String? reviewedAt;
  final String? rejectionReason;
  final String? submittedAt;

  factory TractorAccountOwner.fromJson(Map<String, dynamic> j) => TractorAccountOwner(
        status: J.str(j['status']),
        kind: j['kind'] == null ? null : J.str(j['kind']),
        businessName: j['business_name'] == null ? null : J.str(j['business_name']),
        voen: j['voen'] == null ? null : J.str(j['voen']),
        fin: j['fin'] == null ? null : J.str(j['fin']),
        hasIdDocument: J.boolean(j['has_id_document']),
        drivesSelf: J.boolean(j['drives_self']),
        tractors: J.int_(j['tractors']),
        tractorsPending: j['tractors_pending'] == null ? null : J.dbl(j['tractors_pending']),
        tractorList: j['tractor_list'] == null ? null : J.list(j['tractor_list'], (x) => TractorAccountTractor.fromJson(J.map(x))),
        reviewedAt: j['reviewed_at'] == null ? null : J.str(j['reviewed_at']),
        rejectionReason: j['rejection_reason'] == null ? null : J.str(j['rejection_reason']),
        submittedAt: j['submitted_at'] == null ? null : J.str(j['submitted_at']),
      );

  Map<String, dynamic> toJson() => {
        'status': status,
        'kind': kind,
        'business_name': businessName,
        'voen': voen,
        'fin': fin,
        'has_id_document': hasIdDocument,
        'drives_self': drivesSelf,
        'tractors': tractors,
        'tractors_pending': tractorsPending,
        'tractor_list': tractorList?.map((e) => e.toJson()).toList(),
        'reviewed_at': reviewedAt,
        'rejection_reason': rejectionReason,
        'submitted_at': submittedAt,
      };

  TractorAccountOwner copyWith({
    Object? status = _unset,
    Object? kind = _unset,
    Object? businessName = _unset,
    Object? voen = _unset,
    Object? fin = _unset,
    Object? hasIdDocument = _unset,
    Object? drivesSelf = _unset,
    Object? tractors = _unset,
    Object? tractorsPending = _unset,
    Object? tractorList = _unset,
    Object? reviewedAt = _unset,
    Object? rejectionReason = _unset,
    Object? submittedAt = _unset,
  }) =>
      TractorAccountOwner(
        status: identical(status, _unset) ? this.status : status as String,
        kind: identical(kind, _unset) ? this.kind : kind as String?,
        businessName: identical(businessName, _unset) ? this.businessName : businessName as String?,
        voen: identical(voen, _unset) ? this.voen : voen as String?,
        fin: identical(fin, _unset) ? this.fin : fin as String?,
        hasIdDocument: identical(hasIdDocument, _unset) ? this.hasIdDocument : hasIdDocument as bool,
        drivesSelf: identical(drivesSelf, _unset) ? this.drivesSelf : drivesSelf as bool,
        tractors: identical(tractors, _unset) ? this.tractors : tractors as int,
        tractorsPending: identical(tractorsPending, _unset) ? this.tractorsPending : tractorsPending as double?,
        tractorList: identical(tractorList, _unset) ? this.tractorList : tractorList as List<TractorAccountTractor>?,
        reviewedAt: identical(reviewedAt, _unset) ? this.reviewedAt : reviewedAt as String?,
        rejectionReason: identical(rejectionReason, _unset) ? this.rejectionReason : rejectionReason as String?,
        submittedAt: identical(submittedAt, _unset) ? this.submittedAt : submittedAt as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TractorAccountOwner &&
          status == other.status &&
          kind == other.kind &&
          businessName == other.businessName &&
          voen == other.voen &&
          fin == other.fin &&
          hasIdDocument == other.hasIdDocument &&
          drivesSelf == other.drivesSelf &&
          tractors == other.tractors &&
          tractorsPending == other.tractorsPending &&
          _deep.equals(tractorList, other.tractorList) &&
          reviewedAt == other.reviewedAt &&
          rejectionReason == other.rejectionReason &&
          submittedAt == other.submittedAt;

  @override
  int get hashCode => Object.hashAll([
        status,
        kind,
        businessName,
        voen,
        fin,
        hasIdDocument,
        drivesSelf,
        tractors,
        tractorsPending,
        _deep.hash(tractorList),
        reviewedAt,
        rejectionReason,
        submittedAt,
      ]);
}

@immutable
class TractorAccountOperator {
  const TractorAccountOperator({
    required this.status,
    this.profile,
    required this.hasLicenceDocument,
    this.reviewedAt,
    this.rejectionReason,
    this.submittedAt,
  });

  final String status;
  final OperatorProfile? profile;
  final bool hasLicenceDocument;
  final String? reviewedAt;
  final String? rejectionReason;
  final String? submittedAt;

  factory TractorAccountOperator.fromJson(Map<String, dynamic> j) => TractorAccountOperator(
        status: J.str(j['status']),
        profile: j['profile'] == null ? null : OperatorProfile.fromJson(J.map(j['profile'])),
        hasLicenceDocument: J.boolean(j['has_licence_document']),
        reviewedAt: j['reviewed_at'] == null ? null : J.str(j['reviewed_at']),
        rejectionReason: j['rejection_reason'] == null ? null : J.str(j['rejection_reason']),
        submittedAt: j['submitted_at'] == null ? null : J.str(j['submitted_at']),
      );

  Map<String, dynamic> toJson() => {
        'status': status,
        'profile': profile?.toJson(),
        'has_licence_document': hasLicenceDocument,
        'reviewed_at': reviewedAt,
        'rejection_reason': rejectionReason,
        'submitted_at': submittedAt,
      };

  TractorAccountOperator copyWith({
    Object? status = _unset,
    Object? profile = _unset,
    Object? hasLicenceDocument = _unset,
    Object? reviewedAt = _unset,
    Object? rejectionReason = _unset,
    Object? submittedAt = _unset,
  }) =>
      TractorAccountOperator(
        status: identical(status, _unset) ? this.status : status as String,
        profile: identical(profile, _unset) ? this.profile : profile as OperatorProfile?,
        hasLicenceDocument: identical(hasLicenceDocument, _unset) ? this.hasLicenceDocument : hasLicenceDocument as bool,
        reviewedAt: identical(reviewedAt, _unset) ? this.reviewedAt : reviewedAt as String?,
        rejectionReason: identical(rejectionReason, _unset) ? this.rejectionReason : rejectionReason as String?,
        submittedAt: identical(submittedAt, _unset) ? this.submittedAt : submittedAt as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TractorAccountOperator &&
          status == other.status &&
          profile == other.profile &&
          hasLicenceDocument == other.hasLicenceDocument &&
          reviewedAt == other.reviewedAt &&
          rejectionReason == other.rejectionReason &&
          submittedAt == other.submittedAt;

  @override
  int get hashCode => Object.hashAll([
        status,
        profile,
        hasLicenceDocument,
        reviewedAt,
        rejectionReason,
        submittedAt,
      ]);
}

@immutable
class TractorAccount {
  const TractorAccount({
    required this.user,
    this.tractorList,
    required this.tractorStrikes,
    this.hasIdDocument,
    this.owner,
    this.operator,
  });

  final User user;
  /// Every tractor of the account (also for an operator-only account).
  final List<TractorAccountTractor>? tractorList;
  final int tractorStrikes;
  /// The person's ID card, also when the owner side is off.
  final bool? hasIdDocument;
  final TractorAccountOwner? owner;
  final TractorAccountOperator? operator;

  factory TractorAccount.fromJson(Map<String, dynamic> j) => TractorAccount(
        user: User.fromJson(J.map(j['user'])),
        tractorList: j['tractor_list'] == null ? null : J.list(j['tractor_list'], (x) => TractorAccountTractor.fromJson(J.map(x))),
        tractorStrikes: J.int_(j['tractor_strikes']),
        hasIdDocument: j['has_id_document'] == null ? null : J.boolean(j['has_id_document']),
        owner: j['owner'] == null ? null : TractorAccountOwner.fromJson(J.map(j['owner'])),
        operator: j['operator'] == null ? null : TractorAccountOperator.fromJson(J.map(j['operator'])),
      );

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'tractor_list': tractorList?.map((e) => e.toJson()).toList(),
        'tractor_strikes': tractorStrikes,
        'has_id_document': hasIdDocument,
        'owner': owner?.toJson(),
        'operator': operator?.toJson(),
      };

  TractorAccount copyWith({
    Object? user = _unset,
    Object? tractorList = _unset,
    Object? tractorStrikes = _unset,
    Object? hasIdDocument = _unset,
    Object? owner = _unset,
    Object? operator = _unset,
  }) =>
      TractorAccount(
        user: identical(user, _unset) ? this.user : user as User,
        tractorList: identical(tractorList, _unset) ? this.tractorList : tractorList as List<TractorAccountTractor>?,
        tractorStrikes: identical(tractorStrikes, _unset) ? this.tractorStrikes : tractorStrikes as int,
        hasIdDocument: identical(hasIdDocument, _unset) ? this.hasIdDocument : hasIdDocument as bool?,
        owner: identical(owner, _unset) ? this.owner : owner as TractorAccountOwner?,
        operator: identical(operator, _unset) ? this.operator : operator as TractorAccountOperator?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TractorAccount &&
          user == other.user &&
          _deep.equals(tractorList, other.tractorList) &&
          tractorStrikes == other.tractorStrikes &&
          hasIdDocument == other.hasIdDocument &&
          owner == other.owner &&
          operator == other.operator;

  @override
  int get hashCode => Object.hashAll([
        user,
        _deep.hash(tractorList),
        tractorStrikes,
        hasIdDocument,
        owner,
        operator,
      ]);
}

@immutable
class PlanningDemand {
  const PlanningDemand({
    required this.open,
    required this.wonByOthers,
    required this.mine,
    required this.lastYear,
  });

  final List<double> open;
  final List<double> wonByOthers;
  final List<double> mine;
  final List<double> lastYear;

  factory PlanningDemand.fromJson(Map<String, dynamic> j) => PlanningDemand(
        open: J.list(j['open'], (x) => J.dbl(x)),
        wonByOthers: J.list(j['won_by_others'], (x) => J.dbl(x)),
        mine: J.list(j['mine'], (x) => J.dbl(x)),
        lastYear: J.list(j['last_year'], (x) => J.dbl(x)),
      );

  Map<String, dynamic> toJson() => {
        'open': open,
        'won_by_others': wonByOthers,
        'mine': mine,
        'last_year': lastYear,
      };

  PlanningDemand copyWith({
    Object? open = _unset,
    Object? wonByOthers = _unset,
    Object? mine = _unset,
    Object? lastYear = _unset,
  }) =>
      PlanningDemand(
        open: identical(open, _unset) ? this.open : open as List<double>,
        wonByOthers: identical(wonByOthers, _unset) ? this.wonByOthers : wonByOthers as List<double>,
        mine: identical(mine, _unset) ? this.mine : mine as List<double>,
        lastYear: identical(lastYear, _unset) ? this.lastYear : lastYear as List<double>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanningDemand &&
          _deep.equals(open, other.open) &&
          _deep.equals(wonByOthers, other.wonByOthers) &&
          _deep.equals(mine, other.mine) &&
          _deep.equals(lastYear, other.lastYear);

  @override
  int get hashCode => Object.hashAll([
        _deep.hash(open),
        _deep.hash(wonByOthers),
        _deep.hash(mine),
        _deep.hash(lastYear),
      ]);
}

@immutable
class PlanningService {
  const PlanningService({
    required this.categoryId,
    required this.slug,
    required this.name,
    required this.referencePricePerHa,
    this.myPricePerHa,
    required this.pricePerHa,
    required this.fuelLPerHa,
    required this.fuelCostPerHa,
    required this.operatorPerHa,
    required this.commissionPerHa,
    required this.netPerHa,
    required this.demand,
  });

  final int categoryId;
  final String slug;
  final String name;
  final double referencePricePerHa;
  final double? myPricePerHa;
  final double pricePerHa;
  final double fuelLPerHa;
  final double fuelCostPerHa;
  final double operatorPerHa;
  final double commissionPerHa;
  final double netPerHa;
  final PlanningDemand demand;

  factory PlanningService.fromJson(Map<String, dynamic> j) => PlanningService(
        categoryId: J.int_(j['category_id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        referencePricePerHa: J.dbl(j['reference_price_per_ha']),
        myPricePerHa: j['my_price_per_ha'] == null ? null : J.dbl(j['my_price_per_ha']),
        pricePerHa: J.dbl(j['price_per_ha']),
        fuelLPerHa: J.dbl(j['fuel_l_per_ha']),
        fuelCostPerHa: J.dbl(j['fuel_cost_per_ha']),
        operatorPerHa: J.dbl(j['operator_per_ha']),
        commissionPerHa: J.dbl(j['commission_per_ha']),
        netPerHa: J.dbl(j['net_per_ha']),
        demand: PlanningDemand.fromJson(J.map(j['demand'])),
      );

  Map<String, dynamic> toJson() => {
        'category_id': categoryId,
        'slug': slug,
        'name': name,
        'reference_price_per_ha': referencePricePerHa,
        'my_price_per_ha': myPricePerHa,
        'price_per_ha': pricePerHa,
        'fuel_l_per_ha': fuelLPerHa,
        'fuel_cost_per_ha': fuelCostPerHa,
        'operator_per_ha': operatorPerHa,
        'commission_per_ha': commissionPerHa,
        'net_per_ha': netPerHa,
        'demand': demand.toJson(),
      };

  PlanningService copyWith({
    Object? categoryId = _unset,
    Object? slug = _unset,
    Object? name = _unset,
    Object? referencePricePerHa = _unset,
    Object? myPricePerHa = _unset,
    Object? pricePerHa = _unset,
    Object? fuelLPerHa = _unset,
    Object? fuelCostPerHa = _unset,
    Object? operatorPerHa = _unset,
    Object? commissionPerHa = _unset,
    Object? netPerHa = _unset,
    Object? demand = _unset,
  }) =>
      PlanningService(
        categoryId: identical(categoryId, _unset) ? this.categoryId : categoryId as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as String,
        referencePricePerHa: identical(referencePricePerHa, _unset) ? this.referencePricePerHa : referencePricePerHa as double,
        myPricePerHa: identical(myPricePerHa, _unset) ? this.myPricePerHa : myPricePerHa as double?,
        pricePerHa: identical(pricePerHa, _unset) ? this.pricePerHa : pricePerHa as double,
        fuelLPerHa: identical(fuelLPerHa, _unset) ? this.fuelLPerHa : fuelLPerHa as double,
        fuelCostPerHa: identical(fuelCostPerHa, _unset) ? this.fuelCostPerHa : fuelCostPerHa as double,
        operatorPerHa: identical(operatorPerHa, _unset) ? this.operatorPerHa : operatorPerHa as double,
        commissionPerHa: identical(commissionPerHa, _unset) ? this.commissionPerHa : commissionPerHa as double,
        netPerHa: identical(netPerHa, _unset) ? this.netPerHa : netPerHa as double,
        demand: identical(demand, _unset) ? this.demand : demand as PlanningDemand,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanningService &&
          categoryId == other.categoryId &&
          slug == other.slug &&
          name == other.name &&
          referencePricePerHa == other.referencePricePerHa &&
          myPricePerHa == other.myPricePerHa &&
          pricePerHa == other.pricePerHa &&
          fuelLPerHa == other.fuelLPerHa &&
          fuelCostPerHa == other.fuelCostPerHa &&
          operatorPerHa == other.operatorPerHa &&
          commissionPerHa == other.commissionPerHa &&
          netPerHa == other.netPerHa &&
          demand == other.demand;

  @override
  int get hashCode => Object.hashAll([
        categoryId,
        slug,
        name,
        referencePricePerHa,
        myPricePerHa,
        pricePerHa,
        fuelLPerHa,
        fuelCostPerHa,
        operatorPerHa,
        commissionPerHa,
        netPerHa,
        demand,
      ]);
}

@immutable
class PlanningTractor {
  const PlanningTractor({
    required this.id,
    required this.name,
    this.make,
    this.model,
    this.horsepower,
    required this.haPerDay,
    required this.haPerDayEstimated,
    required this.capacityPerMonth,
    required this.booked,
  });

  final int id;
  final String name;
  final String? make;
  final String? model;
  final int? horsepower;
  final double haPerDay;
  final bool haPerDayEstimated;
  final double capacityPerMonth;
  final List<double> booked;

  factory PlanningTractor.fromJson(Map<String, dynamic> j) => PlanningTractor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        make: j['make'] == null ? null : J.str(j['make']),
        model: j['model'] == null ? null : J.str(j['model']),
        horsepower: j['horsepower'] == null ? null : J.int_(j['horsepower']),
        haPerDay: J.dbl(j['ha_per_day']),
        haPerDayEstimated: J.boolean(j['ha_per_day_estimated']),
        capacityPerMonth: J.dbl(j['capacity_per_month']),
        booked: J.list(j['booked'], (x) => J.dbl(x)),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'make': make,
        'model': model,
        'horsepower': horsepower,
        'ha_per_day': haPerDay,
        'ha_per_day_estimated': haPerDayEstimated,
        'capacity_per_month': capacityPerMonth,
        'booked': booked,
      };

  PlanningTractor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? make = _unset,
    Object? model = _unset,
    Object? horsepower = _unset,
    Object? haPerDay = _unset,
    Object? haPerDayEstimated = _unset,
    Object? capacityPerMonth = _unset,
    Object? booked = _unset,
  }) =>
      PlanningTractor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        make: identical(make, _unset) ? this.make : make as String?,
        model: identical(model, _unset) ? this.model : model as String?,
        horsepower: identical(horsepower, _unset) ? this.horsepower : horsepower as int?,
        haPerDay: identical(haPerDay, _unset) ? this.haPerDay : haPerDay as double,
        haPerDayEstimated: identical(haPerDayEstimated, _unset) ? this.haPerDayEstimated : haPerDayEstimated as bool,
        capacityPerMonth: identical(capacityPerMonth, _unset) ? this.capacityPerMonth : capacityPerMonth as double,
        booked: identical(booked, _unset) ? this.booked : booked as List<double>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanningTractor &&
          id == other.id &&
          name == other.name &&
          make == other.make &&
          model == other.model &&
          horsepower == other.horsepower &&
          haPerDay == other.haPerDay &&
          haPerDayEstimated == other.haPerDayEstimated &&
          capacityPerMonth == other.capacityPerMonth &&
          _deep.equals(booked, other.booked);

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        make,
        model,
        horsepower,
        haPerDay,
        haPerDayEstimated,
        capacityPerMonth,
        _deep.hash(booked),
      ]);
}

@immutable
class OwnerPlanning {
  const OwnerPlanning({
    required this.year,
    required this.fuelPricePerL,
    required this.commissionRate,
    required this.workingDaysPerMonth,
    required this.services,
    required this.tractors,
  });

  final int year;
  final double fuelPricePerL;
  final double commissionRate;
  final double workingDaysPerMonth;
  final List<PlanningService> services;
  final List<PlanningTractor> tractors;

  factory OwnerPlanning.fromJson(Map<String, dynamic> j) => OwnerPlanning(
        year: J.int_(j['year']),
        fuelPricePerL: J.dbl(j['fuel_price_per_l']),
        commissionRate: J.dbl(j['commission_rate']),
        workingDaysPerMonth: J.dbl(j['working_days_per_month']),
        services: J.list(j['services'], (x) => PlanningService.fromJson(J.map(x))),
        tractors: J.list(j['tractors'], (x) => PlanningTractor.fromJson(J.map(x))),
      );

  Map<String, dynamic> toJson() => {
        'year': year,
        'fuel_price_per_l': fuelPricePerL,
        'commission_rate': commissionRate,
        'working_days_per_month': workingDaysPerMonth,
        'services': services.map((e) => e.toJson()).toList(),
        'tractors': tractors.map((e) => e.toJson()).toList(),
      };

  OwnerPlanning copyWith({
    Object? year = _unset,
    Object? fuelPricePerL = _unset,
    Object? commissionRate = _unset,
    Object? workingDaysPerMonth = _unset,
    Object? services = _unset,
    Object? tractors = _unset,
  }) =>
      OwnerPlanning(
        year: identical(year, _unset) ? this.year : year as int,
        fuelPricePerL: identical(fuelPricePerL, _unset) ? this.fuelPricePerL : fuelPricePerL as double,
        commissionRate: identical(commissionRate, _unset) ? this.commissionRate : commissionRate as double,
        workingDaysPerMonth: identical(workingDaysPerMonth, _unset) ? this.workingDaysPerMonth : workingDaysPerMonth as double,
        services: identical(services, _unset) ? this.services : services as List<PlanningService>,
        tractors: identical(tractors, _unset) ? this.tractors : tractors as List<PlanningTractor>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OwnerPlanning &&
          year == other.year &&
          fuelPricePerL == other.fuelPricePerL &&
          commissionRate == other.commissionRate &&
          workingDaysPerMonth == other.workingDaysPerMonth &&
          _deep.equals(services, other.services) &&
          _deep.equals(tractors, other.tractors);

  @override
  int get hashCode => Object.hashAll([
        year,
        fuelPricePerL,
        commissionRate,
        workingDaysPerMonth,
        _deep.hash(services),
        _deep.hash(tractors),
      ]);
}

@immutable
class BusyRange {
  const BusyRange({
    required this.start,
    required this.end,
  });

  final String start;
  final String end;

  factory BusyRange.fromJson(Map<String, dynamic> j) => BusyRange(
        start: J.str(j['start']),
        end: J.str(j['end']),
      );

  Map<String, dynamic> toJson() => {
        'start': start,
        'end': end,
      };

  BusyRange copyWith({
    Object? start = _unset,
    Object? end = _unset,
  }) =>
      BusyRange(
        start: identical(start, _unset) ? this.start : start as String,
        end: identical(end, _unset) ? this.end : end as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusyRange &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => Object.hashAll([
        start,
        end,
      ]);
}

@immutable
class CrewMember {
  const CrewMember({
    required this.id,
    required this.name,
    this.phone,
    this.avatarUrl,
    required this.equipmentIds,
  });

  final int id;
  final String name;
  final String? phone;
  final String? avatarUrl;
  final List<int> equipmentIds;

  factory CrewMember.fromJson(Map<String, dynamic> j) => CrewMember(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        phone: j['phone'] == null ? null : J.str(j['phone']),
        avatarUrl: j['avatar_url'] == null ? null : J.str(j['avatar_url']),
        equipmentIds: J.list(j['equipment_ids'], (x) => J.int_(x)),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'avatar_url': avatarUrl,
        'equipment_ids': equipmentIds,
      };

  CrewMember copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? phone = _unset,
    Object? avatarUrl = _unset,
    Object? equipmentIds = _unset,
  }) =>
      CrewMember(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        phone: identical(phone, _unset) ? this.phone : phone as String?,
        avatarUrl: identical(avatarUrl, _unset) ? this.avatarUrl : avatarUrl as String?,
        equipmentIds: identical(equipmentIds, _unset) ? this.equipmentIds : equipmentIds as List<int>,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CrewMember &&
          id == other.id &&
          name == other.name &&
          phone == other.phone &&
          avatarUrl == other.avatarUrl &&
          _deep.equals(equipmentIds, other.equipmentIds);

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        phone,
        avatarUrl,
        _deep.hash(equipmentIds),
      ]);
}

@immutable
class CrewLookup {
  const CrewLookup({
    required this.exists,
    this.name,
  });

  final bool exists;
  final String? name;

  factory CrewLookup.fromJson(Map<String, dynamic> j) => CrewLookup(
        exists: J.boolean(j['exists']),
        name: j['name'] == null ? null : J.str(j['name']),
      );

  Map<String, dynamic> toJson() => {
        'exists': exists,
        'name': name,
      };

  CrewLookup copyWith({
    Object? exists = _unset,
    Object? name = _unset,
  }) =>
      CrewLookup(
        exists: identical(exists, _unset) ? this.exists : exists as bool,
        name: identical(name, _unset) ? this.name : name as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CrewLookup &&
          exists == other.exists &&
          name == other.name;

  @override
  int get hashCode => Object.hashAll([
        exists,
        name,
      ]);
}

@immutable
class SellerProfileCategories {
  const SellerProfileCategories({
    required this.id,
    required this.slug,
    required this.name,
    this.icon,
  });

  final int id;
  final String slug;
  final String name;
  final String? icon;

  factory SellerProfileCategories.fromJson(Map<String, dynamic> j) => SellerProfileCategories(
        id: J.int_(j['id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
        icon: j['icon'] == null ? null : J.str(j['icon']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'icon': icon,
      };

  SellerProfileCategories copyWith({
    Object? id = _unset,
    Object? slug = _unset,
    Object? name = _unset,
    Object? icon = _unset,
  }) =>
      SellerProfileCategories(
        id: identical(id, _unset) ? this.id : id as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as String,
        icon: identical(icon, _unset) ? this.icon : icon as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SellerProfileCategories &&
          id == other.id &&
          slug == other.slug &&
          name == other.name &&
          icon == other.icon;

  @override
  int get hashCode => Object.hashAll([
        id,
        slug,
        name,
        icon,
      ]);
}

@immutable
class ListingContactPhones {
  const ListingContactPhones({
    required this.display,
    this.tel,
  });

  final String display;
  final String? tel;

  factory ListingContactPhones.fromJson(Map<String, dynamic> j) => ListingContactPhones(
        display: J.str(j['display']),
        tel: j['tel'] == null ? null : J.str(j['tel']),
      );

  Map<String, dynamic> toJson() => {
        'display': display,
        'tel': tel,
      };

  ListingContactPhones copyWith({
    Object? display = _unset,
    Object? tel = _unset,
  }) =>
      ListingContactPhones(
        display: identical(display, _unset) ? this.display : display as String,
        tel: identical(tel, _unset) ? this.tel : tel as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListingContactPhones &&
          display == other.display &&
          tel == other.tel;

  @override
  int get hashCode => Object.hashAll([
        display,
        tel,
      ]);
}

@immutable
class ListingLocation {
  const ListingLocation({
    this.city,
    this.cityName,
    this.lat,
    this.lng,
    this.serviceRadiusKm,
  });

  /// City/district slug (see City) and its name in the caller's locale.
  final String? city;
  final String? cityName;
  final double? lat;
  final double? lng;
  final int? serviceRadiusKm;

  factory ListingLocation.fromJson(Map<String, dynamic> j) => ListingLocation(
        city: j['city'] == null ? null : J.str(j['city']),
        cityName: j['city_name'] == null ? null : J.str(j['city_name']),
        lat: j['lat'] == null ? null : J.dbl(j['lat']),
        lng: j['lng'] == null ? null : J.dbl(j['lng']),
        serviceRadiusKm: j['service_radius_km'] == null ? null : J.int_(j['service_radius_km']),
      );

  Map<String, dynamic> toJson() => {
        'city': city,
        'city_name': cityName,
        'lat': lat,
        'lng': lng,
        'service_radius_km': serviceRadiusKm,
      };

  ListingLocation copyWith({
    Object? city = _unset,
    Object? cityName = _unset,
    Object? lat = _unset,
    Object? lng = _unset,
    Object? serviceRadiusKm = _unset,
  }) =>
      ListingLocation(
        city: identical(city, _unset) ? this.city : city as String?,
        cityName: identical(cityName, _unset) ? this.cityName : cityName as String?,
        lat: identical(lat, _unset) ? this.lat : lat as double?,
        lng: identical(lng, _unset) ? this.lng : lng as double?,
        serviceRadiusKm: identical(serviceRadiusKm, _unset) ? this.serviceRadiusKm : serviceRadiusKm as int?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListingLocation &&
          city == other.city &&
          cityName == other.cityName &&
          lat == other.lat &&
          lng == other.lng &&
          serviceRadiusKm == other.serviceRadiusKm;

  @override
  int get hashCode => Object.hashAll([
        city,
        cityName,
        lat,
        lng,
        serviceRadiusKm,
      ]);
}

@immutable
class AuctionOrder {
  const AuctionOrder({
    required this.id,
    required this.reference,
    required this.status,
    this.isFunded,
    required this.isCompleted,
  });

  final int id;
  final String reference;
  final String status;
  final bool? isFunded;
  final bool isCompleted;

  factory AuctionOrder.fromJson(Map<String, dynamic> j) => AuctionOrder(
        id: J.int_(j['id']),
        reference: J.str(j['reference']),
        status: J.str(j['status']),
        isFunded: j['is_funded'] == null ? null : J.boolean(j['is_funded']),
        isCompleted: J.boolean(j['is_completed']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'status': status,
        'is_funded': isFunded,
        'is_completed': isCompleted,
      };

  AuctionOrder copyWith({
    Object? id = _unset,
    Object? reference = _unset,
    Object? status = _unset,
    Object? isFunded = _unset,
    Object? isCompleted = _unset,
  }) =>
      AuctionOrder(
        id: identical(id, _unset) ? this.id : id as int,
        reference: identical(reference, _unset) ? this.reference : reference as String,
        status: identical(status, _unset) ? this.status : status as String,
        isFunded: identical(isFunded, _unset) ? this.isFunded : isFunded as bool?,
        isCompleted: identical(isCompleted, _unset) ? this.isCompleted : isCompleted as bool,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuctionOrder &&
          id == other.id &&
          reference == other.reference &&
          status == other.status &&
          isFunded == other.isFunded &&
          isCompleted == other.isCompleted;

  @override
  int get hashCode => Object.hashAll([
        id,
        reference,
        status,
        isFunded,
        isCompleted,
      ]);
}

@immutable
class WeatherAdvice {
  const WeatherAdvice({
    required this.key,
    required this.message,
  });

  final String key;
  final String message;

  factory WeatherAdvice.fromJson(Map<String, dynamic> j) => WeatherAdvice(
        key: J.str(j['key']),
        message: J.str(j['message']),
      );

  Map<String, dynamic> toJson() => {
        'key': key,
        'message': message,
      };

  WeatherAdvice copyWith({
    Object? key = _unset,
    Object? message = _unset,
  }) =>
      WeatherAdvice(
        key: identical(key, _unset) ? this.key : key as String,
        message: identical(message, _unset) ? this.message : message as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeatherAdvice &&
          key == other.key &&
          message == other.message;

  @override
  int get hashCode => Object.hashAll([
        key,
        message,
      ]);
}

@immutable
class BannerCrop {
  const BannerCrop({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  final double x;
  final double y;
  final double w;
  final double h;

  factory BannerCrop.fromJson(Map<String, dynamic> j) => BannerCrop(
        x: J.dbl(j['x']),
        y: J.dbl(j['y']),
        w: J.dbl(j['w']),
        h: J.dbl(j['h']),
      );

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
        'w': w,
        'h': h,
      };

  BannerCrop copyWith({
    Object? x = _unset,
    Object? y = _unset,
    Object? w = _unset,
    Object? h = _unset,
  }) =>
      BannerCrop(
        x: identical(x, _unset) ? this.x : x as double,
        y: identical(y, _unset) ? this.y : y as double,
        w: identical(w, _unset) ? this.w : w as double,
        h: identical(h, _unset) ? this.h : h as double,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BannerCrop &&
          x == other.x &&
          y == other.y &&
          w == other.w &&
          h == other.h;

  @override
  int get hashCode => Object.hashAll([
        x,
        y,
        w,
        h,
      ]);
}

@immutable
class BookingLocation {
  const BookingLocation({
    this.lat,
    this.lng,
    this.address,
    this.boundary,
    this.regionLabel,
  });

  final double? lat;
  final double? lng;
  final String? address;
  /// The field to work (GeoJSON Polygon): drawn with the order, else the farm's.
  final Map<String, dynamic>? boundary;
  /// The nearest place on our list ("Lənkəran").
  final String? regionLabel;

  factory BookingLocation.fromJson(Map<String, dynamic> j) => BookingLocation(
        lat: j['lat'] == null ? null : J.dbl(j['lat']),
        lng: j['lng'] == null ? null : J.dbl(j['lng']),
        address: j['address'] == null ? null : J.str(j['address']),
        boundary: j['boundary'] == null ? null : J.map(j['boundary']),
        regionLabel: j['region_label'] == null ? null : J.str(j['region_label']),
      );

  Map<String, dynamic> toJson() => {
        'lat': lat,
        'lng': lng,
        'address': address,
        'boundary': boundary,
        'region_label': regionLabel,
      };

  BookingLocation copyWith({
    Object? lat = _unset,
    Object? lng = _unset,
    Object? address = _unset,
    Object? boundary = _unset,
    Object? regionLabel = _unset,
  }) =>
      BookingLocation(
        lat: identical(lat, _unset) ? this.lat : lat as double?,
        lng: identical(lng, _unset) ? this.lng : lng as double?,
        address: identical(address, _unset) ? this.address : address as String?,
        boundary: identical(boundary, _unset) ? this.boundary : boundary as Map<String, dynamic>?,
        regionLabel: identical(regionLabel, _unset) ? this.regionLabel : regionLabel as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingLocation &&
          lat == other.lat &&
          lng == other.lng &&
          address == other.address &&
          _deep.equals(boundary, other.boundary) &&
          regionLabel == other.regionLabel;

  @override
  int get hashCode => Object.hashAll([
        lat,
        lng,
        address,
        _deep.hash(boundary),
        regionLabel,
      ]);
}

@immutable
class CityName {
  const CityName({
    required this.az,
    required this.en,
    required this.ru,
  });

  final String az;
  final String en;
  final String ru;

  factory CityName.fromJson(Map<String, dynamic> j) => CityName(
        az: J.str(j['az']),
        en: J.str(j['en']),
        ru: J.str(j['ru']),
      );

  Map<String, dynamic> toJson() => {
        'az': az,
        'en': en,
        'ru': ru,
      };

  CityName copyWith({
    Object? az = _unset,
    Object? en = _unset,
    Object? ru = _unset,
  }) =>
      CityName(
        az: identical(az, _unset) ? this.az : az as String,
        en: identical(en, _unset) ? this.en : en as String,
        ru: identical(ru, _unset) ? this.ru : ru as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CityName &&
          az == other.az &&
          en == other.en &&
          ru == other.ru;

  @override
  int get hashCode => Object.hashAll([
        az,
        en,
        ru,
      ]);
}

@immutable
class InviteJobCategory {
  const InviteJobCategory({
    required this.id,
    required this.slug,
    required this.name,
  });

  final int id;
  final String slug;
  final String name;

  factory InviteJobCategory.fromJson(Map<String, dynamic> j) => InviteJobCategory(
        id: J.int_(j['id']),
        slug: J.str(j['slug']),
        name: J.str(j['name']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
      };

  InviteJobCategory copyWith({
    Object? id = _unset,
    Object? slug = _unset,
    Object? name = _unset,
  }) =>
      InviteJobCategory(
        id: identical(id, _unset) ? this.id : id as int,
        slug: identical(slug, _unset) ? this.slug : slug as String,
        name: identical(name, _unset) ? this.name : name as String,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteJobCategory &&
          id == other.id &&
          slug == other.slug &&
          name == other.name;

  @override
  int get hashCode => Object.hashAll([
        id,
        slug,
        name,
      ]);
}

@immutable
class InviteJobTractor {
  const InviteJobTractor({
    required this.id,
    required this.name,
    this.make,
    this.model,
    this.horsepower,
  });

  final int id;
  final String name;
  final String? make;
  final String? model;
  final int? horsepower;

  factory InviteJobTractor.fromJson(Map<String, dynamic> j) => InviteJobTractor(
        id: J.int_(j['id']),
        name: J.str(j['name']),
        make: j['make'] == null ? null : J.str(j['make']),
        model: j['model'] == null ? null : J.str(j['model']),
        horsepower: j['horsepower'] == null ? null : J.int_(j['horsepower']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'make': make,
        'model': model,
        'horsepower': horsepower,
      };

  InviteJobTractor copyWith({
    Object? id = _unset,
    Object? name = _unset,
    Object? make = _unset,
    Object? model = _unset,
    Object? horsepower = _unset,
  }) =>
      InviteJobTractor(
        id: identical(id, _unset) ? this.id : id as int,
        name: identical(name, _unset) ? this.name : name as String,
        make: identical(make, _unset) ? this.make : make as String?,
        model: identical(model, _unset) ? this.model : model as String?,
        horsepower: identical(horsepower, _unset) ? this.horsepower : horsepower as int?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InviteJobTractor &&
          id == other.id &&
          name == other.name &&
          make == other.make &&
          model == other.model &&
          horsepower == other.horsepower;

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        make,
        model,
        horsepower,
      ]);
}

