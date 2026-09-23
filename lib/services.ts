import { API_BASE, ApiError, getAuthToken, http } from "./api";
import type {
  AiConversation,
  Auction,
  AuctionBid,
  AuctionEvent,
  BidOutcome,
  AppNotification,
  AuthResponse,
  Banner,
  Booking,
  Category,
  City,
  Conversation,
  Envelope,
  Equipment,
  Farm,
  GeoJsonPolygon,
  Listing,
  ListingStatus,
  ListingType,
  Message,
  Paginated,
  Payment,
  PaymentMethod,
  PriceUnit,
  Review,
  Sector,
  SupportMessage,
  SupportThread,
  ListingContact,
  SaleMode,
  User,
  Weather,
} from "./types";

const data = <T>(r: { data: T }) => r.data;

// ---------------------------------------------------------------- Auth
/** What a one-time code is for. Tokens are bound to their purpose server-side. */
export type OtpPurpose = "register" | "password_reset";

export interface RegisterBody {
  name: string;
  /** E.164 Azerbaijani mobile. The account's identity. */
  phone: string;
  /** Proof from AuthApi.verifyOtp that this phone was confirmed. */
  otp_token: string;
  password: string;
  password_confirmation: string;
  /** Optional contact detail, not identity. Can be added later from Profile. */
  email?: string;
  country?: string;
  region?: string;
  home_lat?: number;
  home_lng?: number;
  /** App language so notifications match the UI. */
  locale?: string;
  /** How the member self-identified in the wizard (fermer / təchizatçı). */
  is_farmer?: boolean;
  is_seller?: boolean;
  /** Member accepted the Terms of Service + Privacy Policy (required). */
  accept_terms?: boolean;
}

/** Upsert body for a member's supplier (təchizatçı) business identity. */
export interface SellerProfileBody {
  business_name: string;
  /** AZ taxpayer id (10 digits). Optional at signup, required before selling. */
  voen?: string | null;
  /** Top-level Goods category ids the supplier sells in. */
  category_ids?: number[];
}

export const AuthApi = {
  async login(phone: string, password: string, device_name = "mobile") {
    const r = await http.post<AuthResponse>("/auth/login", { phone, password, device_name });
    return r.data;
  },
  async register(body: RegisterBody) {
    const r = await http.post<AuthResponse>("/auth/register", body);
    return r.data;
  },
  /**
   * Send a code by SMS. Also the wizard's step-1 gate: registering a number that
   * is already taken throws ApiError(422) with a `phone` error and costs no SMS.
   * Rate limited server-side, so a 422 here can also be the resend cooldown.
   */
  async requestOtp(phone: string, purpose: OtpPurpose) {
    const r = await http.post<{ sent: boolean; expires_in: number; resend_in: number }>(
      "/auth/otp/request",
      { phone, purpose },
    );
    return r.data;
  },
  /** Answer the code. Returns the token to hand to register / resetPassword. */
  async verifyOtp(phone: string, code: string, purpose: OtpPurpose) {
    const r = await http.post<{ token: string; expires_in: number }>("/auth/otp/verify", {
      phone,
      code,
      purpose,
    });
    return r.data.token;
  },
  /** Finish a forgotten-password flow with a token from verifyOtp. */
  async resetPassword(body: {
    phone: string;
    otp_token: string;
    password: string;
    password_confirmation: string;
  }) {
    await http.post("/auth/password/reset", body);
  },
  async me() {
    const r = await http.get<Envelope<User>>("/auth/me");
    return r.data.data;
  },
  async updateProfile(body: Partial<{
    name: string;
    /** Optional contact detail. Null clears it. */
    email: string | null;
    country: string | null;
    region: string | null;
    home_lat: number | null;
    home_lng: number | null;
    /** App language – drives the language of server-sent notifications/push. */
    locale: string;
    /** Hosted profile photo URL (from UploadApi.image), or null to remove. */
    avatar_url: string | null;
  }>) {
    // No `phone` here: it is the sign-in identity and is confirmed by SMS, so
    // changing it needs a fresh code. The API rejects it too.
    const r = await http.patch<Envelope<User>>("/auth/profile", body);
    return r.data.data;
  },
  async logout() {
    await http.post("/auth/logout");
  },
  /** Soft-close the account (anonymize + revoke tokens). Backend guards escrow. */
  async deleteAccount() {
    await http.delete("/auth/account");
  },
};

