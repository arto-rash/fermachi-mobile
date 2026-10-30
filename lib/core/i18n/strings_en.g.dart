///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<SlangLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [SlangLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<SlangLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: SlangLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<SlangLocale, Translations> _meta;
	@override TranslationMetadata<SlangLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<SlangLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$onboarding$en onboarding = _Translations$onboarding$en._(_root);
	@override late final _Translations$tour$en tour = _Translations$tour$en._(_root);
	@override late final _Translations$listingModeration$en listingModeration = _Translations$listingModeration$en._(_root);
	@override late final _Translations$admin$en admin = _Translations$admin$en._(_root);
	@override late final _Translations$support$en support = _Translations$support$en._(_root);
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$brand$en brand = _Translations$brand$en._(_root);
	@override late final _Translations$legal$en legal = _Translations$legal$en._(_root);
	@override late final _Translations$map$en map = _Translations$map$en._(_root);
	@override late final _Translations$auth$en auth = _Translations$auth$en._(_root);
	@override late final _Translations$tabs$en tabs = _Translations$tabs$en._(_root);
	@override late final _Translations$home$en home = _Translations$home$en._(_root);
	@override late final _Translations$discover$en discover = _Translations$discover$en._(_root);
	@override late final _Translations$bookings$en bookings = _Translations$bookings$en._(_root);
	@override late final _Translations$listing$en listing = _Translations$listing$en._(_root);
	@override late final _Translations$myListings$en myListings = _Translations$myListings$en._(_root);
	@override late final _Translations$premium$en premium = _Translations$premium$en._(_root);
	@override late final _Translations$attribute$en attribute = _Translations$attribute$en._(_root);
	@override late final _Translations$external$en external = _Translations$external$en._(_root);
	@override late final _Translations$listingStatus$en listingStatus = _Translations$listingStatus$en._(_root);
	@override late final _Translations$newListing$en newListing = _Translations$newListing$en._(_root);
	@override late final _Translations$imagePicker$en imagePicker = _Translations$imagePicker$en._(_root);
	@override late final _Translations$video$en video = _Translations$video$en._(_root);
	@override late final _Translations$book$en book = _Translations$book$en._(_root);
	@override late final _Translations$requests$en requests = _Translations$requests$en._(_root);
	@override late final _Translations$booking$en booking = _Translations$booking$en._(_root);
	@override late final _Translations$farms$en farms = _Translations$farms$en._(_root);
	@override late final _Translations$messages$en messages = _Translations$messages$en._(_root);
	@override late final _Translations$profile$en profile = _Translations$profile$en._(_root);
	@override late final _Translations$notifications$en notifications = _Translations$notifications$en._(_root);
	@override late final _Translations$nav$en nav = _Translations$nav$en._(_root);
	@override late final _Translations$ai$en ai = _Translations$ai$en._(_root);
	@override late final _Translations$equipment$en equipment = _Translations$equipment$en._(_root);
	@override late final _Translations$weather$en weather = _Translations$weather$en._(_root);
	@override late final _Translations$auction$en auction = _Translations$auction$en._(_root);
	@override late final _Translations$priceUnitOption$en priceUnitOption = _Translations$priceUnitOption$en._(_root);
	@override late final _Translations$card$en card = _Translations$card$en._(_root);
	@override late final _Translations$news$en news = _Translations$news$en._(_root);
	@override late final _Translations$accountTypes$en accountTypes = _Translations$accountTypes$en._(_root);
	@override late final _Translations$ownerSetup$en ownerSetup = _Translations$ownerSetup$en._(_root);
	@override late final _Translations$operatorSetup$en operatorSetup = _Translations$operatorSetup$en._(_root);
	@override late final _Translations$tractorForm$en tractorForm = _Translations$tractorForm$en._(_root);
	@override late final _Translations$tractorJob$en tractorJob = _Translations$tractorJob$en._(_root);
	@override late final _Translations$adminTractor$en adminTractor = _Translations$adminTractor$en._(_root);
	@override late final _Translations$planning$en planning = _Translations$planning$en._(_root);
	@override late final _Translations$kiss$en kiss = _Translations$kiss$en._(_root);
	@override late final _Translations$payMethod$en payMethod = _Translations$payMethod$en._(_root);
	@override late final _Translations$crew$en crew = _Translations$crew$en._(_root);
}

// Path: onboarding
class _Translations$onboarding$en extends Translations$onboarding$az {
	_Translations$onboarding$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get skip => 'Skip';
	@override String get next => 'Next';
	@override String get getStarted => 'Get started';
	@override String get s1Title => 'Need a tractor? Call one.';
	@override String get s1Body => 'Order at a fixed price. The first owner to take it comes.';
	@override String get s2Title => 'Have a tractor? Earn.';
	@override String get s2Body => 'See every job and take the ones near you. You drive your own tractor.';
	@override String get s3Title => 'Your money is safe';
	@override String get s3Body => 'You pay by card and the money is held until the work is done.';
	@override String get s4Title => 'Your FermachiAI assistant';
	@override String get s4Body => 'Ask about your farm and get advice – in your own language.';
}

// Path: tour
class _Translations$tour$en extends Translations$tour$az {
	_Translations$tour$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => 'Let\'s get you started';
	@override String get welcomeBody => 'A quick look around. Tap "Skip" any time.';
	@override String get aiTitle => 'FermachiAI assistant';
	@override String get aiBody => 'Ask about your farm and get an instant answer.';
	@override String get weatherTitle => 'Weather and advice';
	@override String get weatherBody => 'The forecast for your place, with advice for field work.';
	@override String get auctionsTitle => 'Auctions';
	@override String get auctionsBody => 'Browse live lots and place bids.';
	@override String get searchTitle => 'Search';
	@override String get searchBody => 'Find machinery, services or supplies by name.';
	@override String get nearMeTitle => 'Near me';
	@override String get nearMeBody => 'Turn this on to see the closest listings first.';
	@override String get shelvesTitle => 'Sections';
	@override String get shelvesBody => 'Switch between machinery, services and supplies.';
	@override String get cardTitle => 'Listings';
	@override String get cardBody => 'Tap a listing for details, price and ordering.';
	@override String get messagesTitle => 'Messages';
	@override String get messagesBody => 'Farmers, owners and drivers chat here.';
	@override String get notificationsTitle => 'Notifications';
	@override String get notificationsBody => 'News about offers and jobs shows up here.';
	@override String get whatsappTitle => 'Write to us';
	@override String get whatsappBody => 'Questions? Message us directly on WhatsApp.';
	@override String get createTitle => 'The "+" button';
	@override String get createBody => 'Opens the menu of everything you can do.';
	@override String get servicesCreateTitle => 'Order, request, listing';
	@override String get servicesCreateBody => 'Order machinery, post a request for a job, or share your own listing.';
	@override String get servicesMoreTitle => 'More services';
	@override String get servicesMoreBody => 'Auctions, weather, FermachiAI, your farms, your equipment and support.';
	@override String get listingsTitle => 'My listings';
	@override String get listingsBody => 'Your own listings live here. Add a new one with this button.';
	@override String get requestsTitle => 'Nearby requests';
	@override String get requestsBody => 'See open jobs around you and claim them.';
	@override String get ordersTitle => 'My jobs';
	@override String get ordersBody => 'All your jobs are here. The ones waiting for you come first.';
	@override String get languageTitle => 'Language';
	@override String get languageBody => 'Switch the app language anytime: Azerbaijani, English, Russian.';
	@override String get profileLinksTitle => 'Your account';
	@override String get profileLinksBody => 'Farms, equipment, payments and notification settings.';
	@override String get supportTitle => 'Support';
	@override String get supportBody => 'Message us with any question. You can replay this tour here too.';
	@override String get doneTitle => 'All set';
	@override String get doneBody => 'That\'s everything. Replay the tour anytime from Profile.';
	@override String get welcomeStart => 'Let\'s start';
	@override String get next => 'Next';
	@override String get skip => 'Skip';
	@override String get done => 'Finish';
	@override String get replay => 'Replay the app tour';
	@override String get demoReplay => 'See the first-run intro';
	@override String get demoSeeSignup => 'See sign-up';
	@override String get demoSignupTitle => 'Sign up';
	@override String get demoSignupNote => 'This is how a new user registers. Preview only.';
	@override String get demoClose => 'Close';
	@override String get newsTitle => 'Farming news';
	@override String get newsBody => 'Ministry and sector news, updated daily.';
	@override String get homeTitle => 'Home';
	@override String get homeBody => 'Your next step is always here.';
}

// Path: listingModeration
class _Translations$listingModeration$en extends Translations$listingModeration$az {
	_Translations$listingModeration$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get pending => 'Pending';
	@override String get approved => 'Approved';
	@override String get rejected => 'Rejected';
}

// Path: admin
class _Translations$admin$en extends Translations$admin$az {
	_Translations$admin$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Admin';
	@override String get panel => 'Admin panel';
	@override String get moderation => 'Approvals';
	@override String get pendingListings => 'Pending listings';
	@override String pendingCount({required Object count}) => '${count} awaiting review';
	@override String get overview => 'Overview';
	@override String get users => 'Users';
	@override String get listingsTotal => 'Listings';
	@override String get bookings => 'Bookings';
	@override String get suspended => 'Suspended';
	@override String get revenue => 'Revenue';
	@override String get inEscrow => 'In escrow';
	@override String get approve => 'Approve';
	@override String get reject => 'Reject';
	@override String get queueEmptyTitle => 'All clear';
	@override String get queueEmptyBody => 'No listings awaiting review.';
	@override String get rejectTitle => 'Reject listing';
	@override String get rejectReason => 'Reason (optional)';
	@override String get rejectReasonPlaceholder => 'Explain the reason to the seller';
	@override String byProvider({required Object name}) => 'By ${name}';
	@override String get support => 'Support';
	@override String supportOpenCount({required Object count}) => '${count} open';
	@override String get conversations => 'User messages';
	@override String get conversationsSub => 'Oversee chats for safety (read-only)';
	@override String get conversationsEmpty => 'No conversations yet';
	@override String get supportEmptyTitle => 'No threads';
	@override String get supportEmptyBody => 'No open support threads.';
	@override String get supportThreadTitle => 'Support';
	@override String get resolve => 'Resolve';
	@override String get supportResolvedNote => 'This thread is resolved.';
	@override String get ratingLabel => 'Member rating';
	@override String get filterPending => 'Pending';
	@override String get filterApproved => 'Approved';
	@override String get filterRejected => 'Rejected';
	@override String get details => 'Details';
	@override String get seller => 'Seller';
	@override String get photos => 'Photos';
	@override String get photosHint => 'Tap a photo to remove it';
	@override String get removed => 'Will be removed';
	@override String get message => 'Message (optional)';
	@override String get messagePlaceholder => 'Add a note for the seller';
	@override String get photosReason => 'Reason for removing photos';
	@override String get photosReasonPlaceholder => 'Why are you removing these photos? The seller will see this.';
	@override String get needPhotosReason => 'Add a reason for removing the photos.';
	@override String get needRejectMessage => 'Write a reject reason. The seller will see it as a notification.';
	@override late final _Translations$admin$tabs$en tabs = _Translations$admin$tabs$en._(_root);
	@override late final _Translations$admin$inbox$en inbox = _Translations$admin$inbox$en._(_root);
	@override Map<String, String> get attentionBooking => {
		'payment_failed': 'Payment failed',
		'overdue_start': 'Paid, not started',
		'unfunded_past_start': 'Past start, unpaid',
		'awaiting_confirmation': 'Buyer not confirming',
		'stale': 'Stalled',
		'tractor_no_operator': 'No operator',
		'tractor_unfunded': 'Not paid',
		'tractor_no_offers': 'No offers',
		'bank_transfer_pending': 'Transfer to check',
	};
	@override Map<String, String> get attentionAuction => {
		'payment_overdue_soon': 'Payment due soon',
		'stuck_draft': 'Didn\'t start',
		'relist_candidate': 'Can be relisted',
		'sale_unpublished': 'Sale not published',
	};
	@override Map<String, String> get action => {
		'listing_approved': 'Listing approved',
		'listing_rejected': 'Listing rejected',
		'listing_auction_runs_set': 'Auction attempts changed',
		'listing_created': 'Listing posted',
		'listing_edited': 'Listing edited',
		'auction_cancelled': 'Auction cancelled',
		'auction_event_created': 'Sale created',
		'auction_event_updated': 'Sale updated',
		'auction_event_published': 'Sale published',
		'user_suspended': 'User suspended',
		'user_reactivated': 'User reactivated',
		'user_restored': 'Account restored',
		'support_replied': 'Support reply sent',
		'support_resolved': 'Ticket resolved',
		'conversation_replied': 'Replied as Fermachi',
		'banner_created': 'Banner added',
		'banner_updated': 'Banner updated',
		'banner_deleted': 'Banner deleted',
		'legal_updated': 'Legal page updated',
		'settings_contact_updated': 'Contact info updated',
		'user_owner_approved': 'Tractor owner approved',
		'user_owner_rejected': 'Tractor owner rejected',
		'user_operator_approved': 'Operator approved',
		'user_operator_rejected': 'Operator rejected',
		'tractor_service_updated': 'Tractor price changed',
		'settings_tractor_updated': 'Fuel price changed',
		'user_document_viewed': 'Document viewed',
		'user_updated': 'User edited',
		'equipment_approved': 'Tractor approved',
		'equipment_rejected': 'Tractor rejected',
		'equipment_updated': 'Tractor edited',
		'booking_status_changed': 'Order status changed',
		'payment_received': 'Payment received',
	};
	@override Map<String, String> get field => {
		'title': 'title',
		'description': 'description',
		'location': 'location',
		'starts_at': 'opening',
		'ends_at': 'closing',
		'lot_interval_seconds': 'gap',
		'inspection_note': 'inspection note',
		'photo_url': 'photo',
		'photos': 'photos',
		'price': 'price',
		'lot_grade': 'condition',
		'is_active': 'visibility',
		'image_url': 'image',
		'link_url': 'link',
		'sort_order': 'order',
		'show_title': 'caption',
		'phone': 'phone',
		'email': 'email',
		'whatsapp': 'WhatsApp',
		'address': 'address',
		'socials': 'social links',
		'bank_name': 'bank',
		'bank_iban': 'IBAN',
		'bank_recipient': 'recipient',
		'bank_voen': 'VÖEN',
	};
	@override late final _Translations$admin$history$en history = _Translations$admin$history$en._(_root);
	@override late final _Translations$admin$activity$en activity = _Translations$admin$activity$en._(_root);
	@override late final _Translations$admin$lookup$en lookup = _Translations$admin$lookup$en._(_root);
	@override late final _Translations$admin$user$en user = _Translations$admin$user$en._(_root);
	@override late final _Translations$admin$booking$en booking = _Translations$admin$booking$en._(_root);
	@override String get approveNext => 'Approve & next';
	@override String get rejectNext => 'Reject & next';
	@override String position({required Object n, required Object total}) => '${n} / ${total}';
	@override String submitted({required Object ago}) => 'sent ${ago}';
	@override String get searchListings => 'Listing title or seller';
	@override late final _Translations$admin$supportFilter$en supportFilter = _Translations$admin$supportFilter$en._(_root);
	@override String get searchSupport => 'Name, phone or email';
	@override List<String> get quickReplies => [
		'Hi! How can I help?',
		'Thanks, we\'re looking into it.',
		'Please send your order code.',
		'Give us a moment, we\'ll reply shortly.',
		'This is sorted. Anything else?',
	];
	@override late final _Translations$admin$more$en more = _Translations$admin$more$en._(_root);
	@override late final _Translations$admin$contact$en contact = _Translations$admin$contact$en._(_root);
}

// Path: support
class _Translations$support$en extends Translations$support$az {
	_Translations$support$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Support';
	@override String get inputPlaceholder => 'Write a message…';
	@override String get emptyHint => 'Ask your question and our team will reply.';
	@override String get faqTab => 'FAQ';
	@override String get chatTab => 'Live chat';
	@override String get contactTitle => 'Contact us';
	@override String get askUs => 'No answer? Write to us';
	@override String get askUsHint => 'Our team replies in live chat';
	@override String get rateTitle => 'This support session is closed';
	@override String get rateSubtitle => 'Rate the session, and leave feedback if you like.';
	@override String get rateFeedbackPlaceholder => 'Your feedback (optional)';
	@override String get rateSubmit => 'Send';
	@override String get rateLater => 'Later';
	@override String get rateThanks => 'Thanks! Your rating was recorded.';
	@override String get resolvedBanner => 'This support session is closed.';
	@override String get faq1q => 'How do I place an order?';
	@override String get faq1a => 'Tap the \'+\' button on Home and choose \'Place an order\'. Pick a listing, set your farm and time, confirm. Three steps.';
	@override String get faq2q => 'How does payment work?';
	@override String get faq2a => 'Once the price is agreed, payment is taken but held safely. The seller gets it only when both sides confirm the work is done. If the job falls through, the money comes back.';
	@override String get faq3q => 'How much is the commission?';
	@override String get faq3a => 'Buyers pay no commission. Sellers pay 20% on completed sales. Joining, listing, posting requests, and messaging are free.';
	@override String get faq4q => 'How do I create a listing?';
	@override String get faq4a => 'From the \'+\' button choose \'Create a listing\'. Pick the type, add a photo and name, set your price, confirm. It goes live after review.';
	@override String get faq5q => 'What is an open request?';
	@override String get faq5a => 'If you don\'t want to pick a listing, describe the job: what, where, when. Providers with matching machinery get notified and send offers.';
	@override String get faq6q => 'Who sets the price?';
	@override String get faq6a => 'You do, together. The seller proposes, you accept or counter. Work doesn\'t start until you agree.';
}

// Path: common
class _Translations$common$en extends Translations$common$az {
	_Translations$common$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get all => 'All';
	@override String get tryAgain => 'Try again';
	@override String get somethingWentWrong => 'Something went wrong';
	@override String get cancel => 'Cancel';
	@override String get delete => 'Delete';
	@override String get save => 'Save';
	@override String get seeAll => 'See all';
	@override String get back => 'Back';
	@override String get kContinue => 'Continue';
	@override String get optional => '(optional)';
	@override String get required => 'Required';
	@override String get error => 'Error';
	@override String get failed => 'Failed';
	@override String get notFound => 'Not found';
	@override String get km => 'km';
	@override String get ha => 'ha';
	@override String get location => 'Location';
	@override String get ok => 'OK';
	@override String get share => 'Share';
	@override String get showPassword => 'Show password';
	@override String get hidePassword => 'Hide password';
	@override String get close => 'Close';
	@override String get remove => 'Remove';
	@override String stars({required Object n}) => 'Rating: ${n}';
	@override String get networkError => 'No connection. Check your internet and try again.';
	@override String get serverError => 'Something went wrong. Please try again shortly.';
}

// Path: brand
class _Translations$brand$en extends Translations$brand$az {
	_Translations$brand$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tagline => 'Farm marketplace';
}

// Path: legal
class _Translations$legal$en extends Translations$legal$az {
	_Translations$legal$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get privacy => 'Privacy Policy';
	@override String get terms => 'Terms of Service';
	@override String get agreePrefix => 'By continuing, you agree to the';
	@override String get agreeAnd => 'and';
	@override String get agreeSuffix => '.';
	@override String get acceptPrefix => 'I accept the';
	@override String get acceptSuffix => '.';
	@override String get mustAccept => 'Please accept the terms to continue.';
}

// Path: map
class _Translations$map$en extends Translations$map$az {
	_Translations$map$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get finish => 'Finish';
	@override String get clear => 'Clear';
	@override String get undo => 'Undo';
	@override String get tapToDraw => 'Tap to add the corners of your field';
	@override String get tapToDrop => 'Tap the map to pick a location';
	@override String get search => 'Search a place…';
	@override String get drawYourFarm => 'Draw your farm';
	@override String get drawHint => 'Tap the corners of your field to trace the boundary. Area is computed automatically.';
	@override String get pickLocation => 'Pick a location';
	@override String get pickLocationHint => 'Tap the map to set the location of your request.';
	@override String get boundary => 'Boundary';
	@override String get locationSelected => 'Location selected';
	@override String get noBoundary => 'No boundary drawn';
	@override String get zoomIn => 'Zoom in';
	@override String get zoomOut => 'Zoom out';
}

// Path: auth
class _Translations$auth$en extends Translations$auth$az {
	_Translations$auth$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Farmers call a tractor, tractor owners find work.';
	@override String get signIn => 'Sign in';
	@override String get password => 'Password';
	@override String get enterCredentials => 'Enter your number and password.';
	@override String get couldNotSignIn => 'Could not sign in. Check your connection.';
	@override String get newHere => 'New here?';
	@override String get createAccount => 'Create an account';
	@override String get forgotPassword => 'Forgot your password?';
	@override String get demoAccounts => 'Demo accounts – password “password”';
	@override String get apiHint => 'API: configure EXPO_PUBLIC_API_BASE_URL for your device.';
	@override String get roleMember => 'Member';
	@override String get roleSeller => 'Member · seller';
	@override String get roleBuyer => 'Member · buyer';
	@override String get countryLabel => 'Country';
	@override String get sectorsTitle => 'What do you grow?';
	@override String get sectorsHint => 'Pick any that apply';
	@override String get roleTitle => 'Who are you?';
	@override String get roleHint => 'Pick one or more';
	@override String get roleFarmer => 'Farmer';
	@override String get roleFarmerDesc => 'I work the land and grow crops';
	@override String get roleSupplier => 'Supplier';
	@override String get roleSupplierDesc => 'I sell produce, inputs or supplies';
	@override String get rolePickOne => 'Pick at least one';
	@override String get sellerTitle => 'Seller details';
	@override String get sellerHint => 'So buyers know who you are';
	@override String get businessName => 'Name / business name';
	@override String get voen => 'VÖEN';
	@override String get voenHint => '10 digits. Needed before you sell; you can leave it for now.';
	@override String get voenNeededToSell => 'A VÖEN is required to sell products.';
	@override String get productTypes => 'What do you sell?';
	@override String get locationTitle => 'Where is your farm?';
	@override String get locationHint => 'We found you. Drag the pin if needed.';
	@override String get locating => 'Finding your location…';
	@override String farmNameAuto({required Object name}) => '${name}\'s farm';
	@override String get roleOperator => 'I drive tractors';
	@override String get roleAdmin => 'Admin';
	@override String get createYourAccount => 'Create your account';
	@override String get registerIntro => 'One account to order a tractor or find work for yours.';
	@override String get fullName => 'Full name';
	@override String get firstName => 'First name';
	@override String get lastName => 'Surname';
	@override String get firstNamePlaceholder => 'Aysel';
	@override String get lastNamePlaceholder => 'Mammadova';
	@override String get nameHint => 'As written on your ID card.';
	@override String get phone => 'Phone';
	@override String get phoneHint => 'We\'ll text you a confirmation code.';
	@override String get phoneCountry => 'Select country';
	@override String get phoneSearch => 'Search country…';
	@override String get photoTitle => 'Profile photo';
	@override String get photoHint => 'Optional. It helps people recognize you.';
	@override String get confirmPassword => 'Confirm password';
	@override String get minPassword => 'At least 8 characters';
	@override String get passwordsDontMatch => 'Passwords don\'t match';
	@override String get couldNotRegister => 'Could not register.';
	@override String get alreadyHaveAccount => 'Already have an account?';
	@override String get otpTitle => 'Confirm your number';
	@override String otpSentTo({required Object phone}) => 'We sent a code to ${phone}.';
	@override String get otpConfirm => 'Confirm';
	@override String get otpResend => 'Send the code again';
	@override String otpResendIn({required Object seconds}) => 'New code in ${seconds} s';
	@override String get otpInvalid => 'That code is incorrect.';
	@override String get otpWrongNumber => 'Change the number';
	@override String get resetTitle => 'Reset your password';
	@override String get resetIntro => 'Enter your number and we\'ll text you a code.';
	@override String get resetNewPassword => 'New password';
	@override String get resetSubmit => 'Update password';
	@override String get resetDone => 'Your password is updated. You can sign in now.';
	@override String get emailOptional => 'Email (optional)';
	@override String get emailOptionalHint => 'For notices. Not required.';
	@override String get roleOwner => 'I have a tractor';
	@override String get roleOwnerDesc => 'I do the work with my own tractor, or my driver does';
	@override String get roleOperatorDesc => 'No tractor of my own, I drive for others';
}

// Path: tabs
class _Translations$tabs$en extends Translations$tabs$az {
	_Translations$tabs$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get home => 'Home';
	@override String get discover => 'Market';
	@override String get jobs => 'My work';
	@override String get orders => 'My orders';
	@override String get listings => 'My listings';
	@override String get messages => 'Messages';
	@override String get profile => 'Profile';
	@override String get farms => 'My farms';
	@override String get create => 'Create';
}

// Path: home
class _Translations$home$en extends Translations$home$az {
	_Translations$home$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get subtitle => 'Your farm marketplace.';
	@override String get goodMorning => 'Good morning';
	@override String get goodAfternoon => 'Good afternoon';
	@override String get goodEvening => 'Good evening';
	@override String get there => 'there';
	@override String get services => 'Services';
	@override String get rentMachinery => 'Rent machinery';
	@override String get fieldServices => 'Field services';
	@override String get buySupplies => 'Produce & supplies';
	@override String get sellAndEarn => 'Sell & earn';
	@override String get activeOrders => 'Active orders';
	@override String get ordersHint => 'See your work in progress';
	@override String get noActiveOrders => 'No active orders yet';
	@override String get placeAnOrder => 'Place an order';
	@override String get postRequest => 'Post an open request';
	@override String get postListing => 'Create a listing';
	@override String get nearbyRequests => 'Nearby requests';
	@override String get nearbyRequestsHint => 'See open requests near you and claim work';
	@override String get heroTitle => 'The field is ready. Call a tractor.';
	@override String get newListings => 'New listings';
	@override String get tileRequest => 'Request';
	@override String get seasonTitle => 'In season now';
	@override String get yourOrder => 'Your order';
	@override String avgPerHa({required Object price}) => 'avg ${price} ₼/ha';
	@override String allN({required Object n}) => 'All (${n})';
	@override String offersIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} offer in. Pick it or wait.',
		other: '${n} offers in. Pick one.',
	);
}

