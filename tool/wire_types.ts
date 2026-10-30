// Wire types matching the Fermachi Laravel backend.
// Unified-accounts marketplace: every user is a "member"; some are also admins.
// Listings span rentals, services and goods.

export type Role = "member" | "admin";

export type ListingType = "rental" | "service" | "goods";

export type BookingKind = "booking" | "order";

export type BookingStatus =
  | "pending"
  | "accepted"
  | "declined"
  | "scheduled"
  | "in_progress"
  | "completed"
  | "cancelled";

export type ListingStatus =
  | "available"
  | "busy"
  | "maintenance"
  | "inactive"
  | "out_of_stock";

/** Our own members' listings, or an imported partner catalogue (referral only). */
export type ListingSource = "fermachi" | "tapagro";

export type PriceUnit =
  | "per_hour"
  | "per_day"
  | "per_hectare"
  | "per_trip"
  | "per_item"
  | "per_kg";

export type PaymentMethod = "cash" | "mobile_money" | "card" | "bank_transfer";

export type PaymentStatus =
  | "pending"
  | "processing"
  | "held"
  | "completed"
  | "failed"
  | "refunded";

export interface User {
  id: number;
  name: string;
  /** Optional contact detail since the phone-first switch; often null. */
  email: string | null;
  /** E.164. The sign-in identity. Null only on a closed/anonymized account. */
  phone: string | null;
  avatar_url: string | null;
  roles: Role[];
  country: string | null;
  /** A config/cities.php slug (Azerbaijan's places). */
  region: string | null;
  /** The region's name in the request language. */
  region_label?: string | null;
  /** App language synced from the client; drives notification/push language. */
  locale: string | null;
  home_lat: string | number | null;
  home_lng: string | number | null;
  rating_avg: number;
  rating_count: number | null;
  is_active: boolean | null;
  /** Whether the member has proven their phone by SMS. Gates ordering/selling. */
  phone_verified?: boolean;
  /** Identity proven with SIMA; required to bid at auction. */
  sima_verified?: boolean;
  sima_name?: string | null;
  /** How the member self-identified at signup (fermer / təchizatçı). */
  is_farmer?: boolean;
  is_seller?: boolean;
  /** Tractor side (FLOWS.md "Traktor işi"); owner/operator need admin approval. */
  is_tractor_owner?: boolean;
  is_operator?: boolean;
  owner_status?: ApprovalState;
  operator_status?: ApprovalState;
  owner_rejection_reason?: string | null;
  operator_rejection_reason?: string | null;
  /** True once they may publish a Goods listing (a VÖEN on the seller profile). */
  can_sell_goods?: boolean;
  /** The supplier business identity, present when eager-loaded (e.g. /me). */
  seller_profile?: SellerProfile | null;
  /** A tractor owner's identity (themselves and admins only). */
  owner_profile?: OwnerProfile | null;
  created_at: string;
}

/** Who stands behind a tractor owner's account, and whether they drive. */
export interface OwnerProfile {
  /** company | person */
  kind: string;
  business_name: string | null;
  voen: string | null;
  /** Masked (•••••7P) on the member's own view. */
  fin: string | null;
  has_id_document: boolean;
  drives_self: boolean;
}

/** A selling member's (təchizatçı) minimal business identity. */
export interface SellerProfile {
  business_name: string;
  voen: string | null;
  has_voen: boolean;
  /** Top-level Goods categories they sell in. */
  categories: { id: number; slug: string; name: string; icon: string | null }[];
}

/**
 * How to reach the seller behind an imported listing. Served only by
 * /listings/{id}/contact, never as part of a Listing, so the numbers stay out
 * of payloads that could be harvested in bulk.
 */
export interface ListingContact {
  seller: string | null;
  phones: { display: string; tel: string | null }[];
  email: string | null;
  website: string | null;
  address: string | null;
  delivery_cities: string[];
}

/**
 * The three shelves the marketplace browses by.
 *
 * Distinct from `ListingType`, which says how a listing is transacted. Nobody
 * shops that way: a tractor to rent and a tractor for sale are both "Texnika",
 * though their types are `rental` and `goods`.
 */
export type Segment = "machinery" | "services" | "supplies";