// ---------------------------------------------------------------- Billing
export const BillingApi = {
  /** The member's own charge history (read-only). */
  async page(page = 1) {
    const r = await http.get<Paginated<Payment>>("/billing", { params: { page } });
    return r.data;
  },
};

// ---------------------------------------------------------------- Catalog (public)
export const CatalogApi = {
  async categories(type?: ListingType) {
    const r = await http.get<{ data: Category[] }>("/categories", {
      params: type ? { type } : {},
    });
    return r.data.data;
  },
  async category(id: number) {
    const r = await http.get<Envelope<Category>>(`/categories/${id}`);
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Cities (public)
export const CitiesApi = {
  /** Every city/district a listing can be placed in, in Azerbaijani order. */
  async list() {
    const r = await http.get<{ data: City[] }>("/cities");
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Listing discovery (public)
export interface ListingSearch {
  type?: ListingType;
  category_id?: number;
  q?: string;
  lat?: number;
  lng?: number;
  radius_km?: number;
  min_hp?: number;
  per_page?: number;
  page?: number;
}

export const DiscoveryApi = {
  async search(params: ListingSearch = {}) {
    const r = await http.get<Paginated<Listing>>("/listings", { params });
    return r.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<Listing>>(`/listings/${id}`);
    return r.data.data;
  },
  /**
   * Seller contact details for an imported listing. Its own request, fired only
   * when someone presses "show contact": keeping these off the listing payload
   * is what stops the numbers being harvested in bulk.
   */
  async contact(id: number) {
    const r = await http.get<Envelope<ListingContact>>(`/listings/${id}/contact`);
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Banners (public)
export const BannersApi = {
  /** Active promo banners for the dashboard carousel (empty = render nothing). */
  async list() {
    const r = await http.get<{ data: Banner[] }>("/banners");
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Legal
/** One localized legal document (Terms/Privacy). `body` is rendered HTML. */
export interface LegalDoc {
  slug: string;
  locale: string;
  title: string;
  intro: string | null;
  body: string;
  updated_at: string | null;
}

export const LegalApi = {
  /** All localized versions of a legal doc ("terms" | "privacy"). */
  async get(slug: string) {
    const r = await http.get<{ data: LegalDoc[] }>(`/legal/${slug}`);
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Farms
export interface FarmBody {
  name: string;
  latitude: number;
  longitude: number;
  /** Optional: omit (or null) when only a point is set; prefilled from area when a boundary is drawn. */
  size_hectares?: number | null;
  address?: string | null;
  region?: string | null;
  country?: string | null;
  primary_crop?: string | null;
  soil_type?: string | null;
  notes?: string | null;
  /** GeoJSON polygon traced on the map; centroid -> latitude/longitude. */
  boundary?: GeoJsonPolygon | null;
  /** Production sectors picked in the registration wizard. */
  sector_ids?: number[];
}

export const WeatherApi = {
  /**
   * The forecast for the member's own land. Always 200: `data` is null when
   * there is no location to report on, or the provider could not be reached.
   */
  async get(at?: { lat: number; lng: number }) {
    // Only consulted when the account knows of no land; a member with a farm
    // always gets the forecast for the field.
    const r = await http.get<{ data: Weather | null }>("/weather", { params: at });
    return r.data.data;
  },
};

export const FarmApi = {
  async list() {
    const r = await http.get<Paginated<Farm>>("/farms");
    return r.data.data;
  },
  /** One page of farms (full envelope) for the infinite list screen. */
  async page(page = 1) {
    const r = await http.get<Paginated<Farm>>("/farms", { params: { page } });
    return r.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<Farm>>(`/farms/${id}`);
    return r.data.data;
  },
  async create(body: FarmBody) {
    const r = await http.post<Envelope<Farm>>("/farms", body);
    return r.data.data;
  },
  async update(id: number, body: Partial<FarmBody>) {
    const r = await http.put<Envelope<Farm>>(`/farms/${id}`, body);
    return r.data.data;
  },
  async remove(id: number) {
    await http.delete(`/farms/${id}`);
  },
};

// ---------------------------------------------------------------- Seller profile
export const SellerApi = {
  /** The caller's user with their seller profile loaded (for the profile editor). */
  async get() {
    const r = await http.get<Envelope<User>>("/seller-profile");
    return r.data.data;
  },
  /** Upsert the caller's seller profile; returns the refreshed user. */
  async upsert(body: SellerProfileBody) {
    const r = await http.put<Envelope<User>>("/seller-profile", body);
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Sectors (public)
export const SectorApi = {
  /** The production sectors shown as picker cards in the registration wizard. */
  async list() {
    const r = await http.get<{ data: Sector[] }>("/sectors");
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Equipment / machinery
export interface EquipmentBody {
  name: string;
  serial_number?: string | null;
  /** Equipment type as a rental category id; omit/null for "Other". */
  category_id?: number | null;
  type_other?: string | null;
  /** Service category ids this machine can perform. */
  function_ids?: number[];
  tracking_status?: "coming_soon" | "manual" | "live";
  last_lat?: number | null;
  last_lng?: number | null;
  is_active?: boolean;
  notes?: string | null;
}

export const EquipmentApi = {
  async list() {
    const r = await http.get<Paginated<Equipment>>("/equipment");
    return r.data.data;
  },
  /** One page of equipment (full envelope) for the infinite list screen. */
  async page(page = 1) {
    const r = await http.get<Paginated<Equipment>>("/equipment", { params: { page } });
    return r.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<Equipment>>(`/equipment/${id}`);
    return r.data.data;
  },
  async create(body: EquipmentBody) {
    const r = await http.post<Envelope<Equipment>>("/equipment", body);
    return r.data.data;
  },
  async update(id: number, body: Partial<EquipmentBody>) {
    const r = await http.put<Envelope<Equipment>>(`/equipment/${id}`, body);
    return r.data.data;
  },
  async remove(id: number) {
    await http.delete(`/equipment/${id}`);
  },
};

// ---------------------------------------------------------------- Bookings / orders
export interface CreateBookingBody {
  /** Optional: omit to post an *open request* (matched by category, not a listing). */
  listing_id?: number | null;
  /** Required when posting an open request (no listing_id). */
  category_id?: number | null;
  farm_id?: number | null;
  scheduled_for?: string | null; // ISO
  quantity?: number | null;
  /** Goods orders: pickup (default, free) | seller_delivery (fee proposed by seller). */
  delivery_method?: "pickup" | "seller_delivery" | null;
  estimated_hectares?: number | null;
  estimated_hours?: number | null;
  location_lat?: number | null;
  location_lng?: number | null;
  location_address?: string | null;
  notes?: string | null;
}

export interface BookingFilters {
  status?: string;
  /** Perspective filter: "customer" (placed by me) or "provider" (served by me). */
  role?: "customer" | "provider";
  page?: number;
  per_page?: number;
}

export const BookingApi = {
  async list(filters: BookingFilters = {}) {
    const r = await http.get<Paginated<Booking>>("/bookings", { params: filters });
    return r.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<Booking>>(`/bookings/${id}`);
    return r.data.data;
  },
  async create(body: CreateBookingBody) {
    const r = await http.post<Envelope<Booking>>("/bookings", body);
    return r.data.data;
  },
  async cancel(id: number, reason?: string) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/cancel`, { reason });
    return r.data.data;
  },
  /** Claim an open request: you become the provider, status -> accepted, chat opens.
   *  Pass `quoted_price` to make an opening price proposal in the same step. */
  async claim(id: number, body: { quoted_price?: number | null } = {}) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/claim`, body);
    return r.data.data;
  },
  /** Propose (or counter-propose) new terms – a price, a new time, or both.
   *  Voids any prior agreement until the other side agrees. */
  async proposePrice(
    id: number,
    body: { price?: number | null; scheduled_for?: string | null; delivery_fee?: number | null },
  ) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/propose-price`, body);
    return r.data.data;
  },
  /** Agree to the counterparty's current proposal – locks the price and applies
   *  any proposed new time. */
  async agreePrice(id: number) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/agree-price`, {});
    return r.data.data;
  },
  /** Provider backs out before work starts: an open request reopens for others,
   *  a direct booking is declined. */
  async withdraw(id: number, reason?: string) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/withdraw`, { reason });
    return r.data.data;
  },
  async accept(
    id: number,
    body: {
      quoted_price?: number | null;
      scheduled_for?: string | null;
      /** Seller-delivery fee proposal (goods orders) – needs buyer consent. */
      delivery_fee?: number | null;
    } = {},
  ) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/accept`, body);
    return r.data.data;
  },
  async decline(id: number, reason?: string) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/decline`, { reason });
    return r.data.data;
  },
  async start(id: number) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/start`, {});
    return r.data.data;
  },
  /** The bill is the pre-agreed price – completion only records actuals. */
  async complete(
    id: number,
    body: {
      actual_hectares?: number | null;
      actual_hours?: number | null;
      quantity?: number | null;
      completion_notes?: string | null;
    } = {},
  ) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/complete`, body);
    return r.data.data;
  },
  /** Customer confirms the job is done → releases the held escrow to the provider. */
  async confirmDone(id: number) {
    const r = await http.patch<Envelope<Booking>>(`/bookings/${id}/confirm-done`, {});
    return r.data.data;
  },
  async review(id: number, body: { rating: number; comment?: string | null }) {
    const r = await http.post<Envelope<Review>>(`/bookings/${id}/review`, body);
    return r.data.data;
  },
  async pay(
    id: number,
    body: { amount: number; method: PaymentMethod; currency?: string; provider_reference?: string | null },
  ) {
    const r = await http.post<Envelope<Payment>>(`/bookings/${id}/payments`, {
      currency: "AZN",
      ...body,
    });
    return r.data.data;
  },
  /** Settle a redirect payment after the buyer returns from the hosted page. */
  async confirmPayment(paymentId: number) {
    const r = await http.post<Envelope<Payment>>(`/payments/${paymentId}/confirm`, {});
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Open requests (provider feed)
export interface OpenRequestParams {
  /** Omit lat/lng to list ALL open requests (newest first). Pass both to sort/filter by distance. */
  lat?: number;
  lng?: number;
  radius_km?: number;
  category_id?: number;
  per_page?: number;
  page?: number;
}

export const RequestApi = {
  /**
   * Paginated open bookings (excludes own). With no point: ALL open requests, newest first.
   * With lat/lng: includes distance_km and (optionally) filters by radius_km.
   */
  async openRequests(params: OpenRequestParams = {}) {
    const r = await http.get<Paginated<Booking>>("/requests/open", { params });
    return r.data;
  },
};

// ---------------------------------------------------------------- Provider listings
export interface ProviderListingBody {
  type: ListingType;
  category_id: number;
  title: string;
  description?: string | null;
  status?: ListingStatus | null;
  price?: number | null;
  price_unit?: PriceUnit | null;
  currency?: string | null;
  unit?: string | null;
  quantity_available?: number | null;
  /** City/district slug from CitiesApi. */
  city?: string | null;
  current_lat?: number | null;
  current_lng?: number | null;
  service_radius_km?: number | null;
  photo_url?: string | null;
  /** All listing images; the backend mirrors photos[0] into photo_url. */
  photo_urls?: string[];
  /** Optional single product video (hosted URL). */
  video_url?: string | null;
  attributes?: Record<string, unknown>;
  /** fixed (default) or auction; the auction block is required in auction mode. */
  sale_mode?: SaleMode;
  /** reparable | parts | scrap; required on an auction lot. */
  lot_grade?: string | null;
  auction?: {
    starting_price: number;
    reserve_price?: number | null;
    buy_now_price?: number | null;
    /** File the lot into a dated sale; it then closes when the sale does. */
    event_id?: number | null;
    duration_days?: number | null;
    scheduled_start_at?: string | null;
  } | null;
}

export const ProviderApi = {
  async list() {
    const r = await http.get<Paginated<Listing>>("/provider/listings");
    return r.data.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<Listing>>(`/provider/listings/${id}`);
    return r.data.data;
  },
  async create(body: ProviderListingBody) {
    const r = await http.post<Envelope<Listing>>("/provider/listings", body);
    return r.data.data;
  },
  async update(id: number, body: Partial<ProviderListingBody>) {
    const r = await http.put<Envelope<Listing>>(`/provider/listings/${id}`, body);
    return r.data.data;
  },
  async remove(id: number) {
    await http.delete(`/provider/listings/${id}`);
  },
  /** Pay the monthly fee to promote this listing to the top of discovery. */
  async makePremium(id: number) {
    const r = await http.post<Envelope<Listing>>(`/provider/listings/${id}/premium`, {});
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Auctions (Hərrac)
export interface AuctionSearch {
  status?: "live" | "scheduled" | "ended" | "all";
  segment?: string;
  category_id?: number;
  /** Only lots in one sale. */
  event_id?: number;
  /** reparable | parts | scrap. */
  grade?: string;
  /** Only lots that can still be taken outright. */
  buy_now?: number;
  q?: string;
  sort?: "ending_soon" | "newest" | "price_asc" | "price_desc";
  per_page?: number;
  page?: number;
}

export type MyAuctionsRole = "selling" | "bidding" | "watching";

export const AuctionApi = {
  /** The public lot catalogue. */
  async list(params: AuctionSearch = {}) {
    const r = await http.get<Paginated<Auction>>("/auctions", { params });
    return r.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<Auction>>(`/auctions/${id}`);
    return r.data.data;
  },
  async bids(id: number, page = 1) {
    const r = await http.get<Paginated<AuctionBid>>(`/auctions/${id}/bids`, { params: { page } });
    return r.data;
  },
  /**
   * Name the most you will pay. The server bids the minimum needed to lead and
   * answers challengers up to it, so this is a ceiling, not the price.
   */
  async bid(id: number, maxAmount: number) {
    const r = await http.post<Envelope<Auction> & { outcome: BidOutcome }>(`/auctions/${id}/bids`, {
      max_amount: maxAmount,
    });
    return { auction: r.data.data, outcome: r.data.outcome };
  },
  async watch(id: number) {
    const r = await http.post<Envelope<Auction>>(`/auctions/${id}/watch`, {});
    return r.data.data;
  },
  async unwatch(id: number) {
    const r = await http.delete<Envelope<Auction>>(`/auctions/${id}/watch`);
    return r.data.data;
  },
  /** The member's own lots: selling, bidding on, or watching. */
  async mine(role: MyAuctionsRole, page = 1) {
    const r = await http.get<Paginated<Auction>>("/me/auctions", { params: { role, page } });
    return r.data;
  },
  async cancel(id: number, reason?: string) {
    const r = await http.patch<Envelope<Auction>>(`/auctions/${id}/cancel`, { reason });
    return r.data.data;
  },
  async acceptReserve(id: number) {
    const r = await http.patch<Envelope<Auction>>(`/auctions/${id}/accept-reserve`, {});
    return r.data.data;
  },
  async declineReserve(id: number) {
    const r = await http.patch<Envelope<Auction>>(`/auctions/${id}/decline-reserve`, {});
    return r.data.data;
  },
  async relist(id: number) {
    const r = await http.patch<Envelope<Auction>>(`/auctions/${id}/relist`, {});
    return r.data.data;
  },
  /** Take the lot outright instead of waiting for the sale. */
  async buyNow(id: number) {
    const r = await http.post<Envelope<Auction>>(`/auctions/${id}/buy-now`, {});
    return r.data.data;
  },
};

/** Sales: the dated catalogues lots belong to. */
export const AuctionEventApi = {
  async list(params: { status?: "open" | "closed" | "all"; per_page?: number } = {}) {
    const r = await http.get<Paginated<AuctionEvent>>("/auction-events", { params });
    return r.data;
  },
  async get(slug: string) {
    const r = await http.get<Envelope<AuctionEvent>>(`/auction-events/${slug}`);
    return r.data.data;
  },
  async lots(slug: string, page = 1, params: { grade?: string; q?: string } = {}) {
    const r = await http.get<Paginated<Auction>>(`/auction-events/${slug}/lots`, {
      params: { page, ...params },
    });
    return r.data;
  },
};

/** SIMA identity, required to bid. Two steps: the app confirms out of band. */
export interface SimaChallenge {
  reference: string;
  expires_at: string;
  deep_link: string | null;
  code: string | null;
  verified?: boolean;
}

export const SimaApi = {
  async start() {
    const r = await http.post<SimaChallenge>("/auth/sima/start", {});
    return r.data;
  },
  async confirm(reference: string) {
    const r = await http.post<Envelope<User>>("/auth/sima/confirm", { reference });
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Admin
export interface AdminStats {
  users: { total: number; members: number; providers: number; suspended: number };
  listings: { total: number; available: number; pending_approval: number; by_type: Record<string, number> };
  bookings: { total: number; pending: number; in_progress: number; completed: number; cancelled: number; by_kind: Record<string, number> };
  payments: { completed_total: number; pending_total: number };
}

export const AdminApi = {
  /** Moderation queue. Defaults to pending; pass "approved" | "rejected" | "all". */
  async listings(status = "pending") {
    const r = await http.get<Paginated<Listing>>("/admin/listings", {
      params: status === "pending" ? {} : { status },
    });
    return r.data.data;
  },
  /** One page of the moderation queue (full envelope) for the infinite list. */
  async listingsPage(status = "pending", page = 1) {
    const r = await http.get<Paginated<Listing>>("/admin/listings", {
      params: { ...(status === "pending" ? {} : { status }), page },
    });
    return r.data;
  },
  async listing(id: number) {
    const r = await http.get<Envelope<Listing>>(`/admin/listings/${id}`);
    return r.data.data;
  },
  async approveListing(id: number, opts?: { note?: string; photos?: string[]; photos_reason?: string }) {
    const r = await http.patch<Envelope<Listing>>(`/admin/listings/${id}/approve`, opts ?? {});
    return r.data.data;
  },
  async rejectListing(id: number, reason?: string) {
    const r = await http.patch<Envelope<Listing>>(`/admin/listings/${id}/reject`, { reason });
    return r.data.data;
  },
  async stats() {
    const r = await http.get<AdminStats>("/admin/stats");
    return r.data;
  },
  /** Support inbox. Defaults to open threads; pass "resolved" | "all". */
  async supportThreads(status = "open") {
    const r = await http.get<Paginated<SupportThread>>("/admin/support", {
      params: status === "open" ? {} : { status },
    });
    return r.data.data;
  },
  /** One page of the support inbox (full envelope) for the infinite list. */
  async supportThreadsPage(status = "open", page = 1) {
    const r = await http.get<Paginated<SupportThread>>("/admin/support", {
      params: { ...(status === "open" ? {} : { status }), page },
    });
    return r.data;
  },
  async supportThread(id: number) {
    const r = await http.get<Envelope<SupportThread>>(`/admin/support/${id}`);
    return r.data.data;
  },
  async supportReply(id: number, body: string, attachment_url?: string | null) {
    const r = await http.post<Envelope<SupportMessage>>(`/admin/support/${id}/messages`, { body, attachment_url });
    return r.data.data;
  },
  async supportResolve(id: number) {
    const r = await http.patch<Envelope<SupportThread>>(`/admin/support/${id}/resolve`, {});
    return r.data.data;
  },
  /** Read-only oversight of user↔user conversations (safety). */
  async conversationsPage(page = 1) {
    const r = await http.get<Paginated<Conversation>>("/admin/conversations", { params: { page } });
    return r.data;
  },
  async conversation(id: number) {
    const r = await http.get<Envelope<Conversation>>(`/admin/conversations/${id}`);
    return r.data.data;
  },
  async conversationMessages(id: number) {
    const r = await http.get<Paginated<Message>>(`/admin/conversations/${id}/messages`);
    return r.data.data;
  },
};

// ------------------------------------------------------------------ Support
export const SupportApi = {
  /** The signed-in member's support thread (created on first view). */
  async thread() {
    const r = await http.get<Envelope<SupportThread>>("/support");
    return r.data.data;
  },
  async send(body: string, attachment_url?: string | null) {
    const r = await http.post<Envelope<SupportMessage>>("/support/messages", { body, attachment_url });
    return r.data.data;
  },
  /** Rate a resolved support session (1–5) with optional feedback. */
  async rate(rating: number, feedback?: string | null) {
    const r = await http.post<Envelope<SupportThread>>("/support/rate", { rating, feedback });
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Messaging
export const MessagingApi = {
  async conversations() {
    const r = await http.get<Paginated<Conversation>>("/conversations");
    return r.data.data;
  },
  /** One page of conversations (full envelope) for the infinite list screen. */
  async conversationsPage(page = 1) {
    const r = await http.get<Paginated<Conversation>>("/conversations", { params: { page } });
    return r.data;
  },
  async conversation(id: number) {
    const r = await http.get<Envelope<Conversation>>(`/conversations/${id}`);
    return r.data.data;
  },
  async messages(id: number) {
    const r = await http.get<Paginated<Message>>(`/conversations/${id}/messages`);
    return r.data.data;
  },
  async send(id: number, body: string, attachment_url?: string | null) {
    const r = await http.post<Envelope<Message>>(`/conversations/${id}/messages`, {
      body,
      attachment_url,
    });
    return r.data.data;
  },
  async markRead(id: number) {
    await http.patch(`/conversations/${id}/read`, {});
  },
};

// ---------------------------------------------------------------- Uploads
export interface UploadResult {
  url: string;
  path: string;
}

export const UploadApi = {
  /**
   * Upload a local image (from expo-image-picker) to `POST /api/uploads/image`.
   *
   * Uses React Native's native `fetch` + `FormData` rather than axios: RN's fetch
   * sets `multipart/form-data` with the correct boundary on its own and reliably
   * streams a `file://` URI, whereas axios' transformRequest/Content-Type dance is
   * fragile on-device (a common source of "Network Error"). We attach the bearer
   * token manually since this bypasses the axios interceptor.
   */
  async image(
    localUri: string,
    /** Crop rectangle in source-image pixels; the server does the pixel work. */
    crop?: { x: number; y: number; w: number; h: number },
  ): Promise<UploadResult> {
    const name = localUri.split("/").pop() || `upload-${Date.now()}.jpg`;
    const ext = (name.split(".").pop() || "jpg").toLowerCase();
    const type =
      ext === "png" ? "image/png" : ext === "webp" ? "image/webp" : ext === "heic" ? "image/heic" : "image/jpeg";

    const form = new FormData();
    // RN's FormData accepts this file descriptor; cast for the DOM typings.
    form.append("file", { uri: localUri, name, type } as unknown as Blob);
    if (crop) {
      form.append("crop_x", String(crop.x));
      form.append("crop_y", String(crop.y));
      form.append("crop_w", String(crop.w));
      form.append("crop_h", String(crop.h));
    }

    const token = getAuthToken();
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 90000);
    try {
      const res = await fetch(`${API_BASE}/api/uploads/image`, {
        method: "POST",
        headers: {
          Accept: "application/json",
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
          // No Content-Type: RN fills in multipart/form-data; boundary included.
        },
        body: form,
        signal: controller.signal,
      });
      const text = await res.text();
      const data = text ? JSON.parse(text) : {};
      if (!res.ok) {
        throw new ApiError(res.status, (data as { message?: string })?.message || `Upload failed (${res.status})`, data);
      }
      return data as UploadResult;
    } catch (e) {
      if (e instanceof ApiError) throw e;
      throw new ApiError(0, e instanceof Error ? e.message : "Upload failed");
    } finally {
      clearTimeout(timer);
    }
  },

  /** Upload a local video (from expo-image-picker) to `POST /api/uploads/video`.
   *  Same fetch+FormData approach as image(); a longer timeout since clips are big. */
  async video(localUri: string): Promise<UploadResult> {
    const name = localUri.split("/").pop() || `upload-${Date.now()}.mp4`;
    const ext = (name.split(".").pop() || "mp4").toLowerCase();
    const type = ext === "mov" ? "video/quicktime" : ext === "webm" ? "video/webm" : "video/mp4";

    const form = new FormData();
    form.append("file", { uri: localUri, name, type } as unknown as Blob);

    const token = getAuthToken();
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 180000);
    try {
      const res = await fetch(`${API_BASE}/api/uploads/video`, {
        method: "POST",
        headers: {
          Accept: "application/json",
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
        body: form,
        signal: controller.signal,
      });
      const text = await res.text();
      const data = text ? JSON.parse(text) : {};
      if (!res.ok) {
        throw new ApiError(res.status, (data as { message?: string })?.message || `Upload failed (${res.status})`, data);
      }
      return data as UploadResult;
    } catch (e) {
      if (e instanceof ApiError) throw e;
      throw new ApiError(0, e instanceof Error ? e.message : "Upload failed");
    } finally {
      clearTimeout(timer);
    }
  },

  /** Upload several local images in sequence, returning their hosted URLs. */
  async images(localUris: string[]): Promise<string[]> {
    const urls: string[] = [];
    for (const uri of localUris) {
      const { url } = await this.image(uri);
      urls.push(url);
    }
    return urls;
  },
};

// ---------------------------------------------------------------- FermachiAI
/**
 * In-app AI assistant. The backend injects the user's farms into the prompt and
 * auto-sets the conversation title from the first user message. Sending a
 * message is a NON-streaming request: the assistant reply comes back in one
 * response (RN/Expo Go streaming/SSE is unreliable, so we await the full reply).
 */
export const AiApi = {
  async list() {
    const r = await http.get<Paginated<AiConversation>>("/ai/conversations");
    return r.data.data;
  },
  /** One page of saved chats (full envelope) for the infinite list screen. */
  async page(page = 1) {
    const r = await http.get<Paginated<AiConversation>>("/ai/conversations", { params: { page } });
    return r.data;
  },
  async create(title?: string) {
    const r = await http.post<Envelope<AiConversation>>("/ai/conversations", title ? { title } : {});
    return r.data.data;
  },
  async get(id: number) {
    const r = await http.get<Envelope<AiConversation>>(`/ai/conversations/${id}`);
    return r.data.data;
  },
  async remove(id: number) {
    await http.delete(`/ai/conversations/${id}`);
  },
  /**
   * Send a user message. The backend returns 202 and generates the reply on its
   * queue; the answer streams back over the user's private channel as
   * `ai.reply.delta` chunks then `ai.reply.done` (see the AI chat screen).
   */
  async send(id: number, content: string, attachment_url?: string | null) {
    const r = await http.post<{ conversation: AiConversation }>(
      `/ai/conversations/${id}/messages`,
      { content, attachment_url: attachment_url ?? undefined },
    );
    return r.data;
  },
  /** Stub-activate the FermachiAI subscription (payments not wired yet). */
  async subscribe() {
    const r = await http.post<Envelope<User>>("/ai/subscribe", {});
    return r.data.data;
  },
};

// ---------------------------------------------------------------- Notifications
export const NotificationApi = {
  async list() {
    const r = await http.get<{ data: AppNotification[]; unread_count: number }>("/notifications");
    return r.data;
  },
  /** One page of notifications (full envelope + unread_count) for the infinite list. */
  async page(page = 1) {
    const r = await http.get<Paginated<AppNotification> & { unread_count: number }>("/notifications", {
      params: { page },
    });
    return r.data;
  },
  async markRead(id: string) {
    await http.patch(`/notifications/${id}/read`, {});
  },
  async markAllRead() {
    await http.patch("/notifications/read-all", {});
  },
  async registerDevice(token: string, platform: "ios" | "android" | "web", device_name?: string) {
    await http.post("/device-tokens", { token, platform, device_name });
  },
};

// ---------------------------------------------------------------- Site settings
export type SocialPlatform =
  | "instagram" | "facebook" | "whatsapp" | "telegram"
  | "tiktok" | "youtube" | "linkedin" | "x" | "website";

export interface ContactSettings {
  phone: string | null;
  email: string | null;
  whatsapp: string | null;
  address: string | null;
  socials: { platform: SocialPlatform; url: string }[];
}

export const SettingsApi = {
  /** The admin-managed contact block (phone, email, socials). Public. */
  async contact() {
    const r = await http.get<Envelope<ContactSettings>>("/settings/contact");
    return r.data.data;
  },
};

export { data };
