// Typed endpoints.
//
// Request bodies are plain maps with the API's own snake_case keys (exactly
// what the RN app sent); responses are parsed into the generated models.

import 'dart:io';

import 'package:dio/dio.dart';

import '../core/api/api_client.dart';
import '../core/api/api_error.dart';
import 'json.dart';
import 'models.g.dart';

typedef Json = Map<String, dynamic>;

/// A Laravel paginated resource: `{data, meta: {current_page, last_page, …}}`.
class ApiPage<T> {
  const ApiPage(this.data, {this.currentPage = 1, this.lastPage = 1, this.total = 0, this.extra = const {}});

  final List<T> data;
  final int currentPage;
  final int lastPage;
  final int total;

  /// Top-level keys beside data/meta (e.g. notifications' `unread_count`).
  final Json extra;

  bool get hasMore => currentPage < lastPage;

  static ApiPage<T> parse<T>(Object? body, T Function(Json) f) {
    final j = J.map(body);
    final meta = J.map(j['meta']);
    return ApiPage<T>(
      J.list(j['data'], (x) => f(J.map(x))),
      currentPage: meta.isEmpty ? 1 : J.int_(meta['current_page']),
      lastPage: meta.isEmpty ? 1 : J.int_(meta['last_page']),
      total: J.int_(meta['total']),
      extra: j,
    );
  }
}

Json _j(Response<dynamic> r) => J.map(r.data);
T _data<T>(Response<dynamic> r, T Function(Json) f) => f(J.map(_j(r)['data']));
List<T> _list<T>(Response<dynamic> r, T Function(Json) f) => J.list(_j(r)['data'], (x) => f(J.map(x)));

/// Drops null values so optional query params are omitted (like axios does).
Json _q(Json m) => {
      for (final e in m.entries)
        if (e.value != null) e.key: e.value,
    };

// ---------------------------------------------------------------- Auth
class AuthResponse {
  AuthResponse(this.token, this.user);
  final String token;
  final User user;
}

class OtpSent {
  OtpSent(this.sent, this.expiresIn, this.resendIn);
  final bool sent;
  final int expiresIn;
  final int resendIn;
}

abstract final class AuthApi {
  static Future<AuthResponse> login(String phone, String password, {String deviceName = 'mobile'}) => call(() async {
        final r = await http.post<dynamic>('/auth/login', data: {'phone': phone, 'password': password, 'device_name': deviceName});
        return AuthResponse(J.str(_j(r)['token']), User.fromJson(J.map(_j(r)['user'])));
      });

  static Future<AuthResponse> register(Json body) => call(() async {
        final r = await http.post<dynamic>('/auth/register', data: body);
        return AuthResponse(J.str(_j(r)['token']), User.fromJson(J.map(_j(r)['user'])));
      });

  /// purpose: "register" | "password_reset".
  static Future<OtpSent> requestOtp(String phone, String purpose) => call(() async {
        final r = await http.post<dynamic>('/auth/otp/request', data: {'phone': phone, 'purpose': purpose});
        final j = _j(r);
        return OtpSent(J.boolean(j['sent']), J.int_(j['expires_in']), J.int_(j['resend_in']));
      });

  static Future<String> verifyOtp(String phone, String code, String purpose) => call(() async {
        final r = await http.post<dynamic>('/auth/otp/verify', data: {'phone': phone, 'code': code, 'purpose': purpose});
        return J.str(_j(r)['token']);
      });

  static Future<void> resetPassword(Json body) => call(() => http.post<dynamic>('/auth/password/reset', data: body));

  static Future<User> me() => call(() async => _data(await http.get<dynamic>('/auth/me'), User.fromJson));

  static Future<User> updateProfile(Json body) =>
      call(() async => _data(await http.patch<dynamic>('/auth/profile', data: body), User.fromJson));

  static Future<void> logout() => call(() => http.post<dynamic>('/auth/logout'));

  static Future<void> deleteAccount() => call(() => http.delete<dynamic>('/auth/account'));
}

abstract final class BillingApi {
  static Future<ApiPage<Payment>> page([int page = 1]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/billing', queryParameters: {'page': page})).data, Payment.fromJson));
}

// ---------------------------------------------------------------- Catalog
abstract final class CatalogApi {
  static Future<List<Category>> categories([String? type]) =>
      call(() async => _list(await http.get<dynamic>('/categories', queryParameters: _q({'type': type})), Category.fromJson));

  static Future<Category> category(int id) => call(() async => _data(await http.get<dynamic>('/categories/$id'), Category.fromJson));
}

abstract final class CitiesApi {
  static Future<List<City>> list() => call(() async => _list(await http.get<dynamic>('/cities'), City.fromJson));
}

abstract final class DiscoveryApi {
  /// params: type, category_id, q, lat, lng, radius_km, min_hp, per_page, page.
  static Future<ApiPage<Listing>> search([Json params = const {}]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/listings', queryParameters: _q(params))).data, Listing.fromJson));

  static Future<Listing> get(int id) => call(() async => _data(await http.get<dynamic>('/listings/$id'), Listing.fromJson));

  static Future<ListingContact> contact(int id) =>
      call(() async => _data(await http.get<dynamic>('/listings/$id/contact'), ListingContact.fromJson));
}

abstract final class BannersApi {
  static Future<List<PromoBanner>> list() => call(() async => _list(await http.get<dynamic>('/banners'), PromoBanner.fromJson));
}

class LegalDoc {
  LegalDoc.fromJson(Json j)
      : slug = J.str(j['slug']),
        locale = J.str(j['locale']),
        title = J.str(j['title']),
        intro = j['intro']?.toString(),
        body = J.str(j['body']),
        updatedAt = j['updated_at']?.toString();
  final String slug, locale, title, body;
  final String? intro, updatedAt;
}

abstract final class LegalApi {
  static Future<List<LegalDoc>> get(String slug) => call(() async => _list(await http.get<dynamic>('/legal/$slug'), LegalDoc.fromJson));
}

abstract final class WeatherApi {
  /// Null when there is no location to report on or the provider is down.
  static Future<Weather?> get({double? lat, double? lng}) => call(() async {
        final r = await http.get<dynamic>('/weather', queryParameters: _q({'lat': lat, 'lng': lng}));
        final d = _j(r)['data'];
        return d == null ? null : Weather.fromJson(J.map(d));
      });
}

// ---------------------------------------------------------------- Farms
abstract final class FarmApi {
  static Future<List<Farm>> list() => call(() async => _list(await http.get<dynamic>('/farms'), Farm.fromJson));