/** Ids of the machinery-for-sale root and everything under it. */
export function machinerySaleIds(categories: Category[]): Set<number> {
  const out = new Set<number>();
  const collect = (c: Category) => {
    out.add(c.id);
    (c.children ?? []).forEach(collect);
  };
  const find = (list: Category[]): void => {
    for (const c of list) {
      if (c.slug === "machinery-sale") collect(c);
      else find(c.children ?? []);
    }
  };
  find(categories);
  return out;
}

/** Whether a category belongs on the given shelf. */
export function categoryInSegment(c: Category, segment: Segment, saleIds: Set<number>): boolean {
  if (segment === "machinery") return c.type === "rental" || saleIds.has(c.id);
  if (segment === "services") return c.type === "service";
  return c.type === "goods" && !saleIds.has(c.id);
}

export interface Category {
  id: number;
  parent_id: number | null;
  type: ListingType;
  name: string;
  slug: string;
  default_price_unit: PriceUnit | null;
  icon: string | null;
  description: string | null;
  is_active: boolean;
  /** Ordered through the tractor-job flow, not as an open request (once it's open). */
  tractor_work?: boolean;
  /** Nested subtree (three levels max); present on the categories index. */
  children?: Category[];
}

/** One segment of a listing's category breadcrumb (root -> leaf). */
export interface CategoryPathNode {
  id: number;
  name: string;
  slug: string;
}

export type EquipmentTrackingStatus = "coming_soon" | "manual" | "live";

/** A machine the user owns. `category` is the type (a rental category) or null
 *  for a free-text "Other"; `functions` are the service categories it performs. */
export interface Equipment {
  id: number;
  name: string;
  /** False for a company tractor I'm assigned to drive (Şirkət operatorları). */
  is_mine?: boolean;
  /** The company, only when the tractor isn't mine. */
  owner?: PersonRef | null;
  /** Who may drive it (the owner's view only). */
  operators?: PersonRef[];
  serial_number: string | null;
  category_id: number | null;
  type_other: string | null;
  /** Slug of the equipment type category, or "other". */
  type_slug: string;
  /** Display name of the type (category name, or the free-text "Other" label). */
  type_name: string;
  category: Category | null;
  functions: Category[];
  function_ids: number[];
  tracking_status: EquipmentTrackingStatus;
  last_lat: number | null;
  last_lng: number | null;
  last_location_at: string | null;
  is_active: boolean;
  /** The admin's check (tractors; other types come approved). */
  has_texpasport?: boolean;
  has_texpasport_back?: boolean;
  approval_status?: ApprovalStatus | null;
  approval_reason?: string | null;
  reviewed_at?: string | null;
  notes: string | null;
  created_at: string;
  /** Tractor details and per-work rates. */
  services?: EquipmentService[];
  make?: string | null;
  model?: string | null;
  year?: number | null;
  horsepower?: number | null;
  plate_number?: string | null;
  photos?: string[];
  base_lat?: number | null;
  base_lng?: number | null;
  service_radius_km?: number | null;
  ha_per_day?: number | null;
}

/** One work a machine does, with its own rate and pace. */
export interface EquipmentService {
  category_id: number;
  slug: string;
  name: string;
  price_per_ha: number | null;
  ha_per_day: number | null;
}

/** GeoJSON polygon geometry: { type:"Polygon", coordinates:[[[lng,lat],...]] }. */
export interface GeoJsonPolygon {
  type: "Polygon";
  coordinates: number[][][];
}

export interface Farm {
  id: number;
  name: string;
  address: string | null;
  /** A config/cities.php slug (Azerbaijan's places). */
  region: string | null;
  /** The region's name in the request language. */
  region_label?: string | null;
  country: string | null;
  latitude: number;
  longitude: number;
  size_hectares: number | null;
  primary_crop: string | null;
  soil_type: string | null;
  notes: string | null;
  boundary: GeoJsonPolygon | null;
  sectors?: Sector[];
  created_at: string;
}

/** A production sector a farm operates in (crops, livestock, dairy ...). */
export interface Sector {
  id: number;
  slug: string;
  name: string;
  icon: string | null;
}