// Path: discover
class _Translations$discover$en extends Translations$discover$az {
	_Translations$discover$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get locationUnavailable => 'Couldn\'t find your location. Check location permission.';
	@override String get searchPlaceholder => 'Search equipment, services & supplies';
	@override String get equipment => 'Equipment';
	@override String get services => 'Services';
	@override String get supplies => 'Supplies';
	@override String get allCategories => 'All categories';
	@override String wholeCategory({required Object name}) => 'All ${name}';
	@override String get nothingFound => 'Nothing found';
	@override String get tryDifferentSearch => 'Try a different category or search term.';
	@override String get nearMe => 'Near me';
	@override String get locating => 'Locating…';
	@override String get nearMeFailed => 'Couldn\'t get your location. Allow location in Settings.';
}

// Path: bookings
class _Translations$bookings$en extends Translations$bookings$az {
	_Translations$bookings$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get active => 'Active';
	@override String get completed => 'Completed';
	@override String get cancelled => 'Cancelled';
	@override String get buying => 'Buying';
	@override String get selling => 'Selling';
	@override String get nothingHereYet => 'Nothing here yet';
	@override String get ordersWillAppear => 'Your orders and bookings will appear here.';
	@override String get noneForFilter => 'No orders match this filter';
}

// Path: listing
class _Translations$listing$en extends Translations$listing$az {
	_Translations$listing$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get orderThis => 'Order this';
	@override String get requestThis => 'Request this';
	@override String get adminBrowseOnly => 'As an admin you can browse but not place orders.';
	@override String get price => 'Price';
	@override String get details => 'Details';
	@override String get type => 'Type';
	@override String get category => 'Category';
	@override String get available => 'Available';
	@override String get serviceRadius => 'Service radius';
	@override String get city => 'Location';
	@override String get distance => 'Distance';
	@override String get specs => 'Specs';
	@override String get about => 'About';
	@override String get pendingReviewNote => 'This listing is under review and not public until approved.';
	@override String get rejectedTitle => 'Listing rejected';
	@override String get rejectedNoReason => 'No reason given.';
	@override String get provider => 'Provider';
	@override String get priceOnRequest => 'Price on request';
	@override String get kmAway => 'km away';
	@override String get typeRental => 'Rental';
	@override String get typeService => 'Service';
	@override String get typeGoods => 'Goods';
	@override String get similar => 'Similar listings';
}

// Path: myListings
class _Translations$myListings$en extends Translations$myListings$az {
	_Translations$myListings$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get noListingsYet => 'No listings yet';
	@override String get listSomething => 'List equipment, a service or supplies so others can find and book them.';
	@override String get status => 'Status';
	@override String get pricing => 'Pricing';
	@override String get deleteListing => 'Delete listing';
	@override String get editListing => 'Edit listing';
	@override String get deleteListingConfirm => 'This removes it from the marketplace. Continue?';
	@override String get couldNotDelete => 'Could not delete';
}

// Path: premium
class _Translations$premium$en extends Translations$premium$az {
	_Translations$premium$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get badge => 'Premium';
	@override String get make => 'Make premium';
	@override String get extend => 'Extend premium';
	@override String get subtitle => 'Show your listing at the top';
	@override String get priceMonthly => '5 ₼ / month';
	@override String activeUntil({required Object date}) => 'Premium until ${date}';
	@override String get confirmTitle => 'Make listing premium';
	@override String get confirmBody => '5 ₼ for 30 days. Your listing shows at the top of discovery.';
	@override String get confirm => 'Pay and promote';
	@override String get success => 'Your listing is now premium';
	@override String get failed => 'Couldn\'t complete that';
}

// Path: attribute
class _Translations$attribute$en extends Translations$attribute$az {
	_Translations$attribute$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get brand => 'Brand';
	@override String get pack_size => 'Pack size';
	@override String get production_country => 'Country of origin';
	@override String get production_year => 'Year made';
	@override String get horsepower => 'Horsepower';
	@override String get make => 'Make';
	@override String get model => 'Model';
	@override String get year => 'Year';
	@override String get engine_type => 'Engine';
	@override String get mileage => 'Mileage';
	@override String get kNew => 'New';
	@override String get variety => 'Variety';
	@override String get grade => 'Grade';
	@override String get mkt_code => 'MKT code';
	@override String get barcode => 'Barcode';
}

// Path: external
class _Translations$external$en extends Translations$external$az {
	_Translations$external$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get showContact => 'Show contact';
	@override String get contactHint => 'Reach the seller directly.';
	@override String get noContact => 'No contact details for this seller.';
	@override String get somethingWrong => 'Something went wrong. Try again.';
}

// Path: listingStatus
class _Translations$listingStatus$en extends Translations$listingStatus$az {
	_Translations$listingStatus$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get available => 'Available';
	@override String get busy => 'Busy';
	@override String get maintenance => 'Maintenance';
	@override String get inactive => 'Inactive';
	@override String get out_of_stock => 'Out of stock';
}

// Path: newListing
class _Translations$newListing$en extends Translations$newListing$az {
	_Translations$newListing$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get rentalLabel => 'Equipment';
	@override String get rentalHint => 'Rent out machinery';
	@override String get serviceLabel => 'Service';
	@override String get serviceHint => 'Offer field work';
	@override String get goodsLabel => 'Supplies';
	@override String get goodsHint => 'Sell seed, feed…';
	@override String get whatAreYouListing => 'What are you listing?';
	@override String get category => 'Category';
	@override String get pickCategory => 'Pick a category';
	@override String get categorySearch => 'Search categories…';
	@override String categoryAll({required Object name}) => 'All of ${name}';
	@override String get categoryNoMatch => 'No matching category.';
	@override String get details => 'Details';
	@override String get title => 'Title';
	@override String get titlePlaceholderGoods => 'e.g. Wheat seed (50kg)';
	@override String get titlePlaceholderEquip => 'e.g. John Deere 6155M';
	@override String get photo => 'Photo';
	@override String get photos => 'Photos';
	@override String get submittedTitle => 'Sent for review';
	@override String get submittedBody => 'Your listing goes live after an admin approves it.';
	@override String get description => 'Description';
	@override String get descriptionPlaceholder => 'Optional details…';
	@override String get priceAzn => 'Price (AZN)';
	@override String get price => 'Price';
	@override String get pricePlaceholder => 'e.g. 40';
	@override String get unit => 'Unit';
	@override String get stock => 'Stock';
	@override String get quantityAvailable => 'Quantity available';
	@override String get unitPlaceholder => 'kg, bag, item…';
	@override String get unitOther => 'Other';
	@override String get specs => 'Specs';
	@override String get make => 'Make';
	@override String get model => 'Model';
	@override String get horsepower => 'Horsepower';
	@override String get baseLocation => 'Base location';
	@override String get cityLabel => 'City / district';
	@override String get goodsCityLabel => 'Where it is';
	@override String get cityPick => 'Choose a city';
	@override String get citySearch => 'Search a city or district';
	@override String get cityUseMine => 'Use my location';
	@override String get cityLocating => 'Finding you...';
	@override String get cityNoFix => 'Couldn\'t find your location. Pick from the list.';
	@override String get cityNone => 'No matches';
	@override String get cityExact => 'Exact spot';
	@override String get coordinates => 'Coordinates';
	@override String get createListing => 'Create listing';
	@override String get saveChanges => 'Save changes';
	@override String get editNavTitle => 'Edit listing';
	@override String get updatedTitle => 'Listing updated';
	@override String get updatedBody => 'Your changes were sent for re-approval.';
}

// Path: imagePicker
class _Translations$imagePicker$en extends Translations$imagePicker$az {
	_Translations$imagePicker$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get addPhoto => 'Add a photo';
	@override String get optionalHint => 'Optional, but listings with photos perform better';
	@override String maxReached({required Object count}) => 'Up to ${count} photos';
	@override String photosHint({required Object count}) => 'Add up to ${count} photos. The first one is the cover.';
	@override String get cover => 'Cover';
	@override String get chooseFromLibrary => 'Choose from library';
	@override String get takePhoto => 'Take a photo';
	@override String get cropTitle => 'Adjust the photo';
	@override String get cropHint => 'Drag and pinch to fit the circle.';
	@override String get replace => 'Replace';
	@override String get remove => 'Remove';
	@override String get removePhoto => 'Remove photo?';
	@override String get uploadFailed => 'Upload failed';
	@override String get permissionNeeded => 'Permission needed';
	@override String get libraryPermission => 'Allow photo library access to pick an image.';
	@override String get cameraPermission => 'Allow camera access to take a photo.';
}

// Path: video
class _Translations$video$en extends Translations$video$az {
	_Translations$video$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get sectionTitle => 'Video';
	@override String get add => 'Add a video';
	@override String get uploading => 'Uploading...';
	@override String get attached => 'Video added';
	@override String get remove => 'Remove';
	@override String get uploadFailed => 'Video upload failed';
	@override String get hint => 'A short product clip, up to 50 MB.';
}

// Path: book
class _Translations$book$en extends Translations$book$az {
	_Translations$book$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get whatDoYouNeed => 'What do you need?';
	@override String get noListingsAvailable => 'No listings available right now.';
	@override String get quantity => 'Quantity';
	@override String get quantityPlaceholder => 'e.g. 10';
	@override String get available => 'available';
	@override String get whichFarm => 'Which farm?';
	@override String get locationSet => 'Location set';
	@override String get noFarmsYet => 'You don\'t have any farms yet. Add one to request this.';
	@override String get addAFarm => 'Add a farm';
	@override String get when => 'When?';
	@override String get date => 'Date';
	@override String get time => 'Time';
	@override String get today => 'Today';
	@override String get done => 'Done';
	@override String get estimatedSize => 'Estimated size (hectares)';
	@override String get estimatedSizePlaceholder => 'e.g. 12';
	@override String get estimatedSizeHint => 'Used to estimate the quote. The price is agreed before work starts.';
	@override String get farmSizePrefilled => 'Pre-filled from your farm\'s size – change it if needed.';
	@override String get notesForProvider => 'Notes for the provider';
	@override String get notesPlaceholder => 'Anything they should know…';
	@override String get estimatedTotal => 'Estimated total';
	@override String get placeOrder => 'Place order';
	@override String get sendRequest => 'Send request';
	@override String get ordering => 'Ordering';
	@override String get requesting => 'Requesting';
	@override String get couldNotPlaceOrder => 'Could not place this order.';
	@override String get pickListingFirst => 'Pick a listing first.';
	@override String get enterQuantity => 'Enter a quantity.';
	@override String get addFarmFirst => 'Add a farm first, then come back to book.';
	@override String get tomorrow => 'Tomorrow';
	@override String inDays({required Object n}) => 'In ${n} days';
	@override String get nextWeek => 'Next week';
	@override String get modeBookListing => 'Book a listing';
	@override String get adminBrowseOnly => 'As an admin you can browse but not place orders.';
	@override String get modePostRequest => 'Post a request';
	@override String get stepDetails => 'Details';
	@override String get stepConfirm => 'Review & confirm';
	@override String get whereAndWhen => 'Where and when?';
	@override String get farm => 'Farm';
	@override String get postRequest => 'Post a request';
	@override String get postRequestHint => 'Choose a category and post your request for providers to offer on.';
	@override String get chooseCategory => 'Choose a category';
	@override String get pickCategoryFirst => 'Pick a category first.';
	@override String get locationLabel => 'Location';
	@override String get useMyFarm => 'My farms';
	@override String get dropPin => 'Pick on map';
	@override String get pickLocationFirst => 'Pick a location first.';
	@override String get requestPosted => 'Request posted';
	@override String get couldNotPostRequest => 'Could not post the request.';
	@override String get estHours => 'Estimated hours';
	@override String get enterHours => 'Enter the hours (1–240).';
}

// Path: requests
class _Translations$requests$en extends Translations$requests$az {
	_Translations$requests$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Nearby requests';
	@override String get subtitle => 'Open requests near you. Claim one, then agree on the price with the customer.';
	@override String get nearbyRequests => 'Nearby requests';
	@override String get allRequests => 'All requests';
	@override String get allRequestsHint => 'All open requests, newest first.';
	@override String get nearMe => 'Near me';
	@override String get radius => 'Radius';
	@override String get noRequests => 'No open requests';
	@override String get noRequestsHint => 'There are no open requests nearby. Check back later.';
	@override String get claim => 'Claim';
	@override String get claimed => 'Claimed';
	@override String get couldNotClaim => 'Could not claim the request.';
	@override String get needHomeLocation => 'Set your home location to see nearby requests.';
	@override String get open => 'Nearby requests';
}

// Path: booking
class _Translations$booking$en extends Translations$booking$az {
	_Translations$booking$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get couldNotLoad => 'Could not load booking.';
	@override String get cancelOrder => 'Cancel order';
	@override String get cancelRequest => 'Cancel request';
	@override String get payNow => 'Pay now';
	@override String get payIntoEscrow => 'Pay securely';
	@override String get inEscrow => 'In escrow';
	@override String get released => 'Released';
	@override String get markDone => 'Work done';
	@override String get confirmDone => 'Confirm the work';
	@override String get confirmDoneCta => 'Confirm the work';
	@override String get confirmDoneBody => 'Confirm if the work is done. The held money is then paid out.';
	@override String get confirmDonePrompt => 'Job done? Confirm to release the payment.';
	@override String get awaitingCustomerConfirm => 'Waiting for the customer to confirm. The payment is released to you once they do.';
	@override String get nextWaitingAccept => 'Waiting for the seller to accept your order.';
	@override String get nextAgreePrice => 'Agree on the price to continue.';
	@override String get nextFund => 'Your turn: pay';
	@override String get nextConfirm => 'Your turn: confirm the work';
	@override String get nextWaitingWork => 'The money is held. The work is being done.';
	@override String get nextReviewRequest => 'Review the order, then accept it or propose a price.';
	@override String get nextWaitingPayment => 'Waiting for the farmer to pay.';
	@override String get nextWaitingCustomerConfirm => 'Waiting for the farmer to confirm.';
	@override String get nextDoWork => 'Do the work, then tap "Work done".';
	@override String get couldNotConfirm => 'Could not confirm';
	@override String get escrowNote => 'Your payment is held safely and only goes to the provider after both sides confirm the job is done.';
	@override String get escrowHeldTitle => 'Payment held';
	@override String get escrowHeldBody => 'The money is held in escrow. Confirm when the job is done to release it to the provider.';
	@override String get leaveReview => 'Leave a review';
	@override String get accept => 'Accept';
	@override String get decline => 'Decline';
	@override String get startJob => 'Start job';
	@override String get markFulfilled => 'Mark fulfilled';
	@override String get completeAndInvoice => 'Complete & invoice';
	@override String get couldNotStart => 'Could not start';
	@override String get orderDetails => 'Order details';
	@override String get jobDetails => 'Job details';
	@override String get category => 'Category';
	@override String get quantity => 'Quantity';
	@override String get unitPrice => 'Unit price';
	@override String get farm => 'Farm';
	@override String get address => 'Address';
	@override String get scheduled => 'Scheduled';
	@override String get estSize => 'Est. size';
	@override String get actualSize => 'Actual size';
	@override String get notes => 'Notes';
	@override String get completionNotes => 'Completion notes';
	@override String get reason => 'Reason';
	@override String get finalPrice => 'Final price';
	@override String get quotedPrice => 'Quoted price';
	@override String get listing => 'Listing';
	@override String get provider => 'Provider';
	@override String get customer => 'Customer';
	@override String get message => 'Message';
	@override String get timeline => 'Timeline';
	@override String get requested => 'Requested';
	@override String get started => 'Started';
	@override String get completed => 'Completed';
	@override String get cancelledAt => 'Cancelled';
	@override String get order => 'Order';
	@override String get booking => 'Booking';
	@override String get acceptOrder => 'Accept order';
	@override String get acceptRequest => 'Accept request';
	@override String get setQuoteHint => 'Accept at the current price, or quote your own. A different price needs the customer\'s agreement.';
	@override String get quotedPriceAzn => 'Quoted price (AZN)';
	@override String get couldNotAccept => 'Could not accept';
	@override String get fulfillOrder => 'Fulfill order';
	@override String get finalPriceAzn => 'Final price (AZN)';
	@override String get finalPricePlaceholder => 'e.g. 480';
	@override String get quantitySupplied => 'Quantity supplied';
	@override String get priceAgreement => 'Price agreement';
	@override String get agreedPrice => 'Agreed price';
	@override String get priceAgreedOn => 'Price agreed';
	@override String get yourProposal => 'Your proposal';
	@override String get theirProposal => 'Their proposal';
	@override String get waitingForTheirAgreement => 'Waiting for the other side to agree.';
	@override String get agreeToPrice => 'Agree to price';
	@override String get counterOffer => 'Counter-offer';
	@override String get proposePrice => 'Propose a price';
	@override String get proposePriceTitle => 'Price proposal';
	@override String get proposePriceHint => 'Name your price for this job. Once the other side agrees, the price is locked.';
	@override String get priceAzn => 'Price (AZN)';
	@override String get noPriceYet => 'No price agreed yet';
	@override String get negotiationExplainer => 'Both sides must agree on the price before work starts. If you can\'t agree, the customer can cancel up to 6 hours before the scheduled start.';
	@override String get couldNotPropose => 'Could not send the proposal';
	@override String get couldNotAgree => 'Could not agree';
	@override String get priceLockedHint => 'The price was agreed up front – the invoice will be for this amount.';
	@override String get farmSize => 'Farm size';
	@override String get cancelDeadline => 'Cancellable until';
	@override String get cancelTooLate => 'Less than 6 hours to the start – it can no longer be cancelled.';
	@override String get discussInChat => 'Discuss in chat';
	@override String get paid => 'Paid';
	@override String get reviewed => 'Review left';
	@override String get withdraw => 'Withdraw from job';
	@override String get withdrawHint => 'You can withdraw before work starts. An open request reopens for other providers.';
	@override String get couldNotWithdraw => 'Could not withdraw';
	@override String get proposedNewTime => 'Proposed new time';
	@override String get changeTimeToo => 'Change the time too';
	@override String get startWindowHint => 'You can start the job close to its scheduled time (at most 2 hours early).';
	@override String get expired => 'Expired';
	@override String get expiredHint => 'The request wasn\'t accepted before its scheduled time. You can post a new one.';
	@override String get delivery => 'Delivery';
	@override String get deliveryPickup => 'I\'ll pick it up';
	@override String get deliverySeller => 'Seller delivers';
	@override String get deliveryPlatform => 'Fermachi delivers';
	@override String get comingSoon => 'Coming soon';
	@override String get deliveryFee => 'Delivery fee';
	@override String get deliveryFeeAzn => 'Delivery fee (AZN)';
	@override String get deliveryFreePickup => 'Pickup is free';
	@override String get totalDue => 'Total due';
	@override String get lateCancelWarning => 'The free-cancellation window has passed – a cancellation fee of 15% of the agreed price will apply.';
	@override String get freeCancelUntil => 'Free cancellation until';
	@override String get cancellationFee => 'Cancellation fee';
	@override String get payCancellationFee => 'Pay cancellation fee';
	@override String get commission => 'Platform commission';
	@override String get youReceive => 'You receive';
	@override String commissionNote({required Object rate}) => 'After ${rate}% Fermachi commission';
	@override String serviceFee({required Object rate}) => 'Service fee (${rate}%)';
	@override String get actualHectares => 'Actual hectares';
	@override String get markCompleted => 'Mark completed';
	@override String get couldNotComplete => 'Could not complete';
	@override String get leaveReviewTitle => 'Leave a review';
	@override String get comment => 'Comment';
	@override String get commentPlaceholder => 'How did it go?';
	@override String get submitReview => 'Submit review';
	@override String get couldNotSubmitReview => 'Could not submit review';
	@override String get pay => 'Pay';
	@override String get choosePaymentMethod => 'Choose a payment method.';
	@override String get paymentComplete => 'Payment complete';
	@override String get paymentRecorded => 'Thanks! Your payment has been recorded.';
	@override String get paymentFailed => 'Payment failed';
	@override String get completingPayment => 'Completing payment';
	@override String get completePaymentInBrowser => 'Complete the payment in your browser, then come back here.';
	@override String get iPaidCheckStatus => 'I\'ve paid, check status';
	@override String get paymentDeclined => 'Payment declined. Please try again.';
	@override String get paymentStillProcessing => 'Payment is still processing. Check again shortly.';
	@override String get methodCash => 'Cash';
	@override String get methodCard => 'Card';
	@override String get methodMobile => 'Mobile';
	@override String get methodBank => 'Bank';
	@override String get declineRequest => 'Decline request';
	@override String get cancel => 'Cancel';
	@override String get declineReasonHint => 'Let the customer know why you\'re declining.';
	@override String get cancelHint => 'This will release the booking. You can re-order later.';
	@override String get reasonOptional => 'Reason (optional)';
	@override String get reasonPlaceholder => 'Reason…';
	@override String get actionFailed => 'Action failed';
	@override String get waitingForProvider => 'Waiting for provider';
	@override String get accepted => 'Accepted';
	@override String get scheduledStatus => 'Scheduled';
	@override String get inProgress => 'In progress';
	@override String get fulfilled => 'Fulfilled';
	@override String get completedStatus => 'Completed';
	@override String get cancelledStatus => 'Cancelled';
	@override String get declined => 'Declined';
}

// Path: farms
class _Translations$farms$en extends Translations$farms$az {
	_Translations$farms$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get noFarmsYet => 'No farms yet';
	@override String get addPlots => 'Add your plots so you can request services for them.';
	@override String get addAFarm => 'Add a farm';
	@override String get farmName => 'Farm name';
	@override String get farmNamePlaceholder => 'e.g. Şirvan plot';
	@override String get stepLocationTitle => 'Name & location';
	@override String get stepDetailsTitle => 'Details';
	@override String get region => 'Region';
	@override String get coordinates => 'Coordinates';
	@override String get sizeHectares => 'Size (hectares)';
	@override String get sizePlaceholder => 'e.g. 24';
	@override String get enterSize => 'Enter a size in hectares';
	@override String get primaryCrop => 'Primary crop';
	@override String get cropPlaceholder => 'wheat, cotton, grapes…';
	@override String get soilType => 'Soil type';
	@override String get soilTypePlaceholder => 'clay, sandy…';
	@override String get notes => 'Notes';
	@override String get notesPlaceholder => 'Notes about this farm…';
	@override String get saveFarm => 'Save farm';
	@override String get saveChanges => 'Save changes';
	@override String get editFarm => 'Edit farm';
	@override String get deleteFarm => 'Delete farm';
	@override String get deleteFarmConfirm => 'Delete this farm? This can\'t be undone.';
	@override String get couldNotDelete => 'Could not delete';
	@override String get boundary => 'Field boundary';
	@override String get boundaryHint => 'Draw your field on the map. The center and size are set automatically.';
	@override String get pointHint => 'Tap the map to set your farm\'s location.';
	@override String get drawFieldBoundary => 'Draw field boundary';
	@override String get pickLocationFirst => 'Pick a location on the map first.';
	@override String get locationUnavailable => 'Location unavailable. Tap the map to set it.';
	@override String get drawnArea => 'Drawn area';
	@override String get drawBoundaryFirst => 'Draw the field boundary first, or enter a size.';
}

// Path: messages
class _Translations$messages$en extends Translations$messages$az {
	_Translations$messages$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get noConversations => 'No conversations';
	@override String get chatsOpenUp => 'Chats open up once a booking is accepted.';
	@override String get conversation => 'Conversation';
	@override String get messagePlaceholder => 'Message…';
	@override String get today => 'Today';
	@override String get yesterday => 'Yesterday';
	@override String get viewBooking => 'View order';
	@override String mine({required Object text}) => 'You: ${text}';
	@override String get photo => 'Photo';
}

// Path: profile
class _Translations$profile$en extends Translations$profile$az {
	_Translations$profile$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get notifications => 'Notifications';
	@override String get myListings => 'My offers';
	@override String get myFarms => 'My farms';
	@override String get openWebDashboard => 'Open web dashboard';
	@override String get contact => 'Contact';
	@override String get contactSaved => 'Saved.';
	@override String get connection => 'Connection';
	@override String get apiEndpoint => 'API endpoint';
	@override String get language => 'Language';
	@override String get signOut => 'Sign out';
	@override String get signOutConfirm => 'Are you sure you want to sign out?';
	@override String get version => 'Fermachi · v1.0.0';
	@override String get billing => 'Billing';
	@override String get billingEmpty => 'No charges yet.';
	@override String get dangerZone => 'Danger zone';
	@override String get deleteAccount => 'Delete account';
	@override String get deleteAccountConfirm => 'Your account will be closed and your personal data anonymized. This cannot be undone. Continue?';
	@override String get deleteAccountFailed => 'Couldn\'t delete the account.';
	@override String get chargeBooking => 'Order payment';
	@override String get chargePremium => 'Listing premium';
	@override String get chargeAi => 'FermachiAI subscription';
	@override String get chargeCancel => 'Cancellation fee';
	@override String get chargeOther => 'Payment';
	@override String get account => 'Account';
	@override String get name => 'Full name';
	@override String get namePlaceholder => 'Your name';
	@override String get nameRequired => 'Enter your name.';
	@override String get region => 'Region';
	@override String get regionPlaceholder => 'City / district';
	@override String get country => 'Country';
	@override String get memberSince => 'Member since';
	@override String get roleMember => 'Member';
	@override String get roleOperator => 'Operator';
	@override String get roleAdmin => 'Admin';
	@override String get appearance => 'Appearance';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Light';
	@override String get themeDark => 'Dark';
	@override String get settings => 'Settings';
}