  static Future<ApiPage<Farm>> page([int page = 1]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/farms', queryParameters: {'page': page})).data, Farm.fromJson));

  static Future<Farm> get(int id) => call(() async => _data(await http.get<dynamic>('/farms/$id'), Farm.fromJson));

  static Future<Farm> create(Json body) => call(() async => _data(await http.post<dynamic>('/farms', data: body), Farm.fromJson));

  static Future<Farm> update(int id, Json body) =>
      call(() async => _data(await http.put<dynamic>('/farms/$id', data: body), Farm.fromJson));

  static Future<void> remove(int id) => call(() => http.delete<dynamic>('/farms/$id'));
}

abstract final class SellerApi {
  static Future<User> get() => call(() async => _data(await http.get<dynamic>('/seller-profile'), User.fromJson));

  /// body: business_name, voen, category_ids.
  static Future<User> upsert(Json body) =>
      call(() async => _data(await http.put<dynamic>('/seller-profile', data: body), User.fromJson));
}

// ---------------------------------------------------------------- Tractor side
/// The tractor works with reference prices, plus the platform's terms.
class TractorCatalog {
  TractorCatalog(this.services, this.fuelPricePerL, this.commissionRate, this.enabled);
  final List<TractorService> services;
  final double fuelPricePerL;
  final double commissionRate;

  /// Farmers can post tractor jobs only once this is on.
  final bool enabled;

  TractorService? bySlug(String? slug) => services.where((s) => s.slug == slug).firstOrNull;
}

/// The owner's nearby feed: open jobs their tractors can do, plus the works
/// of other jobs in a tractor's reach that none of theirs does (to add).
class NearbyJobs {
  NearbyJobs(this.jobs, this.missedWorks);
  final List<Booking> jobs;
  final List<MissedWork> missedWorks;
}

class MissedWork {
  MissedWork(this.id, this.name, this.slug, this.jobs);
  final int id;
  final String name;
  final String slug;
  final int jobs;
}

/// Who an owner can invite to drive a won job, the suggested pay and the
/// invite already out (one at a time).
class OperatorCandidates {
  OperatorCandidates(this.operators, this.suggestedRate, this.liveInvite);
  final List<OperatorCandidate> operators;
  final double? suggestedRate;
  final OperatorInvite? liveInvite;
}

abstract final class TractorApi {
  static Future<TractorCatalog> catalog() => call(() async {
        final j = _j(await http.get<dynamic>('/tractor-services'));
        return TractorCatalog(
          J.list(j['data'], (x) => TractorService.fromJson(J.map(x))),
          J.dbl(j['fuel_price_per_l']),
          J.dbl(j['commission_rate']),
          j['enabled'] == true,
        );
      });

  /// Become (or update) a Texnika sahibi; goes to an admin for approval.
  /// "Traktorum var": a company (name + VÖEN) or a person (FIN + ID card);
  /// [drivesSelf] brings the licence along, one review for both sides.
  /// Document paths come from [UploadApi.document]; null keeps the one on file.
  static Future<User> submitOwner({
    required String kind,
    String? businessName,
    String? voen,
    String? fin,
    String? idDocument,
    required bool drivesSelf,
    String? licenceDocument,
    String? licenceNumber,
  }) =>
      call(() async => _data(
          await http.put<dynamic>('/owner-profile', data: {
            'kind': kind,
            'business_name': businessName,
            'voen': voen,
            'fin': fin,
            'id_document': idDocument,
            'drives_self': drivesSelf,
            'licence_document': licenceDocument,
            'licence_number': licenceNumber,
          }),
          User.fromJson));

  static Future<OperatorProfile?> operatorProfile() => call(() async {
        final d = _j(await http.get<dynamic>('/operator-profile'))['data'];
        return d == null ? null : OperatorProfile.fromJson(J.map(d));
      });

  // ---- Jobs and offers ----

  /// Post a tractor job (farmer). body: category_id, farm_id | location_lat/lng, hectares,
  /// window_start, window_end, notes. The price is the work's typical one.
  static Future<Booking> createJob(Json body) =>
      call(() async => _data(await http.post<dynamic>('/tractor-jobs', data: body), Booking.fromJson));

  /// Every open job for the tractor side, near or far: `can_take`, else
  /// `cannot_take_reason`. And the works my tractors miss nearby.
  static Future<NearbyJobs> nearby({int? categoryId, String? month}) => call(() async {
        final j = _j(await http.get<dynamic>('/tractor-jobs/nearby', queryParameters: _q({'category_id': categoryId, 'month': month})));
        return NearbyJobs(
          J.list(j['data'], (x) => Booking.fromJson(J.map(x))),
          J.list(J.map(j['meta'])['missed_works'], (x) {
            final m = J.map(x);
            return MissedWork(J.int_(m['id']), J.str(m['name']), J.str(m['slug']), J.int_(m['jobs']));
          }),
        );
      });