export interface Listing {
  id: number;
  type: ListingType;
  category_id: number;
  category: Category | null;
  /** Breadcrumb root -> leaf, e.g. Gübrə › Kaliumlu gübrələr › Kalium sulfat. */
  category_path?: CategoryPathNode[];
  title: string;
  description: string | null;
  status: ListingStatus;
  price: number | null;
  price_unit: PriceUnit | null;
  currency: string;
  unit: string | null;
  quantity_available: number | null;
  location: {
    /** City/district slug (see City) and its name in the caller's locale. */
    city?: string | null;
    city_name?: string | null;
    lat: number | null;
    lng: number | null;
    service_radius_km: number | null;
  };
  distance_km: number | null;
  attributes: Record<string, unknown>;
  rating_avg: number;
  rating_count: number;
  photo_url: string | null;
  /** All listing images (falls back to [photo_url] from older data). */
  photos: string[];
  /** Optional short product video (hosted URL), one per listing. */
  video_url: string | null;
  /** Moderation state: hidden from public discovery until "approved". */
  approval_status?: ApprovalStatus;
  approved_at?: string | null;
  /** When it last went to the moderation queue (admin lists). */
  submitted_at?: string | null;
  created_at?: string | null;
  /** Admin review of a pending listing: its place in the queue. */
  queue?: ModerationQueue | null;
  rejection_reason?: string | null;
  /** Paid promotion: true while the promotion window is active (floats to top). */
  is_premium?: boolean;
  /** ISO timestamp the premium promotion runs until, or null when not promoted. */
  premium_until?: string | null;
  /** fixed (default) or auction. Auction lots live under the Hərrac screens. */
  sale_mode?: SaleMode;
  /** reparable | parts | scrap, on an auction lot. */
  lot_grade?: LotGrade | null;
  /** The lot's current auction run, when the endpoint eager-loads it. */
  auction?: AuctionSummary | null;
  /** Where the listing came from. Our own members post "fermachi" listings. */
  source?: ListingSource;
  /**
   * Imported from a partner catalogue. Renders as a normal card but cannot be
   * ordered: the detail screen reveals the seller's contact details instead,
   * and the server rejects any booking against it.
   */
  is_external?: boolean;
  /** The partner's product page. Null for sources that do not link out. */
  external_url?: string | null;
  /** The partner shop's name, shown where a provider name normally goes. */
  external_store_name?: string | null;
  /** Null on imported listings: no Fermachi member stands behind them. */
  provider: User | null;
}

export type ApprovalStatus = "pending" | "approved" | "rejected";

/** How a listing is sold: at its price, or to the highest bidder (Hərrac). */
export type SaleMode = "fixed" | "auction";

/**
 * What a lot is worth buying for. Three different markets: a farmer wanting
 * a machine, a shop wanting a donor unit, a yard buying by weight.
 */
export type LotGrade = "reparable" | "parts" | "scrap";

/** How a key component rated at inspection. */
export type ConditionRating = "works" | "repair" | "broken" | "unknown";

export type AuctionEventStatus = "draft" | "scheduled" | "live" | "closed" | "cancelled";

/** A sale: the dated catalogue lots belong to, and the countdown to it. */
export interface AuctionEvent {
  id: number;
  slug: string;
  title: string;
  description: string | null;
  location: string | null;
  lat: number | null;
  lng: number | null;
  photo_url: string | null;
  status: AuctionEventStatus;
  starts_at: string | null;
  ends_at: string | null;
  seconds_until_start: number;
  seconds_until_end: number;
  lot_interval_seconds: number;
  inspection_note: string | null;
  lot_count: number | null;
  lots?: Auction[];
  server_time: string;
}

export type AuctionStatus =
  | "draft"
  | "scheduled"
  | "live"
  | "sold"
  | "reserve_not_met"
  | "unsold"
  | "cancelled"
  | "unpaid";

/** The auction summary embedded in a Listing (its current or latest run). */
export interface AuctionSummary {
  id: number;
  status: AuctionStatus;
  starting_price: number;
  current_price: number | null;
  min_next_bid: number;
  buy_now_price: number | null;
  can_buy_now: boolean;
  bid_count: number;
  ends_at: string | null;
  reserve_met: boolean | null;
  has_reserve: boolean;
  duration_days: number;
  scheduled_start_at: string | null;
  /** Only the seller and admins receive the reserve itself. */
  reserve_price?: number | null;
}

/** One row of a lot's public history. The bidder is only ever an alias. */
export interface AuctionBid {
  id: number;
  alias_no: number;
  amount: number;
  kind: "bid" | "auto";
  created_at: string;
  is_me: boolean;
}