// Path: notifications
class _Translations$notifications$en extends Translations$notifications$az {
	_Translations$notifications$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Notifications';
	@override String get markAllRead => 'Mark all read';
	@override String get noNotifications => 'No notifications';
	@override String get allCaughtUp => 'You\'re all caught up.';
	@override String bookingRef({required Object ref}) => 'Booking ${ref}';
	@override String get typeOpenRequestTitle => 'New request nearby';
	@override String typeOpenRequestBody({required Object category}) => 'New request nearby: ${category}. Take a look and claim the work.';
	@override String get typeRequestClaimedTitle => 'Your request was accepted';
	@override String typeRequestClaimedBody({required Object ref}) => 'A provider took your request ${ref}. Agree on the price now.';
	@override String get typeBookingRequestedTitle => 'New booking request';
	@override String typeBookingRequestedBody({required Object ref}) => '${ref} – you have a new booking request.';
	@override String get typeBookingAcceptedTitle => 'Your booking was accepted';
	@override String typeBookingAcceptedBody({required Object ref}) => '${ref} was accepted.';
	@override String get typePriceProposedTitle => 'New price proposal';
	@override String typePriceProposedBody({required Object ref, required Object price, required Object currency}) => 'Proposal for ${ref}: ${price} ${currency}. Agree or counter-offer.';
	@override String get typePriceAgreedTitle => 'Price agreed';
	@override String typePriceAgreedBody({required Object ref, required Object price, required Object currency}) => 'Price for ${ref}: ${price} ${currency}.';
	@override String get typeBookingCancelledTitle => 'Booking cancelled';
	@override String typeBookingCancelledBody({required Object ref}) => '${ref} was cancelled by the customer.';
	@override String get typeBookingCompletedTitle => 'Job completed';
	@override String typeBookingCompletedBody({required Object ref, required Object price, required Object currency}) => '${ref} is complete. Amount due: ${price} ${currency}.';
	@override String get typeBookingWithdrawnTitle => 'Provider withdrew';
	@override String typeBookingWithdrawnBody({required Object ref}) => 'The provider withdrew from ${ref}.';
	@override String get typeBookingExpiredTitle => 'Request expired';
	@override String typeBookingExpiredBody({required Object ref}) => '${ref} wasn\'t accepted in time and has expired.';
	@override String get typeListingSubmittedTitle => 'Listing awaiting approval';
	@override String typeListingSubmittedBody({required Object title}) => '"${title}" is waiting for review.';
	@override String get typeListingApprovedTitle => 'Listing approved';
	@override String typeListingApprovedBody({required Object title}) => '"${title}" is now live.';
	@override String get typeListingRejectedTitle => 'Listing rejected';
	@override String typeListingRejectedBody({required Object title}) => '"${title}" was rejected. Edit it and resubmit.';
}

// Path: nav
class _Translations$nav$en extends Translations$nav$az {
	_Translations$nav$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get listing => 'Listing';
	@override String get booking => 'Booking';
	@override String get placeAnOrder => 'Place an order';
	@override String get addFarm => 'Add farm';
	@override String get editFarm => 'Edit farm';
	@override String get newListing => 'New listing';
	@override String get conversation => 'Conversation';
	@override String get notifications => 'Notifications';
	@override String get requests => 'Nearby requests';
	@override String get ai => 'FermachiAI';
	@override String get aiChat => 'FermachiAI';
}

// Path: ai
class _Translations$ai$en extends Translations$ai$az {
	_Translations$ai$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'FermachiAI';
	@override String get subtitle => 'AI assistant for your farm';
	@override String get open => 'Open FermachiAI';
	@override String get newChat => 'New chat';
	@override String get noChats => 'No chats yet';
	@override String get noChatsHint => 'Start a new chat to ask farming questions.';
	@override String get untitled => 'New chat';
	@override String get usage => 'Usage';
	@override String messageCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count,
		one: '${count} message',
		other: '${count} messages',
	);
	@override String get placeholder => 'Ask FermachiAI…';
	@override String get send => 'Send';
	@override String get attachImage => 'Attach image';
	@override String get thinking => 'Thinking…';
	@override String get delete => 'Delete chat';
	@override String get deleteConfirm => 'Delete this chat?';
	@override String get sendFailed => 'Couldn\'t get a reply. Please try again.';
	@override String get retry => 'Try again';
	@override String get disclaimer => 'FermachiAI can make mistakes. Check important details.';
	@override String greeting({required Object name}) => 'Hi, ${name}';
	@override String get greetingAnon => 'Hi there!';
	@override String get welcomeHint => 'What would you like to ask about your farm?';
	@override String get topicFertilizer => 'Fertiliser';
	@override String get topicDisease => 'Diseases';
	@override String get topicIrrigation => 'Irrigation';
	@override String get topicPlanting => 'Planting time';
	@override String get topicToday => 'Today';
	@override String get exampleFertilizer => 'Fertiliser advice for wheat';
	@override String get exampleDisease => 'How do I identify leaf diseases on tomatoes?';
	@override String get exampleIrrigation => 'Make an irrigation schedule for my farm';
	@override String get examplePlanting => 'What is worth planting this season?';
	@override String weatherPrompt({required Object advice}) => 'Weather forecast: "${advice}" What should I do on my farm in this weather?';
	@override String get historyToday => 'Today';
	@override String get historyYesterday => 'Yesterday';
	@override String get historyWeek => 'This week';
	@override String get historyEarlier => 'Earlier';
}

// Path: equipment
class _Translations$equipment$en extends Translations$equipment$az {
	_Translations$equipment$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get navTitle => 'Equipment';
	@override String get navNew => 'Add equipment';
	@override String get navEdit => 'Edit equipment';
	@override String get myEquipment => 'My equipment';
	@override String get title => 'My equipment';
	@override String get subtitle => 'Register your machinery to take on jobs';
	@override String get add => 'Add equipment';
	@override String get addFirst => 'Add your first machine';
	@override String get empty => 'No equipment yet';
	@override String get emptyHint => 'Add your tractor, drone or other machinery – only owners of the matching equipment can take that job.';
	@override String get typeLabel => 'Equipment type';
	@override String get pickType => 'Pick a type';
	@override String get typeStepTitle => 'What kind of machinery?';
	@override String get detailsStepTitle => 'Machinery details';
	@override String get typeOther => 'Other';
	@override String get otherTypeLabel => 'Type name';
	@override String get otherTypePlaceholder => 'e.g. Plough, Truck';
	@override String get nameLabel => 'Name / Model';
	@override String get namePlaceholder => 'e.g. MTZ Belarus 1221.3';
	@override String get nameRequired => 'Name is required';
	@override String get serialLabel => 'Serial number';
	@override String get serialPlaceholder => 'e.g. MTZ-1221-0007';
	@override String get functionsLabel => 'Functions';
	@override String get functionsHint => 'The jobs this machine can perform';
	@override String functionsCount({required Object count}) => '${count} functions';
	@override String get trackingLabel => 'GPS tracking';
	@override String get trackingComingSoon => 'Coming soon';
	@override String get trackingNote => 'Live GPS tracking is in the works. For now location is set manually.';
	@override String get notesLabel => 'Notes';
	@override String get notesPlaceholder => 'Optional notes';
	@override String get save => 'Save';
	@override String get remove => 'Delete equipment';
	@override String get deleteConfirm => 'Delete this equipment?';
	@override String get saveFailed => 'Couldn\'t save equipment';
	@override String requiresType({required Object type}) => 'Only ${type} owners can take this job';
	@override String addToClaim({required Object type}) => 'Add ${type}';
	@override String get edit => 'Edit';
	@override String get texpasport => 'Registration certificate';
	@override String get texpasportRequired => 'Add the tractor\'s registration certificate.';
	@override String get addTexpasport => 'Add registration';
	@override String get statusPending => 'Being checked';
	@override String get statusRejected => 'Rejected';
	@override String get statusApproved => 'Approved';
	@override String get checking => 'We\'re checking your tractor and will let you know.';
	@override String get texpasportFront => 'Registration certificate, front';
	@override String get texpasportBack => 'Registration certificate, back';
	@override String get bothSides => 'Add photos of both the front and the back.';
	@override String get texpasportBackRequired => 'Add a photo of the back of the registration certificate.';
	@override String get front => 'Front';
	@override String get back => 'Back';
}

// Path: weather
class _Translations$weather$en extends Translations$weather$az {
	_Translations$weather$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Weather';
	@override String forFarm({required Object name}) => 'For ${name}';
	@override String get nearYou => 'Your area';
	@override String feelsLike({required Object t}) => 'Feels like ${t}°';
	@override String wind({required Object kmh}) => 'Wind ${kmh} km/h';
	@override String humidity({required Object pct}) => 'Humidity ${pct}%';
	@override String rainChance({required Object pct}) => '${pct}% chance of rain';
	@override String nightLow({required Object t}) => '${t}° tonight';
	@override String get outlook => 'The days ahead';
	@override String get today => 'Today';
	@override String get tomorrow => 'Tomorrow';
	@override String get noLocation => 'Add a farm and we will show its forecast.';
	@override String get askTitle => 'Weather';
	@override String get askBlurb => 'You have no farm yet. Use this device\'s location?';
	@override String get askAction => 'Use my location';
	@override String get askDenied => 'Location was not allowed. You can add a farm instead.';
	@override String get unavailable => 'The forecast is not available right now.';
	@override String get attribution => 'Source: OpenWeather';
	@override String get conditionClear => 'Clear';
	@override String get conditionPartlyCloudy => 'Partly cloudy';
	@override String get conditionCloudy => 'Cloudy';
	@override String get conditionRain => 'Rain';
	@override String get conditionStorm => 'Storms';
	@override String get conditionSnow => 'Snow';
	@override String get conditionFog => 'Fog';
}

// Path: auction
class _Translations$auction$en extends Translations$auction$az {
	_Translations$auction$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Auctions';
	@override String get subtitle => 'Machinery, produce and livestock lots';
	@override String get sales => 'Sales';
	@override String get saleTitle => 'Sale';
	@override String get upcomingSale => 'Next sale';
	@override String get salesEmpty => 'No sale is scheduled.';
	@override String get saleStartsIn => 'Sale starts in';
	@override String get saleEndsIn => 'Closing in';
	@override String saleLots({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} lot',
		other: '${n} lots',
	);
	@override String get saleLocation => 'Location';
	@override String get saleInspection => 'Inspection';
	@override String get saleCatalogue => 'Catalogue';
	@override String get saleClosed => 'Sale ended';
	@override String get saleOpen => 'Sale in progress';
	@override String get viewSale => 'View the sale';
	@override String get viewLots => 'View the lots';
	@override String lotNumber({required Object n}) => 'Lot ${n}';
	@override String get inSale => 'In the sale';
	@override String get closesInOrder => 'Lots close in order, a few minutes apart.';
	@override String get buyNow => 'Buy now';
	@override String get buyNowPrice => 'Buy now price';
	@override String get buyNowHint => 'Take it today instead of waiting for the sale. The offer goes once someone bids.';
	@override String buyNowConfirm({required Object price}) => 'Buy this lot for ${price}? An order is created straight away.';
	@override String get bought => 'Bought outright';
	@override String get grade => 'What the lot is';
	@override String get gradeReparable => 'Working / repairable';
	@override String get gradeParts => 'For parts';
	@override String get gradeScrap => 'Scrap';
	@override String get gradeReparableHint => 'Runs, or will run after light repair.';
	@override String get gradePartsHint => 'Does not run; a donor unit for disassembly.';
	@override String get gradeScrapHint => 'Beyond repair, sold by weight.';
	@override String get machine => 'Machine data';
	@override String get make => 'Make';
	@override String get model => 'Model';
	@override String get year => 'Year';
	@override String get hours => 'Operating hours';
	@override String get serialNumber => 'Serial number';
	@override String get maintenance => 'Maintenance history';
	@override String get condition => 'Condition of key components';
	@override String get conditionHint => 'The lot passed an independent inspection.';
	@override String get componentEngine => 'Engine';
	@override String get componentTransmission => 'Transmission';
	@override String get componentHydraulics => 'Hydraulics';
	@override String get componentUndercarriage => 'Undercarriage';
	@override String get componentCabElectrics => 'Cab and electrics';
	@override String get componentTyres => 'Tyres';
	@override String get ratingWorks => 'Works';
	@override String get ratingRepair => 'Needs repair';
	@override String get ratingBroken => 'Not working';
	@override String get ratingUnknown => 'Not checked';
	@override String get simaTitle => 'Verify with SIMA';
	@override String get simaWhy => 'Verify your identity with SIMA before bidding. Signing up and browsing do not need it.';
	@override String get simaStart => 'Verify with SIMA';
	@override String get simaWaiting => 'Confirm it in your SIMA app';
	@override String simaCode({required Object code}) => 'Confirmation code: ${code}';
	@override String get simaConfirm => 'I have confirmed';
	@override String get simaDone => 'Identity verified';
	@override String get simaFailed => 'The confirmation did not go through. Try again.';
	@override String get simaVerified => 'Verified with SIMA';
	@override String get couldNotBuy => 'The purchase did not go through';
	@override String get mine => 'My auctions';
	@override String get lot => 'Lot';
	@override String get tabLive => 'Live';
	@override String get tabScheduled => 'Upcoming';
	@override String get tabEnded => 'Ended';
	@override String get sortEnding => 'Ending soon';
	@override String get sortNewest => 'Newest';
	@override String get sortPriceAsc => 'Price, low first';
	@override String get sortPriceDesc => 'Price, high first';
	@override String get searchPlaceholder => 'Search lots';
	@override String get nothingFound => 'No lots found';
	@override String get tryDifferent => 'Try another category or search term.';
	@override String get currentBid => 'Current bid';
	@override String get startingPrice => 'Starting price';
	@override String get noBidsYet => 'No bids yet';
	@override String bids({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} bid',
		other: '${n} bids',
	);
	@override String bidders({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} bidder',
		other: '${n} bidders',
	);
	@override String get endsIn => 'Ends in';
	@override String get startsIn => 'Starts in';
	@override String get ended => 'Ended';
	@override String get extended => 'Time extended';
	@override String get dayShort => 'd';
	@override String get hourShort => 'h';
	@override String get minuteShort => 'm';
	@override String get reserveMet => 'Reserve met';
	@override String get reserveNotMet => 'Reserve not met';
	@override String get reservePrice => 'Reserve price';
	@override String get placeBid => 'Place bid';
	@override String get yourMax => 'Your maximum bid (₼)';
	@override String get yourMaxHint => 'We bid only the minimum needed to keep you in the lead.';
	@override String minNext({required Object price}) => 'Minimum: ${price}';
	@override String get youLead => 'You are leading';
	@override String get outbid => 'You have been outbid';
	@override String get tieLost => 'The same amount was bid earlier';
	@override String get raised => 'Your maximum was raised';
	@override String yourMaxIs({required Object price}) => 'Your maximum: ${price}';
	@override String get bidsFinal => 'Bids are final and cannot be withdrawn.';
	@override String bidderAlias({required Object n}) => 'Bidder ${n}';
	@override String get you => 'You';
	@override String get auto => 'auto';
	@override String get history => 'Bid history';
	@override String get noHistory => 'No bids yet.';
	@override String get showAll => 'Show all';
	@override String get watch => 'Watch';
	@override String get watching => 'Watching';
	@override String get adminBrowseOnly => 'As an admin you can browse, but not bid.';
	@override String get sellerCannotBid => 'You cannot bid on your own lot.';
	@override String get seller => 'Seller';
	@override String get hammer => 'Final price';
	@override String liveCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} live lot',
		other: '${n} live lots',
	);
	@override String get browse => 'Browse auctions';
	@override String get won => 'You won the auction';
	@override String get lost => 'The lot sold to another bidder';
	@override String get soldTitle => 'Lot sold';
	@override String payBy({required Object date}) => 'Pay by: ${date}';
	@override String get goToOrder => 'Go to payment';
	@override String get orderFromAuction => 'Auction order';
	@override String get paymentDue => 'Payment due';
	@override String get sellerDecision => 'Accept the highest bid?';
	@override String decisionUntil({required Object date}) => 'Decide by: ${date}';
	@override String get acceptTopBid => 'Accept the bid';
	@override String get acceptConfirm => 'Accept the highest bid? An order will be created.';
	@override String get declineTopBid => 'Decline';
	@override String get declineConfirm => 'Decline the bid? The lot stays unsold.';
	@override String get cancel => 'Cancel auction';
	@override String get cancelConfirm => 'Cancel this auction?';
	@override String get relist => 'Relist the lot';
	@override String attempts({required Object used, required Object allowed}) => 'Attempt ${used} of ${allowed}';
	@override String attemptsLeft({required Object n}) => '${n} attempts left';
	@override String get attemptsNone => 'No attempts left';
	@override String get relistConfirm => 'Put this lot up for auction again?';
	@override String get couldNotBid => 'The bid was not placed';
	@override String get statusDraft => 'Awaiting approval';
	@override String get statusScheduled => 'Scheduled';
	@override String get statusLive => 'Live';
	@override String get statusSold => 'Sold';
	@override String get statusReserveNotMet => 'Reserve not met';
	@override String get statusUnsold => 'Unsold';
	@override String get statusCancelled => 'Cancelled';
	@override String get statusUnpaid => 'Unpaid';
	@override String get mineSelling => 'Selling';
	@override String get mineBidding => 'Bidding';
	@override String get mineWatching => 'Watching';
	@override String get mineEmpty => 'No lots here yet.';
	@override String get saleMode => 'How to sell';
	@override String get saleFixed => 'Fixed price';
	@override String get saleAuction => 'Auction';
	@override String get saleAuctionHint => 'Buyers bid; the highest bid wins.';
	@override String get formStartingPrice => 'Starting price (₼)';
	@override String get formReservePrice => 'Reserve price (₼)';
	@override String get formReserveHint => 'A hidden minimum. Leave empty for no reserve.';
	@override String get formDuration => 'Duration';
	@override String formDays({required Object n}) => '${n} days';
	@override String get formCommission => 'Commission: 5% of the sale price, paid by the seller.';
	@override String get formStartsAfterApproval => 'The auction starts once an admin approves it.';
	@override String get formLocked => 'A listing cannot be edited while its auction is running.';
	@override String get lotQuantity => 'Lot size';
	@override String get sellByAuction => 'Sell by auction';
	@override String get formScheduledStart => 'Start time';
	@override String get formAfterApproval => 'After approval';
	@override String get formPickTime => 'Pick a time';
	@override String get formOwnTiming => 'On its own';
}

// Path: priceUnitOption
class _Translations$priceUnitOption$en extends Translations$priceUnitOption$az {
	_Translations$priceUnitOption$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get per_hour => 'Per hour';
	@override String get per_day => 'Per day';
	@override String get per_hectare => 'Per hectare';
	@override String get per_trip => 'Per trip';
	@override String get per_item => 'Per item';
	@override String get per_kg => 'Per kg';
}

// Path: card
class _Translations$card$en extends Translations$card$az {
	_Translations$card$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get order => 'Order';
}

// Path: news
class _Translations$news$en extends Translations$news$az {
	_Translations$news$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Farming news';
	@override String get subtitle => 'Agriculture news';
	@override String get empty => 'No news yet.';
	@override String get notFound => 'News item not found.';
	@override String get source => 'Source';
	@override String get more => 'More news';
}

// Path: accountTypes
class _Translations$accountTypes$en extends Translations$accountTypes$az {
	_Translations$accountTypes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Account types';
	@override String get hint => 'You can pick more than one.';
	@override String get statusNone => 'Documents needed';
	@override String get statusPending => 'Under review';
	@override String get statusApproved => 'Approved';
	@override String get statusRejected => 'Rejected';
	@override String get complete => 'Complete';
	@override String get edit => 'Edit';
	@override String reason({required Object reason}) => 'Reason: ${reason}';
	@override String get atLeastOne => 'Choose at least one account type.';
	@override String get drivesSelf => 'I drive it myself';
}

// Path: ownerSetup
class _Translations$ownerSetup$en extends Translations$ownerSetup$az {
	_Translations$ownerSetup$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Finish your account';
	@override String get intro => 'We check it, then you see jobs nearby.';
	@override String get businessName => 'Company name';
	@override String get businessNamePlaceholder => 'E.g. Agro Park LLC';
	@override String get voen => 'VÖEN (tax ID)';
	@override String get submit => 'Send for review';
	@override String get sent => 'Sent. Under review.';
	@override String get addTractor => 'Add your tractor';
	@override String get myTractors => 'My tractors';
	@override String get kindLabel => 'Who are you working as?';
	@override String get kindCompany => 'Company';
	@override String get kindPerson => 'Individual';
	@override String get fin => 'FIN';
	@override String get finHint => '7 characters on your ID card';
	@override String get idPhoto => 'Photo of your ID card';
	@override String get drivesSelf => 'I drive it myself';
	@override String get drivesSelfHint => 'Turn off if your driver does the work.';
	@override String get licencePhoto => 'Photo of your tractor driving licence';
	@override String get addPhoto => 'Add a photo';
	@override String get changePhoto => 'Change photo';
	@override String get privacy => 'Only the Fermachi team sees your documents.';
	@override String get needId => 'Add a photo of your ID card.';
	@override String get needLicence => 'Add a photo of your driving licence.';
	@override String get sentTitle => 'Sent';
	@override String get sentBody => 'We are checking it and will let you know. Meanwhile, add your tractor.';
	@override String get later => 'Later';
}

// Path: operatorSetup
class _Translations$operatorSetup$en extends Translations$operatorSetup$az {
	_Translations$operatorSetup$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Operator profile';
	@override String get intro => 'Once reviewed, owners can invite you to jobs.';
	@override String get machines => 'What do you drive?';
	@override String get experience => 'Experience (years)';
	@override String get licenceNumber => 'Tractor driving licence number';
	@override String get licenceNumberHint => 'Issued by the Ministry of Agriculture, e.g. SV 123456';
	@override String get licencePhoto => 'Tractor driving licence photo';
	@override String get addPhoto => 'Add a photo';
	@override String get changePhoto => 'Change photo';
	@override String get radius => 'How far you travel (km)';
	@override String get available => 'I\'m taking work';
	@override String get minRate => 'Minimum pay (₼/ha)';
	@override String get bio => 'About you';
	@override String get save => 'Save and send';
	@override String get saved => 'Saved';
	@override String get needPhoto => 'Add a photo of your licence.';
	@override String get needLicenceNumber => 'Enter your licence number.';
	@override String get needMachine => 'Choose at least one machine type.';
	@override String get later => 'Later';
}

// Path: tractorForm
class _Translations$tractorForm$en extends Translations$tractorForm$az {
	_Translations$tractorForm$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get details => 'Tractor details';
	@override String get make => 'Make';
	@override String get model => 'Model';
	@override String get year => 'Year';
	@override String get horsepower => 'Horsepower';
	@override String get plate => 'Plate number';
	@override String get base => 'Base';
	@override String get baseHint => 'Where the tractor sets out from.';
	@override String get radius => 'Service radius (km)';
	@override String get works => 'Works and prices';
	@override String get worksHint => 'Pick the works it does and set a price.';
	@override String get pricePerHa => '₼/ha';
	@override String get haPerDay => 'ha/day';
	@override String reference({required Object price}) => 'Typical ${price} ₼/ha';
	@override String worksCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} work',
		other: '${n} works',
	);
}