  /// First come, first served: take the job at the farmer's price and drive
  /// it. 409 when someone was quicker.
  static Future<Booking> take(int jobId, {int? equipmentId}) => call(() async => _data(
      await http.post<dynamic>('/tractor-jobs/$jobId/take', data: {'equipment_id': ?equipmentId}), Booking.fromJson));

  // OFFERS (disabled) since 21 Oct 2026: offers, date proposals and driver
  // invites below hit routes the server has switched off.

  static Future<List<JobOffer>> offers(int jobId) =>
      call(() async => _list(await http.get<dynamic>('/tractor-jobs/$jobId/offers'), JobOffer.fromJson));

  /// body: equipment_id, price_per_ha, start_date, end_date, self_operated, note.
  static Future<JobOffer> sendOffer(int jobId, Json body) =>
      call(() async => _data(await http.post<dynamic>('/tractor-jobs/$jobId/offers', data: body), JobOffer.fromJson));

  static Future<JobOffer> updateOffer(int offerId, Json body) =>
      call(() async => _data(await http.patch<dynamic>('/job-offers/$offerId', data: body), JobOffer.fromJson));

  static Future<JobOffer> withdrawOffer(int offerId) =>
      call(() async => _data(await http.patch<dynamic>('/job-offers/$offerId/withdraw', data: {}), JobOffer.fromJson));

  static Future<Booking> acceptOffer(int offerId) =>
      call(() async => _data(await http.patch<dynamic>('/job-offers/$offerId/accept', data: {}), Booking.fromJson));

  static Future<Booking> proposeDates(int jobId, String start, String end) => call(() async =>
      _data(await http.patch<dynamic>('/tractor-jobs/$jobId/propose-dates', data: {'start_date': start, 'end_date': end}), Booking.fromJson));

  static Future<Booking> agreeDates(int jobId) =>
      call(() async => _data(await http.patch<dynamic>('/tractor-jobs/$jobId/agree-dates', data: {}), Booking.fromJson));

  /// The owner's year: demand near their tractors, capacity, economics.
  static Future<OwnerPlanning> planning(int year) =>
      call(() async => _data(await http.get<dynamic>('/owner/planning', queryParameters: {'year': year}), OwnerPlanning.fromJson));

  // ---- Operator hire ----

  static Future<OperatorCandidates> operators(int jobId) => call(() async {
        final j = _j(await http.get<dynamic>('/tractor-jobs/$jobId/operators'));
        return OperatorCandidates(
          J.list(j['data'], (x) => OperatorCandidate.fromJson(J.map(x))),
          j['suggested_rate_per_ha'] == null ? null : J.dbl(j['suggested_rate_per_ha']),
          j['live_invite'] == null ? null : OperatorInvite.fromJson(J.map(j['live_invite'])),
        );
      });

  /// Invite an operator at a pay per hectare; inviting yourself assigns you.
  static Future<void> invite(int jobId, int operatorId, double? ratePerHa) => call(() async {
        await http.post<dynamic>('/tractor-jobs/$jobId/invites', data: {'operator_id': operatorId, 'rate_per_ha': ratePerHa});
      });

  /// My invites as an operator (live first).
  static Future<List<OperatorInvite>> invites() =>
      call(() async => _list(await http.get<dynamic>('/operator-invites'), OperatorInvite.fromJson));

  static Future<OperatorInvite> acceptInvite(int id) =>
      call(() async => _data(await http.patch<dynamic>('/operator-invites/$id/accept', data: {}), OperatorInvite.fromJson));

  static Future<OperatorInvite> declineInvite(int id) =>
      call(() async => _data(await http.patch<dynamic>('/operator-invites/$id/decline', data: {}), OperatorInvite.fromJson));

  static Future<OperatorInvite> cancelInvite(int id) =>
      call(() async => _data(await http.patch<dynamic>('/operator-invites/$id/cancel', data: {}), OperatorInvite.fromJson));

  /// The operator steps off a job before it starts.
  static Future<void> withdrawAsOperator(int jobId) => call(() async {
        await http.patch<dynamic>('/tractor-jobs/$jobId/operator/withdraw', data: {});
      });

  /// Save the operator profile (and apply for approval). Returns the profile and the updated user.
  static Future<(OperatorProfile, User)> saveOperator(Json body) => call(() async {
        final j = _j(await http.put<dynamic>('/operator-profile', data: body));
        return (OperatorProfile.fromJson(J.map(j['data'])), User.fromJson(J.map(j['user'])));
      });
}

abstract final class SectorApi {
  static Future<List<Sector>> list() => call(() async => _list(await http.get<dynamic>('/sectors'), Sector.fromJson));
}

// ---------------------------------------------------------------- Equipment
abstract final class EquipmentApi {
  static Future<List<Equipment>> list() => call(() async => _list(await http.get<dynamic>('/equipment'), Equipment.fromJson));