/**
 * One auction run. The viewer block (my_max_bid, am_leading…) is present only
 * for the member asking; `reserve_price` only for the seller or an admin;
 * `order` only for the seller, the winner or an admin.
 */
export interface Auction {
  id: number;
  status: AuctionStatus;
  /** Admin lists: why the work inbox flagged it. */
  attention_reason?: string | null;
  currency: string;
  listing_id: number;
  listing?: Listing;
  seller_id: number;
  /** The sale this lot belongs to, and its turn in the closing order. */
  event_id: number | null;
  event?: AuctionEvent | null;
  lot_number: number | null;
  starting_price: number;
  current_price: number | null;
  min_next_bid: number;
  increment: number;
  bid_count: number;
  bidder_count: number;
  /** Take it outright instead of waiting; `can_buy_now` says if it is still on. */
  buy_now_price: number | null;
  can_buy_now: boolean;
  bought_now_at: string | null;
  has_reserve: boolean;
  reserve_met: boolean | null;
  duration_days: number | null;
  scheduled_start_at: string | null;
  starts_at: string | null;
  ends_at: string | null;
  original_ends_at: string | null;
  extension_count: number;
  is_extended: boolean;
  seconds_left: number;
  closed_at: string | null;
  reserve_decision_due_at: string | null;
  payment_due_at: string | null;
  leading_alias_no: number | null;
  winner_alias_no: number | null;
  hammer_price: number | null;
  watchers_count: number | null;
  /** The API's clock at response time; the countdown corrects against it. */
  server_time: string;
  my_alias_no?: number | null;
  my_max_bid?: number | null;
  am_leading?: boolean;
  i_won?: boolean;
  is_watching?: boolean | null;
  is_seller?: boolean;
  can_bid?: boolean;
  /** The viewer must verify with SIMA before they can bid or buy. */
  needs_sima?: boolean;
  can_buy_now_now?: boolean;
  can_cancel?: boolean;
  can_accept_reserve?: boolean;
  can_relist?: boolean;
  reserve_price?: number | null;
  /** Which attempt this run is, and the lot's total. Seller and admin only. */
  run_no?: number | null;
  runs_used?: number | null;
  runs_allowed?: number | null;
  order?: {
    id: number;
    reference: string;
    status: BookingStatus;
    is_funded: boolean | null;
    is_completed: boolean;
  } | null;
}

/** What placing a bid did, alongside the fresh auction. */
export interface BidOutcome {
  am_leading: boolean;
  reason: "leading" | "raised" | "outbid" | "tie_lost";
  extended: boolean;
}

/** The live payload on the public `auction.{id}` channel. */
export interface BidPlacedPayload {
  auction_id: number;
  status: AuctionStatus;
  current_price: number | null;
  min_next_bid: number;
  increment: number;
  bid_count: number;
  bidder_count: number;
  ends_at: string | null;
  extension_count: number;
  extended: boolean;
  reserve_met: boolean | null;
  leading_alias_no: number | null;
  server_time: string;
  last_bid: AuctionBid;
}

/** Admin-managed promo banner shown in the dashboard carousel. */
/** Our own vocabulary for the sky, so a provider swap never reaches the client. */
export type WeatherCondition =
  | "clear"
  | "partly_cloudy"
  | "cloudy"
  | "rain"
  | "storm"
  | "snow"
  | "fog";

/** What the advice is about, so the card can pick an icon. */
export type WeatherAdviceKey = "frost" | "rain" | "wind" | "heat" | "calm";

export interface WeatherDay {
  /** ISO date; the client formats it in its own locale. */
  date: string;
  min_c: number;
  max_c: number;
  wind_kmh: number;
  rain_chance: number;
  condition: WeatherCondition;
}

export interface Weather {
  /** The farm's name when there is one, else the nearest settlement. */
  place: string | null;
  /** The settlement, never the farm's name (the home chip). */
  town?: string | null;
  source: "farm" | "home";
  lat: number;
  lng: number;
  temperature_c: number;
  feels_like_c: number;
  wind_kmh: number;
  humidity: number;
  condition: WeatherCondition;
  /** The one line worth reading, already localized by the API. */
  advice: { key: WeatherAdviceKey; message: string };
  days: WeatherDay[];
}