// Path: tractorJob
class _Translations$tractorJob$en extends Translations$tractorJob$az {
	_Translations$tractorJob$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get orderTitle => 'Book a tractor';
	@override String get orderShort => 'Tractor booking';
	@override String get stepWork => 'Which work?';
	@override String referencePrice({required Object price}) => 'Typical ${price} ₼/ha';
	@override String get farm => 'Farm';
	@override String get pickOnMap => 'Pick a place on the map';
	@override String get orPickOnMap => 'or pick a place on the map';
	@override String get hectares => 'Area (ha)';
	@override String get hectaresHint => 'Taken from the farm; you can change it.';
	@override String get window => 'Date window';
	@override String get windowHint => 'The work must be done within it. Up to 60 days.';
	@override String get pickDates => 'Pick dates';
	@override String get priceRange => 'Price range per hectare (₼)';
	@override String get priceMin => 'Min';
	@override String get priceMax => 'Max';
	@override String get priceHint => 'Filled in from the typical price.';
	@override String get notes => 'Note';
	@override String get notesPlaceholder => 'Soil, access road or anything else important';
	@override String get submit => 'Send the request';
	@override String get posted => 'Request sent. Offers will come in.';
	@override String get needFarmOrPin => 'Choose a farm or pick a place on the map.';
	@override String get needHectares => 'Enter the area.';
	@override String get needWindow => 'Pick the date window.';
	@override String get notOpen => 'Tractor booking opens soon.';
	@override Map<String, String> get stage => {
		'open': 'Finding a tractor',
		'needs_operator': 'Picking a driver',
		'awaiting_funding': 'Waiting for payment',
		'ready': 'Ready',
		'in_progress': 'In progress',
		'awaiting_confirmation': 'Waiting for confirmation',
		'completed': 'Completed',
		'cancelled': 'Cancelled',
		'awaiting_bank': 'Transfer being checked',
	};
	@override String get offers => 'Offers';
	@override String get noOffers => 'No offers yet. We\'ve told the owners nearby.';
	@override String get sortPrice => 'Price';
	@override String get sortDate => 'Earliest';
	@override String get sortRating => 'Rating';
	@override String get outsideRange => 'Outside your range';
	@override String get total => 'Total';
	@override String perHa({required Object price}) => '${price} ₼/ha';
	@override String get accept => 'Accept';
	@override String get acceptTitle => 'Accept this offer?';
	@override String get acceptBody => 'The other offers will be declined.';
	@override String get area => 'Area';
	@override String get agreed => 'Agreed price';
	@override String get workDays => 'Work days';
	@override String get tractor => 'Tractor';
	@override String get owner => 'Tractor owner';
	@override String get farmer => 'Farmer';
	@override String get proposeDates => 'Change dates';
	@override String proposedDates({required Object dates}) => 'New dates proposed: ${dates}';
	@override String get agreeDates => 'Agree';
	@override String get waitingDates => 'Waiting for a reply';
	@override String fundingDue({required Object date}) => 'Payment due: ${date}';
	@override String get nearbyTitle => 'Jobs';
	@override String get nearbyEmpty => 'No open jobs yet.';
	@override String get notApprovedOwner => 'You will see jobs once your account is approved.';
	@override String get allServices => 'All';
	@override String distance({required Object km}) => '${km} km';
	@override String farmerRange({required Object min, required Object max}) => 'Farmer: ${min}–${max} ₼/ha';
	@override String myRate({required Object price}) => 'Your price: ${price} ₼/ha';
	@override String offersSoFar({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} offer',
		other: '${n} offers',
	);
	@override String get sendOffer => 'Send offer';
	@override String get editOffer => 'Change offer';
	@override String get withdrawOffer => 'Withdraw';
	@override String myOffer({required Object price}) => 'Your offer: ${price} ₼/ha';
	@override String get offerTractor => 'Tractor';
	@override String get tractorBusy => 'Busy';
	@override String get offerPrice => 'Price (₼/ha)';
	@override String get offerDates => 'Work days';
	@override String get selfOperated => 'I\'ll drive it myself';
	@override String get offerNote => 'Note';
	@override String get offerSent => 'Offer sent';
	@override String get noFreeTractor => 'No free tractor on these dates.';
	@override String get operator => 'Driver';
	@override String get findOperator => 'Pick a driver';
	@override String get driveMyself => 'I will drive';
	@override String get operatorsEmpty => 'No free operator nearby on these days.';
	@override String get inviteTitle => 'Invite the operator';
	@override String get operatorPayPerHa => 'Operator pay (₼/ha)';
	@override String suggestedPay({required Object price}) => 'Suggested: ${price} ₼/ha';
	@override String payTotal({required Object total}) => 'Total ${total} ₼';
	@override String get sendInvite => 'Send invite';
	@override String get inviteSent => 'Invite sent';
	@override String invitedOperator({required Object name, required Object price}) => 'Invited: ${name}, ${price} ₼/ha';
	@override String inviteExpires({required Object time}) => 'Waiting for a reply until ${time}';
	@override String get cancelInvite => 'Cancel invite';
	@override String experienceYears({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} yr experience',
		other: '${n} yrs experience',
	);
	@override String minRate({required Object price}) => 'From ${price} ₼/ha';
	@override String get operatorPay => 'Operator pay';
	@override String get yourPay => 'Your pay';
	@override String get withdrawOperator => 'Leave the job';
	@override String get withdrawOperatorTitle => 'Leave this job?';
	@override String get withdrawOperatorBody => 'The tractor owner will look for a new operator.';
	@override String get invitesTitle => 'Invites';
	@override String get invitesEmpty => 'No invites yet.';
	@override String get notApprovedOperator => 'Invites come once your account is approved.';
	@override String get decline => 'Decline';
	@override String get inviteAccepted => 'The job is yours';
	@override String get phoneAfterFunding => 'The phone shows once the job is paid.';
	@override String get call => 'Call';
	@override Map<String, String> get inviteStatus => {
		'pending': 'Waiting',
		'accepted': 'Accepted',
		'declined': 'Declined',
		'expired': 'Expired',
		'cancelled': 'Cancelled',
	};
	@override String get hintPickOffer => 'Your turn: pick an offer.';
	@override String get hintFindOperator => 'Your turn: pick a driver.';
	@override String get hintWaitOperator => 'The owner is picking a driver.';
	@override String get roleAll => 'All';
	@override String get roleMine => 'My orders';
	@override String get roleOwner => 'Equipment jobs';
	@override String get roleOperator => 'Operator jobs';
	@override String canStartOn({required Object date}) => 'Can start from ${date}';
	@override String get capHint => 'Never billed above the area paid for.';
	@override String get worked => 'Work done';
	@override String get bill => 'Bill';
	@override String get refundBack => 'Refunded to you';
	@override String get refunded => 'Refunded';
	@override String get settlement => 'Settlement';
	@override String get ownerNet => 'Owner keeps';
	@override String get commission => 'Fermachi commission';
	@override String get confirmWork => 'Confirm the work';
	@override String reviewPerson({required Object name}) => 'Review ${name}';
	@override String get withdrawJob => 'Withdraw from the job';
	@override String get withdrawJobHint => 'The job reopens for offers. Less than 7 days before the start, this counts as a strike.';
	@override String get callFarmer => 'Call the farmer';
	@override String busyDays({required Object dates}) => 'Already booked: ${dates}';
	@override String payLow({required Object price}) => 'Usual pay is ${price} ₼/ha. Operators may decline less.';
	@override String payBelowMin({required Object name, required Object price}) => '${name} asks at least ${price} ₼/ha.';
	@override String get wizStep1 => 'What work do you need?';
	@override String get wizStep1Sub => 'Prices are market averages per hectare.';
	@override String get wizStep2 => 'Where and when?';
	@override String get wizStep3 => 'How much per hectare?';
	@override String wideWindow({required Object range}) => '${range}. A wide window brings more offers.';
	@override String get change => 'Change';
	@override String avgTag({required Object price}) => 'Avg ${price}';
	@override String get estimate => 'Estimate';
	@override String get escrowNote => 'You pay before the work. The money is held until it is done.';
	@override String pickOne({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} offer. Pick it or wait.',
		other: '${n} offers. Pick one.',
	);
	@override String get tagEarliest => 'earliest';
	@override String get tagCheapest => 'cheapest';
	@override String tagAbove({required Object price}) => '${price} ₼ over';
	@override String agreeWith({required Object name}) => 'Agree with ${name}';
	@override String haTimes({required Object ha, required Object price}) => '${ha} ha × ${price} ₼';
	@override String startsOn({required Object date}) => 'Starts ${date}';
	@override String moneyHeld({required Object total}) => '${total} held safely';
	@override String get moneyHeldHint => 'Paid out once you confirm the work.';
	@override String get tlOffer => 'Owner took it';
	@override String get tlOperator => 'Driver assigned';
	@override String get tlPaid => 'Paid';
	@override String get tlStart => 'Work starts';
	@override String get tlWorking => 'Work in progress';
	@override String get tlConfirm => 'Farmer confirmed';
	@override String get tlDone => 'Done';
	@override String get ownerEyebrow => 'Tractor owner';
	@override String nearbySub({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} open job',
		other: '${n} open jobs',
	);
	@override String get newTag => 'New';
	@override String inRange({required Object price}) => 'Your ${price} ₼ is in range';
	@override String overRange({required Object price, required Object diff}) => 'Your ${price} ₼ is ${diff} ₼ over';
	@override String get details => 'Details';
	@override String invitedBy({required Object name}) => '${name} is calling you';
	@override String hoursLeft({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} hour left',
		other: '${n} hours left',
	);
	@override String get earnings => 'Your earnings';
	@override String get moneySafe => 'Money protected';
	@override String get phonePrivate => 'The farmer sees your number after payment.';
	@override String get workLabel => 'Work';
	@override String get whenLabel => 'When';
}

// Path: adminTractor
class _Translations$adminTractor$en extends Translations$adminTractor$az {
	_Translations$adminTractor$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get approvalsTitle => 'Account approvals';
	@override String get approvalsEmpty => 'No applications waiting';
	@override String get owner => 'Tractor owner';
	@override String get operator => 'Operator';
	@override String get company => 'Company';
	@override String get voen => 'VÖEN';
	@override String get tractors => 'Tractors';
	@override String get licence => 'Licence';
	@override String get licenceNumber => 'Licence no.';
	@override String get experience => 'Experience';
	@override String years({required Object n}) => '${n} yrs';
	@override String get machines => 'Drives';
	@override String get radius => 'Radius';
	@override String get minRate => 'Lowest pay';
	@override String get approve => 'Approve';
	@override String get reject => 'Reject';
	@override String get rejectReason => 'Reason';
	@override String get rejectPlaceholder => 'E.g. the VÖEN does not match';
	@override String get strikes => 'Late withdrawals';
	@override String get tractorSide => 'Tractor side';
	@override String get waiting => 'Waiting';
	@override String get kind => 'Type';
	@override String get fin => 'FIN';
	@override String get drivesSelf => 'Drives it';
	@override String get yes => 'Yes';
	@override String get no => 'No';
	@override String get idDocument => 'ID card';
	@override String get licenceDocument => 'Tractor licence';
	@override String get approveBoth => 'Approve both';
	@override String get texpasport => 'Registration';
	@override String get noTexpasport => 'No registration';
	@override String get inactive => 'Inactive';
	@override String get filterTractor => 'Tractor';
	@override String get editTractor => 'Edit tractor';
	@override String get active => 'Active';
	@override String get saved => 'Saved';
	@override String get noTractors => 'No tractors';
	@override String get texpasportFront => 'Front';
	@override String get texpasportBack => 'Back';
	@override String get noTexpasportBack => 'No back side';
}

// Path: planning
class _Translations$planning$en extends Translations$planning$az {
	_Translations$planning$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Planning';
	@override String get perHa => 'Per hectare';
	@override String get price => 'Price';
	@override String get fuel => 'Fuel';
	@override String get operator => 'Operator';
	@override String get commission => 'Commission';
	@override String get net => 'You keep';
	@override String get fuelPrice => 'Fuel price (₼/l)';
	@override String get usingReference => 'No price of yours yet, using the typical one.';
	@override String get demand => 'Demand nearby, ha';
	@override String get mine => 'Your jobs';
	@override String get others => 'Won by others';
	@override String get open => 'Open requests';
	@override String get lastYear => 'Last year';
	@override String get forecast => 'Forecast';
	@override String share({required Object pct}) => 'If you win ${pct}% of open demand';
	@override String get forecastHa => 'Area for the year';
	@override String get forecastNet => 'Income for the year';
	@override String get capacity => 'Tractor load';
	@override String perMonth({required Object ha}) => '${ha} ha/month';
	@override String get estimated => 'estimate';
	@override String get noTractors => 'Add a tractor to plan.';
	@override String get noDemand => 'No demand nearby this year.';
	@override String get notApproved => 'Planning opens once your account is approved.';
}

// Path: kiss
class _Translations$kiss$en extends Translations$kiss$az {
	_Translations$kiss$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get orderCta => 'Call a tractor';
	@override String get heroSub => 'A tractor owner nearby takes it and comes.';
	@override String get yourJobs => 'Your jobs';
	@override String get jobsEmptyFarmer => 'Call a tractor and your job shows up here.';
	@override String get jobsEmpty => 'Your jobs show up here.';
	@override String get nearbyNone => 'No jobs nearby yet';
	@override String get ownerHeroSub => 'The first to take a job gets it.';
	@override String get addTractorTitle => 'Add your tractor';
	@override String get addTractorBody => 'Add your tractor to see the jobs nearby.';
	@override String get addTractor => 'Add tractor';
	@override String get checkingTitle => 'We are checking your documents';
	@override String get checkingBody => 'It usually takes a day. We will let you know.';
	@override String get rejectedTitle => 'Documents not accepted';
	@override String get resend => 'Send again';
	@override String get finishTitle => 'Finish your account';
	@override String get finishBody => 'Send your documents to get started.';
	@override String get finish => 'Finish';
	@override String get driverHero => 'Drive a tractor, earn.';
	@override String get invites => 'Invites';
	@override String get noInvites => 'No invites yet';
	@override String get whatNeeded => 'What do you need?';
	@override String get where => 'Where, how many hectares?';
	@override String get when => 'When?';
	@override String get thisWeek => 'This week';
	@override String get nextWeek => 'Next week';
	@override String get pickDates => 'Pick dates';
	@override String get rangeStart => 'Pick the first day';
	@override String get rangeEnd => 'Pick the last day';
	@override String rangeMax({required Object n}) => 'Up to ${n} days';
	@override String get choose => 'Choose';
	@override String get prevMonth => 'Previous month';
	@override String get nextMonth => 'Next month';
	@override String usualPrice({required Object p, required Object total}) => 'Usual price: ${p} ₼/ha · about ${total} ₼';
	@override String get priceInfo => 'The first tractor owner to take it works for this price. Your money is held until the work is done.';
	@override String get send => 'Send';
	@override String get change => 'Change';
	@override String get onMap => 'Pick on the map';
	@override String get newPlace => 'New place';
	@override String get drawField => 'Draw the field (optional)';
	@override String get pinnedPlace => 'Place picked on the map';
	@override String get openInMaps => 'Open in maps';
	@override String get place => 'Place';
	@override String get yourTurn => 'Your turn';
	@override String get active => 'Active';
	@override String get past => 'Past';
	@override String payCard({required Object amount}) => 'Pay ${amount}';
	@override String get payCardNote => 'The money is held until the work is done.';
	@override String get reviewTitle => 'How did it go?';
	@override String get reviewSent => 'Thanks for your review';
	@override String get myRole => 'My role';
	@override String get roleQuestion => 'Who are you?';
	@override String get roleHint => 'Pick one. You can change it later in Profile.';
	@override String get roleFarmer => 'Farmer';
	@override String get roleFarmerDesc => 'I need a tractor';
	@override String get roleOwner => 'Tractor owner';
	@override String get roleOwnerDesc => 'I have a tractor';
	@override String get roleDriver => 'Driver';
	@override String get roleDriverDesc => 'I drive tractors';
	@override String get rolePick => 'Pick one';
	@override String get drivesQuestion => 'Do you drive it yourself?';
	@override String get yes => 'Yes';
	@override String get no => 'No';
	@override String get switchRoleTitle => 'Change role?';
	@override String get switchRoleBody => 'Your home screen changes to the new role.';
	@override String get myTractors => 'My tractors';
	@override String missedWorks({required Object works}) => 'There’s ${works} work nearby, but your tractor doesn’t do it.';
	@override String get addWork => 'Add it to your tractor';
	@override String get notOwner => 'Your tractors don’t show on jobs';
	@override String notOwnerSub({required Object role}) => 'Only tractor owners see jobs. Your role: ${role}.';
	@override String get becomeOwner => 'Become a tractor owner';
	@override String get news => 'News';
	@override String get weather => 'Weather';
	@override String get nextStep => 'Next step';
	@override String get waitingOffers => 'Waiting for a tractor owner. We will let you know when one takes it.';
	@override String driverComes({required Object date}) => 'The money is held. The driver comes on ${date}.';
	@override String get workGoing => 'The work is under way.';
	@override String startOn({required Object date}) => 'Start the work on ${date}.';
	@override String get finishWork => 'Tap when the work is done.';
	@override String get doneThanks => 'The work is done. Leave a review.';
	@override String get allDone => 'The work is done. Thank you!';
	@override String get cancelled => 'This job was cancelled.';
	@override String get people => 'People';
	@override String get farmer => 'Farmer';
	@override String get driver => 'Driver';
	@override String get call => 'Call';
	@override String get chat => 'Message';
	@override String nearbyHero({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} job nearby',
		other: '${n} jobs nearby',
	);
	@override String get now => 'Now';
	@override String sendTotal({required Object total}) => 'Send · ${total}';
	@override String get take => 'Take the job';
	@override String get takenByOther => 'Someone else has already taken this job.';
	@override String get takenYours => 'The job is yours. You start once the farmer pays.';
	@override String reasonTooFar({required Object distance, required Object reach}) => 'Too far: ${distance} km. Your tractor goes up to ${reach} km.';
	@override String get reasonWork => 'Your tractor does not do this work.';
	@override String get reasonNoTractor => 'Add your tractor first.';
	@override String get reasonNotApproved => 'Your account is waiting for approval.';
	@override String get whatsappAsk => 'Want this job anyway? Write to us on WhatsApp';
	@override String get whatsappShort => 'Message us on WhatsApp';
	@override String get waitingOwner => 'Waiting for a tractor owner';
	@override String get waitingOwnerBody => 'The first tractor owner to take it will come. We will notify you.';
	@override String get price => 'Price';
	@override String get region => 'Region';
	@override String get regionPick => 'Choose a region';
	@override String get reasonTractorPending => 'Your tractor is being checked.';
}

// Path: payMethod
class _Translations$payMethod$en extends Translations$payMethod$az {
	_Translations$payMethod$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'How will you pay?';
	@override String get method => 'Payment method';
	@override Map<String, String> get name => {
		'cash': 'Cash',
		'bank_transfer': 'Bank transfer',
		'card': 'By card',
		'farm_card': 'Farm card',
	};
	@override String get cashSub => 'To the owner after the work';
	@override String get bankSub => 'To the Fermachi account';
	@override String get soon => 'Soon';
	@override String get cashNote => 'You pay the tractor owner in cash after the work.';
	@override String get cashCta => 'I\'ll pay cash';
	@override String get cashDone => 'Cash chosen. The job is ready.';
	@override String get bankNote => 'Send it to this account, then tap I sent it.';
	@override String get bankCta => 'I sent it';
	@override String get bankDone => 'We\'re checking your transfer and will let you know.';
	@override String get bankMissing => 'Bank details are not set yet. Message us.';
	@override String get bankName => 'Bank';
	@override String get iban => 'IBAN';
	@override String get recipient => 'Recipient';
	@override String get voen => 'Tax ID (VÖEN)';
	@override String get amount => 'Amount';
	@override String get copy => 'Copy';
	@override String get copied => 'Copied';
	@override String get awaitingBank => 'Your transfer is being checked. The job is ready once it\'s confirmed.';
	@override String get awaitingBankOther => 'The farmer\'s transfer is being checked.';
	@override String get farmerCash => 'Pay the tractor owner in cash after the work.';
	@override String ownerCash({required Object rate}) => 'The farmer pays you cash after the work. You owe Fermachi the ${rate}% commission.';
}

// Path: crew
class _Translations$crew$en extends Translations$crew$az {
	_Translations$crew$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Operators';
	@override String get add => 'Add operator';
	@override String get empty => 'Add the drivers of your tractors.';
	@override String tractors({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} tractor',
		other: '${n} tractors',
	);
	@override String get allTractors => 'All tractors';
	@override String get hasAccount => 'Has an account';
	@override String get name => 'Name';
	@override String get surname => 'Surname';
	@override String get newAccount => 'A new account will be created and sent an SMS.';
	@override String get tractorsLabel => 'Tractors';
	@override String get assignAll => 'Assign to all';
	@override String get remove => 'Remove operator';
	@override String get removeTitle => 'Remove this operator?';
	@override String removeBody({required Object name}) => '${name} will no longer drive your tractors.';
	@override String operators({required Object names}) => 'Operator: ${names}';
	@override String get noOperator => 'No operator';
	@override String get assign => 'Assign';
	@override String company({required Object name}) => 'Company: ${name}';
	@override String get leave => 'Leave';
	@override String get leaveTitle => 'Leave this tractor?';
	@override String get leaveBody => 'You won\'t take jobs with this tractor anymore.';
	@override String get saved => 'Saved';
}

// Path: admin.tabs
class _Translations$admin$tabs$en extends Translations$admin$tabs$az {
	_Translations$admin$tabs$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get inbox => 'Tasks';
	@override String get listings => 'Listings';
	@override String get support => 'Support';
	@override String get lookup => 'Search';
	@override String get more => 'More';
}

// Path: admin.inbox
class _Translations$admin$inbox$en extends Translations$admin$inbox$az {
	_Translations$admin$inbox$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Work inbox';
	@override String get listings => 'Listings to review';
	@override String get support => 'Support awaiting reply';
	@override String get bookings => 'Bookings needing attention';
	@override String get auctions => 'Auctions needing attention';
	@override String get allClear => 'All clear';
	@override String get nothing => 'Nothing waiting';
	@override String get recent => 'Recent activity';
	@override String get seeAll => 'See all';
	@override String get sale => 'Sale';
	@override String get noActivity => 'Nothing yet';
	@override String get approvals => 'Account approvals';
}

// Path: admin.history
class _Translations$admin$history$en extends Translations$admin$history$az {
	_Translations$admin$history$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'History';
	@override String get empty => 'Nothing recorded yet';
	@override String get reason => 'Reason';
	@override String get note => 'Note';
	@override String get fields => 'Changed';
	@override String photosRemoved({required Object n}) => '${n} photos removed';
	@override String get houseLimit => 'default';
}

// Path: admin.activity
class _Translations$admin$activity$en extends Translations$admin$activity$az {
	_Translations$admin$activity$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Activity';
	@override String get groupAll => 'All';
	@override String get groupListings => 'Listings';
	@override String get groupUsers => 'Users';
	@override String get groupSupport => 'Support';
	@override String get groupAuctions => 'Auctions';
	@override String get groupContent => 'Content';
	@override String get groupBookings => 'Orders';
}

// Path: admin.lookup
class _Translations$admin$lookup$en extends Translations$admin$lookup$az {
	_Translations$admin$lookup$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Search';
	@override String get users => 'Users';
	@override String get bookings => 'Bookings';
	@override String get payments => 'Payments';
	@override String get searchUsers => 'Name, phone or email';
	@override String get searchBookings => 'Code, name or listing';
	@override String get searchPayments => 'Code, booking or name';
	@override String get noResults => 'Nothing found';
	@override String get pendingTransfers => 'Pending transfers';
}

// Path: admin.user
class _Translations$admin$user$en extends Translations$admin$user$az {
	_Translations$admin$user$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get phone => 'Phone';
	@override String get email => 'Email';
	@override String get region => 'Region';
	@override String get joined => 'Joined';
	@override String get status => 'Status';
	@override String get active => 'Active';
	@override String get suspended => 'Suspended';
	@override String get deleted => 'Deleted';
	@override String get suspend => 'Suspend';
	@override String get reactivate => 'Reactivate';
	@override String get suspendTitle => 'Suspend this user?';
	@override String get suspendBody => 'They will be signed out and can\'t sign in.';
	@override String get reactivateTitle => 'Reactivate this user?';
	@override String get ordersPlaced => 'Orders placed';
	@override String get jobsTaken => 'Jobs taken';
	@override String get spent => 'Spent';
	@override String get earned => 'Earned';
	@override String get recentBookings => 'Recent bookings';
	@override String get noBookings => 'No bookings';
	@override String get edit => 'Edit';
	@override String get editTitle => 'Edit user';
	@override String get name => 'Name';
	@override String get types => 'Account types';
	@override String get farmer => 'Farmer';
	@override String get experienceYears => 'Experience (years)';
	@override String get radiusKm => 'Radius (km)';
	@override String get minRate => 'Minimum rate (₼/ha)';
	@override String get saved => 'Saved';
}

// Path: admin.booking
class _Translations$admin$booking$en extends Translations$admin$booking$az {
	_Translations$admin$booking$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Booking';
	@override String get parties => 'Parties';
	@override String get customer => 'Buyer';
	@override String get provider => 'Seller / provider';
	@override String get listing => 'Listing';
	@override String get details => 'Details';
	@override String get requested => 'Ordered';
	@override String get scheduled => 'Scheduled';
	@override String get quantity => 'Quantity';
	@override String get quoted => 'Quoted price';
	@override String get agreed => 'Agreed price';
	@override String get kFinal => 'Final price';
	@override String get payments => 'Payments';
	@override String get noPayments => 'No payments';
	@override String get openChat => 'Open conversation';
	@override String get changeStatus => 'Change status';
	@override String get stage => 'Stage';
	@override String get note => 'Note';
	@override String get notePlaceholder => 'Write why. Both sides will see it.';
	@override String get noteRequired => 'Write a note.';
	@override String get statusChanged => 'Status changed';
	@override Map<String, String> get target => {
		'open': 'Open',
		'ready': 'Ready',
		'in_progress': 'In progress',
		'completed': 'Completed',
		'cancelled': 'Cancelled',
	};
	@override String get received => 'Payment received';
	@override String get receivedTitle => 'Did the transfer arrive?';
	@override String get receivedBody => 'The job becomes ready.';
	@override String get bankPending => 'Transfer pending';
	@override String get commissionOwed => 'Commission owed';
}

// Path: admin.supportFilter
class _Translations$admin$supportFilter$en extends Translations$admin$supportFilter$az {
	_Translations$admin$supportFilter$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get awaiting => 'Awaiting reply';
	@override String get open => 'Open';
	@override String get resolved => 'Resolved';
	@override String get all => 'All';
}

// Path: admin.more
class _Translations$admin$more$en extends Translations$admin$more$az {
	_Translations$admin$more$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'More';
	@override String get goMarket => 'Go to marketplace';
	@override String get profile => 'Profile';
	@override String get contact => 'Contact and bank';
}