  static Future<ApiPage<Equipment>> page([int page = 1]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/equipment', queryParameters: {'page': page})).data, Equipment.fromJson));

  static Future<Equipment> get(int id) => call(() async => _data(await http.get<dynamic>('/equipment/$id'), Equipment.fromJson));

  static Future<Equipment> create(Json body) =>
      call(() async => _data(await http.post<dynamic>('/equipment', data: body), Equipment.fromJson));

  static Future<Equipment> update(int id, Json body) =>
      call(() async => _data(await http.put<dynamic>('/equipment/$id', data: body), Equipment.fromJson));

  static Future<void> remove(int id) => call(() => http.delete<dynamic>('/equipment/$id'));

  /// An operator leaves a company's tractor ("Tərk et").
  static Future<void> leave(int id) => call(() => http.delete<dynamic>('/equipment/$id/assignment'));
}

// ---------------------------------------------------------------- Crew
/// A company's operators and its tractors (GET /crew).
class Crew {
  Crew(this.members, this.tractors);
  final List<CrewMember> members;
  final List<PersonRef> tractors;
}

/// Company owners only (403 otherwise). FLOWS.md "Şirkət operatorları".
abstract final class CrewApi {
  static Future<Crew> list() => call(() async {
        final j = _j(await http.get<dynamic>('/crew'));
        return Crew(J.list(j['data'], (x) => CrewMember.fromJson(J.map(x))), J.list(j['tractors'], (x) => PersonRef.fromJson(J.map(x))));
      });

  static Future<CrewLookup> lookup(String phone) =>
      call(() async => CrewLookup.fromJson(_j(await http.get<dynamic>('/crew/lookup', queryParameters: {'phone': phone}))));

  /// body: phone, name?, equipment_ids? | all.
  static Future<CrewMember> add(Json body) => call(() async => _data(await http.post<dynamic>('/crew', data: body), CrewMember.fromJson));

  /// body: equipment_ids | all. An empty list removes them.
  static Future<CrewMember> update(int id, Json body) =>
      call(() async => _data(await http.put<dynamic>('/crew/$id', data: body), CrewMember.fromJson));

  static Future<void> remove(int id) => call(() => http.delete<dynamic>('/crew/$id'));
}

// ---------------------------------------------------------------- Bookings
abstract final class BookingApi {
  /// filters: status, role ("customer" | "provider"), page, per_page.
  static Future<ApiPage<Booking>> list([Json filters = const {}]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/bookings', queryParameters: _q(filters))).data, Booking.fromJson));

  static Future<Booking> get(int id) => call(() async => _data(await http.get<dynamic>('/bookings/$id'), Booking.fromJson));

  static Future<Booking> create(Json body) =>
      call(() async => _data(await http.post<dynamic>('/bookings', data: body), Booking.fromJson));

  static Future<Booking> _patch(int id, String action, [Json body = const {}]) =>
      call(() async => _data(await http.patch<dynamic>('/bookings/$id/$action', data: body), Booking.fromJson));

  static Future<Booking> cancel(int id, [String? reason]) => _patch(id, 'cancel', {'reason': reason});
  static Future<Booking> claim(int id, {double? quotedPrice}) => _patch(id, 'claim', _q({'quoted_price': quotedPrice}));

  /// body: price, scheduled_for, delivery_fee.
  static Future<Booking> proposePrice(int id, Json body) => _patch(id, 'propose-price', body);
  static Future<Booking> agreePrice(int id) => _patch(id, 'agree-price');
  static Future<Booking> withdraw(int id, [String? reason]) => _patch(id, 'withdraw', {'reason': reason});

  /// body: quoted_price, scheduled_for, delivery_fee.
  static Future<Booking> accept(int id, [Json body = const {}]) => _patch(id, 'accept', body);
  static Future<Booking> decline(int id, [String? reason]) => _patch(id, 'decline', {'reason': reason});
  static Future<Booking> start(int id) => _patch(id, 'start');

  /// body: actual_hectares, actual_hours, quantity, completion_notes.
  static Future<Booking> complete(int id, [Json body = const {}]) => _patch(id, 'complete', body);
  static Future<Booking> confirmDone(int id) => _patch(id, 'confirm-done');

  /// [revieweeId]: on a tractor job, whom (the owner or the operator).
  static Future<Review> review(int id, {required int rating, String? comment, int? revieweeId}) => call(() async => _data(
      await http.post<dynamic>('/bookings/$id/review', data: {'rating': rating, 'comment': comment, 'reviewee_id': ?revieweeId}),
      Review.fromJson));

  /// body: amount, method, currency, provider_reference.
  static Future<Payment> pay(int id, Json body) => call(() async =>
      _data(await http.post<dynamic>('/bookings/$id/payments', data: {'currency': 'AZN', ...body}), Payment.fromJson));

  static Future<Payment> confirmPayment(int paymentId) =>
      call(() async => _data(await http.post<dynamic>('/payments/$paymentId/confirm', data: {}), Payment.fromJson));
}

abstract final class RequestApi {
  /// params: lat, lng, radius_km, category_id, per_page, page.
  static Future<ApiPage<Booking>> openRequests([Json params = const {}]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/requests/open', queryParameters: _q(params))).data, Booking.fromJson));
}

// ---------------------------------------------------------------- Provider listings
abstract final class ProviderApi {
  /// One page of the member's own listings, newest first.
  static Future<ApiPage<Listing>> list([int page = 1]) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/provider/listings', queryParameters: {'page': page, 'per_page': 20})).data, Listing.fromJson));

  static Future<Listing> get(int id) => call(() async => _data(await http.get<dynamic>('/provider/listings/$id'), Listing.fromJson));

  static Future<Listing> create(Json body) =>
      call(() async => _data(await http.post<dynamic>('/provider/listings', data: body), Listing.fromJson));