export interface Banner {
  id: number;
  title: string | null;
  /** False when the artwork carries its own headline: the title is then alt text only. */
  show_title: boolean;
  image_url: string;
  /** The picture's own proportions; the slot follows them, within limits. */
  image_width?: number | null;
  image_height?: number | null;
  /** The visible rectangle, in fractions of the original. Null shows all of it. */
  crop?: { x: number; y: number; w: number; h: number } | null;
  /** Where a tap navigates: an in-app path (e.g. "/discover") or a full URL. */
  link_url: string | null;
  is_active: boolean;
  sort_order: number;
  created_at: string;
}

export interface Booking {
  id: number;
  reference: string;
  /** Admin lists: why the work inbox flagged it. */
  attention_reason?: string | null;
  // ---- Tractor jobs (kind "tractor_job"; FLOWS.md "Traktor işi") ----
  stage?: string | null;
  /** How the farmer pays: cash | bank_transfer | card, null before paying. */
  payment_method?: string | null;
  window_start?: string | null;
  window_end?: string | null;
  price_min_per_ha?: number | null;
  price_max_per_ha?: number | null;
  price_per_ha?: number | null;
  start_date?: string | null;
  end_date?: string | null;
  proposed_start_date?: string | null;
  proposed_end_date?: string | null;
  dates_proposed_by?: number | null;
  funding_due_at?: string | null;
  operator_rate_per_ha?: number | null;
  operator_pay?: number | null;
  offers_count?: number | null;
  reference_price_per_ha?: number | null;
  /** First come, first served: the price the farmer ordered at, and its total. */
  offered_price_per_ha?: number | null;
  offered_total?: number | null;
  /** Open-jobs feed: whether I can take it, else why (not_approved, no_tractor, too_far, work_not_done). */
  can_take?: boolean | null;
  cannot_take_reason?: string | null;
  /** My widest tractor radius (open-jobs feed). */
  reach_km?: number | null;
  my_role?: string | null;
  tractor?: JobTractor | null;
  operator?: User | null;
  matching_equipment?: MatchingTractor[];
  my_offer?: JobOffer | null;
  /** Earliest the work may start (tractor jobs: the first work day). */
  startable_at?: string | null;
  billed_hectares?: number | null;
  owner_net?: number | null;
  commission_amount?: number | null;
  refunded_amount?: number | null;
  review_targets?: ReviewTarget[];
  /** The shared user-to-user conversation for this booking's chat, if started. */
  conversation_id?: number | null;
  kind: BookingKind;
  status: BookingStatus;
  /** Set when the order settles a won auction (5% commission, pay-by deadline). */
  auction_id?: number | null;
  auction_payment_due_at?: string | null;
  /** True when this is an open request not yet tied to a listing/provider. */
  is_open?: boolean;
  /** Distance in km from the query point (set by /requests/open). */
  distance_km?: number | null;
  currency: string | null;
  quantity: number | null;
  unit_price: number | null;
  estimated_hectares: number | null;
  actual_hectares: number | null;
  estimated_hours: number | null;
  actual_hours: number | null;
  quoted_price: number | null;
  /** Price both sides locked in; the job can't start (and the bill is fixed) once set. */
  agreed_price: number | null;
  /** User id of whoever made the current `quoted_price` proposal. */
  price_proposed_by: number | null;
  price_agreed_at: string | null;
  final_price: number | null;
  /** Late-cancellation fee owed (set when cancelling inside the free window). */
  cancellation_fee?: number | null;
  /** Goods orders: pickup (free) | seller_delivery (fee) | platform (soon). */
  delivery_method?: "pickup" | "seller_delivery" | "platform" | null;
  delivery_fee?: number | null;
  /** What the customer owes right now (price + delivery + buyer fee, or the cancel fee). */
  total_due?: number | null;
  /** Buyer-side commission (0 today; the buyer pays no service fee), and its rate. */
  buyer_commission_rate?: number;
  buyer_fee?: number | null;
  /** Seller-side commission rate (e.g. 0.20) and the provider's net after it. */
  commission_rate?: number;
  provider_net?: number | null;
  /** FREE cancellation deadline; later cancellations incur the fee. */
  cancellable_until: string | null;
  /** The escrow has been RELEASED to the provider (held → completed). */
  is_paid?: boolean;
  /** The buyer has funded escrow (money held or released). */
  is_funded?: boolean;
  /** The provider has confirmed their side is done. */
  provider_done_at?: string | null;
  /** The customer has confirmed the job is done (releases the escrow). */
  customer_done_at?: string | null;
  /** The current user already left a review – hide the review action. */
  has_my_review?: boolean;
  notes: string | null;
  completion_notes: string | null;
  cancellation_reason: string | null;
  requested_at: string | null;
  scheduled_for: string | null;
  /** A schedule-change proposal awaiting the other side's consent. */
  proposed_scheduled_for: string | null;
  /** Pending + scheduled time already passed → can no longer be accepted. */
  is_expired?: boolean;
  started_at: string | null;
  completed_at: string | null;
  cancelled_at: string | null;
  location: {
    lat: number | null;
    lng: number | null;
    address: string | null;
    /** The field to work (GeoJSON Polygon): drawn with the order, else the farm's. */
    boundary?: Record<string, unknown> | null;
    /** The nearest place on our list ("Lənkəran"). */
    region_label?: string | null;
  } | null;
  customer?: User;
  provider?: User | null;
  farm?: Farm | null;
  category?: Category | null;
  listing?: Listing | null;
}