// Path: admin.contact
class _Translations$admin$contact$en extends Translations$admin$contact$az {
	_Translations$admin$contact$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Contact and bank';
	@override String get phone => 'Phone';
	@override String get email => 'Email';
	@override String get whatsapp => 'WhatsApp';
	@override String get address => 'Address';
	@override String get bank => 'Bank account';
	@override String get bankHint => 'Farmers see this account for bank transfers.';
	@override String get bankName => 'Bank name';
	@override String get iban => 'IBAN';
	@override String get recipient => 'Recipient';
	@override String get voen => 'Tax ID (VÖEN)';
	@override String get saved => 'Saved';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'onboarding.skip' => 'Skip',
			'onboarding.next' => 'Next',
			'onboarding.getStarted' => 'Get started',
			'onboarding.s1Title' => 'Need a tractor? Call one.',
			'onboarding.s1Body' => 'Order at a fixed price. The first owner to take it comes.',
			'onboarding.s2Title' => 'Have a tractor? Earn.',
			'onboarding.s2Body' => 'See every job and take the ones near you. You drive your own tractor.',
			'onboarding.s3Title' => 'Your money is safe',
			'onboarding.s3Body' => 'You pay by card and the money is held until the work is done.',
			'onboarding.s4Title' => 'Your FermachiAI assistant',
			'onboarding.s4Body' => 'Ask about your farm and get advice – in your own language.',
			'tour.welcomeTitle' => 'Let\'s get you started',
			'tour.welcomeBody' => 'A quick look around. Tap "Skip" any time.',
			'tour.aiTitle' => 'FermachiAI assistant',
			'tour.aiBody' => 'Ask about your farm and get an instant answer.',
			'tour.weatherTitle' => 'Weather and advice',
			'tour.weatherBody' => 'The forecast for your place, with advice for field work.',
			'tour.auctionsTitle' => 'Auctions',
			'tour.auctionsBody' => 'Browse live lots and place bids.',
			'tour.searchTitle' => 'Search',
			'tour.searchBody' => 'Find machinery, services or supplies by name.',
			'tour.nearMeTitle' => 'Near me',
			'tour.nearMeBody' => 'Turn this on to see the closest listings first.',
			'tour.shelvesTitle' => 'Sections',
			'tour.shelvesBody' => 'Switch between machinery, services and supplies.',
			'tour.cardTitle' => 'Listings',
			'tour.cardBody' => 'Tap a listing for details, price and ordering.',
			'tour.messagesTitle' => 'Messages',
			'tour.messagesBody' => 'Farmers, owners and drivers chat here.',
			'tour.notificationsTitle' => 'Notifications',
			'tour.notificationsBody' => 'News about offers and jobs shows up here.',
			'tour.whatsappTitle' => 'Write to us',
			'tour.whatsappBody' => 'Questions? Message us directly on WhatsApp.',
			'tour.createTitle' => 'The "+" button',
			'tour.createBody' => 'Opens the menu of everything you can do.',
			'tour.servicesCreateTitle' => 'Order, request, listing',
			'tour.servicesCreateBody' => 'Order machinery, post a request for a job, or share your own listing.',
			'tour.servicesMoreTitle' => 'More services',
			'tour.servicesMoreBody' => 'Auctions, weather, FermachiAI, your farms, your equipment and support.',
			'tour.listingsTitle' => 'My listings',
			'tour.listingsBody' => 'Your own listings live here. Add a new one with this button.',
			'tour.requestsTitle' => 'Nearby requests',
			'tour.requestsBody' => 'See open jobs around you and claim them.',
			'tour.ordersTitle' => 'My jobs',
			'tour.ordersBody' => 'All your jobs are here. The ones waiting for you come first.',
			'tour.languageTitle' => 'Language',
			'tour.languageBody' => 'Switch the app language anytime: Azerbaijani, English, Russian.',
			'tour.profileLinksTitle' => 'Your account',
			'tour.profileLinksBody' => 'Farms, equipment, payments and notification settings.',
			'tour.supportTitle' => 'Support',
			'tour.supportBody' => 'Message us with any question. You can replay this tour here too.',
			'tour.doneTitle' => 'All set',
			'tour.doneBody' => 'That\'s everything. Replay the tour anytime from Profile.',
			'tour.welcomeStart' => 'Let\'s start',
			'tour.next' => 'Next',
			'tour.skip' => 'Skip',
			'tour.done' => 'Finish',
			'tour.replay' => 'Replay the app tour',
			'tour.demoReplay' => 'See the first-run intro',
			'tour.demoSeeSignup' => 'See sign-up',
			'tour.demoSignupTitle' => 'Sign up',
			'tour.demoSignupNote' => 'This is how a new user registers. Preview only.',
			'tour.demoClose' => 'Close',
			'tour.newsTitle' => 'Farming news',
			'tour.newsBody' => 'Ministry and sector news, updated daily.',
			'tour.homeTitle' => 'Home',
			'tour.homeBody' => 'Your next step is always here.',
			'listingModeration.pending' => 'Pending',
			'listingModeration.approved' => 'Approved',
			'listingModeration.rejected' => 'Rejected',
			'admin.title' => 'Admin',
			'admin.panel' => 'Admin panel',
			'admin.moderation' => 'Approvals',
			'admin.pendingListings' => 'Pending listings',
			'admin.pendingCount' => ({required Object count}) => '${count} awaiting review',
			'admin.overview' => 'Overview',
			'admin.users' => 'Users',
			'admin.listingsTotal' => 'Listings',
			'admin.bookings' => 'Bookings',
			'admin.suspended' => 'Suspended',
			'admin.revenue' => 'Revenue',
			'admin.inEscrow' => 'In escrow',
			'admin.approve' => 'Approve',
			'admin.reject' => 'Reject',
			'admin.queueEmptyTitle' => 'All clear',
			'admin.queueEmptyBody' => 'No listings awaiting review.',
			'admin.rejectTitle' => 'Reject listing',
			'admin.rejectReason' => 'Reason (optional)',
			'admin.rejectReasonPlaceholder' => 'Explain the reason to the seller',
			'admin.byProvider' => ({required Object name}) => 'By ${name}',
			'admin.support' => 'Support',
			'admin.supportOpenCount' => ({required Object count}) => '${count} open',
			'admin.conversations' => 'User messages',
			'admin.conversationsSub' => 'Oversee chats for safety (read-only)',
			'admin.conversationsEmpty' => 'No conversations yet',
			'admin.supportEmptyTitle' => 'No threads',
			'admin.supportEmptyBody' => 'No open support threads.',
			'admin.supportThreadTitle' => 'Support',
			'admin.resolve' => 'Resolve',
			'admin.supportResolvedNote' => 'This thread is resolved.',
			'admin.ratingLabel' => 'Member rating',
			'admin.filterPending' => 'Pending',
			'admin.filterApproved' => 'Approved',
			'admin.filterRejected' => 'Rejected',
			'admin.details' => 'Details',
			'admin.seller' => 'Seller',
			'admin.photos' => 'Photos',
			'admin.photosHint' => 'Tap a photo to remove it',
			'admin.removed' => 'Will be removed',
			'admin.message' => 'Message (optional)',
			'admin.messagePlaceholder' => 'Add a note for the seller',
			'admin.photosReason' => 'Reason for removing photos',
			'admin.photosReasonPlaceholder' => 'Why are you removing these photos? The seller will see this.',
			'admin.needPhotosReason' => 'Add a reason for removing the photos.',
			'admin.needRejectMessage' => 'Write a reject reason. The seller will see it as a notification.',
			'admin.tabs.inbox' => 'Tasks',
			'admin.tabs.listings' => 'Listings',
			'admin.tabs.support' => 'Support',
			'admin.tabs.lookup' => 'Search',
			'admin.tabs.more' => 'More',
			'admin.inbox.title' => 'Work inbox',
			'admin.inbox.listings' => 'Listings to review',
			'admin.inbox.support' => 'Support awaiting reply',
			'admin.inbox.bookings' => 'Bookings needing attention',
			'admin.inbox.auctions' => 'Auctions needing attention',
			'admin.inbox.allClear' => 'All clear',
			'admin.inbox.nothing' => 'Nothing waiting',
			'admin.inbox.recent' => 'Recent activity',
			'admin.inbox.seeAll' => 'See all',
			'admin.inbox.sale' => 'Sale',
			'admin.inbox.noActivity' => 'Nothing yet',
			'admin.inbox.approvals' => 'Account approvals',
			'admin.attentionBooking.payment_failed' => 'Payment failed',
			'admin.attentionBooking.overdue_start' => 'Paid, not started',
			'admin.attentionBooking.unfunded_past_start' => 'Past start, unpaid',
			'admin.attentionBooking.awaiting_confirmation' => 'Buyer not confirming',
			'admin.attentionBooking.stale' => 'Stalled',
			'admin.attentionBooking.tractor_no_operator' => 'No operator',
			'admin.attentionBooking.tractor_unfunded' => 'Not paid',
			'admin.attentionBooking.tractor_no_offers' => 'No offers',
			'admin.attentionBooking.bank_transfer_pending' => 'Transfer to check',
			'admin.attentionAuction.payment_overdue_soon' => 'Payment due soon',
			'admin.attentionAuction.stuck_draft' => 'Didn\'t start',
			'admin.attentionAuction.relist_candidate' => 'Can be relisted',
			'admin.attentionAuction.sale_unpublished' => 'Sale not published',
			'admin.action.listing_approved' => 'Listing approved',
			'admin.action.listing_rejected' => 'Listing rejected',
			'admin.action.listing_auction_runs_set' => 'Auction attempts changed',
			'admin.action.listing_created' => 'Listing posted',
			'admin.action.listing_edited' => 'Listing edited',
			'admin.action.auction_cancelled' => 'Auction cancelled',
			'admin.action.auction_event_created' => 'Sale created',
			'admin.action.auction_event_updated' => 'Sale updated',
			'admin.action.auction_event_published' => 'Sale published',
			'admin.action.user_suspended' => 'User suspended',
			'admin.action.user_reactivated' => 'User reactivated',
			'admin.action.user_restored' => 'Account restored',
			'admin.action.support_replied' => 'Support reply sent',
			'admin.action.support_resolved' => 'Ticket resolved',
			'admin.action.conversation_replied' => 'Replied as Fermachi',
			'admin.action.banner_created' => 'Banner added',
			'admin.action.banner_updated' => 'Banner updated',
			'admin.action.banner_deleted' => 'Banner deleted',
			'admin.action.legal_updated' => 'Legal page updated',
			'admin.action.settings_contact_updated' => 'Contact info updated',
			'admin.action.user_owner_approved' => 'Tractor owner approved',
			'admin.action.user_owner_rejected' => 'Tractor owner rejected',
			'admin.action.user_operator_approved' => 'Operator approved',
			'admin.action.user_operator_rejected' => 'Operator rejected',
			'admin.action.tractor_service_updated' => 'Tractor price changed',
			'admin.action.settings_tractor_updated' => 'Fuel price changed',
			'admin.action.user_document_viewed' => 'Document viewed',
			'admin.action.user_updated' => 'User edited',
			'admin.action.equipment_approved' => 'Tractor approved',
			'admin.action.equipment_rejected' => 'Tractor rejected',
			'admin.action.equipment_updated' => 'Tractor edited',
			'admin.action.booking_status_changed' => 'Order status changed',
			'admin.action.payment_received' => 'Payment received',
			'admin.field.title' => 'title',
			'admin.field.description' => 'description',
			'admin.field.location' => 'location',
			'admin.field.starts_at' => 'opening',
			'admin.field.ends_at' => 'closing',
			'admin.field.lot_interval_seconds' => 'gap',
			'admin.field.inspection_note' => 'inspection note',
			'admin.field.photo_url' => 'photo',
			'admin.field.photos' => 'photos',
			'admin.field.price' => 'price',
			'admin.field.lot_grade' => 'condition',
			'admin.field.is_active' => 'visibility',
			'admin.field.image_url' => 'image',
			'admin.field.link_url' => 'link',
			'admin.field.sort_order' => 'order',
			'admin.field.show_title' => 'caption',
			'admin.field.phone' => 'phone',
			'admin.field.email' => 'email',
			'admin.field.whatsapp' => 'WhatsApp',
			'admin.field.address' => 'address',
			'admin.field.socials' => 'social links',
			'admin.field.bank_name' => 'bank',
			'admin.field.bank_iban' => 'IBAN',
			'admin.field.bank_recipient' => 'recipient',
			'admin.field.bank_voen' => 'VÖEN',
			'admin.history.title' => 'History',
			'admin.history.empty' => 'Nothing recorded yet',
			'admin.history.reason' => 'Reason',
			'admin.history.note' => 'Note',
			'admin.history.fields' => 'Changed',
			'admin.history.photosRemoved' => ({required Object n}) => '${n} photos removed',
			'admin.history.houseLimit' => 'default',
			'admin.activity.title' => 'Activity',
			'admin.activity.groupAll' => 'All',
			'admin.activity.groupListings' => 'Listings',
			'admin.activity.groupUsers' => 'Users',
			'admin.activity.groupSupport' => 'Support',
			'admin.activity.groupAuctions' => 'Auctions',
			'admin.activity.groupContent' => 'Content',
			'admin.activity.groupBookings' => 'Orders',
			'admin.lookup.title' => 'Search',
			'admin.lookup.users' => 'Users',
			'admin.lookup.bookings' => 'Bookings',
			'admin.lookup.payments' => 'Payments',
			'admin.lookup.searchUsers' => 'Name, phone or email',
			'admin.lookup.searchBookings' => 'Code, name or listing',
			'admin.lookup.searchPayments' => 'Code, booking or name',
			'admin.lookup.noResults' => 'Nothing found',
			'admin.lookup.pendingTransfers' => 'Pending transfers',
			'admin.user.phone' => 'Phone',
			'admin.user.email' => 'Email',
			'admin.user.region' => 'Region',
			'admin.user.joined' => 'Joined',
			'admin.user.status' => 'Status',
			'admin.user.active' => 'Active',
			'admin.user.suspended' => 'Suspended',
			'admin.user.deleted' => 'Deleted',
			'admin.user.suspend' => 'Suspend',
			'admin.user.reactivate' => 'Reactivate',
			'admin.user.suspendTitle' => 'Suspend this user?',
			'admin.user.suspendBody' => 'They will be signed out and can\'t sign in.',
			'admin.user.reactivateTitle' => 'Reactivate this user?',
			'admin.user.ordersPlaced' => 'Orders placed',
			'admin.user.jobsTaken' => 'Jobs taken',
			'admin.user.spent' => 'Spent',
			'admin.user.earned' => 'Earned',
			'admin.user.recentBookings' => 'Recent bookings',
			'admin.user.noBookings' => 'No bookings',
			'admin.user.edit' => 'Edit',
			'admin.user.editTitle' => 'Edit user',
			'admin.user.name' => 'Name',
			'admin.user.types' => 'Account types',
			'admin.user.farmer' => 'Farmer',
			'admin.user.experienceYears' => 'Experience (years)',
			'admin.user.radiusKm' => 'Radius (km)',
			'admin.user.minRate' => 'Minimum rate (₼/ha)',
			'admin.user.saved' => 'Saved',
			'admin.booking.title' => 'Booking',
			'admin.booking.parties' => 'Parties',
			'admin.booking.customer' => 'Buyer',
			'admin.booking.provider' => 'Seller / provider',
			'admin.booking.listing' => 'Listing',
			'admin.booking.details' => 'Details',
			'admin.booking.requested' => 'Ordered',
			'admin.booking.scheduled' => 'Scheduled',
			'admin.booking.quantity' => 'Quantity',
			'admin.booking.quoted' => 'Quoted price',
			'admin.booking.agreed' => 'Agreed price',
			'admin.booking.kFinal' => 'Final price',
			'admin.booking.payments' => 'Payments',
			'admin.booking.noPayments' => 'No payments',
			'admin.booking.openChat' => 'Open conversation',
			'admin.booking.changeStatus' => 'Change status',
			'admin.booking.stage' => 'Stage',
			'admin.booking.note' => 'Note',
			'admin.booking.notePlaceholder' => 'Write why. Both sides will see it.',
			'admin.booking.noteRequired' => 'Write a note.',
			'admin.booking.statusChanged' => 'Status changed',
			'admin.booking.target.open' => 'Open',
			'admin.booking.target.ready' => 'Ready',
			'admin.booking.target.in_progress' => 'In progress',
			'admin.booking.target.completed' => 'Completed',
			'admin.booking.target.cancelled' => 'Cancelled',
			'admin.booking.received' => 'Payment received',
			'admin.booking.receivedTitle' => 'Did the transfer arrive?',
			'admin.booking.receivedBody' => 'The job becomes ready.',
			'admin.booking.bankPending' => 'Transfer pending',
			'admin.booking.commissionOwed' => 'Commission owed',
			'admin.approveNext' => 'Approve & next',
			'admin.rejectNext' => 'Reject & next',
			'admin.position' => ({required Object n, required Object total}) => '${n} / ${total}',
			'admin.submitted' => ({required Object ago}) => 'sent ${ago}',
			'admin.searchListings' => 'Listing title or seller',
			'admin.supportFilter.awaiting' => 'Awaiting reply',
			'admin.supportFilter.open' => 'Open',
			'admin.supportFilter.resolved' => 'Resolved',
			'admin.supportFilter.all' => 'All',
			'admin.searchSupport' => 'Name, phone or email',
			'admin.quickReplies.0' => 'Hi! How can I help?',
			'admin.quickReplies.1' => 'Thanks, we\'re looking into it.',
			'admin.quickReplies.2' => 'Please send your order code.',
			'admin.quickReplies.3' => 'Give us a moment, we\'ll reply shortly.',
			'admin.quickReplies.4' => 'This is sorted. Anything else?',
			'admin.more.title' => 'More',
			'admin.more.goMarket' => 'Go to marketplace',
			'admin.more.profile' => 'Profile',
			'admin.more.contact' => 'Contact and bank',
			'admin.contact.title' => 'Contact and bank',
			'admin.contact.phone' => 'Phone',
			'admin.contact.email' => 'Email',
			'admin.contact.whatsapp' => 'WhatsApp',
			'admin.contact.address' => 'Address',
			'admin.contact.bank' => 'Bank account',
			'admin.contact.bankHint' => 'Farmers see this account for bank transfers.',
			'admin.contact.bankName' => 'Bank name',
			'admin.contact.iban' => 'IBAN',
			'admin.contact.recipient' => 'Recipient',
			'admin.contact.voen' => 'Tax ID (VÖEN)',
			'admin.contact.saved' => 'Saved',
			'support.title' => 'Support',
			'support.inputPlaceholder' => 'Write a message…',
			'support.emptyHint' => 'Ask your question and our team will reply.',
			'support.faqTab' => 'FAQ',
			'support.chatTab' => 'Live chat',
			'support.contactTitle' => 'Contact us',
			'support.askUs' => 'No answer? Write to us',
			'support.askUsHint' => 'Our team replies in live chat',
			'support.rateTitle' => 'This support session is closed',
			'support.rateSubtitle' => 'Rate the session, and leave feedback if you like.',
			'support.rateFeedbackPlaceholder' => 'Your feedback (optional)',
			'support.rateSubmit' => 'Send',
			'support.rateLater' => 'Later',
			'support.rateThanks' => 'Thanks! Your rating was recorded.',
			'support.resolvedBanner' => 'This support session is closed.',
			'support.faq1q' => 'How do I place an order?',
			'support.faq1a' => 'Tap the \'+\' button on Home and choose \'Place an order\'. Pick a listing, set your farm and time, confirm. Three steps.',
			'support.faq2q' => 'How does payment work?',
			'support.faq2a' => 'Once the price is agreed, payment is taken but held safely. The seller gets it only when both sides confirm the work is done. If the job falls through, the money comes back.',
			'support.faq3q' => 'How much is the commission?',
			'support.faq3a' => 'Buyers pay no commission. Sellers pay 20% on completed sales. Joining, listing, posting requests, and messaging are free.',
			'support.faq4q' => 'How do I create a listing?',
			'support.faq4a' => 'From the \'+\' button choose \'Create a listing\'. Pick the type, add a photo and name, set your price, confirm. It goes live after review.',
			'support.faq5q' => 'What is an open request?',
			'support.faq5a' => 'If you don\'t want to pick a listing, describe the job: what, where, when. Providers with matching machinery get notified and send offers.',
			'support.faq6q' => 'Who sets the price?',
			'support.faq6a' => 'You do, together. The seller proposes, you accept or counter. Work doesn\'t start until you agree.',
			'common.all' => 'All',
			'common.tryAgain' => 'Try again',
			'common.somethingWentWrong' => 'Something went wrong',
			'common.cancel' => 'Cancel',
			'common.delete' => 'Delete',
			'common.save' => 'Save',
			'common.seeAll' => 'See all',
			'common.back' => 'Back',
			'common.kContinue' => 'Continue',
			'common.optional' => '(optional)',
			'common.required' => 'Required',
			'common.error' => 'Error',
			'common.failed' => 'Failed',
			'common.notFound' => 'Not found',
			'common.km' => 'km',
			'common.ha' => 'ha',
			'common.location' => 'Location',
			'common.ok' => 'OK',
			'common.share' => 'Share',
			'common.showPassword' => 'Show password',
			'common.hidePassword' => 'Hide password',
			'common.close' => 'Close',
			'common.remove' => 'Remove',
			'common.stars' => ({required Object n}) => 'Rating: ${n}',
			'common.networkError' => 'No connection. Check your internet and try again.',
			'common.serverError' => 'Something went wrong. Please try again shortly.',
			'brand.tagline' => 'Farm marketplace',
			'legal.privacy' => 'Privacy Policy',
			'legal.terms' => 'Terms of Service',
			'legal.agreePrefix' => 'By continuing, you agree to the',
			'legal.agreeAnd' => 'and',
			'legal.agreeSuffix' => '.',
			'legal.acceptPrefix' => 'I accept the',
			'legal.acceptSuffix' => '.',
			'legal.mustAccept' => 'Please accept the terms to continue.',
			'map.finish' => 'Finish',
			'map.clear' => 'Clear',
			'map.undo' => 'Undo',
			'map.tapToDraw' => 'Tap to add the corners of your field',
			'map.tapToDrop' => 'Tap the map to pick a location',
			'map.search' => 'Search a place…',
			'map.drawYourFarm' => 'Draw your farm',
			'map.drawHint' => 'Tap the corners of your field to trace the boundary. Area is computed automatically.',
			'map.pickLocation' => 'Pick a location',
			'map.pickLocationHint' => 'Tap the map to set the location of your request.',
			'map.boundary' => 'Boundary',
			'map.locationSelected' => 'Location selected',
			'map.noBoundary' => 'No boundary drawn',
			'map.zoomIn' => 'Zoom in',
			'map.zoomOut' => 'Zoom out',
			'auth.intro' => 'Farmers call a tractor, tractor owners find work.',
			'auth.signIn' => 'Sign in',
			'auth.password' => 'Password',
			'auth.enterCredentials' => 'Enter your number and password.',
			'auth.couldNotSignIn' => 'Could not sign in. Check your connection.',
			'auth.newHere' => 'New here?',
			'auth.createAccount' => 'Create an account',
			'auth.forgotPassword' => 'Forgot your password?',
			'auth.demoAccounts' => 'Demo accounts – password “password”',
			'auth.apiHint' => 'API: configure EXPO_PUBLIC_API_BASE_URL for your device.',
			'auth.roleMember' => 'Member',
			'auth.roleSeller' => 'Member · seller',
			'auth.roleBuyer' => 'Member · buyer',
			'auth.countryLabel' => 'Country',
			'auth.sectorsTitle' => 'What do you grow?',
			'auth.sectorsHint' => 'Pick any that apply',
			'auth.roleTitle' => 'Who are you?',
			'auth.roleHint' => 'Pick one or more',
			'auth.roleFarmer' => 'Farmer',
			'auth.roleFarmerDesc' => 'I work the land and grow crops',
			'auth.roleSupplier' => 'Supplier',
			'auth.roleSupplierDesc' => 'I sell produce, inputs or supplies',
			'auth.rolePickOne' => 'Pick at least one',
			'auth.sellerTitle' => 'Seller details',
			'auth.sellerHint' => 'So buyers know who you are',
			'auth.businessName' => 'Name / business name',
			'auth.voen' => 'VÖEN',
			'auth.voenHint' => '10 digits. Needed before you sell; you can leave it for now.',
			'auth.voenNeededToSell' => 'A VÖEN is required to sell products.',
			'auth.productTypes' => 'What do you sell?',
			'auth.locationTitle' => 'Where is your farm?',
			'auth.locationHint' => 'We found you. Drag the pin if needed.',
			'auth.locating' => 'Finding your location…',
			'auth.farmNameAuto' => ({required Object name}) => '${name}\'s farm',
			'auth.roleOperator' => 'I drive tractors',
			'auth.roleAdmin' => 'Admin',
			'auth.createYourAccount' => 'Create your account',
			'auth.registerIntro' => 'One account to order a tractor or find work for yours.',
			'auth.fullName' => 'Full name',
			'auth.firstName' => 'First name',
			'auth.lastName' => 'Surname',
			'auth.firstNamePlaceholder' => 'Aysel',
			'auth.lastNamePlaceholder' => 'Mammadova',
			'auth.nameHint' => 'As written on your ID card.',
			'auth.phone' => 'Phone',
			'auth.phoneHint' => 'We\'ll text you a confirmation code.',
			'auth.phoneCountry' => 'Select country',
			'auth.phoneSearch' => 'Search country…',
			'auth.photoTitle' => 'Profile photo',
			'auth.photoHint' => 'Optional. It helps people recognize you.',
			'auth.confirmPassword' => 'Confirm password',
			'auth.minPassword' => 'At least 8 characters',
			'auth.passwordsDontMatch' => 'Passwords don\'t match',
			'auth.couldNotRegister' => 'Could not register.',
			'auth.alreadyHaveAccount' => 'Already have an account?',
			'auth.otpTitle' => 'Confirm your number',
			'auth.otpSentTo' => ({required Object phone}) => 'We sent a code to ${phone}.',
			'auth.otpConfirm' => 'Confirm',
			'auth.otpResend' => 'Send the code again',
			'auth.otpResendIn' => ({required Object seconds}) => 'New code in ${seconds} s',
			'auth.otpInvalid' => 'That code is incorrect.',
			'auth.otpWrongNumber' => 'Change the number',
			'auth.resetTitle' => 'Reset your password',
			'auth.resetIntro' => 'Enter your number and we\'ll text you a code.',
			'auth.resetNewPassword' => 'New password',
			'auth.resetSubmit' => 'Update password',
			'auth.resetDone' => 'Your password is updated. You can sign in now.',
			'auth.emailOptional' => 'Email (optional)',
			'auth.emailOptionalHint' => 'For notices. Not required.',
			'auth.roleOwner' => 'I have a tractor',
			'auth.roleOwnerDesc' => 'I do the work with my own tractor, or my driver does',
			'auth.roleOperatorDesc' => 'No tractor of my own, I drive for others',
			'tabs.home' => 'Home',
			'tabs.discover' => 'Market',
			'tabs.jobs' => 'My work',
			'tabs.orders' => 'My orders',
			'tabs.listings' => 'My listings',
			'tabs.messages' => 'Messages',
			'tabs.profile' => 'Profile',
			'tabs.farms' => 'My farms',
			'tabs.create' => 'Create',
			'home.subtitle' => 'Your farm marketplace.',
			'home.goodMorning' => 'Good morning',
			'home.goodAfternoon' => 'Good afternoon',
			'home.goodEvening' => 'Good evening',
			'home.there' => 'there',
			'home.services' => 'Services',
			'home.rentMachinery' => 'Rent machinery',
			'home.fieldServices' => 'Field services',
			'home.buySupplies' => 'Produce & supplies',
			'home.sellAndEarn' => 'Sell & earn',
			'home.activeOrders' => 'Active orders',
			'home.ordersHint' => 'See your work in progress',
			'home.noActiveOrders' => 'No active orders yet',
			'home.placeAnOrder' => 'Place an order',
			'home.postRequest' => 'Post an open request',
			'home.postListing' => 'Create a listing',
			'home.nearbyRequests' => 'Nearby requests',
			'home.nearbyRequestsHint' => 'See open requests near you and claim work',
			'home.heroTitle' => 'The field is ready. Call a tractor.',
			'home.newListings' => 'New listings',
			'home.tileRequest' => 'Request',
			'home.seasonTitle' => 'In season now',
			'home.yourOrder' => 'Your order',
			'home.avgPerHa' => ({required Object price}) => 'avg ${price} ₼/ha',
			'home.allN' => ({required Object n}) => 'All (${n})',
			'home.offersIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} offer in. Pick it or wait.', other: '${n} offers in. Pick one.', ), 
			'discover.locationUnavailable' => 'Couldn\'t find your location. Check location permission.',
			'discover.searchPlaceholder' => 'Search equipment, services & supplies',
			'discover.equipment' => 'Equipment',
			'discover.services' => 'Services',
			'discover.supplies' => 'Supplies',
			'discover.allCategories' => 'All categories',
			'discover.wholeCategory' => ({required Object name}) => 'All ${name}',
			'discover.nothingFound' => 'Nothing found',
			'discover.tryDifferentSearch' => 'Try a different category or search term.',
			'discover.nearMe' => 'Near me',
			'discover.locating' => 'Locating…',
			_ => null,
		} ?? switch (path) {
			'discover.nearMeFailed' => 'Couldn\'t get your location. Allow location in Settings.',
			'bookings.active' => 'Active',
			'bookings.completed' => 'Completed',
			'bookings.cancelled' => 'Cancelled',
			'bookings.buying' => 'Buying',
			'bookings.selling' => 'Selling',
			'bookings.nothingHereYet' => 'Nothing here yet',
			'bookings.ordersWillAppear' => 'Your orders and bookings will appear here.',
			'bookings.noneForFilter' => 'No orders match this filter',
			'listing.orderThis' => 'Order this',
			'listing.requestThis' => 'Request this',
			'listing.adminBrowseOnly' => 'As an admin you can browse but not place orders.',
			'listing.price' => 'Price',
			'listing.details' => 'Details',
			'listing.type' => 'Type',
			'listing.category' => 'Category',
			'listing.available' => 'Available',
			'listing.serviceRadius' => 'Service radius',
			'listing.city' => 'Location',
			'listing.distance' => 'Distance',
			'listing.specs' => 'Specs',
			'listing.about' => 'About',
			'listing.pendingReviewNote' => 'This listing is under review and not public until approved.',
			'listing.rejectedTitle' => 'Listing rejected',
			'listing.rejectedNoReason' => 'No reason given.',
			'listing.provider' => 'Provider',
			'listing.priceOnRequest' => 'Price on request',
			'listing.kmAway' => 'km away',
			'listing.typeRental' => 'Rental',
			'listing.typeService' => 'Service',
			'listing.typeGoods' => 'Goods',
			'listing.similar' => 'Similar listings',
			'myListings.noListingsYet' => 'No listings yet',
			'myListings.listSomething' => 'List equipment, a service or supplies so others can find and book them.',
			'myListings.status' => 'Status',
			'myListings.pricing' => 'Pricing',
			'myListings.deleteListing' => 'Delete listing',
			'myListings.editListing' => 'Edit listing',
			'myListings.deleteListingConfirm' => 'This removes it from the marketplace. Continue?',
			'myListings.couldNotDelete' => 'Could not delete',
			'premium.badge' => 'Premium',
			'premium.make' => 'Make premium',
			'premium.extend' => 'Extend premium',
			'premium.subtitle' => 'Show your listing at the top',
			'premium.priceMonthly' => '5 ₼ / month',
			'premium.activeUntil' => ({required Object date}) => 'Premium until ${date}',
			'premium.confirmTitle' => 'Make listing premium',
			'premium.confirmBody' => '5 ₼ for 30 days. Your listing shows at the top of discovery.',
			'premium.confirm' => 'Pay and promote',
			'premium.success' => 'Your listing is now premium',
			'premium.failed' => 'Couldn\'t complete that',
			'attribute.brand' => 'Brand',
			'attribute.pack_size' => 'Pack size',
			'attribute.production_country' => 'Country of origin',
			'attribute.production_year' => 'Year made',
			'attribute.horsepower' => 'Horsepower',
			'attribute.make' => 'Make',
			'attribute.model' => 'Model',
			'attribute.year' => 'Year',
			'attribute.engine_type' => 'Engine',
			'attribute.mileage' => 'Mileage',
			'attribute.kNew' => 'New',
			'attribute.variety' => 'Variety',
			'attribute.grade' => 'Grade',
			'attribute.mkt_code' => 'MKT code',
			'attribute.barcode' => 'Barcode',
			'external.showContact' => 'Show contact',
			'external.contactHint' => 'Reach the seller directly.',
			'external.noContact' => 'No contact details for this seller.',
			'external.somethingWrong' => 'Something went wrong. Try again.',
			'listingStatus.available' => 'Available',
			'listingStatus.busy' => 'Busy',
			'listingStatus.maintenance' => 'Maintenance',
			'listingStatus.inactive' => 'Inactive',
			'listingStatus.out_of_stock' => 'Out of stock',
			'newListing.rentalLabel' => 'Equipment',
			'newListing.rentalHint' => 'Rent out machinery',
			'newListing.serviceLabel' => 'Service',
			'newListing.serviceHint' => 'Offer field work',
			'newListing.goodsLabel' => 'Supplies',
			'newListing.goodsHint' => 'Sell seed, feed…',
			'newListing.whatAreYouListing' => 'What are you listing?',
			'newListing.category' => 'Category',
			'newListing.pickCategory' => 'Pick a category',
			'newListing.categorySearch' => 'Search categories…',
			'newListing.categoryAll' => ({required Object name}) => 'All of ${name}',
			'newListing.categoryNoMatch' => 'No matching category.',
			'newListing.details' => 'Details',
			'newListing.title' => 'Title',
			'newListing.titlePlaceholderGoods' => 'e.g. Wheat seed (50kg)',
			'newListing.titlePlaceholderEquip' => 'e.g. John Deere 6155M',
			'newListing.photo' => 'Photo',
			'newListing.photos' => 'Photos',
			'newListing.submittedTitle' => 'Sent for review',
			'newListing.submittedBody' => 'Your listing goes live after an admin approves it.',
			'newListing.description' => 'Description',
			'newListing.descriptionPlaceholder' => 'Optional details…',
			'newListing.priceAzn' => 'Price (AZN)',
			'newListing.price' => 'Price',
			'newListing.pricePlaceholder' => 'e.g. 40',
			'newListing.unit' => 'Unit',
			'newListing.stock' => 'Stock',
			'newListing.quantityAvailable' => 'Quantity available',
			'newListing.unitPlaceholder' => 'kg, bag, item…',
			'newListing.unitOther' => 'Other',
			'newListing.specs' => 'Specs',
			'newListing.make' => 'Make',
			'newListing.model' => 'Model',
			'newListing.horsepower' => 'Horsepower',
			'newListing.baseLocation' => 'Base location',
			'newListing.cityLabel' => 'City / district',
			'newListing.goodsCityLabel' => 'Where it is',
			'newListing.cityPick' => 'Choose a city',
			'newListing.citySearch' => 'Search a city or district',
			'newListing.cityUseMine' => 'Use my location',
			'newListing.cityLocating' => 'Finding you...',
			'newListing.cityNoFix' => 'Couldn\'t find your location. Pick from the list.',
			'newListing.cityNone' => 'No matches',
			'newListing.cityExact' => 'Exact spot',
			'newListing.coordinates' => 'Coordinates',
			'newListing.createListing' => 'Create listing',
			'newListing.saveChanges' => 'Save changes',
			'newListing.editNavTitle' => 'Edit listing',
			'newListing.updatedTitle' => 'Listing updated',
			'newListing.updatedBody' => 'Your changes were sent for re-approval.',
			'imagePicker.addPhoto' => 'Add a photo',
			'imagePicker.optionalHint' => 'Optional, but listings with photos perform better',
			'imagePicker.maxReached' => ({required Object count}) => 'Up to ${count} photos',
			'imagePicker.photosHint' => ({required Object count}) => 'Add up to ${count} photos. The first one is the cover.',
			'imagePicker.cover' => 'Cover',
			'imagePicker.chooseFromLibrary' => 'Choose from library',
			'imagePicker.takePhoto' => 'Take a photo',
			'imagePicker.cropTitle' => 'Adjust the photo',
			'imagePicker.cropHint' => 'Drag and pinch to fit the circle.',
			'imagePicker.replace' => 'Replace',
			'imagePicker.remove' => 'Remove',
			'imagePicker.removePhoto' => 'Remove photo?',
			'imagePicker.uploadFailed' => 'Upload failed',
			'imagePicker.permissionNeeded' => 'Permission needed',
			'imagePicker.libraryPermission' => 'Allow photo library access to pick an image.',
			'imagePicker.cameraPermission' => 'Allow camera access to take a photo.',
			'video.sectionTitle' => 'Video',
			'video.add' => 'Add a video',
			'video.uploading' => 'Uploading...',
			'video.attached' => 'Video added',
			'video.remove' => 'Remove',
			'video.uploadFailed' => 'Video upload failed',
			'video.hint' => 'A short product clip, up to 50 MB.',
			'book.whatDoYouNeed' => 'What do you need?',
			'book.noListingsAvailable' => 'No listings available right now.',
			'book.quantity' => 'Quantity',
			'book.quantityPlaceholder' => 'e.g. 10',
			'book.available' => 'available',
			'book.whichFarm' => 'Which farm?',
			'book.locationSet' => 'Location set',
			'book.noFarmsYet' => 'You don\'t have any farms yet. Add one to request this.',
			'book.addAFarm' => 'Add a farm',
			'book.when' => 'When?',
			'book.date' => 'Date',
			'book.time' => 'Time',
			'book.today' => 'Today',
			'book.done' => 'Done',
			'book.estimatedSize' => 'Estimated size (hectares)',
			'book.estimatedSizePlaceholder' => 'e.g. 12',
			'book.estimatedSizeHint' => 'Used to estimate the quote. The price is agreed before work starts.',
			'book.farmSizePrefilled' => 'Pre-filled from your farm\'s size – change it if needed.',
			'book.notesForProvider' => 'Notes for the provider',
			'book.notesPlaceholder' => 'Anything they should know…',
			'book.estimatedTotal' => 'Estimated total',
			'book.placeOrder' => 'Place order',
			'book.sendRequest' => 'Send request',
			'book.ordering' => 'Ordering',
			'book.requesting' => 'Requesting',
			'book.couldNotPlaceOrder' => 'Could not place this order.',
			'book.pickListingFirst' => 'Pick a listing first.',
			'book.enterQuantity' => 'Enter a quantity.',
			'book.addFarmFirst' => 'Add a farm first, then come back to book.',
			'book.tomorrow' => 'Tomorrow',
			'book.inDays' => ({required Object n}) => 'In ${n} days',
			'book.nextWeek' => 'Next week',
			'book.modeBookListing' => 'Book a listing',
			'book.adminBrowseOnly' => 'As an admin you can browse but not place orders.',
			'book.modePostRequest' => 'Post a request',
			'book.stepDetails' => 'Details',
			'book.stepConfirm' => 'Review & confirm',
			'book.whereAndWhen' => 'Where and when?',
			'book.farm' => 'Farm',
			'book.postRequest' => 'Post a request',
			'book.postRequestHint' => 'Choose a category and post your request for providers to offer on.',
			'book.chooseCategory' => 'Choose a category',
			'book.pickCategoryFirst' => 'Pick a category first.',
			'book.locationLabel' => 'Location',
			'book.useMyFarm' => 'My farms',
			'book.dropPin' => 'Pick on map',
			'book.pickLocationFirst' => 'Pick a location first.',
			'book.requestPosted' => 'Request posted',
			'book.couldNotPostRequest' => 'Could not post the request.',
			'book.estHours' => 'Estimated hours',
			'book.enterHours' => 'Enter the hours (1–240).',
			'requests.title' => 'Nearby requests',
			'requests.subtitle' => 'Open requests near you. Claim one, then agree on the price with the customer.',
			'requests.nearbyRequests' => 'Nearby requests',
			'requests.allRequests' => 'All requests',
			'requests.allRequestsHint' => 'All open requests, newest first.',
			'requests.nearMe' => 'Near me',
			'requests.radius' => 'Radius',
			'requests.noRequests' => 'No open requests',
			'requests.noRequestsHint' => 'There are no open requests nearby. Check back later.',
			'requests.claim' => 'Claim',
			'requests.claimed' => 'Claimed',
			'requests.couldNotClaim' => 'Could not claim the request.',
			'requests.needHomeLocation' => 'Set your home location to see nearby requests.',
			'requests.open' => 'Nearby requests',
			'booking.couldNotLoad' => 'Could not load booking.',
			'booking.cancelOrder' => 'Cancel order',
			'booking.cancelRequest' => 'Cancel request',
			'booking.payNow' => 'Pay now',
			'booking.payIntoEscrow' => 'Pay securely',
			'booking.inEscrow' => 'In escrow',
			'booking.released' => 'Released',
			'booking.markDone' => 'Work done',
			'booking.confirmDone' => 'Confirm the work',
			'booking.confirmDoneCta' => 'Confirm the work',
			'booking.confirmDoneBody' => 'Confirm if the work is done. The held money is then paid out.',
			'booking.confirmDonePrompt' => 'Job done? Confirm to release the payment.',
			'booking.awaitingCustomerConfirm' => 'Waiting for the customer to confirm. The payment is released to you once they do.',
			'booking.nextWaitingAccept' => 'Waiting for the seller to accept your order.',
			'booking.nextAgreePrice' => 'Agree on the price to continue.',
			'booking.nextFund' => 'Your turn: pay',
			'booking.nextConfirm' => 'Your turn: confirm the work',
			'booking.nextWaitingWork' => 'The money is held. The work is being done.',
			'booking.nextReviewRequest' => 'Review the order, then accept it or propose a price.',
			'booking.nextWaitingPayment' => 'Waiting for the farmer to pay.',
			'booking.nextWaitingCustomerConfirm' => 'Waiting for the farmer to confirm.',
			'booking.nextDoWork' => 'Do the work, then tap "Work done".',
			'booking.couldNotConfirm' => 'Could not confirm',
			'booking.escrowNote' => 'Your payment is held safely and only goes to the provider after both sides confirm the job is done.',
			'booking.escrowHeldTitle' => 'Payment held',
			'booking.escrowHeldBody' => 'The money is held in escrow. Confirm when the job is done to release it to the provider.',
			'booking.leaveReview' => 'Leave a review',
			'booking.accept' => 'Accept',
			'booking.decline' => 'Decline',
			'booking.startJob' => 'Start job',
			'booking.markFulfilled' => 'Mark fulfilled',
			'booking.completeAndInvoice' => 'Complete & invoice',
			'booking.couldNotStart' => 'Could not start',
			'booking.orderDetails' => 'Order details',
			'booking.jobDetails' => 'Job details',
			'booking.category' => 'Category',
			'booking.quantity' => 'Quantity',
			'booking.unitPrice' => 'Unit price',
			'booking.farm' => 'Farm',
			'booking.address' => 'Address',
			'booking.scheduled' => 'Scheduled',
			'booking.estSize' => 'Est. size',
			'booking.actualSize' => 'Actual size',
			'booking.notes' => 'Notes',
			'booking.completionNotes' => 'Completion notes',
			'booking.reason' => 'Reason',
			'booking.finalPrice' => 'Final price',
			'booking.quotedPrice' => 'Quoted price',
			'booking.listing' => 'Listing',
			'booking.provider' => 'Provider',
			'booking.customer' => 'Customer',
			'booking.message' => 'Message',
			'booking.timeline' => 'Timeline',
			'booking.requested' => 'Requested',
			'booking.started' => 'Started',
			'booking.completed' => 'Completed',
			'booking.cancelledAt' => 'Cancelled',
			'booking.order' => 'Order',
			'booking.booking' => 'Booking',
			'booking.acceptOrder' => 'Accept order',
			'booking.acceptRequest' => 'Accept request',
			'booking.setQuoteHint' => 'Accept at the current price, or quote your own. A different price needs the customer\'s agreement.',
			'booking.quotedPriceAzn' => 'Quoted price (AZN)',
			'booking.couldNotAccept' => 'Could not accept',
			'booking.fulfillOrder' => 'Fulfill order',
			'booking.finalPriceAzn' => 'Final price (AZN)',
			'booking.finalPricePlaceholder' => 'e.g. 480',
			'booking.quantitySupplied' => 'Quantity supplied',
			'booking.priceAgreement' => 'Price agreement',
			'booking.agreedPrice' => 'Agreed price',
			'booking.priceAgreedOn' => 'Price agreed',
			'booking.yourProposal' => 'Your proposal',
			'booking.theirProposal' => 'Their proposal',
			'booking.waitingForTheirAgreement' => 'Waiting for the other side to agree.',
			'booking.agreeToPrice' => 'Agree to price',
			'booking.counterOffer' => 'Counter-offer',
			'booking.proposePrice' => 'Propose a price',
			'booking.proposePriceTitle' => 'Price proposal',
			'booking.proposePriceHint' => 'Name your price for this job. Once the other side agrees, the price is locked.',
			'booking.priceAzn' => 'Price (AZN)',
			'booking.noPriceYet' => 'No price agreed yet',
			'booking.negotiationExplainer' => 'Both sides must agree on the price before work starts. If you can\'t agree, the customer can cancel up to 6 hours before the scheduled start.',
			'booking.couldNotPropose' => 'Could not send the proposal',
			'booking.couldNotAgree' => 'Could not agree',
			'booking.priceLockedHint' => 'The price was agreed up front – the invoice will be for this amount.',
			'booking.farmSize' => 'Farm size',
			'booking.cancelDeadline' => 'Cancellable until',
			'booking.cancelTooLate' => 'Less than 6 hours to the start – it can no longer be cancelled.',
			'booking.discussInChat' => 'Discuss in chat',
			'booking.paid' => 'Paid',
			'booking.reviewed' => 'Review left',
			'booking.withdraw' => 'Withdraw from job',
			'booking.withdrawHint' => 'You can withdraw before work starts. An open request reopens for other providers.',
			'booking.couldNotWithdraw' => 'Could not withdraw',
			'booking.proposedNewTime' => 'Proposed new time',
			'booking.changeTimeToo' => 'Change the time too',
			'booking.startWindowHint' => 'You can start the job close to its scheduled time (at most 2 hours early).',
			'booking.expired' => 'Expired',
			'booking.expiredHint' => 'The request wasn\'t accepted before its scheduled time. You can post a new one.',
			'booking.delivery' => 'Delivery',
			'booking.deliveryPickup' => 'I\'ll pick it up',
			'booking.deliverySeller' => 'Seller delivers',
			'booking.deliveryPlatform' => 'Fermachi delivers',
			'booking.comingSoon' => 'Coming soon',
			'booking.deliveryFee' => 'Delivery fee',
			'booking.deliveryFeeAzn' => 'Delivery fee (AZN)',
			'booking.deliveryFreePickup' => 'Pickup is free',
			'booking.totalDue' => 'Total due',
			'booking.lateCancelWarning' => 'The free-cancellation window has passed – a cancellation fee of 15% of the agreed price will apply.',
			'booking.freeCancelUntil' => 'Free cancellation until',
			'booking.cancellationFee' => 'Cancellation fee',
			'booking.payCancellationFee' => 'Pay cancellation fee',
			'booking.commission' => 'Platform commission',
			'booking.youReceive' => 'You receive',
			'booking.commissionNote' => ({required Object rate}) => 'After ${rate}% Fermachi commission',
			'booking.serviceFee' => ({required Object rate}) => 'Service fee (${rate}%)',
			'booking.actualHectares' => 'Actual hectares',
			'booking.markCompleted' => 'Mark completed',
			'booking.couldNotComplete' => 'Could not complete',
			'booking.leaveReviewTitle' => 'Leave a review',
			'booking.comment' => 'Comment',
			'booking.commentPlaceholder' => 'How did it go?',
			'booking.submitReview' => 'Submit review',
			'booking.couldNotSubmitReview' => 'Could not submit review',
			'booking.pay' => 'Pay',
			'booking.choosePaymentMethod' => 'Choose a payment method.',
			'booking.paymentComplete' => 'Payment complete',
			'booking.paymentRecorded' => 'Thanks! Your payment has been recorded.',
			'booking.paymentFailed' => 'Payment failed',
			'booking.completingPayment' => 'Completing payment',
			'booking.completePaymentInBrowser' => 'Complete the payment in your browser, then come back here.',
			'booking.iPaidCheckStatus' => 'I\'ve paid, check status',
			'booking.paymentDeclined' => 'Payment declined. Please try again.',
			'booking.paymentStillProcessing' => 'Payment is still processing. Check again shortly.',
			'booking.methodCash' => 'Cash',
			'booking.methodCard' => 'Card',
			'booking.methodMobile' => 'Mobile',
			'booking.methodBank' => 'Bank',
			'booking.declineRequest' => 'Decline request',
			'booking.cancel' => 'Cancel',
			'booking.declineReasonHint' => 'Let the customer know why you\'re declining.',
			'booking.cancelHint' => 'This will release the booking. You can re-order later.',
			'booking.reasonOptional' => 'Reason (optional)',
			'booking.reasonPlaceholder' => 'Reason…',
			'booking.actionFailed' => 'Action failed',
			'booking.waitingForProvider' => 'Waiting for provider',
			'booking.accepted' => 'Accepted',
			'booking.scheduledStatus' => 'Scheduled',
			'booking.inProgress' => 'In progress',
			'booking.fulfilled' => 'Fulfilled',
			'booking.completedStatus' => 'Completed',
			'booking.cancelledStatus' => 'Cancelled',
			'booking.declined' => 'Declined',
			'farms.noFarmsYet' => 'No farms yet',
			'farms.addPlots' => 'Add your plots so you can request services for them.',
			'farms.addAFarm' => 'Add a farm',
			'farms.farmName' => 'Farm name',
			'farms.farmNamePlaceholder' => 'e.g. Şirvan plot',
			'farms.stepLocationTitle' => 'Name & location',
			'farms.stepDetailsTitle' => 'Details',
			'farms.region' => 'Region',
			'farms.coordinates' => 'Coordinates',
			'farms.sizeHectares' => 'Size (hectares)',
			'farms.sizePlaceholder' => 'e.g. 24',
			'farms.enterSize' => 'Enter a size in hectares',
			'farms.primaryCrop' => 'Primary crop',
			'farms.cropPlaceholder' => 'wheat, cotton, grapes…',
			'farms.soilType' => 'Soil type',
			'farms.soilTypePlaceholder' => 'clay, sandy…',
			'farms.notes' => 'Notes',
			'farms.notesPlaceholder' => 'Notes about this farm…',
			'farms.saveFarm' => 'Save farm',
			'farms.saveChanges' => 'Save changes',
			'farms.editFarm' => 'Edit farm',
			'farms.deleteFarm' => 'Delete farm',
			'farms.deleteFarmConfirm' => 'Delete this farm? This can\'t be undone.',
			'farms.couldNotDelete' => 'Could not delete',
			'farms.boundary' => 'Field boundary',
			'farms.boundaryHint' => 'Draw your field on the map. The center and size are set automatically.',
			'farms.pointHint' => 'Tap the map to set your farm\'s location.',
			'farms.drawFieldBoundary' => 'Draw field boundary',
			'farms.pickLocationFirst' => 'Pick a location on the map first.',
			'farms.locationUnavailable' => 'Location unavailable. Tap the map to set it.',
			'farms.drawnArea' => 'Drawn area',
			'farms.drawBoundaryFirst' => 'Draw the field boundary first, or enter a size.',
			'messages.noConversations' => 'No conversations',
			'messages.chatsOpenUp' => 'Chats open up once a booking is accepted.',
			'messages.conversation' => 'Conversation',
			'messages.messagePlaceholder' => 'Message…',
			'messages.today' => 'Today',
			'messages.yesterday' => 'Yesterday',
			'messages.viewBooking' => 'View order',
			'messages.mine' => ({required Object text}) => 'You: ${text}',
			'messages.photo' => 'Photo',
			'profile.notifications' => 'Notifications',
			'profile.myListings' => 'My offers',
			'profile.myFarms' => 'My farms',
			'profile.openWebDashboard' => 'Open web dashboard',
			'profile.contact' => 'Contact',
			'profile.contactSaved' => 'Saved.',
			'profile.connection' => 'Connection',
			'profile.apiEndpoint' => 'API endpoint',
			'profile.language' => 'Language',
			'profile.signOut' => 'Sign out',
			'profile.signOutConfirm' => 'Are you sure you want to sign out?',
			'profile.version' => 'Fermachi · v1.0.0',
			'profile.billing' => 'Billing',
			'profile.billingEmpty' => 'No charges yet.',
			'profile.dangerZone' => 'Danger zone',
			'profile.deleteAccount' => 'Delete account',
			'profile.deleteAccountConfirm' => 'Your account will be closed and your personal data anonymized. This cannot be undone. Continue?',
			'profile.deleteAccountFailed' => 'Couldn\'t delete the account.',
			'profile.chargeBooking' => 'Order payment',
			'profile.chargePremium' => 'Listing premium',
			'profile.chargeAi' => 'FermachiAI subscription',
			'profile.chargeCancel' => 'Cancellation fee',
			'profile.chargeOther' => 'Payment',
			'profile.account' => 'Account',
			'profile.name' => 'Full name',
			'profile.namePlaceholder' => 'Your name',
			'profile.nameRequired' => 'Enter your name.',
			'profile.region' => 'Region',
			'profile.regionPlaceholder' => 'City / district',
			'profile.country' => 'Country',
			'profile.memberSince' => 'Member since',
			'profile.roleMember' => 'Member',
			'profile.roleOperator' => 'Operator',
			'profile.roleAdmin' => 'Admin',
			'profile.appearance' => 'Appearance',
			'profile.themeSystem' => 'System',
			'profile.themeLight' => 'Light',
			'profile.themeDark' => 'Dark',
			'profile.settings' => 'Settings',
			'notifications.title' => 'Notifications',
			'notifications.markAllRead' => 'Mark all read',
			'notifications.noNotifications' => 'No notifications',
			'notifications.allCaughtUp' => 'You\'re all caught up.',
			'notifications.bookingRef' => ({required Object ref}) => 'Booking ${ref}',
			'notifications.typeOpenRequestTitle' => 'New request nearby',
			'notifications.typeOpenRequestBody' => ({required Object category}) => 'New request nearby: ${category}. Take a look and claim the work.',
			'notifications.typeRequestClaimedTitle' => 'Your request was accepted',
			'notifications.typeRequestClaimedBody' => ({required Object ref}) => 'A provider took your request ${ref}. Agree on the price now.',
			'notifications.typeBookingRequestedTitle' => 'New booking request',
			'notifications.typeBookingRequestedBody' => ({required Object ref}) => '${ref} – you have a new booking request.',
			'notifications.typeBookingAcceptedTitle' => 'Your booking was accepted',
			'notifications.typeBookingAcceptedBody' => ({required Object ref}) => '${ref} was accepted.',
			'notifications.typePriceProposedTitle' => 'New price proposal',
			'notifications.typePriceProposedBody' => ({required Object ref, required Object price, required Object currency}) => 'Proposal for ${ref}: ${price} ${currency}. Agree or counter-offer.',
			'notifications.typePriceAgreedTitle' => 'Price agreed',
			'notifications.typePriceAgreedBody' => ({required Object ref, required Object price, required Object currency}) => 'Price for ${ref}: ${price} ${currency}.',
			'notifications.typeBookingCancelledTitle' => 'Booking cancelled',
			'notifications.typeBookingCancelledBody' => ({required Object ref}) => '${ref} was cancelled by the customer.',
			'notifications.typeBookingCompletedTitle' => 'Job completed',
			'notifications.typeBookingCompletedBody' => ({required Object ref, required Object price, required Object currency}) => '${ref} is complete. Amount due: ${price} ${currency}.',
			'notifications.typeBookingWithdrawnTitle' => 'Provider withdrew',
			'notifications.typeBookingWithdrawnBody' => ({required Object ref}) => 'The provider withdrew from ${ref}.',
			'notifications.typeBookingExpiredTitle' => 'Request expired',
			'notifications.typeBookingExpiredBody' => ({required Object ref}) => '${ref} wasn\'t accepted in time and has expired.',
			'notifications.typeListingSubmittedTitle' => 'Listing awaiting approval',
			'notifications.typeListingSubmittedBody' => ({required Object title}) => '"${title}" is waiting for review.',
			'notifications.typeListingApprovedTitle' => 'Listing approved',
			'notifications.typeListingApprovedBody' => ({required Object title}) => '"${title}" is now live.',
			'notifications.typeListingRejectedTitle' => 'Listing rejected',
			'notifications.typeListingRejectedBody' => ({required Object title}) => '"${title}" was rejected. Edit it and resubmit.',
			'nav.listing' => 'Listing',
			'nav.booking' => 'Booking',
			'nav.placeAnOrder' => 'Place an order',
			'nav.addFarm' => 'Add farm',
			'nav.editFarm' => 'Edit farm',
			'nav.newListing' => 'New listing',
			'nav.conversation' => 'Conversation',
			'nav.notifications' => 'Notifications',
			'nav.requests' => 'Nearby requests',
			'nav.ai' => 'FermachiAI',
			'nav.aiChat' => 'FermachiAI',
			'ai.title' => 'FermachiAI',
			'ai.subtitle' => 'AI assistant for your farm',
			'ai.open' => 'Open FermachiAI',
			'ai.newChat' => 'New chat',
			'ai.noChats' => 'No chats yet',
			'ai.noChatsHint' => 'Start a new chat to ask farming questions.',
			'ai.untitled' => 'New chat',
			'ai.usage' => 'Usage',
			'ai.messageCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(count, one: '${count} message', other: '${count} messages', ), 
			'ai.placeholder' => 'Ask FermachiAI…',
			'ai.send' => 'Send',
			'ai.attachImage' => 'Attach image',
			'ai.thinking' => 'Thinking…',
			'ai.delete' => 'Delete chat',
			'ai.deleteConfirm' => 'Delete this chat?',
			'ai.sendFailed' => 'Couldn\'t get a reply. Please try again.',
			'ai.retry' => 'Try again',
			'ai.disclaimer' => 'FermachiAI can make mistakes. Check important details.',
			'ai.greeting' => ({required Object name}) => 'Hi, ${name}',
			'ai.greetingAnon' => 'Hi there!',
			'ai.welcomeHint' => 'What would you like to ask about your farm?',
			'ai.topicFertilizer' => 'Fertiliser',
			'ai.topicDisease' => 'Diseases',
			'ai.topicIrrigation' => 'Irrigation',
			_ => null,
		} ?? switch (path) {
			'ai.topicPlanting' => 'Planting time',
			'ai.topicToday' => 'Today',
			'ai.exampleFertilizer' => 'Fertiliser advice for wheat',
			'ai.exampleDisease' => 'How do I identify leaf diseases on tomatoes?',
			'ai.exampleIrrigation' => 'Make an irrigation schedule for my farm',
			'ai.examplePlanting' => 'What is worth planting this season?',
			'ai.weatherPrompt' => ({required Object advice}) => 'Weather forecast: "${advice}" What should I do on my farm in this weather?',
			'ai.historyToday' => 'Today',
			'ai.historyYesterday' => 'Yesterday',
			'ai.historyWeek' => 'This week',
			'ai.historyEarlier' => 'Earlier',
			'equipment.navTitle' => 'Equipment',
			'equipment.navNew' => 'Add equipment',
			'equipment.navEdit' => 'Edit equipment',
			'equipment.myEquipment' => 'My equipment',
			'equipment.title' => 'My equipment',
			'equipment.subtitle' => 'Register your machinery to take on jobs',
			'equipment.add' => 'Add equipment',
			'equipment.addFirst' => 'Add your first machine',
			'equipment.empty' => 'No equipment yet',
			'equipment.emptyHint' => 'Add your tractor, drone or other machinery – only owners of the matching equipment can take that job.',
			'equipment.typeLabel' => 'Equipment type',
			'equipment.pickType' => 'Pick a type',
			'equipment.typeStepTitle' => 'What kind of machinery?',
			'equipment.detailsStepTitle' => 'Machinery details',
			'equipment.typeOther' => 'Other',
			'equipment.otherTypeLabel' => 'Type name',
			'equipment.otherTypePlaceholder' => 'e.g. Plough, Truck',
			'equipment.nameLabel' => 'Name / Model',
			'equipment.namePlaceholder' => 'e.g. MTZ Belarus 1221.3',
			'equipment.nameRequired' => 'Name is required',
			'equipment.serialLabel' => 'Serial number',
			'equipment.serialPlaceholder' => 'e.g. MTZ-1221-0007',
			'equipment.functionsLabel' => 'Functions',
			'equipment.functionsHint' => 'The jobs this machine can perform',
			'equipment.functionsCount' => ({required Object count}) => '${count} functions',
			'equipment.trackingLabel' => 'GPS tracking',
			'equipment.trackingComingSoon' => 'Coming soon',
			'equipment.trackingNote' => 'Live GPS tracking is in the works. For now location is set manually.',
			'equipment.notesLabel' => 'Notes',
			'equipment.notesPlaceholder' => 'Optional notes',
			'equipment.save' => 'Save',
			'equipment.remove' => 'Delete equipment',
			'equipment.deleteConfirm' => 'Delete this equipment?',
			'equipment.saveFailed' => 'Couldn\'t save equipment',
			'equipment.requiresType' => ({required Object type}) => 'Only ${type} owners can take this job',
			'equipment.addToClaim' => ({required Object type}) => 'Add ${type}',
			'equipment.edit' => 'Edit',
			'equipment.texpasport' => 'Registration certificate',
			'equipment.texpasportRequired' => 'Add the tractor\'s registration certificate.',
			'equipment.addTexpasport' => 'Add registration',
			'equipment.statusPending' => 'Being checked',
			'equipment.statusRejected' => 'Rejected',
			'equipment.statusApproved' => 'Approved',
			'equipment.checking' => 'We\'re checking your tractor and will let you know.',
			'equipment.texpasportFront' => 'Registration certificate, front',
			'equipment.texpasportBack' => 'Registration certificate, back',
			'equipment.bothSides' => 'Add photos of both the front and the back.',
			'equipment.texpasportBackRequired' => 'Add a photo of the back of the registration certificate.',
			'equipment.front' => 'Front',
			'equipment.back' => 'Back',
			'weather.title' => 'Weather',
			'weather.forFarm' => ({required Object name}) => 'For ${name}',
			'weather.nearYou' => 'Your area',
			'weather.feelsLike' => ({required Object t}) => 'Feels like ${t}°',
			'weather.wind' => ({required Object kmh}) => 'Wind ${kmh} km/h',
			'weather.humidity' => ({required Object pct}) => 'Humidity ${pct}%',
			'weather.rainChance' => ({required Object pct}) => '${pct}% chance of rain',
			'weather.nightLow' => ({required Object t}) => '${t}° tonight',
			'weather.outlook' => 'The days ahead',
			'weather.today' => 'Today',
			'weather.tomorrow' => 'Tomorrow',
			'weather.noLocation' => 'Add a farm and we will show its forecast.',
			'weather.askTitle' => 'Weather',
			'weather.askBlurb' => 'You have no farm yet. Use this device\'s location?',
			'weather.askAction' => 'Use my location',
			'weather.askDenied' => 'Location was not allowed. You can add a farm instead.',
			'weather.unavailable' => 'The forecast is not available right now.',
			'weather.attribution' => 'Source: OpenWeather',
			'weather.conditionClear' => 'Clear',
			'weather.conditionPartlyCloudy' => 'Partly cloudy',
			'weather.conditionCloudy' => 'Cloudy',
			'weather.conditionRain' => 'Rain',
			'weather.conditionStorm' => 'Storms',
			'weather.conditionSnow' => 'Snow',
			'weather.conditionFog' => 'Fog',
			'auction.title' => 'Auctions',
			'auction.subtitle' => 'Machinery, produce and livestock lots',
			'auction.sales' => 'Sales',
			'auction.saleTitle' => 'Sale',
			'auction.upcomingSale' => 'Next sale',
			'auction.salesEmpty' => 'No sale is scheduled.',
			'auction.saleStartsIn' => 'Sale starts in',
			'auction.saleEndsIn' => 'Closing in',
			'auction.saleLots' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} lot', other: '${n} lots', ), 
			'auction.saleLocation' => 'Location',
			'auction.saleInspection' => 'Inspection',
			'auction.saleCatalogue' => 'Catalogue',
			'auction.saleClosed' => 'Sale ended',
			'auction.saleOpen' => 'Sale in progress',
			'auction.viewSale' => 'View the sale',
			'auction.viewLots' => 'View the lots',
			'auction.lotNumber' => ({required Object n}) => 'Lot ${n}',
			'auction.inSale' => 'In the sale',
			'auction.closesInOrder' => 'Lots close in order, a few minutes apart.',
			'auction.buyNow' => 'Buy now',
			'auction.buyNowPrice' => 'Buy now price',
			'auction.buyNowHint' => 'Take it today instead of waiting for the sale. The offer goes once someone bids.',
			'auction.buyNowConfirm' => ({required Object price}) => 'Buy this lot for ${price}? An order is created straight away.',
			'auction.bought' => 'Bought outright',
			'auction.grade' => 'What the lot is',
			'auction.gradeReparable' => 'Working / repairable',
			'auction.gradeParts' => 'For parts',
			'auction.gradeScrap' => 'Scrap',
			'auction.gradeReparableHint' => 'Runs, or will run after light repair.',
			'auction.gradePartsHint' => 'Does not run; a donor unit for disassembly.',
			'auction.gradeScrapHint' => 'Beyond repair, sold by weight.',
			'auction.machine' => 'Machine data',
			'auction.make' => 'Make',
			'auction.model' => 'Model',
			'auction.year' => 'Year',
			'auction.hours' => 'Operating hours',
			'auction.serialNumber' => 'Serial number',
			'auction.maintenance' => 'Maintenance history',
			'auction.condition' => 'Condition of key components',
			'auction.conditionHint' => 'The lot passed an independent inspection.',
			'auction.componentEngine' => 'Engine',
			'auction.componentTransmission' => 'Transmission',
			'auction.componentHydraulics' => 'Hydraulics',
			'auction.componentUndercarriage' => 'Undercarriage',
			'auction.componentCabElectrics' => 'Cab and electrics',
			'auction.componentTyres' => 'Tyres',
			'auction.ratingWorks' => 'Works',
			'auction.ratingRepair' => 'Needs repair',
			'auction.ratingBroken' => 'Not working',
			'auction.ratingUnknown' => 'Not checked',
			'auction.simaTitle' => 'Verify with SIMA',
			'auction.simaWhy' => 'Verify your identity with SIMA before bidding. Signing up and browsing do not need it.',
			'auction.simaStart' => 'Verify with SIMA',
			'auction.simaWaiting' => 'Confirm it in your SIMA app',
			'auction.simaCode' => ({required Object code}) => 'Confirmation code: ${code}',
			'auction.simaConfirm' => 'I have confirmed',
			'auction.simaDone' => 'Identity verified',
			'auction.simaFailed' => 'The confirmation did not go through. Try again.',
			'auction.simaVerified' => 'Verified with SIMA',
			'auction.couldNotBuy' => 'The purchase did not go through',
			'auction.mine' => 'My auctions',
			'auction.lot' => 'Lot',
			'auction.tabLive' => 'Live',
			'auction.tabScheduled' => 'Upcoming',
			'auction.tabEnded' => 'Ended',
			'auction.sortEnding' => 'Ending soon',
			'auction.sortNewest' => 'Newest',
			'auction.sortPriceAsc' => 'Price, low first',
			'auction.sortPriceDesc' => 'Price, high first',
			'auction.searchPlaceholder' => 'Search lots',
			'auction.nothingFound' => 'No lots found',
			'auction.tryDifferent' => 'Try another category or search term.',
			'auction.currentBid' => 'Current bid',
			'auction.startingPrice' => 'Starting price',
			'auction.noBidsYet' => 'No bids yet',
			'auction.bids' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} bid', other: '${n} bids', ), 
			'auction.bidders' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} bidder', other: '${n} bidders', ), 
			'auction.endsIn' => 'Ends in',
			'auction.startsIn' => 'Starts in',
			'auction.ended' => 'Ended',
			'auction.extended' => 'Time extended',
			'auction.dayShort' => 'd',
			'auction.hourShort' => 'h',
			'auction.minuteShort' => 'm',
			'auction.reserveMet' => 'Reserve met',
			'auction.reserveNotMet' => 'Reserve not met',
			'auction.reservePrice' => 'Reserve price',
			'auction.placeBid' => 'Place bid',
			'auction.yourMax' => 'Your maximum bid (₼)',
			'auction.yourMaxHint' => 'We bid only the minimum needed to keep you in the lead.',
			'auction.minNext' => ({required Object price}) => 'Minimum: ${price}',
			'auction.youLead' => 'You are leading',
			'auction.outbid' => 'You have been outbid',
			'auction.tieLost' => 'The same amount was bid earlier',
			'auction.raised' => 'Your maximum was raised',
			'auction.yourMaxIs' => ({required Object price}) => 'Your maximum: ${price}',
			'auction.bidsFinal' => 'Bids are final and cannot be withdrawn.',
			'auction.bidderAlias' => ({required Object n}) => 'Bidder ${n}',
			'auction.you' => 'You',
			'auction.auto' => 'auto',
			'auction.history' => 'Bid history',
			'auction.noHistory' => 'No bids yet.',
			'auction.showAll' => 'Show all',
			'auction.watch' => 'Watch',
			'auction.watching' => 'Watching',
			'auction.adminBrowseOnly' => 'As an admin you can browse, but not bid.',
			'auction.sellerCannotBid' => 'You cannot bid on your own lot.',
			'auction.seller' => 'Seller',
			'auction.hammer' => 'Final price',
			'auction.liveCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} live lot', other: '${n} live lots', ), 
			'auction.browse' => 'Browse auctions',
			'auction.won' => 'You won the auction',
			'auction.lost' => 'The lot sold to another bidder',
			'auction.soldTitle' => 'Lot sold',
			'auction.payBy' => ({required Object date}) => 'Pay by: ${date}',
			'auction.goToOrder' => 'Go to payment',
			'auction.orderFromAuction' => 'Auction order',
			'auction.paymentDue' => 'Payment due',
			'auction.sellerDecision' => 'Accept the highest bid?',
			'auction.decisionUntil' => ({required Object date}) => 'Decide by: ${date}',
			'auction.acceptTopBid' => 'Accept the bid',
			'auction.acceptConfirm' => 'Accept the highest bid? An order will be created.',
			'auction.declineTopBid' => 'Decline',
			'auction.declineConfirm' => 'Decline the bid? The lot stays unsold.',
			'auction.cancel' => 'Cancel auction',
			'auction.cancelConfirm' => 'Cancel this auction?',
			'auction.relist' => 'Relist the lot',
			'auction.attempts' => ({required Object used, required Object allowed}) => 'Attempt ${used} of ${allowed}',
			'auction.attemptsLeft' => ({required Object n}) => '${n} attempts left',
			'auction.attemptsNone' => 'No attempts left',
			'auction.relistConfirm' => 'Put this lot up for auction again?',
			'auction.couldNotBid' => 'The bid was not placed',
			'auction.statusDraft' => 'Awaiting approval',
			'auction.statusScheduled' => 'Scheduled',
			'auction.statusLive' => 'Live',
			'auction.statusSold' => 'Sold',
			'auction.statusReserveNotMet' => 'Reserve not met',
			'auction.statusUnsold' => 'Unsold',
			'auction.statusCancelled' => 'Cancelled',
			'auction.statusUnpaid' => 'Unpaid',
			'auction.mineSelling' => 'Selling',
			'auction.mineBidding' => 'Bidding',
			'auction.mineWatching' => 'Watching',
			'auction.mineEmpty' => 'No lots here yet.',
			'auction.saleMode' => 'How to sell',
			'auction.saleFixed' => 'Fixed price',
			'auction.saleAuction' => 'Auction',
			'auction.saleAuctionHint' => 'Buyers bid; the highest bid wins.',
			'auction.formStartingPrice' => 'Starting price (₼)',
			'auction.formReservePrice' => 'Reserve price (₼)',
			'auction.formReserveHint' => 'A hidden minimum. Leave empty for no reserve.',
			'auction.formDuration' => 'Duration',
			'auction.formDays' => ({required Object n}) => '${n} days',
			'auction.formCommission' => 'Commission: 5% of the sale price, paid by the seller.',
			'auction.formStartsAfterApproval' => 'The auction starts once an admin approves it.',
			'auction.formLocked' => 'A listing cannot be edited while its auction is running.',
			'auction.lotQuantity' => 'Lot size',
			'auction.sellByAuction' => 'Sell by auction',
			'auction.formScheduledStart' => 'Start time',
			'auction.formAfterApproval' => 'After approval',
			'auction.formPickTime' => 'Pick a time',
			'auction.formOwnTiming' => 'On its own',
			'priceUnitOption.per_hour' => 'Per hour',
			'priceUnitOption.per_day' => 'Per day',
			'priceUnitOption.per_hectare' => 'Per hectare',
			'priceUnitOption.per_trip' => 'Per trip',
			'priceUnitOption.per_item' => 'Per item',
			'priceUnitOption.per_kg' => 'Per kg',
			'card.order' => 'Order',
			'news.title' => 'Farming news',
			'news.subtitle' => 'Agriculture news',
			'news.empty' => 'No news yet.',
			'news.notFound' => 'News item not found.',
			'news.source' => 'Source',
			'news.more' => 'More news',
			'accountTypes.title' => 'Account types',
			'accountTypes.hint' => 'You can pick more than one.',
			'accountTypes.statusNone' => 'Documents needed',
			'accountTypes.statusPending' => 'Under review',
			'accountTypes.statusApproved' => 'Approved',
			'accountTypes.statusRejected' => 'Rejected',
			'accountTypes.complete' => 'Complete',
			'accountTypes.edit' => 'Edit',
			'accountTypes.reason' => ({required Object reason}) => 'Reason: ${reason}',
			'accountTypes.atLeastOne' => 'Choose at least one account type.',
			'accountTypes.drivesSelf' => 'I drive it myself',
			'ownerSetup.title' => 'Finish your account',
			'ownerSetup.intro' => 'We check it, then you see jobs nearby.',
			'ownerSetup.businessName' => 'Company name',
			'ownerSetup.businessNamePlaceholder' => 'E.g. Agro Park LLC',
			'ownerSetup.voen' => 'VÖEN (tax ID)',
			'ownerSetup.submit' => 'Send for review',
			'ownerSetup.sent' => 'Sent. Under review.',
			'ownerSetup.addTractor' => 'Add your tractor',
			'ownerSetup.myTractors' => 'My tractors',
			'ownerSetup.kindLabel' => 'Who are you working as?',
			'ownerSetup.kindCompany' => 'Company',
			'ownerSetup.kindPerson' => 'Individual',
			'ownerSetup.fin' => 'FIN',
			'ownerSetup.finHint' => '7 characters on your ID card',
			'ownerSetup.idPhoto' => 'Photo of your ID card',
			'ownerSetup.drivesSelf' => 'I drive it myself',
			'ownerSetup.drivesSelfHint' => 'Turn off if your driver does the work.',
			'ownerSetup.licencePhoto' => 'Photo of your tractor driving licence',
			'ownerSetup.addPhoto' => 'Add a photo',
			'ownerSetup.changePhoto' => 'Change photo',
			'ownerSetup.privacy' => 'Only the Fermachi team sees your documents.',
			'ownerSetup.needId' => 'Add a photo of your ID card.',
			'ownerSetup.needLicence' => 'Add a photo of your driving licence.',
			'ownerSetup.sentTitle' => 'Sent',
			'ownerSetup.sentBody' => 'We are checking it and will let you know. Meanwhile, add your tractor.',
			'ownerSetup.later' => 'Later',
			'operatorSetup.title' => 'Operator profile',
			'operatorSetup.intro' => 'Once reviewed, owners can invite you to jobs.',
			'operatorSetup.machines' => 'What do you drive?',
			'operatorSetup.experience' => 'Experience (years)',
			'operatorSetup.licenceNumber' => 'Tractor driving licence number',
			'operatorSetup.licenceNumberHint' => 'Issued by the Ministry of Agriculture, e.g. SV 123456',
			'operatorSetup.licencePhoto' => 'Tractor driving licence photo',
			'operatorSetup.addPhoto' => 'Add a photo',
			'operatorSetup.changePhoto' => 'Change photo',
			'operatorSetup.radius' => 'How far you travel (km)',
			'operatorSetup.available' => 'I\'m taking work',
			'operatorSetup.minRate' => 'Minimum pay (₼/ha)',
			'operatorSetup.bio' => 'About you',
			'operatorSetup.save' => 'Save and send',
			'operatorSetup.saved' => 'Saved',
			'operatorSetup.needPhoto' => 'Add a photo of your licence.',
			'operatorSetup.needLicenceNumber' => 'Enter your licence number.',
			'operatorSetup.needMachine' => 'Choose at least one machine type.',
			'operatorSetup.later' => 'Later',
			'tractorForm.details' => 'Tractor details',
			'tractorForm.make' => 'Make',
			'tractorForm.model' => 'Model',
			'tractorForm.year' => 'Year',
			'tractorForm.horsepower' => 'Horsepower',
			'tractorForm.plate' => 'Plate number',
			'tractorForm.base' => 'Base',
			'tractorForm.baseHint' => 'Where the tractor sets out from.',
			'tractorForm.radius' => 'Service radius (km)',
			'tractorForm.works' => 'Works and prices',
			'tractorForm.worksHint' => 'Pick the works it does and set a price.',
			'tractorForm.pricePerHa' => '₼/ha',
			'tractorForm.haPerDay' => 'ha/day',
			'tractorForm.reference' => ({required Object price}) => 'Typical ${price} ₼/ha',
			'tractorForm.worksCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} work', other: '${n} works', ), 
			'tractorJob.orderTitle' => 'Book a tractor',
			'tractorJob.orderShort' => 'Tractor booking',
			'tractorJob.stepWork' => 'Which work?',
			'tractorJob.referencePrice' => ({required Object price}) => 'Typical ${price} ₼/ha',
			'tractorJob.farm' => 'Farm',
			'tractorJob.pickOnMap' => 'Pick a place on the map',
			'tractorJob.orPickOnMap' => 'or pick a place on the map',
			'tractorJob.hectares' => 'Area (ha)',
			'tractorJob.hectaresHint' => 'Taken from the farm; you can change it.',
			'tractorJob.window' => 'Date window',
			'tractorJob.windowHint' => 'The work must be done within it. Up to 60 days.',
			'tractorJob.pickDates' => 'Pick dates',
			'tractorJob.priceRange' => 'Price range per hectare (₼)',
			'tractorJob.priceMin' => 'Min',
			'tractorJob.priceMax' => 'Max',
			'tractorJob.priceHint' => 'Filled in from the typical price.',
			'tractorJob.notes' => 'Note',
			'tractorJob.notesPlaceholder' => 'Soil, access road or anything else important',
			'tractorJob.submit' => 'Send the request',
			'tractorJob.posted' => 'Request sent. Offers will come in.',
			'tractorJob.needFarmOrPin' => 'Choose a farm or pick a place on the map.',
			'tractorJob.needHectares' => 'Enter the area.',
			'tractorJob.needWindow' => 'Pick the date window.',
			'tractorJob.notOpen' => 'Tractor booking opens soon.',
			'tractorJob.stage.open' => 'Finding a tractor',
			'tractorJob.stage.needs_operator' => 'Picking a driver',
			'tractorJob.stage.awaiting_funding' => 'Waiting for payment',
			'tractorJob.stage.ready' => 'Ready',
			'tractorJob.stage.in_progress' => 'In progress',
			'tractorJob.stage.awaiting_confirmation' => 'Waiting for confirmation',
			'tractorJob.stage.completed' => 'Completed',
			'tractorJob.stage.cancelled' => 'Cancelled',
			'tractorJob.stage.awaiting_bank' => 'Transfer being checked',
			'tractorJob.offers' => 'Offers',
			'tractorJob.noOffers' => 'No offers yet. We\'ve told the owners nearby.',
			'tractorJob.sortPrice' => 'Price',
			'tractorJob.sortDate' => 'Earliest',
			'tractorJob.sortRating' => 'Rating',
			'tractorJob.outsideRange' => 'Outside your range',
			'tractorJob.total' => 'Total',
			'tractorJob.perHa' => ({required Object price}) => '${price} ₼/ha',
			'tractorJob.accept' => 'Accept',
			'tractorJob.acceptTitle' => 'Accept this offer?',
			'tractorJob.acceptBody' => 'The other offers will be declined.',
			'tractorJob.area' => 'Area',
			'tractorJob.agreed' => 'Agreed price',
			'tractorJob.workDays' => 'Work days',
			'tractorJob.tractor' => 'Tractor',
			'tractorJob.owner' => 'Tractor owner',
			'tractorJob.farmer' => 'Farmer',
			'tractorJob.proposeDates' => 'Change dates',
			'tractorJob.proposedDates' => ({required Object dates}) => 'New dates proposed: ${dates}',
			'tractorJob.agreeDates' => 'Agree',
			'tractorJob.waitingDates' => 'Waiting for a reply',
			'tractorJob.fundingDue' => ({required Object date}) => 'Payment due: ${date}',
			'tractorJob.nearbyTitle' => 'Jobs',
			'tractorJob.nearbyEmpty' => 'No open jobs yet.',
			'tractorJob.notApprovedOwner' => 'You will see jobs once your account is approved.',
			'tractorJob.allServices' => 'All',
			'tractorJob.distance' => ({required Object km}) => '${km} km',
			'tractorJob.farmerRange' => ({required Object min, required Object max}) => 'Farmer: ${min}–${max} ₼/ha',
			'tractorJob.myRate' => ({required Object price}) => 'Your price: ${price} ₼/ha',
			'tractorJob.offersSoFar' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} offer', other: '${n} offers', ), 
			'tractorJob.sendOffer' => 'Send offer',
			'tractorJob.editOffer' => 'Change offer',
			'tractorJob.withdrawOffer' => 'Withdraw',
			'tractorJob.myOffer' => ({required Object price}) => 'Your offer: ${price} ₼/ha',
			'tractorJob.offerTractor' => 'Tractor',
			'tractorJob.tractorBusy' => 'Busy',
			'tractorJob.offerPrice' => 'Price (₼/ha)',
			'tractorJob.offerDates' => 'Work days',
			'tractorJob.selfOperated' => 'I\'ll drive it myself',
			'tractorJob.offerNote' => 'Note',
			'tractorJob.offerSent' => 'Offer sent',
			'tractorJob.noFreeTractor' => 'No free tractor on these dates.',
			'tractorJob.operator' => 'Driver',
			'tractorJob.findOperator' => 'Pick a driver',
			'tractorJob.driveMyself' => 'I will drive',
			'tractorJob.operatorsEmpty' => 'No free operator nearby on these days.',
			'tractorJob.inviteTitle' => 'Invite the operator',
			'tractorJob.operatorPayPerHa' => 'Operator pay (₼/ha)',
			'tractorJob.suggestedPay' => ({required Object price}) => 'Suggested: ${price} ₼/ha',
			'tractorJob.payTotal' => ({required Object total}) => 'Total ${total} ₼',
			'tractorJob.sendInvite' => 'Send invite',
			'tractorJob.inviteSent' => 'Invite sent',
			'tractorJob.invitedOperator' => ({required Object name, required Object price}) => 'Invited: ${name}, ${price} ₼/ha',
			'tractorJob.inviteExpires' => ({required Object time}) => 'Waiting for a reply until ${time}',
			'tractorJob.cancelInvite' => 'Cancel invite',
			'tractorJob.experienceYears' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} yr experience', other: '${n} yrs experience', ), 
			'tractorJob.minRate' => ({required Object price}) => 'From ${price} ₼/ha',
			'tractorJob.operatorPay' => 'Operator pay',
			'tractorJob.yourPay' => 'Your pay',
			'tractorJob.withdrawOperator' => 'Leave the job',
			'tractorJob.withdrawOperatorTitle' => 'Leave this job?',
			'tractorJob.withdrawOperatorBody' => 'The tractor owner will look for a new operator.',
			'tractorJob.invitesTitle' => 'Invites',
			'tractorJob.invitesEmpty' => 'No invites yet.',
			'tractorJob.notApprovedOperator' => 'Invites come once your account is approved.',
			'tractorJob.decline' => 'Decline',
			'tractorJob.inviteAccepted' => 'The job is yours',
			'tractorJob.phoneAfterFunding' => 'The phone shows once the job is paid.',
			'tractorJob.call' => 'Call',
			'tractorJob.inviteStatus.pending' => 'Waiting',
			'tractorJob.inviteStatus.accepted' => 'Accepted',
			'tractorJob.inviteStatus.declined' => 'Declined',
			'tractorJob.inviteStatus.expired' => 'Expired',
			'tractorJob.inviteStatus.cancelled' => 'Cancelled',
			'tractorJob.hintPickOffer' => 'Your turn: pick an offer.',
			'tractorJob.hintFindOperator' => 'Your turn: pick a driver.',
			'tractorJob.hintWaitOperator' => 'The owner is picking a driver.',
			'tractorJob.roleAll' => 'All',
			'tractorJob.roleMine' => 'My orders',
			'tractorJob.roleOwner' => 'Equipment jobs',
			'tractorJob.roleOperator' => 'Operator jobs',
			'tractorJob.canStartOn' => ({required Object date}) => 'Can start from ${date}',
			'tractorJob.capHint' => 'Never billed above the area paid for.',
			'tractorJob.worked' => 'Work done',
			'tractorJob.bill' => 'Bill',
			'tractorJob.refundBack' => 'Refunded to you',
			'tractorJob.refunded' => 'Refunded',
			'tractorJob.settlement' => 'Settlement',
			'tractorJob.ownerNet' => 'Owner keeps',
			'tractorJob.commission' => 'Fermachi commission',
			'tractorJob.confirmWork' => 'Confirm the work',
			'tractorJob.reviewPerson' => ({required Object name}) => 'Review ${name}',
			'tractorJob.withdrawJob' => 'Withdraw from the job',
			'tractorJob.withdrawJobHint' => 'The job reopens for offers. Less than 7 days before the start, this counts as a strike.',
			'tractorJob.callFarmer' => 'Call the farmer',
			'tractorJob.busyDays' => ({required Object dates}) => 'Already booked: ${dates}',
			'tractorJob.payLow' => ({required Object price}) => 'Usual pay is ${price} ₼/ha. Operators may decline less.',
			'tractorJob.payBelowMin' => ({required Object name, required Object price}) => '${name} asks at least ${price} ₼/ha.',
			'tractorJob.wizStep1' => 'What work do you need?',
			'tractorJob.wizStep1Sub' => 'Prices are market averages per hectare.',
			'tractorJob.wizStep2' => 'Where and when?',
			'tractorJob.wizStep3' => 'How much per hectare?',
			'tractorJob.wideWindow' => ({required Object range}) => '${range}. A wide window brings more offers.',
			'tractorJob.change' => 'Change',
			'tractorJob.avgTag' => ({required Object price}) => 'Avg ${price}',
			'tractorJob.estimate' => 'Estimate',
			'tractorJob.escrowNote' => 'You pay before the work. The money is held until it is done.',
			'tractorJob.pickOne' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} offer. Pick it or wait.', other: '${n} offers. Pick one.', ), 
			'tractorJob.tagEarliest' => 'earliest',
			'tractorJob.tagCheapest' => 'cheapest',
			'tractorJob.tagAbove' => ({required Object price}) => '${price} ₼ over',
			'tractorJob.agreeWith' => ({required Object name}) => 'Agree with ${name}',
			'tractorJob.haTimes' => ({required Object ha, required Object price}) => '${ha} ha × ${price} ₼',
			'tractorJob.startsOn' => ({required Object date}) => 'Starts ${date}',
			'tractorJob.moneyHeld' => ({required Object total}) => '${total} held safely',
			'tractorJob.moneyHeldHint' => 'Paid out once you confirm the work.',
			'tractorJob.tlOffer' => 'Owner took it',
			'tractorJob.tlOperator' => 'Driver assigned',
			'tractorJob.tlPaid' => 'Paid',
			'tractorJob.tlStart' => 'Work starts',
			'tractorJob.tlWorking' => 'Work in progress',
			'tractorJob.tlConfirm' => 'Farmer confirmed',
			'tractorJob.tlDone' => 'Done',
			'tractorJob.ownerEyebrow' => 'Tractor owner',
			'tractorJob.nearbySub' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} open job', other: '${n} open jobs', ), 
			'tractorJob.newTag' => 'New',
			'tractorJob.inRange' => ({required Object price}) => 'Your ${price} ₼ is in range',
			'tractorJob.overRange' => ({required Object price, required Object diff}) => 'Your ${price} ₼ is ${diff} ₼ over',
			'tractorJob.details' => 'Details',
			'tractorJob.invitedBy' => ({required Object name}) => '${name} is calling you',
			'tractorJob.hoursLeft' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} hour left', other: '${n} hours left', ), 
			'tractorJob.earnings' => 'Your earnings',
			'tractorJob.moneySafe' => 'Money protected',
			'tractorJob.phonePrivate' => 'The farmer sees your number after payment.',
			'tractorJob.workLabel' => 'Work',
			'tractorJob.whenLabel' => 'When',
			'adminTractor.approvalsTitle' => 'Account approvals',
			'adminTractor.approvalsEmpty' => 'No applications waiting',
			'adminTractor.owner' => 'Tractor owner',
			'adminTractor.operator' => 'Operator',
			'adminTractor.company' => 'Company',
			'adminTractor.voen' => 'VÖEN',
			'adminTractor.tractors' => 'Tractors',
			'adminTractor.licence' => 'Licence',
			'adminTractor.licenceNumber' => 'Licence no.',
			'adminTractor.experience' => 'Experience',
			'adminTractor.years' => ({required Object n}) => '${n} yrs',
			_ => null,
		} ?? switch (path) {
			'adminTractor.machines' => 'Drives',
			'adminTractor.radius' => 'Radius',
			'adminTractor.minRate' => 'Lowest pay',
			'adminTractor.approve' => 'Approve',
			'adminTractor.reject' => 'Reject',
			'adminTractor.rejectReason' => 'Reason',
			'adminTractor.rejectPlaceholder' => 'E.g. the VÖEN does not match',
			'adminTractor.strikes' => 'Late withdrawals',
			'adminTractor.tractorSide' => 'Tractor side',
			'adminTractor.waiting' => 'Waiting',
			'adminTractor.kind' => 'Type',
			'adminTractor.fin' => 'FIN',
			'adminTractor.drivesSelf' => 'Drives it',
			'adminTractor.yes' => 'Yes',
			'adminTractor.no' => 'No',
			'adminTractor.idDocument' => 'ID card',
			'adminTractor.licenceDocument' => 'Tractor licence',
			'adminTractor.approveBoth' => 'Approve both',
			'adminTractor.texpasport' => 'Registration',
			'adminTractor.noTexpasport' => 'No registration',
			'adminTractor.inactive' => 'Inactive',
			'adminTractor.filterTractor' => 'Tractor',
			'adminTractor.editTractor' => 'Edit tractor',
			'adminTractor.active' => 'Active',
			'adminTractor.saved' => 'Saved',
			'adminTractor.noTractors' => 'No tractors',
			'adminTractor.texpasportFront' => 'Front',
			'adminTractor.texpasportBack' => 'Back',
			'adminTractor.noTexpasportBack' => 'No back side',
			'planning.title' => 'Planning',
			'planning.perHa' => 'Per hectare',
			'planning.price' => 'Price',
			'planning.fuel' => 'Fuel',
			'planning.operator' => 'Operator',
			'planning.commission' => 'Commission',
			'planning.net' => 'You keep',
			'planning.fuelPrice' => 'Fuel price (₼/l)',
			'planning.usingReference' => 'No price of yours yet, using the typical one.',
			'planning.demand' => 'Demand nearby, ha',
			'planning.mine' => 'Your jobs',
			'planning.others' => 'Won by others',
			'planning.open' => 'Open requests',
			'planning.lastYear' => 'Last year',
			'planning.forecast' => 'Forecast',
			'planning.share' => ({required Object pct}) => 'If you win ${pct}% of open demand',
			'planning.forecastHa' => 'Area for the year',
			'planning.forecastNet' => 'Income for the year',
			'planning.capacity' => 'Tractor load',
			'planning.perMonth' => ({required Object ha}) => '${ha} ha/month',
			'planning.estimated' => 'estimate',
			'planning.noTractors' => 'Add a tractor to plan.',
			'planning.noDemand' => 'No demand nearby this year.',
			'planning.notApproved' => 'Planning opens once your account is approved.',
			'kiss.orderCta' => 'Call a tractor',
			'kiss.heroSub' => 'A tractor owner nearby takes it and comes.',
			'kiss.yourJobs' => 'Your jobs',
			'kiss.jobsEmptyFarmer' => 'Call a tractor and your job shows up here.',
			'kiss.jobsEmpty' => 'Your jobs show up here.',
			'kiss.nearbyNone' => 'No jobs nearby yet',
			'kiss.ownerHeroSub' => 'The first to take a job gets it.',
			'kiss.addTractorTitle' => 'Add your tractor',
			'kiss.addTractorBody' => 'Add your tractor to see the jobs nearby.',
			'kiss.addTractor' => 'Add tractor',
			'kiss.checkingTitle' => 'We are checking your documents',
			'kiss.checkingBody' => 'It usually takes a day. We will let you know.',
			'kiss.rejectedTitle' => 'Documents not accepted',
			'kiss.resend' => 'Send again',
			'kiss.finishTitle' => 'Finish your account',
			'kiss.finishBody' => 'Send your documents to get started.',
			'kiss.finish' => 'Finish',
			'kiss.driverHero' => 'Drive a tractor, earn.',
			'kiss.invites' => 'Invites',
			'kiss.noInvites' => 'No invites yet',
			'kiss.whatNeeded' => 'What do you need?',
			'kiss.where' => 'Where, how many hectares?',
			'kiss.when' => 'When?',
			'kiss.thisWeek' => 'This week',
			'kiss.nextWeek' => 'Next week',
			'kiss.pickDates' => 'Pick dates',
			'kiss.rangeStart' => 'Pick the first day',
			'kiss.rangeEnd' => 'Pick the last day',
			'kiss.rangeMax' => ({required Object n}) => 'Up to ${n} days',
			'kiss.choose' => 'Choose',
			'kiss.prevMonth' => 'Previous month',
			'kiss.nextMonth' => 'Next month',
			'kiss.usualPrice' => ({required Object p, required Object total}) => 'Usual price: ${p} ₼/ha · about ${total} ₼',
			'kiss.priceInfo' => 'The first tractor owner to take it works for this price. Your money is held until the work is done.',
			'kiss.send' => 'Send',
			'kiss.change' => 'Change',
			'kiss.onMap' => 'Pick on the map',
			'kiss.newPlace' => 'New place',
			'kiss.drawField' => 'Draw the field (optional)',
			'kiss.pinnedPlace' => 'Place picked on the map',
			'kiss.openInMaps' => 'Open in maps',
			'kiss.place' => 'Place',
			'kiss.yourTurn' => 'Your turn',
			'kiss.active' => 'Active',
			'kiss.past' => 'Past',
			'kiss.payCard' => ({required Object amount}) => 'Pay ${amount}',
			'kiss.payCardNote' => 'The money is held until the work is done.',
			'kiss.reviewTitle' => 'How did it go?',
			'kiss.reviewSent' => 'Thanks for your review',
			'kiss.myRole' => 'My role',
			'kiss.roleQuestion' => 'Who are you?',
			'kiss.roleHint' => 'Pick one. You can change it later in Profile.',
			'kiss.roleFarmer' => 'Farmer',
			'kiss.roleFarmerDesc' => 'I need a tractor',
			'kiss.roleOwner' => 'Tractor owner',
			'kiss.roleOwnerDesc' => 'I have a tractor',
			'kiss.roleDriver' => 'Driver',
			'kiss.roleDriverDesc' => 'I drive tractors',
			'kiss.rolePick' => 'Pick one',
			'kiss.drivesQuestion' => 'Do you drive it yourself?',
			'kiss.yes' => 'Yes',
			'kiss.no' => 'No',
			'kiss.switchRoleTitle' => 'Change role?',
			'kiss.switchRoleBody' => 'Your home screen changes to the new role.',
			'kiss.myTractors' => 'My tractors',
			'kiss.missedWorks' => ({required Object works}) => 'There’s ${works} work nearby, but your tractor doesn’t do it.',
			'kiss.addWork' => 'Add it to your tractor',
			'kiss.notOwner' => 'Your tractors don’t show on jobs',
			'kiss.notOwnerSub' => ({required Object role}) => 'Only tractor owners see jobs. Your role: ${role}.',
			'kiss.becomeOwner' => 'Become a tractor owner',
			'kiss.news' => 'News',
			'kiss.weather' => 'Weather',
			'kiss.nextStep' => 'Next step',
			'kiss.waitingOffers' => 'Waiting for a tractor owner. We will let you know when one takes it.',
			'kiss.driverComes' => ({required Object date}) => 'The money is held. The driver comes on ${date}.',
			'kiss.workGoing' => 'The work is under way.',
			'kiss.startOn' => ({required Object date}) => 'Start the work on ${date}.',
			'kiss.finishWork' => 'Tap when the work is done.',
			'kiss.doneThanks' => 'The work is done. Leave a review.',
			'kiss.allDone' => 'The work is done. Thank you!',
			'kiss.cancelled' => 'This job was cancelled.',
			'kiss.people' => 'People',
			'kiss.farmer' => 'Farmer',
			'kiss.driver' => 'Driver',
			'kiss.call' => 'Call',
			'kiss.chat' => 'Message',
			'kiss.nearbyHero' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} job nearby', other: '${n} jobs nearby', ), 
			'kiss.now' => 'Now',
			'kiss.sendTotal' => ({required Object total}) => 'Send · ${total}',
			'kiss.take' => 'Take the job',
			'kiss.takenByOther' => 'Someone else has already taken this job.',
			'kiss.takenYours' => 'The job is yours. You start once the farmer pays.',
			'kiss.reasonTooFar' => ({required Object distance, required Object reach}) => 'Too far: ${distance} km. Your tractor goes up to ${reach} km.',
			'kiss.reasonWork' => 'Your tractor does not do this work.',
			'kiss.reasonNoTractor' => 'Add your tractor first.',
			'kiss.reasonNotApproved' => 'Your account is waiting for approval.',
			'kiss.whatsappAsk' => 'Want this job anyway? Write to us on WhatsApp',
			'kiss.whatsappShort' => 'Message us on WhatsApp',
			'kiss.waitingOwner' => 'Waiting for a tractor owner',
			'kiss.waitingOwnerBody' => 'The first tractor owner to take it will come. We will notify you.',
			'kiss.price' => 'Price',
			'kiss.region' => 'Region',
			'kiss.regionPick' => 'Choose a region',
			'kiss.reasonTractorPending' => 'Your tractor is being checked.',
			'payMethod.title' => 'How will you pay?',
			'payMethod.method' => 'Payment method',
			'payMethod.name.cash' => 'Cash',
			'payMethod.name.bank_transfer' => 'Bank transfer',
			'payMethod.name.card' => 'By card',
			'payMethod.name.farm_card' => 'Farm card',
			'payMethod.cashSub' => 'To the owner after the work',
			'payMethod.bankSub' => 'To the Fermachi account',
			'payMethod.soon' => 'Soon',
			'payMethod.cashNote' => 'You pay the tractor owner in cash after the work.',
			'payMethod.cashCta' => 'I\'ll pay cash',
			'payMethod.cashDone' => 'Cash chosen. The job is ready.',
			'payMethod.bankNote' => 'Send it to this account, then tap I sent it.',
			'payMethod.bankCta' => 'I sent it',
			'payMethod.bankDone' => 'We\'re checking your transfer and will let you know.',
			'payMethod.bankMissing' => 'Bank details are not set yet. Message us.',
			'payMethod.bankName' => 'Bank',
			'payMethod.iban' => 'IBAN',
			'payMethod.recipient' => 'Recipient',
			'payMethod.voen' => 'Tax ID (VÖEN)',
			'payMethod.amount' => 'Amount',
			'payMethod.copy' => 'Copy',
			'payMethod.copied' => 'Copied',
			'payMethod.awaitingBank' => 'Your transfer is being checked. The job is ready once it\'s confirmed.',
			'payMethod.awaitingBankOther' => 'The farmer\'s transfer is being checked.',
			'payMethod.farmerCash' => 'Pay the tractor owner in cash after the work.',
			'payMethod.ownerCash' => ({required Object rate}) => 'The farmer pays you cash after the work. You owe Fermachi the ${rate}% commission.',
			'crew.title' => 'Operators',
			'crew.add' => 'Add operator',
			'crew.empty' => 'Add the drivers of your tractors.',
			'crew.tractors' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} tractor', other: '${n} tractors', ), 
			'crew.allTractors' => 'All tractors',
			'crew.hasAccount' => 'Has an account',
			'crew.name' => 'Name',
			'crew.surname' => 'Surname',
			'crew.newAccount' => 'A new account will be created and sent an SMS.',
			'crew.tractorsLabel' => 'Tractors',
			'crew.assignAll' => 'Assign to all',
			'crew.remove' => 'Remove operator',
			'crew.removeTitle' => 'Remove this operator?',
			'crew.removeBody' => ({required Object name}) => '${name} will no longer drive your tractors.',
			'crew.operators' => ({required Object names}) => 'Operator: ${names}',
			'crew.noOperator' => 'No operator',
			'crew.assign' => 'Assign',
			'crew.company' => ({required Object name}) => 'Company: ${name}',
			'crew.leave' => 'Leave',
			'crew.leaveTitle' => 'Leave this tractor?',
			'crew.leaveBody' => 'You won\'t take jobs with this tractor anymore.',
			'crew.saved' => 'Saved',
			_ => null,
		};
	}
}