  static Future<Listing> update(int id, Json body) =>
      call(() async => _data(await http.put<dynamic>('/provider/listings/$id', data: body), Listing.fromJson));

  static Future<void> remove(int id) => call(() => http.delete<dynamic>('/provider/listings/$id'));

  static Future<Listing> makePremium(int id) =>
      call(() async => _data(await http.post<dynamic>('/provider/listings/$id/premium', data: {}), Listing.fromJson));
}

// ---------------------------------------------------------------- Auctions
class BidResult {
  BidResult(this.auction, this.outcome);
  final Auction auction;
  final BidOutcome outcome;
}

abstract final class AuctionApi {
  /// params: status, segment, category_id, event_id, grade, buy_now, q, sort, per_page, page.
  static Future<ApiPage<Auction>> list([Json params = const {}]) =>
      call(() async => ApiPage.parse((await http.get<dynamic>('/auctions', queryParameters: _q(params))).data, Auction.fromJson));

  static Future<Auction> get(int id) => call(() async => _data(await http.get<dynamic>('/auctions/$id'), Auction.fromJson));

  static Future<ApiPage<AuctionBid>> bids(int id, [int page = 1]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/auctions/$id/bids', queryParameters: {'page': page})).data, AuctionBid.fromJson));

  /// The most you will pay; the server proxy-bids up to it.
  static Future<BidResult> bid(int id, int maxAmount) => call(() async {
        final r = await http.post<dynamic>('/auctions/$id/bids', data: {'max_amount': maxAmount});
        return BidResult(Auction.fromJson(J.map(_j(r)['data'])), BidOutcome.fromJson(J.map(_j(r)['outcome'])));
      });

  static Future<Auction> watch(int id) => call(() async => _data(await http.post<dynamic>('/auctions/$id/watch', data: {}), Auction.fromJson));
  static Future<Auction> unwatch(int id) => call(() async => _data(await http.delete<dynamic>('/auctions/$id/watch'), Auction.fromJson));

  /// role: selling | bidding | watching.
  static Future<ApiPage<Auction>> mine(String role, [int page = 1]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/me/auctions', queryParameters: {'role': role, 'page': page})).data, Auction.fromJson));

  static Future<Auction> _patch(int id, String action, [Json body = const {}]) =>
      call(() async => _data(await http.patch<dynamic>('/auctions/$id/$action', data: body), Auction.fromJson));

  static Future<Auction> cancel(int id, [String? reason]) => _patch(id, 'cancel', {'reason': reason});
  static Future<Auction> acceptReserve(int id) => _patch(id, 'accept-reserve');
  static Future<Auction> declineReserve(int id) => _patch(id, 'decline-reserve');
  static Future<Auction> relist(int id) => _patch(id, 'relist');
  static Future<Auction> buyNow(int id) => call(() async => _data(await http.post<dynamic>('/auctions/$id/buy-now', data: {}), Auction.fromJson));
}

abstract final class AuctionEventApi {
  /// params: status (open | closed | all), per_page.
  static Future<ApiPage<AuctionEvent>> list([Json params = const {}]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/auction-events', queryParameters: _q(params))).data, AuctionEvent.fromJson));

  static Future<AuctionEvent> get(String slug) =>
      call(() async => _data(await http.get<dynamic>('/auction-events/$slug'), AuctionEvent.fromJson));

  static Future<ApiPage<Auction>> lots(String slug, {int page = 1, String? grade, String? q}) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/auction-events/$slug/lots', queryParameters: _q({'page': page, 'grade': grade, 'q': q}))).data,
      Auction.fromJson));
}

class SimaChallenge {
  SimaChallenge.fromJson(Json j)
      : reference = J.str(j['reference']),
        expiresAt = J.str(j['expires_at']),
        deepLink = j['deep_link']?.toString(),
        code = j['code']?.toString(),
        verified = j['verified'] == null ? null : J.boolean(j['verified']);
  final String reference, expiresAt;
  final String? deepLink, code;
  final bool? verified;
}

abstract final class SimaApi {
  static Future<SimaChallenge> start() =>
      call(() async => SimaChallenge.fromJson(_j(await http.post<dynamic>('/auth/sima/start', data: {}))));

  static Future<User> confirm(String reference) =>
      call(() async => _data(await http.post<dynamic>('/auth/sima/confirm', data: {'reference': reference}), User.fromJson));
}

// ---------------------------------------------------------------- Admin
/// The admin home: counts plus the first items of every queue.
class AdminInbox {
  AdminInbox(this.counts, this.listings, this.support, this.bookings, this.auctions, this.sales, this.approvals);
  final AdminInboxCounts counts;
  final List<Listing> listings;
  final List<SupportThread> support;
  final List<Booking> bookings;
  final List<Auction> auctions;
  final List<AuctionEvent> sales;

  /// Owners and operators waiting for approval.
  final List<TractorAccount> approvals;

  factory AdminInbox.fromJson(Json j) => AdminInbox(
        AdminInboxCounts.fromJson(J.map(j['counts'])),
        J.list(j['listings'], (x) => Listing.fromJson(J.map(x))),
        J.list(j['support'], (x) => SupportThread.fromJson(J.map(x))),
        J.list(j['bookings'], (x) => Booking.fromJson(J.map(x))),
        J.list(j['auctions'], (x) => Auction.fromJson(J.map(x))),
        J.list(j['sales'], (x) => AuctionEvent.fromJson(J.map(x))),
        J.list(j['approvals'], (x) => TractorAccount.fromJson(J.map(x))),
      );
}

/// One member for the admin: profile, activity totals, recent bookings.
class AdminUserDetail {
  AdminUserDetail(this.user, this.stats, this.recentBookings, [this.equipment = const []]);
  final User user;
  final Json stats;
  final List<Booking> recentBookings;