export interface Payment {
  id: number;
  reference: string;
  booking_id: number;
  /** Admin lists: the order and the people behind the payment. */
  booking?: PaymentBookingRef | null;
  payer?: PersonRef | null;
  payee?: PersonRef | null;
  amount: number;
  currency: string;
  /** Cash tractor jobs: the owner owes us commission_amount. */
  commission_amount?: number | null;
  commission_owed?: boolean;
  /** A bank transfer: our account to send it to. */
  bank_details?: BankDetails | null;
  method: PaymentMethod;
  provider: string | null;
  /** Redirect providers (United Payment): the hosted page to send the buyer to. */
  checkout_url?: string | null;
  provider_reference: string | null;
  status: PaymentStatus;
  /** What the charge was for (booking_payment | listing_premium | ai_subscription …). */
  purpose?: string | null;
  processed_at: string | null;
  created_at?: string | null;
  refunded_at: string | null;
  refunded_amount: number | null;
}

/** Our account for tractor-job bank transfers (admin contact settings). */
export interface BankDetails {
  bank_name: string | null;
  bank_iban: string | null;
  bank_recipient: string | null;
  bank_voen: string | null;
}

export interface Review {
  id: number;
  booking_id: number;
  rating: number;
  comment: string | null;
  direction: string;
  reviewer?: User;
  reviewee?: User;
  listing_id: number | null;
  created_at: string;
}

export interface Message {
  id: number;
  conversation_id: number;
  sender?: User;
  sender_id: number;
  body: string;
  attachment_url: string | null;
  created_at: string;
}

export interface Conversation {
  id: number;
  booking_id: number | null;
  subject: string | null;
  last_message_at: string | null;
  /** Messages from others since my last read (list endpoint only). */
  unread_count?: number;
  participants?: User[];
  messages?: Message[];
  /** The newest message, for the list's preview line (list endpoint only). */
  last_message?: ConversationLastMessage | null;
}

export interface ConversationLastMessage {
  body: string | null;
  has_attachment: boolean;
  sender_id: number;
  created_at: string | null;
}

export interface SupportMessage {
  id: number;
  support_thread_id: number;
  sender?: User;
  sender_id: number;
  body: string | null;
  attachment_url?: string | null;
  created_at: string;
}

export interface SupportThread {
  id: number;
  user?: User;
  status: "open" | "resolved";
  resolved_at?: string | null;
  /** Member's 1–5 rating of a resolved session (null until rated). */
  rating?: number | null;
  feedback?: string | null;
  last_message_at: string | null;
  unread_count: number;
  latest_message?: SupportMessage | null;
  messages?: SupportMessage[];
}

export interface AppNotification {
  id: string;
  type: string;
  data: Record<string, unknown>;
  read_at: string | null;
  created_at: string;
}

// ---------------------------------------------------------------- FermachiAI
export type AiRole = "user" | "assistant";

export interface AiMessage {
  id: number;
  role: AiRole;
  content: string;
  /** Image the farmer attached to ask about (hosted URL), user messages only. */
  attachment_url?: string | null;
  created_at: string;
}

export interface AiConversation {
  id: number;
  title: string | null;
  last_message_at: string | null;
  created_at: string;
  message_count: number;
  /** Present on the show endpoint (GET /ai/conversations/{id}). */
  messages?: AiMessage[];
}

export interface Paginated<T> {
  data: T[];
  links?: {
    first: string | null;
    last: string | null;
    prev: string | null;
    next: string | null;
  };
  meta?: {
    current_page: number;
    last_page: number;
    per_page: number;
    total: number;
  };
}

export interface Envelope<T> {
  data: T;
}

export interface AuthResponse {
  token: string;
  user: User;
}

/** A city or district a listing can be placed in (GET /cities). */
export interface City {
  slug: string;
  name: { az: string; en: string; ru: string };
  /** Town centre. */
  lat: number;
  lng: number;
}

// ---- Admin work inbox & action log ----

export interface ModerationQueue {
  position: number;
  total: number;
  prev_id: number | null;
  next_id: number | null;
}

export interface PaymentBookingRef {
  id: number;
  reference: string;
  status: string;
}

export interface PersonRef {
  id: number;
  name: string;
}

export interface AdminInboxCounts {
  listings_pending: number;
  support_awaiting: number;
  bookings_attention: number;
  auctions_attention: number;
  /** Owners and operators waiting for approval. */
  approvals_pending?: number;
  total: number;
}

export interface AdminActivityActor {
  id: number;
  name: string;
  avatar_url: string | null;
}

export interface AdminActivitySubject {
  type: string;
  id: number | null;
  label: string | null;
}

export interface AdminActivity {
  id: number;
  action: string;
  actor: AdminActivityActor | null;
  subject: AdminActivitySubject;
  meta: Record<string, unknown>;
  created_at: string;
}

// ---- Tractor jobs ----

export type ApprovalState = "none" | "pending" | "approved" | "rejected";

/** A tractor work with its reference economics per hectare. */
export interface TractorService {
  id: number;
  category_id: number;
  slug: string;
  name: string;
  parent_slug: string | null;
  reference_price_per_ha: number;
  fuel_l_per_ha: number;
  operator_rate_per_ha: number | null;
  icon: string | null;
  /** Admin-uploaded photo; null = the app's bundled one (Photos.forService). */
  image_url?: string | null;
  /** Months 1–12 it is in season. */
  season_months?: number[];
  /** In season this month (Baku). */
  in_season?: boolean;
  parent_name?: string | null;
  /** Tractor jobs posted for it in the last 90 days (public catalogue only). */
  orders_last_90d?: number;
  sort_order: number;
}

export interface OperatorProfile {
  experience_years: number | null;
  licence_number: string | null;
  licence_photo_url: string | null;
  /** A private licence upload is on file (admins open it via a short link). */
  has_licence_document?: boolean;
  bio: string | null;
  home_lat: number | null;
  home_lng: number | null;
  radius_km: number;
  is_available: boolean;
  min_rate_per_ha: number | null;
  machine_type_ids?: number[];
  machine_types?: Category[];
}

/** The tractor on a job (summary). */
export interface JobTractor {
  id: number;
  name: string;
  make: string | null;
  model: string | null;
  year: number | null;
  horsepower: number | null;
  plate_number: string | null;
}

/** One of my tractors that fits a nearby job. */
export interface MatchingTractor {
  id: number;
  name: string;
  rate: number | null;
  distance_km: number;
  free: boolean;
  busy?: BusyRange[];
  /** Whole days the tractor needs for the area (at least one). */
  days_needed?: number;
  /** The first run of free days in the window (Y-m-d), prefilled in the offer. */
  suggested_start?: string | null;
  suggested_end?: string | null;
}

export interface JobOfferTractor {
  id: number;
  name: string;
  make: string | null;
  model: string | null;
  year: number | null;
  horsepower: number | null;
  photos: string[];
}

/** An owner's offer on a tractor job. */
export interface JobOffer {
  id: number;
  booking_id: number;
  status: string;
  price_per_ha: number;
  start_date: string;
  end_date: string;
  self_operated: boolean;
  note: string | null;
  total_price: number | null;
  outside_range: boolean;
  provider?: User | null;
  equipment: JobOfferTractor | null;
  created_at: string | null;
}

/** A person on an invite (no contacts). */
export interface InvitePerson {
  id: number;
  name: string;
  avatar_url: string | null;
  rating_avg: number;
  rating_count: number;
}

/** The job an invite is for, in short. */
export interface InviteJob {
  id: number;
  reference: string;
  category: { id: number; slug: string; name: string } | null;
  hectares: number;
  start_date: string | null;
  end_date: string | null;
  place: string | null;
  tractor: { id: number; name: string; make: string | null; model: string | null; horsepower: number | null } | null;
}