  /// Their machines, for the admin to check or correct.
  final List<Equipment> equipment;
}

abstract final class AdminApi {
  static Future<AdminInboxCounts> inboxCounts() => call(() async => _data(await http.get<dynamic>('/admin/inbox/counts'), AdminInboxCounts.fromJson));

  static Future<AdminInbox> inbox() => call(() async => _data(await http.get<dynamic>('/admin/inbox'), AdminInbox.fromJson));

  // ---- Tractor side: owner/operator approvals ----

  /// [type]: owner | operator | tractor, or all when null.
  static Future<List<TractorAccount>> tractorApprovals([String? type]) => call(() async =>
      _list(await http.get<dynamic>('/admin/tractor/approvals', queryParameters: _q({'per_page': 50, 'type': type})), TractorAccount.fromJson));

  // ---- One tractor: texpasport, approval, correction ----

  /// A short-lived link to a tractor's texpasport, its front or ([back]) its back.
  static Future<String> texpasportUrl(int equipmentId, {bool back = false}) => call(() async =>
      J.str(_j(await http.get<dynamic>('/admin/equipment/$equipmentId/texpasport', queryParameters: back ? {'side': 'back'} : null))['url']));

  /// [approve] false needs a [reason] the owner sees.
  static Future<Equipment> decideEquipment(int equipmentId, {required bool approve, String? reason}) => call(() async => _data(
      await http.patch<dynamic>('/admin/equipment/$equipmentId/${approve ? 'approve' : 'reject'}', data: {'reason': ?reason}),
      Equipment.fromJson));

  /// The same fields as the owner's form (the texpasport is ignored).
  static Future<Equipment> updateEquipment(int equipmentId, Json body) =>
      call(() async => _data(await http.put<dynamic>('/admin/equipment/$equipmentId', data: body), Equipment.fromJson));

  static Future<TractorAccount> tractorAccount(int userId) =>
      call(() async => _data(await http.get<dynamic>('/admin/users/$userId/tractor'), TractorAccount.fromJson));

  /// A short-lived link to an applicant's ID card ([kind] id) or licence.
  static Future<String> documentUrl(int userId, String kind) =>
      call(() async => J.str(_j(await http.get<dynamic>('/admin/users/$userId/documents/$kind'))['url']));

  /// [side]: owner | operator; [approve] false needs a [reason] the member sees.
  static Future<TractorAccount> decideTractor(int userId, String side, {required bool approve, String? reason}) => call(() async => _data(
      await http.patch<dynamic>('/admin/users/$userId/tractor/$side/${approve ? 'approve' : 'reject'}', data: {'reason': reason}),
      TractorAccount.fromJson));

  /// The action log; [action] takes a group prefix ("listing.") or several, comma-separated.
  static Future<ApiPage<AdminActivity>> activityPage(int page, {String? action, String? exclude, String? subjectType, int? subjectId, int? perPage}) =>
      call(() async => ApiPage.parse(
          (await http.get<dynamic>('/admin/activity',
                  queryParameters: _q({
                    'page': page,
                    'action': action,
                    'exclude': exclude,
                    'subject_type': subjectType,
                    'subject_id': subjectId,
                    'per_page': perPage,
                  })))
              .data,
          AdminActivity.fromJson));

  static Future<ApiPage<User>> usersPage(int page, {String? q, String? status}) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/admin/users', queryParameters: _q({'page': page, 'q': q, 'status': status}))).data, User.fromJson));

  static Future<AdminUserDetail> user(int id) => call(() async {
        final j = _j(await http.get<dynamic>('/admin/users/$id'));
        return AdminUserDetail(
          User.fromJson(J.map(j['data'])),
          J.map(j['stats']),
          J.list(j['recent_bookings'], (x) => Booking.fromJson(J.map(x))),
          J.list(j['equipment'], (x) => Equipment.fromJson(J.map(x))),
        );
      });

  /// body: name, phone, email, region, is_farmer, is_tractor_owner,
  /// is_operator, owner {kind, business_name, voen, fin, drives_self},
  /// operator {licence_number, experience_years, radius_km, min_rate_per_ha, machine_type_ids}.
  static Future<void> updateUser(int id, Json body) => call(() async => http.patch<dynamic>('/admin/users/$id', data: body));

  static Future<void> suspendUser(int id) => call(() async => http.patch<dynamic>('/admin/users/$id/suspend', data: {}));

  static Future<void> reactivateUser(int id) => call(() async => http.patch<dynamic>('/admin/users/$id/reactivate', data: {}));

  static Future<ApiPage<Booking>> bookingsPage(int page, {String? q, bool attention = false}) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/admin/bookings', queryParameters: _q({'page': page, 'q': q, 'attention': attention ? 1 : null}))).data,
      Booking.fromJson));

  /// One booking (read-only) and its payments.
  static Future<(Booking, List<Payment>)> booking(int id) => call(() async {
        final j = _j(await http.get<dynamic>('/admin/bookings/$id'));
        return (Booking.fromJson(J.map(j['data'])), J.list(j['payments'], (x) => Payment.fromJson(J.map(x))));
      });

  /// Move a tractor job to [status] (open | ready | in_progress | completed | cancelled) with a [note].
  static Future<void> setBookingStatus(int id, String status, String note) =>
      call(() async => http.patch<dynamic>('/admin/bookings/$id/status', data: {'status': status, 'note': note}));