/** An owner's invite to an operator to drive a job. */
export interface OperatorInvite {
  id: number;
  booking_id: number;
  status: string;
  rate_per_ha: number;
  total_pay: number;
  expires_at: string | null;
  responded_at: string | null;
  created_at: string | null;
  distance_km: number | null;
  owner: InvitePerson | null;
  operator: InvitePerson | null;
  job: InviteJob;
}

/** An operator the owner can invite. */
export interface OperatorCandidate {
  id: number;
  name: string;
  avatar_url: string | null;
  rating_avg: number;
  rating_count: number;
  experience_years: number | null;
  min_rate_per_ha: number | null;
  machine_types: string[];
  distance_km: number;
}

/** Someone I can rate on a finished tractor job. */
export interface ReviewTarget {
  id: number;
  name: string;
  role: string;
  reviewed: boolean;
}

/** One of an applicant owner's tractors, as entered. */
export interface TractorAccountTractor {
  id: number;
  name: string;
  make: string | null;
  model: string | null;
  year: number | null;
  horsepower: number | null;
  plate_number: string | null;
  serial_number: string | null;
  photo_url: string | null;
  notes: string | null;
  is_active?: boolean;
  /** The admin's check of this tractor. */
  approval_status?: ApprovalStatus | null;
  approval_reason?: string | null;
  has_texpasport?: boolean;
  has_texpasport_back?: boolean;
}

/** An owner's company as admins review it. */
export interface TractorAccountOwner {
  status: string;
  /** company | person */
  kind: string | null;
  business_name: string | null;
  voen: string | null;
  fin: string | null;
  has_id_document: boolean;
  drives_self: boolean;
  tractors: number;
  tractors_pending?: number;
  /** Each tractor as the owner entered it, to check before approving. */
  tractor_list?: TractorAccountTractor[];
  reviewed_at: string | null;
  rejection_reason: string | null;
  submitted_at: string | null;
}

/** An operator's licence and profile as admins review it. */
export interface TractorAccountOperator {
  status: string;
  profile: OperatorProfile | null;
  has_licence_document: boolean;
  reviewed_at: string | null;
  rejection_reason: string | null;
  submitted_at: string | null;
}

/** One account's tractor side (admin approvals). */
export interface TractorAccount {
  user: User;
  /** Every tractor of the account (also for an operator-only account). */
  tractor_list?: TractorAccountTractor[];
  tractor_strikes: number;
  /** The person's ID card, also when the owner side is off. */
  has_id_document?: boolean;
  owner: TractorAccountOwner | null;
  operator: TractorAccountOperator | null;
}

/** Demand by month (index 0 = January), hectares. */
export interface PlanningDemand {
  open: number[];
  won_by_others: number[];
  mine: number[];
  last_year: number[];
}

/** One work in the owner's planning view. */
export interface PlanningService {
  category_id: number;
  slug: string;
  name: string;
  reference_price_per_ha: number;
  my_price_per_ha: number | null;
  price_per_ha: number;
  fuel_l_per_ha: number;
  fuel_cost_per_ha: number;
  operator_per_ha: number;
  commission_per_ha: number;
  net_per_ha: number;
  demand: PlanningDemand;
}

/** One of my tractors: capacity and booked hectares by month. */
export interface PlanningTractor {
  id: number;
  name: string;
  make: string | null;
  model: string | null;
  horsepower: number | null;
  ha_per_day: number;
  ha_per_day_estimated: boolean;
  capacity_per_month: number;
  booked: number[];
}

/** The owner's year (FLOWS.md "Traktor işi" → Planning). */
export interface OwnerPlanning {
  year: number;
  fuel_price_per_l: number;
  commission_rate: number;
  working_days_per_month: number;
  services: PlanningService[];
  tractors: PlanningTractor[];
}

/** Days a tractor is already committed. */
export interface BusyRange {
  start: string;
  end: string;
}

/** One of a company's operators (GET /crew). */
export interface CrewMember {
  id: number;
  name: string;
  phone: string | null;
  avatar_url: string | null;
  equipment_ids: number[];
}

/** GET /crew/lookup: whether a phone has an account. */
export interface CrewLookup {
  exists: boolean;
  name: string | null;
}