  /// A bank transfer reached our account: the job is funded.
  static Future<Payment> paymentReceived(int paymentId) =>
      call(() async => _data(await http.patch<dynamic>('/admin/payments/$paymentId/received', data: {}), Payment.fromJson));

  static Future<ApiPage<Payment>> paymentsPage(int page, {String? q, String? method, String? status}) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/admin/payments', queryParameters: _q({'page': page, 'q': q, 'method': method, 'status': status}))).data,
      Payment.fromJson));

  static Future<ApiPage<Listing>> listingsPage([String status = 'pending', int page = 1, String? q]) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/admin/listings', queryParameters: _q({'status': status == 'pending' ? null : status, 'page': page, 'q': q})))
          .data,
      Listing.fromJson));

  static Future<Listing> listing(int id) => call(() async => _data(await http.get<dynamic>('/admin/listings/$id'), Listing.fromJson));

  /// opts: note, photos, photos_reason.
  static Future<Listing> approveListing(int id, [Json opts = const {}]) =>
      call(() async => _data(await http.patch<dynamic>('/admin/listings/$id/approve', data: opts), Listing.fromJson));

  static Future<Listing> rejectListing(int id, [String? reason]) =>
      call(() async => _data(await http.patch<dynamic>('/admin/listings/$id/reject', data: {'reason': reason}), Listing.fromJson));

  /// Raw stats map: users/listings/bookings/payments blocks.
  static Future<Json> stats() => call(() async => _j(await http.get<dynamic>('/admin/stats')));

  static Future<ApiPage<SupportThread>> supportThreadsPage([String status = 'open', int page = 1, String? q]) => call(() async => ApiPage.parse(
      (await http.get<dynamic>('/admin/support', queryParameters: _q({'status': status, 'page': page, 'q': q}))).data,
      SupportThread.fromJson));

  static Future<List<SupportThread>> supportThreads([String status = 'open']) =>
      supportThreadsPage(status).then((p) => p.data);

  static Future<SupportThread> supportThread(int id) =>
      call(() async => _data(await http.get<dynamic>('/admin/support/$id'), SupportThread.fromJson));

  static Future<SupportMessage> supportReply(int id, String body, [String? attachmentUrl]) => call(() async => _data(
      await http.post<dynamic>('/admin/support/$id/messages', data: {'body': body, 'attachment_url': attachmentUrl}),
      SupportMessage.fromJson));

  static Future<SupportThread> supportResolve(int id) =>
      call(() async => _data(await http.patch<dynamic>('/admin/support/$id/resolve', data: {}), SupportThread.fromJson));

  static Future<ApiPage<Conversation>> conversationsPage([int page = 1]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/admin/conversations', queryParameters: {'page': page})).data, Conversation.fromJson));

  static Future<Conversation> conversation(int id) =>
      call(() async => _data(await http.get<dynamic>('/admin/conversations/$id'), Conversation.fromJson));

  static Future<List<Message>> conversationMessages(int id) =>
      call(() async => _list(await http.get<dynamic>('/admin/conversations/$id/messages'), Message.fromJson));
}

// ---------------------------------------------------------------- Support
abstract final class SupportApi {
  static Future<SupportThread> thread() => call(() async => _data(await http.get<dynamic>('/support'), SupportThread.fromJson));

  static Future<SupportMessage> send(String body, [String? attachmentUrl]) => call(() async =>
      _data(await http.post<dynamic>('/support/messages', data: {'body': body, 'attachment_url': attachmentUrl}), SupportMessage.fromJson));

  static Future<SupportThread> rate(int rating, [String? feedback]) => call(() async =>
      _data(await http.post<dynamic>('/support/rate', data: {'rating': rating, 'feedback': feedback}), SupportThread.fromJson));
}

// ---------------------------------------------------------------- Messaging
abstract final class MessagingApi {
  static Future<ApiPage<Conversation>> conversationsPage([int page = 1]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/conversations', queryParameters: {'page': page})).data, Conversation.fromJson));

  static Future<List<Conversation>> conversations() => conversationsPage().then((p) => p.data);

  static Future<Conversation> conversation(int id) =>
      call(() async => _data(await http.get<dynamic>('/conversations/$id'), Conversation.fromJson));

  static Future<List<Message>> messages(int id) =>
      call(() async => _list(await http.get<dynamic>('/conversations/$id/messages'), Message.fromJson));

  static Future<Message> send(int id, String body, [String? attachmentUrl]) => call(() async => _data(
      await http.post<dynamic>('/conversations/$id/messages', data: {'body': body, 'attachment_url': attachmentUrl}),
      Message.fromJson));

  static Future<void> markRead(int id) => call(() => http.patch<dynamic>('/conversations/$id/read', data: {}));
}

// ---------------------------------------------------------------- Uploads
class UploadResult {
  UploadResult(this.url, this.path);
  final String url;
  final String path;
}

/// A crop rectangle in source-image pixels; the server does the pixel work.
class CropRect {
  const CropRect(this.x, this.y, this.w, this.h);
  final int x, y, w, h;
}

abstract final class UploadApi {
  static String _mime(String path, {required bool video}) {
    final ext = path.split('.').last.toLowerCase();
    if (video) return ext == 'mov' ? 'video/quicktime' : ext == 'webm' ? 'video/webm' : 'video/mp4';
    return switch (ext) { 'png' => 'image/png', 'webp' => 'image/webp', 'heic' => 'image/heic', _ => 'image/jpeg' };
  }

  static Future<UploadResult> _upload(String endpoint, String localPath, {required bool video, CropRect? crop, required Duration timeout}) =>
      call(() async {
        if (!File(localPath).existsSync()) throw ApiError(0, 'File not found');
        final mime = _mime(localPath, video: video).split('/');
        final form = FormData.fromMap({
          'file': await MultipartFile.fromFile(localPath,
              filename: localPath.split('/').last, contentType: DioMediaType(mime[0], mime[1])),
          if (crop != null) ...{'crop_x': '${crop.x}', 'crop_y': '${crop.y}', 'crop_w': '${crop.w}', 'crop_h': '${crop.h}'},
        });
        final r = await http.post<dynamic>(endpoint,
            data: form, options: Options(sendTimeout: timeout, receiveTimeout: timeout));
        final j = _j(r);
        return UploadResult(J.str(j['url']), J.str(j['path']));
      });

  static Future<UploadResult> image(String localPath, {CropRect? crop}) =>
      _upload('/uploads/image', localPath, video: false, crop: crop, timeout: const Duration(seconds: 90));

  /// An ID card or licence for a tractor approval: private, only admins open
  /// it. Returns the path the owner/operator forms send.
  static Future<String> document(String localPath) async =>
      (await _upload('/uploads/document', localPath, video: false, timeout: const Duration(seconds: 90))).path;

  static Future<UploadResult> video(String localPath) =>
      _upload('/uploads/video', localPath, video: true, timeout: const Duration(seconds: 180));

  /// Uploads several images in sequence, returning their hosted URLs.
  static Future<List<String>> images(List<String> localPaths) async {
    final urls = <String>[];
    for (final p in localPaths) {
      urls.add((await image(p)).url);
    }
    return urls;
  }
}

// ---------------------------------------------------------------- FermachiAI
abstract final class AiApi {
  static Future<ApiPage<AiConversation>> page([int page = 1]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/ai/conversations', queryParameters: {'page': page})).data, AiConversation.fromJson));

  static Future<AiConversation> create([String? title]) => call(() async =>
      _data(await http.post<dynamic>('/ai/conversations', data: title != null ? {'title': title} : {}), AiConversation.fromJson));

  static Future<AiConversation> get(int id) =>
      call(() async => _data(await http.get<dynamic>('/ai/conversations/$id'), AiConversation.fromJson));

  static Future<void> remove(int id) => call(() => http.delete<dynamic>('/ai/conversations/$id'));

  /// 202: the reply streams back over the user channel (ai.reply.delta/done).
  static Future<AiConversation> send(int id, String content, [String? attachmentUrl]) => call(() async {
        final r = await http.post<dynamic>('/ai/conversations/$id/messages',
            data: {'content': content, 'attachment_url': ?attachmentUrl});
        return AiConversation.fromJson(J.map(_j(r)['conversation']));
      });

}

// ---------------------------------------------------------------- Notifications
abstract final class NotificationApi {
  /// `extra['unread_count']` carries the badge count.
  static Future<ApiPage<AppNotification>> page([int page = 1]) => call(() async =>
      ApiPage.parse((await http.get<dynamic>('/notifications', queryParameters: {'page': page})).data, AppNotification.fromJson));

  static Future<void> markRead(String id) => call(() => http.patch<dynamic>('/notifications/$id/read', data: {}));
  static Future<void> markAllRead() => call(() => http.patch<dynamic>('/notifications/read-all', data: {}));

  /// platform: ios | android | web.
  /// Registers this device for push; returns the row id (to remove it on sign-out).
  static Future<int?> registerDevice(String token, String platform, [String? deviceName]) => call(() async {
        final res = await http.post<dynamic>('/device-tokens', data: {'token': token, 'platform': platform, 'device_name': deviceName});
        final id = (res.data is Map ? res.data['data'] : null)?['id'];
        return id is num ? id.toInt() : null;
      });

  static Future<void> removeDevice(int id) => call(() => http.delete<dynamic>('/device-tokens/$id'));
}

// ---------------------------------------------------------------- Site settings
class ContactSettings {
  ContactSettings.fromJson(Json j)
      : phone = j['phone']?.toString(),
        email = j['email']?.toString(),
        whatsapp = j['whatsapp']?.toString(),
        address = j['address']?.toString(),
        bankName = j['bank_name']?.toString(),
        bankIban = j['bank_iban']?.toString(),
        bankRecipient = j['bank_recipient']?.toString(),
        bankVoen = j['bank_voen']?.toString(),
        socials = J.list(j['socials'], (x) {
          final m = J.map(x);
          return (platform: J.str(m['platform']), url: J.str(m['url']));
        });
  final String? phone, email, whatsapp, address;

  /// Our account for tractor-job bank transfers.
  final String? bankName, bankIban, bankRecipient, bankVoen;
  final List<({String platform, String url})> socials;
}

abstract final class SettingsApi {
  static Future<ContactSettings> contact() =>
      call(() async => _data(await http.get<dynamic>('/settings/contact'), ContactSettings.fromJson));

  /// Admin: the contact block for the editor.
  static Future<ContactSettings> adminContact() =>
      call(() async => _data(await http.get<dynamic>('/admin/settings/contact'), ContactSettings.fromJson));

  /// Admin: save the whole block (phone, email, whatsapp, address, socials, bank_*).
  static Future<ContactSettings> updateContact(Json body) =>
      call(() async => _data(await http.put<dynamic>('/admin/settings/contact', data: body), ContactSettings.fromJson));
}

abstract final class MetricsApi {
  static Future<void> visit(Json body) => call(() => http.post<dynamic>('/metrics/visit', data: body));
}
