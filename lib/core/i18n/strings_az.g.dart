///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsAz = Translations; // ignore: unused_element
class Translations with BaseTranslations<SlangLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final slangT = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<SlangLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [SlangLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<SlangLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: SlangLocale.az,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <az>.
	final TranslationMetadata<SlangLocale, Translations> _meta;
	@override TranslationMetadata<SlangLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<SlangLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$onboarding$az onboarding = Translations$onboarding$az.internal(_root);
	late final Translations$tour$az tour = Translations$tour$az.internal(_root);
	late final Translations$listingModeration$az listingModeration = Translations$listingModeration$az.internal(_root);
	late final Translations$admin$az admin = Translations$admin$az.internal(_root);
	late final Translations$support$az support = Translations$support$az.internal(_root);
	late final Translations$common$az common = Translations$common$az.internal(_root);
	late final Translations$brand$az brand = Translations$brand$az.internal(_root);
	late final Translations$legal$az legal = Translations$legal$az.internal(_root);
	late final Translations$map$az map = Translations$map$az.internal(_root);
	late final Translations$auth$az auth = Translations$auth$az.internal(_root);
	late final Translations$tabs$az tabs = Translations$tabs$az.internal(_root);
	late final Translations$home$az home = Translations$home$az.internal(_root);
	late final Translations$discover$az discover = Translations$discover$az.internal(_root);
	late final Translations$bookings$az bookings = Translations$bookings$az.internal(_root);
	late final Translations$listing$az listing = Translations$listing$az.internal(_root);
	late final Translations$myListings$az myListings = Translations$myListings$az.internal(_root);
	late final Translations$premium$az premium = Translations$premium$az.internal(_root);
	late final Translations$attribute$az attribute = Translations$attribute$az.internal(_root);
	late final Translations$external$az external = Translations$external$az.internal(_root);
	late final Translations$listingStatus$az listingStatus = Translations$listingStatus$az.internal(_root);
	late final Translations$newListing$az newListing = Translations$newListing$az.internal(_root);
	late final Translations$imagePicker$az imagePicker = Translations$imagePicker$az.internal(_root);
	late final Translations$video$az video = Translations$video$az.internal(_root);
	late final Translations$book$az book = Translations$book$az.internal(_root);
	late final Translations$requests$az requests = Translations$requests$az.internal(_root);
	late final Translations$booking$az booking = Translations$booking$az.internal(_root);
	late final Translations$farms$az farms = Translations$farms$az.internal(_root);
	late final Translations$messages$az messages = Translations$messages$az.internal(_root);
	late final Translations$profile$az profile = Translations$profile$az.internal(_root);
	late final Translations$notifications$az notifications = Translations$notifications$az.internal(_root);
	late final Translations$nav$az nav = Translations$nav$az.internal(_root);
	late final Translations$ai$az ai = Translations$ai$az.internal(_root);
	late final Translations$equipment$az equipment = Translations$equipment$az.internal(_root);
	late final Translations$weather$az weather = Translations$weather$az.internal(_root);
	late final Translations$auction$az auction = Translations$auction$az.internal(_root);
	late final Translations$priceUnitOption$az priceUnitOption = Translations$priceUnitOption$az.internal(_root);
	late final Translations$card$az card = Translations$card$az.internal(_root);
	late final Translations$news$az news = Translations$news$az.internal(_root);
	late final Translations$accountTypes$az accountTypes = Translations$accountTypes$az.internal(_root);
	late final Translations$ownerSetup$az ownerSetup = Translations$ownerSetup$az.internal(_root);
	late final Translations$operatorSetup$az operatorSetup = Translations$operatorSetup$az.internal(_root);
	late final Translations$tractorForm$az tractorForm = Translations$tractorForm$az.internal(_root);
	late final Translations$tractorJob$az tractorJob = Translations$tractorJob$az.internal(_root);
	late final Translations$adminTractor$az adminTractor = Translations$adminTractor$az.internal(_root);
	late final Translations$planning$az planning = Translations$planning$az.internal(_root);
	late final Translations$kiss$az kiss = Translations$kiss$az.internal(_root);
	late final Translations$payMethod$az payMethod = Translations$payMethod$az.internal(_root);
	late final Translations$crew$az crew = Translations$crew$az.internal(_root);
}

// Path: onboarding
class Translations$onboarding$az {
	Translations$onboarding$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Ötür'
	String get skip => 'Ötür';

	/// az: 'Növbəti'
	String get next => 'Növbəti';

	/// az: 'Başlayaq'
	String get getStarted => 'Başlayaq';

	/// az: 'Traktor lazımdır? Çağır.'
	String get s1Title => 'Traktor lazımdır? Çağır.';

	/// az: 'Sabit qiymətə sifariş ver. İlk qəbul edən traktor sahibi gəlir.'
	String get s1Body => 'Sabit qiymətə sifariş ver. İlk qəbul edən traktor sahibi gəlir.';

	/// az: 'Traktorun var? Qazan.'
	String get s2Title => 'Traktorun var? Qazan.';

	/// az: 'Bütün işləri gör, yaxındakını qəbul et. Traktorunu özün sür.'
	String get s2Body => 'Bütün işləri gör, yaxındakını qəbul et. Traktorunu özün sür.';

	/// az: 'Pul qorunur'
	String get s3Title => 'Pul qorunur';

	/// az: 'Kartla ödəyirsən, pul iş bitənə qədər qorunur.'
	String get s3Body => 'Kartla ödəyirsən, pul iş bitənə qədər qorunur.';

	/// az: 'FermachiAI köməkçin'
	String get s4Title => 'FermachiAI köməkçin';

	/// az: 'Təsərrüfatınla bağlı sual ver, öz dilində məsləhət al.'
	String get s4Body => 'Təsərrüfatınla bağlı sual ver, öz dilində məsləhət al.';
}

// Path: tour
class Translations$tour$az {
	Translations$tour$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Gəlin tanış olaq'
	String get welcomeTitle => 'Gəlin tanış olaq';

	/// az: 'Tətbiqi qısaca gəzək. İstənilən vaxt "Ötür" ilə dayandır.'
	String get welcomeBody => 'Tətbiqi qısaca gəzək. İstənilən vaxt "Ötür" ilə dayandır.';

	/// az: 'FermachiAI köməkçisi'
	String get aiTitle => 'FermachiAI köməkçisi';

	/// az: 'Təsərrüfatınızla bağlı soruşun, dərhal cavab alın.'
	String get aiBody => 'Təsərrüfatınızla bağlı soruşun, dərhal cavab alın.';

	/// az: 'Hava və məsləhət'
	String get weatherTitle => 'Hava və məsləhət';

	/// az: 'Yerinizə görə hava proqnozu və sahə işləri üçün məsləhət.'
	String get weatherBody => 'Yerinizə görə hava proqnozu və sahə işləri üçün məsləhət.';

	/// az: 'Hərrac'
	String get auctionsTitle => 'Hərrac';

	/// az: 'Canlı lotlara baxın və təklif verin.'
	String get auctionsBody => 'Canlı lotlara baxın və təklif verin.';

	/// az: 'Axtarış'
	String get searchTitle => 'Axtarış';

	/// az: 'Texnika, xidmət və ya ləvazimatı adı ilə tapın.'
	String get searchBody => 'Texnika, xidmət və ya ləvazimatı adı ilə tapın.';

	/// az: 'Yaxınlıqda'
	String get nearMeTitle => 'Yaxınlıqda';

	/// az: 'Bunu açın, elanlar sizə ən yaxından başlasın.'
	String get nearMeBody => 'Bunu açın, elanlar sizə ən yaxından başlasın.';

	/// az: 'Bölmələr'
	String get shelvesTitle => 'Bölmələr';

	/// az: 'Texnika, xidmətlər və ləvazimat arasında keçin.'
	String get shelvesBody => 'Texnika, xidmətlər və ləvazimat arasında keçin.';

	/// az: 'Elanlar'
	String get cardTitle => 'Elanlar';

	/// az: 'Elana toxunun: təfərrüatlar, qiymət və sifariş.'
	String get cardBody => 'Elana toxunun: təfərrüatlar, qiymət və sifariş.';

	/// az: 'Mesajlar'
	String get messagesTitle => 'Mesajlar';

	/// az: 'Fermer, traktor sahibi və sürücü burada yazışır.'
	String get messagesBody => 'Fermer, traktor sahibi və sürücü burada yazışır.';

	/// az: 'Bildirişlər'
	String get notificationsTitle => 'Bildirişlər';

	/// az: 'Təklif və işlərlə bağlı yeniliklər burada görünür.'
	String get notificationsBody => 'Təklif və işlərlə bağlı yeniliklər burada görünür.';

	/// az: 'Bizə yazın'
	String get whatsappTitle => 'Bizə yazın';

	/// az: 'Sualınız varsa, WhatsApp-da bizə birbaşa yazın.'
	String get whatsappBody => 'Sualınız varsa, WhatsApp-da bizə birbaşa yazın.';

	/// az: '"+" düyməsi'
	String get createTitle => '"+" düyməsi';

	/// az: 'Bütün əməliyyatların menyusu buradan açılır.'
	String get createBody => 'Bütün əməliyyatların menyusu buradan açılır.';

	/// az: 'Sifariş, sorğu, elan'
	String get servicesCreateTitle => 'Sifariş, sorğu, elan';

	/// az: 'Texnika sifariş edin, iş üçün sorğu yerləşdirin və ya öz elanınızı paylaşın.'
	String get servicesCreateBody => 'Texnika sifariş edin, iş üçün sorğu yerləşdirin və ya öz elanınızı paylaşın.';

	/// az: 'Digər xidmətlər'
	String get servicesMoreTitle => 'Digər xidmətlər';

	/// az: 'Hərrac, hava, FermachiAI, sahələriniz, texnikanız və dəstək.'
	String get servicesMoreBody => 'Hərrac, hava, FermachiAI, sahələriniz, texnikanız və dəstək.';

	/// az: 'Elanlarım'
	String get listingsTitle => 'Elanlarım';

	/// az: 'Öz elanlarınız burada. Yenisini bu düymə ilə əlavə edin.'
	String get listingsBody => 'Öz elanlarınız burada. Yenisini bu düymə ilə əlavə edin.';

	/// az: 'Yaxınlıqdakı sorğular'
	String get requestsTitle => 'Yaxınlıqdakı sorğular';

	/// az: 'Ətrafdakı açıq işləri görün və özünüzə götürün.'
	String get requestsBody => 'Ətrafdakı açıq işləri görün və özünüzə götürün.';

	/// az: 'İşlərim'
	String get ordersTitle => 'İşlərim';

	/// az: 'Bütün işlərin burada. Sənin növbən olanlar yuxarıdadır.'
	String get ordersBody => 'Bütün işlərin burada. Sənin növbən olanlar yuxarıdadır.';

	/// az: 'Dil'
	String get languageTitle => 'Dil';

	/// az: 'Tətbiqin dilini istənilən vaxt dəyiş: Azərbaycan, İngilis, Rus.'
	String get languageBody => 'Tətbiqin dilini istənilən vaxt dəyiş: Azərbaycan, İngilis, Rus.';

	/// az: 'Hesabınız'
	String get profileLinksTitle => 'Hesabınız';

	/// az: 'Sahələr, texnika, ödənişlər və bildiriş ayarları.'
	String get profileLinksBody => 'Sahələr, texnika, ödənişlər və bildiriş ayarları.';

	/// az: 'Dəstək'
	String get supportTitle => 'Dəstək';

	/// az: 'Suala görə bizə yazın. Bu turu da buradan yenidən baxa bilərsiniz.'
	String get supportBody => 'Suala görə bizə yazın. Bu turu da buradan yenidən baxa bilərsiniz.';

	/// az: 'Hazırdır'
	String get doneTitle => 'Hazırdır';

	/// az: 'Hamısı budur. Turu istənilən vaxt Profildən yenidən başlada bilərsən.'
	String get doneBody => 'Hamısı budur. Turu istənilən vaxt Profildən yenidən başlada bilərsən.';

	/// az: 'Başlayaq'
	String get welcomeStart => 'Başlayaq';

	/// az: 'Növbəti'
	String get next => 'Növbəti';

	/// az: 'Ötür'
	String get skip => 'Ötür';

	/// az: 'Bitir'
	String get done => 'Bitir';

	/// az: 'Tətbiq turunu yenidən göstər'
	String get replay => 'Tətbiq turunu yenidən göstər';

	/// az: 'İlk açılış təqdimatına bax'
	String get demoReplay => 'İlk açılış təqdimatına bax';

	/// az: 'Qeydiyyata bax'
	String get demoSeeSignup => 'Qeydiyyata bax';

	/// az: 'Qeydiyyat'
	String get demoSignupTitle => 'Qeydiyyat';

	/// az: 'Yeni istifadəçi belə qeydiyyatdan keçir. Bu yalnız nümayişdir.'
	String get demoSignupNote => 'Yeni istifadəçi belə qeydiyyatdan keçir. Bu yalnız nümayişdir.';

	/// az: 'Bağla'
	String get demoClose => 'Bağla';

	/// az: 'Aqrar xəbərlər'
	String get newsTitle => 'Aqrar xəbərlər';

	/// az: 'Nazirlik və sektor xəbərləri, hər gün yenilənir.'
	String get newsBody => 'Nazirlik və sektor xəbərləri, hər gün yenilənir.';

	/// az: 'Əsas'
	String get homeTitle => 'Əsas';

	/// az: 'Növbəti addımın həmişə buradadır.'
	String get homeBody => 'Növbəti addımın həmişə buradadır.';
}

// Path: listingModeration
class Translations$listingModeration$az {
	Translations$listingModeration$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Gözləyir'
	String get pending => 'Gözləyir';

	/// az: 'Təsdiqləndi'
	String get approved => 'Təsdiqləndi';

	/// az: 'Rədd edildi'
	String get rejected => 'Rədd edildi';
}

// Path: admin
class Translations$admin$az {
	Translations$admin$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Admin paneli'
	String get title => 'Admin paneli';

	/// az: 'Admin paneli'
	String get panel => 'Admin paneli';

	/// az: 'Təsdiqlər'
	String get moderation => 'Təsdiqlər';

	/// az: 'Təsdiq gözləyən elanlar'
	String get pendingListings => 'Təsdiq gözləyən elanlar';

	/// az: '{count} elan gözləyir'
	String pendingCount({required Object count}) => '${count} elan gözləyir';

	/// az: 'Ümumi baxış'
	String get overview => 'Ümumi baxış';

	/// az: 'İstifadəçilər'
	String get users => 'İstifadəçilər';

	/// az: 'Elanlar'
	String get listingsTotal => 'Elanlar';

	/// az: 'Sifarişlər'
	String get bookings => 'Sifarişlər';

	/// az: 'Dayandırılmış'
	String get suspended => 'Dayandırılmış';

	/// az: 'Gəlir'
	String get revenue => 'Gəlir';

	/// az: 'Gözləmədə'
	String get inEscrow => 'Gözləmədə';

	/// az: 'Təsdiqlə'
	String get approve => 'Təsdiqlə';

	/// az: 'Rədd et'
	String get reject => 'Rədd et';

	/// az: 'Hər şey təmizdir'
	String get queueEmptyTitle => 'Hər şey təmizdir';

	/// az: 'Təsdiq gözləyən elan yoxdur.'
	String get queueEmptyBody => 'Təsdiq gözləyən elan yoxdur.';

	/// az: 'Elanı rədd et'
	String get rejectTitle => 'Elanı rədd et';

	/// az: 'Səbəb (istəyə bağlı)'
	String get rejectReason => 'Səbəb (istəyə bağlı)';

	/// az: 'Satıcıya səbəbi izah et'
	String get rejectReasonPlaceholder => 'Satıcıya səbəbi izah et';

	/// az: 'Satıcı: {name}'
	String byProvider({required Object name}) => 'Satıcı: ${name}';

	/// az: 'Dəstək'
	String get support => 'Dəstək';

	/// az: '{count} açıq müraciət'
	String supportOpenCount({required Object count}) => '${count} açıq müraciət';

	/// az: 'İstifadəçi yazışmaları'
	String get conversations => 'İstifadəçi yazışmaları';

	/// az: 'Təhlükəsizlik üçün yazışmalara bax (yalnız oxu)'
	String get conversationsSub => 'Təhlükəsizlik üçün yazışmalara bax (yalnız oxu)';

	/// az: 'Hələ yazışma yoxdur'
	String get conversationsEmpty => 'Hələ yazışma yoxdur';

	/// az: 'Müraciət yoxdur'
	String get supportEmptyTitle => 'Müraciət yoxdur';

	/// az: 'Açıq dəstək müraciəti yoxdur.'
	String get supportEmptyBody => 'Açıq dəstək müraciəti yoxdur.';

	/// az: 'Dəstək'
	String get supportThreadTitle => 'Dəstək';

	/// az: 'Həll edildi'
	String get resolve => 'Həll edildi';

	/// az: 'Bu müraciət bağlanıb.'
	String get supportResolvedNote => 'Bu müraciət bağlanıb.';

	/// az: 'İstifadəçi qiyməti'
	String get ratingLabel => 'İstifadəçi qiyməti';

	/// az: 'Gözləyən'
	String get filterPending => 'Gözləyən';

	/// az: 'Təsdiqlənmiş'
	String get filterApproved => 'Təsdiqlənmiş';

	/// az: 'Rədd edilmiş'
	String get filterRejected => 'Rədd edilmiş';

	/// az: 'Təfərrüatlar'
	String get details => 'Təfərrüatlar';

	/// az: 'Satıcı'
	String get seller => 'Satıcı';

	/// az: 'Şəkillər'
	String get photos => 'Şəkillər';

	/// az: 'Silmək üçün şəklə toxun'
	String get photosHint => 'Silmək üçün şəklə toxun';

	/// az: 'Silinəcək'
	String get removed => 'Silinəcək';

	/// az: 'Mesaj (istəyə bağlı)'
	String get message => 'Mesaj (istəyə bağlı)';

	/// az: 'Satıcıya qeyd əlavə et'
	String get messagePlaceholder => 'Satıcıya qeyd əlavə et';

	/// az: 'Şəkillərin silinmə səbəbi'
	String get photosReason => 'Şəkillərin silinmə səbəbi';

	/// az: 'Bu şəkilləri niyə silirsiniz? Satıcı bunu görəcək.'
	String get photosReasonPlaceholder => 'Bu şəkilləri niyə silirsiniz? Satıcı bunu görəcək.';

	/// az: 'Şəkilləri silmək üçün səbəb yazın.'
	String get needPhotosReason => 'Şəkilləri silmək üçün səbəb yazın.';

	/// az: 'Rədd səbəbini yazın. Satıcı bunu bildiriş kimi görəcək.'
	String get needRejectMessage => 'Rədd səbəbini yazın. Satıcı bunu bildiriş kimi görəcək.';

	late final Translations$admin$tabs$az tabs = Translations$admin$tabs$az.internal(_root);
	late final Translations$admin$inbox$az inbox = Translations$admin$inbox$az.internal(_root);
	Map<String, String> get attentionBooking => {
		'payment_failed': 'Ödəniş alınmadı',
		'overdue_start': 'Ödənilib, başlanmayıb',
		'unfunded_past_start': 'Vaxtı keçib, ödənilməyib',
		'awaiting_confirmation': 'Alıcı təsdiqləmir',
		'stale': 'Uzun müddət açıqdır',
		'tractor_no_operator': 'Operator yoxdur',
		'tractor_unfunded': 'Ödənilməyib',
		'tractor_no_offers': 'Təklif yoxdur',
		'bank_transfer_pending': 'Köçürmə yoxlanılmalıdır',
	};
	Map<String, String> get attentionAuction => {
		'payment_overdue_soon': 'Ödəniş vaxtı bitir',
		'stuck_draft': 'Başlamayıb',
		'relist_candidate': 'Yenidən çıxarıla bilər',
		'sale_unpublished': 'Hərrac dərc olunmayıb',
	};
	Map<String, String> get action => {
		'listing_approved': 'Elan təsdiqləndi',
		'listing_rejected': 'Elan rədd edildi',
		'listing_auction_runs_set': 'Hərrac cəhdləri dəyişdi',
		'listing_created': 'Elan yerləşdirildi',
		'listing_edited': 'Elan düzəldildi',
		'auction_cancelled': 'Hərrac ləğv edildi',
		'auction_event_created': 'Hərrac yaradıldı',
		'auction_event_updated': 'Hərrac dəyişdirildi',
		'auction_event_published': 'Hərrac dərc edildi',
		'user_suspended': 'İstifadəçi dayandırıldı',
		'user_reactivated': 'İstifadəçi bərpa edildi',
		'user_restored': 'Hesab geri qaytarıldı',
		'support_replied': 'Dəstəyə cavab verildi',
		'support_resolved': 'Müraciət həll edildi',
		'conversation_replied': 'Fermachi adından cavab',
		'banner_created': 'Banner əlavə edildi',
		'banner_updated': 'Banner dəyişdirildi',
		'banner_deleted': 'Banner silindi',
		'legal_updated': 'Hüquqi sənəd yeniləndi',
		'settings_contact_updated': 'Əlaqə məlumatı yeniləndi',
		'user_owner_approved': 'Traktor sahibi təsdiqləndi',
		'user_owner_rejected': 'Traktor sahibi rədd edildi',
		'user_operator_approved': 'Operator təsdiqləndi',
		'user_operator_rejected': 'Operator rədd edildi',
		'tractor_service_updated': 'Traktor qiyməti dəyişdi',
		'settings_tractor_updated': 'Yanacaq qiyməti dəyişdi',
		'user_document_viewed': 'Sənədə baxıldı',
		'user_updated': 'İstifadəçi düzəldildi',
		'equipment_approved': 'Traktor təsdiqləndi',
		'equipment_rejected': 'Traktor rədd edildi',
		'equipment_updated': 'Traktor düzəldildi',
		'booking_status_changed': 'Sifarişin statusu dəyişdi',
		'payment_received': 'Ödəniş alındı',
	};
	Map<String, String> get field => {
		'title': 'ad',
		'description': 'təsvir',
		'location': 'yer',
		'starts_at': 'açılış',
		'ends_at': 'bağlanma',
		'lot_interval_seconds': 'fasilə',
		'inspection_note': 'baxış qeydi',
		'photo_url': 'şəkil',
		'photos': 'şəkillər',
		'price': 'qiymət',
		'lot_grade': 'vəziyyət',
		'is_active': 'aktivlik',
		'image_url': 'şəkil',
		'link_url': 'keçid',
		'sort_order': 'sıra',
		'show_title': 'başlıq',
		'phone': 'telefon',
		'email': 'e-poçt',
		'whatsapp': 'WhatsApp',
		'address': 'ünvan',
		'socials': 'sosial şəbəkələr',
		'bank_name': 'bank',
		'bank_iban': 'IBAN',
		'bank_recipient': 'alıcı',
		'bank_voen': 'VÖEN',
	};
	late final Translations$admin$history$az history = Translations$admin$history$az.internal(_root);
	late final Translations$admin$activity$az activity = Translations$admin$activity$az.internal(_root);
	late final Translations$admin$lookup$az lookup = Translations$admin$lookup$az.internal(_root);
	late final Translations$admin$user$az user = Translations$admin$user$az.internal(_root);
	late final Translations$admin$booking$az booking = Translations$admin$booking$az.internal(_root);

	/// az: 'Təsdiqlə və növbəti'
	String get approveNext => 'Təsdiqlə və növbəti';

	/// az: 'Rədd et və növbəti'
	String get rejectNext => 'Rədd et və növbəti';

	/// az: '{n} / {total}'
	String position({required Object n, required Object total}) => '${n} / ${total}';

	/// az: '{ago} göndərilib'
	String submitted({required Object ago}) => '${ago} göndərilib';

	/// az: 'Elan adı və ya satıcı'
	String get searchListings => 'Elan adı və ya satıcı';

	late final Translations$admin$supportFilter$az supportFilter = Translations$admin$supportFilter$az.internal(_root);

	/// az: 'Ad, telefon və ya e-poçt'
	String get searchSupport => 'Ad, telefon və ya e-poçt';

	List<String> get quickReplies => [
		'Salam! Necə kömək edə bilərəm?',
		'Təşəkkürlər, yoxlayırıq.',
		'Zəhmət olmasa sifariş kodunu göndərin.',
		'Bir az gözləyin, tezliklə cavab verəcəyik.',
		'Məsələ həll olundu. Başqa sualınız var?',
	];
	late final Translations$admin$more$az more = Translations$admin$more$az.internal(_root);
	late final Translations$admin$contact$az contact = Translations$admin$contact$az.internal(_root);
}

// Path: support
class Translations$support$az {
	Translations$support$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Dəstək'
	String get title => 'Dəstək';

	/// az: 'Mesaj yazın…'
	String get inputPlaceholder => 'Mesaj yazın…';

	/// az: 'Sualınızı yazın, komandamız cavab verəcək.'
	String get emptyHint => 'Sualınızı yazın, komandamız cavab verəcək.';

	/// az: 'Suallar'
	String get faqTab => 'Suallar';

	/// az: 'Canlı söhbət'
	String get chatTab => 'Canlı söhbət';

	/// az: 'Bizimlə əlaqə'
	String get contactTitle => 'Bizimlə əlaqə';

	/// az: 'Cavab tapmadın? Bizə yaz'
	String get askUs => 'Cavab tapmadın? Bizə yaz';

	/// az: 'Komandamız canlı söhbətdə cavab verir'
	String get askUsHint => 'Komandamız canlı söhbətdə cavab verir';

	/// az: 'Bu dəstək sessiyası bağlandı'
	String get rateTitle => 'Bu dəstək sessiyası bağlandı';

	/// az: 'Sessiyanı qiymətləndirin, istəsəniz rəy yazın.'
	String get rateSubtitle => 'Sessiyanı qiymətləndirin, istəsəniz rəy yazın.';

	/// az: 'Rəyiniz (istəyə bağlı)'
	String get rateFeedbackPlaceholder => 'Rəyiniz (istəyə bağlı)';

	/// az: 'Göndər'
	String get rateSubmit => 'Göndər';

	/// az: 'Sonra'
	String get rateLater => 'Sonra';

	/// az: 'Təşəkkürlər! Rəyiniz qeydə alındı.'
	String get rateThanks => 'Təşəkkürlər! Rəyiniz qeydə alındı.';

	/// az: 'Bu dəstək sessiyası bağlandı.'
	String get resolvedBanner => 'Bu dəstək sessiyası bağlandı.';

	/// az: 'Sifariş necə verilir?'
	String get faq1q => 'Sifariş necə verilir?';

	/// az: 'Əsas səhifədə '+' düyməsinə bas, 'Sifariş ver' seç. Elanı seç, təsərrüfatını və vaxtı göstər, təsdiqlə. Üç addımdır.'
	String get faq1a => 'Əsas səhifədə \'+\' düyməsinə bas, \'Sifariş ver\' seç. Elanı seç, təsərrüfatını və vaxtı göstər, təsdiqlə. Üç addımdır.';

	/// az: 'Ödəniş necə işləyir?'
	String get faq2q => 'Ödəniş necə işləyir?';

	/// az: 'Qiymət razılaşandan sonra ödəniş tutulur, amma qorumada saxlanılır. Satıcıya yalnız hər iki tərəf işin bitdiyini təsdiqləyəndə keçir. İş baş tutmasa, pul geri qayıdır.'
	String get faq2a => 'Qiymət razılaşandan sonra ödəniş tutulur, amma qorumada saxlanılır. Satıcıya yalnız hər iki tərəf işin bitdiyini təsdiqləyəndə keçir. İş baş tutmasa, pul geri qayıdır.';

	/// az: 'Komissiya nə qədərdir?'
	String get faq3q => 'Komissiya nə qədərdir?';

	/// az: 'Alıcı heç bir komissiya ödəmir. Satıcıdan tamamlanan satışdan 20% tutulur. Qoşulmaq, elan yerləşdirmək, sorğu göndərmək və yazışmaq pulsuzdur.'
	String get faq3a => 'Alıcı heç bir komissiya ödəmir. Satıcıdan tamamlanan satışdan 20% tutulur. Qoşulmaq, elan yerləşdirmək, sorğu göndərmək və yazışmaq pulsuzdur.';

	/// az: 'Elanı necə yerləşdirim?'
	String get faq4q => 'Elanı necə yerləşdirim?';

	/// az: ''+' düyməsindən 'Elan yerləşdir' seç. Növü seç, şəkil və ad əlavə et, qiyməti yaz, təsdiqlə. Elan yoxlamadan sonra dərc olunur.'
	String get faq4a => '\'+\' düyməsindən \'Elan yerləşdir\' seç. Növü seç, şəkil və ad əlavə et, qiyməti yaz, təsdiqlə. Elan yoxlamadan sonra dərc olunur.';

	/// az: 'Açıq sorğu nədir?'
	String get faq5q => 'Açıq sorğu nədir?';

	/// az: 'Konkret elan seçmək istəmirsənsə, işi təsvir et: nə lazımdır, harada, nə vaxt. Uyğun texnikası olan təchizatçılara bildiriş gedir və onlar təklif göndərir.'
	String get faq5a => 'Konkret elan seçmək istəmirsənsə, işi təsvir et: nə lazımdır, harada, nə vaxt. Uyğun texnikası olan təchizatçılara bildiriş gedir və onlar təklif göndərir.';

	/// az: 'Qiyməti kim müəyyən edir?'
	String get faq6q => 'Qiyməti kim müəyyən edir?';

	/// az: 'Tərəflər özləri. Satıcı təklif edir, sən qəbul edirsən və ya öz qiymətini yazırsan. Razılaşana qədər iş başlamır.'
	String get faq6a => 'Tərəflər özləri. Satıcı təklif edir, sən qəbul edirsən və ya öz qiymətini yazırsan. Razılaşana qədər iş başlamır.';
}

// Path: common
class Translations$common$az {
	Translations$common$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hamısı'
	String get all => 'Hamısı';

	/// az: 'Yenidən cəhd et'
	String get tryAgain => 'Yenidən cəhd et';

	/// az: 'Nəsə səhv getdi'
	String get somethingWentWrong => 'Nəsə səhv getdi';

	/// az: 'Ləğv et'
	String get cancel => 'Ləğv et';

	/// az: 'Sil'
	String get delete => 'Sil';

	/// az: 'Yadda saxla'
	String get save => 'Yadda saxla';

	/// az: 'Hamısına bax'
	String get seeAll => 'Hamısına bax';

	/// az: 'Geri'
	String get back => 'Geri';

	/// az: 'Davam et'
	String get kContinue => 'Davam et';

	/// az: '(istəyə bağlı)'
	String get optional => '(istəyə bağlı)';

	/// az: 'Tələb olunur'
	String get required => 'Tələb olunur';

	/// az: 'Xəta'
	String get error => 'Xəta';

	/// az: 'Alınmadı'
	String get failed => 'Alınmadı';

	/// az: 'Tapılmadı'
	String get notFound => 'Tapılmadı';

	/// az: 'km'
	String get km => 'km';

	/// az: 'ha'
	String get ha => 'ha';

	/// az: 'Məkan'
	String get location => 'Məkan';

	/// az: 'Oldu'
	String get ok => 'Oldu';

	/// az: 'Paylaş'
	String get share => 'Paylaş';

	/// az: 'Şifrəni göstər'
	String get showPassword => 'Şifrəni göstər';

	/// az: 'Şifrəni gizlət'
	String get hidePassword => 'Şifrəni gizlət';

	/// az: 'Bağla'
	String get close => 'Bağla';

	/// az: 'Sil'
	String get remove => 'Sil';

	/// az: 'Qiymət: {n}'
	String stars({required Object n}) => 'Qiymət: ${n}';

	/// az: 'Bağlantı yoxdur. İnterneti yoxlayıb yenidən cəhd edin.'
	String get networkError => 'Bağlantı yoxdur. İnterneti yoxlayıb yenidən cəhd edin.';

	/// az: 'Nəsə alınmadı. Bir az sonra yenidən cəhd edin.'
	String get serverError => 'Nəsə alınmadı. Bir az sonra yenidən cəhd edin.';
}

// Path: brand
class Translations$brand$az {
	Translations$brand$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Fermer bazarı'
	String get tagline => 'Fermer bazarı';
}

// Path: legal
class Translations$legal$az {
	Translations$legal$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Məxfilik siyasəti'
	String get privacy => 'Məxfilik siyasəti';

	/// az: 'İstifadə şərtləri'
	String get terms => 'İstifadə şərtləri';

	/// az: 'Davam etməklə'
	String get agreePrefix => 'Davam etməklə';

	/// az: 'və'
	String get agreeAnd => 'və';

	/// az: ' ilə razılaşırsınız.'
	String get agreeSuffix => ' ilə razılaşırsınız.';

	/// az: ''
	String get acceptPrefix => '';

	/// az: ' ilə razıyam.'
	String get acceptSuffix => ' ilə razıyam.';

	/// az: 'Davam etmək üçün şərtləri qəbul edin.'
	String get mustAccept => 'Davam etmək üçün şərtləri qəbul edin.';
}

// Path: map
class Translations$map$az {
	Translations$map$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Bitir'
	String get finish => 'Bitir';

	/// az: 'Təmizlə'
	String get clear => 'Təmizlə';

	/// az: 'Geri al'
	String get undo => 'Geri al';

	/// az: 'Sahənin künclərini əlavə etmək üçün toxunun'
	String get tapToDraw => 'Sahənin künclərini əlavə etmək üçün toxunun';

	/// az: 'Məkanı seçmək üçün xəritəyə toxunun'
	String get tapToDrop => 'Məkanı seçmək üçün xəritəyə toxunun';

	/// az: 'Yer axtar…'
	String get search => 'Yer axtar…';

	/// az: 'Təsərrüfatınızı çəkin'
	String get drawYourFarm => 'Təsərrüfatınızı çəkin';

	/// az: 'Sahənin künclərinə toxunaraq sərhədi çəkin. Sahə avtomatik hesablanır.'
	String get drawHint => 'Sahənin künclərinə toxunaraq sərhədi çəkin. Sahə avtomatik hesablanır.';

	/// az: 'Məkanı seçin'
	String get pickLocation => 'Məkanı seçin';

	/// az: 'Sorğunuzun yerini seçmək üçün xəritəyə toxunun.'
	String get pickLocationHint => 'Sorğunuzun yerini seçmək üçün xəritəyə toxunun.';

	/// az: 'Sərhəd'
	String get boundary => 'Sərhəd';

	/// az: 'Məkan seçildi'
	String get locationSelected => 'Məkan seçildi';

	/// az: 'Sərhəd çəkilməyib'
	String get noBoundary => 'Sərhəd çəkilməyib';

	/// az: 'Yaxınlaşdır'
	String get zoomIn => 'Yaxınlaşdır';

	/// az: 'Uzaqlaşdır'
	String get zoomOut => 'Uzaqlaşdır';
}

// Path: auth
class Translations$auth$az {
	Translations$auth$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Fermerlər traktor çağırır, traktor sahibləri iş tapır.'
	String get intro => 'Fermerlər traktor çağırır, traktor sahibləri iş tapır.';

	/// az: 'Daxil ol'
	String get signIn => 'Daxil ol';

	/// az: 'Şifrə'
	String get password => 'Şifrə';

	/// az: 'Nömrənizi və şifrənizi daxil edin.'
	String get enterCredentials => 'Nömrənizi və şifrənizi daxil edin.';

	/// az: 'Daxil olmaq mümkün olmadı. Bağlantınızı yoxlayın.'
	String get couldNotSignIn => 'Daxil olmaq mümkün olmadı. Bağlantınızı yoxlayın.';

	/// az: 'Burada yenisiniz?'
	String get newHere => 'Burada yenisiniz?';

	/// az: 'Hesab yaradın'
	String get createAccount => 'Hesab yaradın';

	/// az: 'Şifrəni unutmusunuz?'
	String get forgotPassword => 'Şifrəni unutmusunuz?';

	/// az: 'Demo hesablar – şifrə “password”'
	String get demoAccounts => 'Demo hesablar – şifrə “password”';

	/// az: 'API: cihazınız üçün EXPO_PUBLIC_API_BASE_URL təyin edin.'
	String get apiHint => 'API: cihazınız üçün EXPO_PUBLIC_API_BASE_URL təyin edin.';

	/// az: 'İstifadəçi'
	String get roleMember => 'İstifadəçi';

	/// az: 'Üzv · satıcı'
	String get roleSeller => 'Üzv · satıcı';

	/// az: 'Üzv · alıcı'
	String get roleBuyer => 'Üzv · alıcı';

	/// az: 'Ölkə'
	String get countryLabel => 'Ölkə';

	/// az: 'Nə yetişdirirsiniz?'
	String get sectorsTitle => 'Nə yetişdirirsiniz?';

	/// az: 'Uyğun olanların hamısını seçin'
	String get sectorsHint => 'Uyğun olanların hamısını seçin';

	/// az: 'Siz kimsiniz?'
	String get roleTitle => 'Siz kimsiniz?';

	/// az: 'Bir və ya bir neçəsini seçin'
	String get roleHint => 'Bir və ya bir neçəsini seçin';

	/// az: 'Fermer'
	String get roleFarmer => 'Fermer';

	/// az: 'Torpaq becərirəm, məhsul yetişdirirəm'
	String get roleFarmerDesc => 'Torpaq becərirəm, məhsul yetişdirirəm';

	/// az: 'Təchizatçı'
	String get roleSupplier => 'Təchizatçı';

	/// az: 'Məhsul, gübrə və ya ləvazimat satıram'
	String get roleSupplierDesc => 'Məhsul, gübrə və ya ləvazimat satıram';

	/// az: 'Ən azı birini seçin'
	String get rolePickOne => 'Ən azı birini seçin';

	/// az: 'Satıcı məlumatları'
	String get sellerTitle => 'Satıcı məlumatları';

	/// az: 'Alıcılar sizi tanısın'
	String get sellerHint => 'Alıcılar sizi tanısın';

	/// az: 'Ad / şirkət adı'
	String get businessName => 'Ad / şirkət adı';

	/// az: 'VÖEN'
	String get voen => 'VÖEN';

	/// az: '10 rəqəm. Satışa başlamazdan əvvəl lazımdır, indi boş buraxa bilərsiniz.'
	String get voenHint => '10 rəqəm. Satışa başlamazdan əvvəl lazımdır, indi boş buraxa bilərsiniz.';

	/// az: 'Məhsul satmaq üçün VÖEN lazımdır.'
	String get voenNeededToSell => 'Məhsul satmaq üçün VÖEN lazımdır.';

	/// az: 'Nə satırsınız?'
	String get productTypes => 'Nə satırsınız?';

	/// az: 'Təsərrüfatınız haradadır?'
	String get locationTitle => 'Təsərrüfatınız haradadır?';

	/// az: 'Sizi tapdıq. Lazım olsa, nişanı sürüşdürün.'
	String get locationHint => 'Sizi tapdıq. Lazım olsa, nişanı sürüşdürün.';

	/// az: 'Yeriniz müəyyən edilir…'
	String get locating => 'Yeriniz müəyyən edilir…';

	/// az: '{name} təsərrüfatı'
	String farmNameAuto({required Object name}) => '${name} təsərrüfatı';

	/// az: 'Traktor sürürəm'
	String get roleOperator => 'Traktor sürürəm';

	/// az: 'Admin'
	String get roleAdmin => 'Admin';

	/// az: 'Hesabınızı yaradın'
	String get createYourAccount => 'Hesabınızı yaradın';

	/// az: 'Traktor çağırmaq və ya traktorunuzla iş tapmaq üçün bir hesab.'
	String get registerIntro => 'Traktor çağırmaq və ya traktorunuzla iş tapmaq üçün bir hesab.';

	/// az: 'Ad və soyad'
	String get fullName => 'Ad və soyad';

	/// az: 'Ad'
	String get firstName => 'Ad';

	/// az: 'Soyad'
	String get lastName => 'Soyad';

	/// az: 'Aysel'
	String get firstNamePlaceholder => 'Aysel';

	/// az: 'Məmmədova'
	String get lastNamePlaceholder => 'Məmmədova';

	/// az: 'Şəxsiyyət vəsiqəsində olduğu kimi yazın.'
	String get nameHint => 'Şəxsiyyət vəsiqəsində olduğu kimi yazın.';

	/// az: 'Telefon'
	String get phone => 'Telefon';

	/// az: 'Nömrənizə təsdiq kodu göndərəcəyik.'
	String get phoneHint => 'Nömrənizə təsdiq kodu göndərəcəyik.';

	/// az: 'Ölkə seçin'
	String get phoneCountry => 'Ölkə seçin';

	/// az: 'Ölkə axtar…'
	String get phoneSearch => 'Ölkə axtar…';

	/// az: 'Profil şəkli'
	String get photoTitle => 'Profil şəkli';

	/// az: 'İstəyə bağlı. Sizi tanınan edir.'
	String get photoHint => 'İstəyə bağlı. Sizi tanınan edir.';

	/// az: 'Şifrəni təsdiqləyin'
	String get confirmPassword => 'Şifrəni təsdiqləyin';

	/// az: 'Ən azı 8 simvol'
	String get minPassword => 'Ən azı 8 simvol';

	/// az: 'Şifrələr uyğun gəlmir'
	String get passwordsDontMatch => 'Şifrələr uyğun gəlmir';

	/// az: 'Qeydiyyat mümkün olmadı.'
	String get couldNotRegister => 'Qeydiyyat mümkün olmadı.';

	/// az: 'Artıq hesabınız var?'
	String get alreadyHaveAccount => 'Artıq hesabınız var?';

	/// az: 'Nömrənizi təsdiqləyin'
	String get otpTitle => 'Nömrənizi təsdiqləyin';

	/// az: 'Kodu {phone} nömrəsinə göndərdik.'
	String otpSentTo({required Object phone}) => 'Kodu ${phone} nömrəsinə göndərdik.';

	/// az: 'Təsdiqlə'
	String get otpConfirm => 'Təsdiqlə';

	/// az: 'Kodu yenidən göndər'
	String get otpResend => 'Kodu yenidən göndər';

	/// az: 'Yeni kod {seconds} saniyə sonra'
	String otpResendIn({required Object seconds}) => 'Yeni kod ${seconds} saniyə sonra';

	/// az: 'Kod yanlışdır.'
	String get otpInvalid => 'Kod yanlışdır.';

	/// az: 'Nömrəni dəyişdirin'
	String get otpWrongNumber => 'Nömrəni dəyişdirin';

	/// az: 'Şifrəni bərpa edin'
	String get resetTitle => 'Şifrəni bərpa edin';

	/// az: 'Nömrənizi daxil edin, kod göndərək.'
	String get resetIntro => 'Nömrənizi daxil edin, kod göndərək.';

	/// az: 'Yeni şifrə'
	String get resetNewPassword => 'Yeni şifrə';

	/// az: 'Şifrəni yenilə'
	String get resetSubmit => 'Şifrəni yenilə';

	/// az: 'Şifrəniz yeniləndi. Daxil ola bilərsiniz.'
	String get resetDone => 'Şifrəniz yeniləndi. Daxil ola bilərsiniz.';

	/// az: 'E-poçt (istəyə bağlı)'
	String get emailOptional => 'E-poçt (istəyə bağlı)';

	/// az: 'Bildirişlər üçün. Tələb olunmur.'
	String get emailOptionalHint => 'Bildirişlər üçün. Tələb olunmur.';

	/// az: 'Traktorum var'
	String get roleOwner => 'Traktorum var';

	/// az: 'Öz traktorumla iş görürəm, sürücüm də ola bilər'
	String get roleOwnerDesc => 'Öz traktorumla iş görürəm, sürücüm də ola bilər';

	/// az: 'Traktorum yoxdur, başqalarının traktorunu sürürəm'
	String get roleOperatorDesc => 'Traktorum yoxdur, başqalarının traktorunu sürürəm';
}

// Path: tabs
class Translations$tabs$az {
	Translations$tabs$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Əsas'
	String get home => 'Əsas';

	/// az: 'Bazar'
	String get discover => 'Bazar';

	/// az: 'İşlərim'
	String get jobs => 'İşlərim';

	/// az: 'Sifarişlərim'
	String get orders => 'Sifarişlərim';

	/// az: 'Elanlarım'
	String get listings => 'Elanlarım';

	/// az: 'Mesajlar'
	String get messages => 'Mesajlar';

	/// az: 'Profil'
	String get profile => 'Profil';

	/// az: 'Təsərrüfatlarım'
	String get farms => 'Təsərrüfatlarım';

	/// az: 'Yarat'
	String get create => 'Yarat';
}

// Path: home
class Translations$home$az {
	Translations$home$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Sizin fermer bazarınız.'
	String get subtitle => 'Sizin fermer bazarınız.';

	/// az: 'Sabahınız xeyir'
	String get goodMorning => 'Sabahınız xeyir';

	/// az: 'Günortanız xeyir'
	String get goodAfternoon => 'Günortanız xeyir';

	/// az: 'Axşamınız xeyir'
	String get goodEvening => 'Axşamınız xeyir';

	/// az: 'dostum'
	String get there => 'dostum';

	/// az: 'Xidmətlər'
	String get services => 'Xidmətlər';

	/// az: 'Texnika icarəsi'
	String get rentMachinery => 'Texnika icarəsi';

	/// az: 'Sahə xidmətləri'
	String get fieldServices => 'Sahə xidmətləri';

	/// az: 'Məhsul və ləvazimat'
	String get buySupplies => 'Məhsul və ləvazimat';

	/// az: 'Sat və qazan'
	String get sellAndEarn => 'Sat və qazan';

	/// az: 'Aktiv sifarişlər'
	String get activeOrders => 'Aktiv sifarişlər';

	/// az: 'Davam edən işlərinə bax'
	String get ordersHint => 'Davam edən işlərinə bax';

	/// az: 'Hələ aktiv sifariş yoxdur'
	String get noActiveOrders => 'Hələ aktiv sifariş yoxdur';

	/// az: 'Sifariş ver'
	String get placeAnOrder => 'Sifariş ver';

	/// az: 'Açıq sorğu göndər'
	String get postRequest => 'Açıq sorğu göndər';

	/// az: 'Elan yerləşdir'
	String get postListing => 'Elan yerləşdir';

	/// az: 'Yaxınlıqdakı sorğular'
	String get nearbyRequests => 'Yaxınlıqdakı sorğular';

	/// az: 'Yaxınlıqdakı açıq sorğulara baxın və iş götürün'
	String get nearbyRequestsHint => 'Yaxınlıqdakı açıq sorğulara baxın və iş götürün';

	/// az: 'Torpaq hazırdır. Traktor gəlsin.'
	String get heroTitle => 'Torpaq hazırdır. Traktor gəlsin.';

	/// az: 'Yeni elanlar'
	String get newListings => 'Yeni elanlar';

	/// az: 'Sorğu'
	String get tileRequest => 'Sorğu';

	/// az: 'Mövsümün işləri'
	String get seasonTitle => 'Mövsümün işləri';

	/// az: 'Sənin sifarişin'
	String get yourOrder => 'Sənin sifarişin';

	/// az: 'orta {price} ₼/ha'
	String avgPerHa({required Object price}) => 'orta ${price} ₼/ha';

	/// az: 'Hamısı ({n})'
	String allN({required Object n}) => 'Hamısı (${n})';

	/// az: '(one) {{n} təklif gəlib. Birini seç.} (other) {{n} təklif gəlib. Birini seç.}'
	String offersIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} təklif gəlib. Birini seç.',
		other: '${n} təklif gəlib. Birini seç.',
	);
}

// Path: discover
class Translations$discover$az {
	Translations$discover$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Yeriniz tapılmadı. Telefonda məkan icazəsini yoxlayın.'
	String get locationUnavailable => 'Yeriniz tapılmadı. Telefonda məkan icazəsini yoxlayın.';

	/// az: 'Texnika, xidmət və ləvazimat axtarın'
	String get searchPlaceholder => 'Texnika, xidmət və ləvazimat axtarın';

	/// az: 'Texnika'
	String get equipment => 'Texnika';

	/// az: 'Xidmətlər'
	String get services => 'Xidmətlər';

	/// az: 'Ləvazimat'
	String get supplies => 'Ləvazimat';

	/// az: 'Bütün kateqoriyalar'
	String get allCategories => 'Bütün kateqoriyalar';

	/// az: 'Bütün {name}'
	String wholeCategory({required Object name}) => 'Bütün ${name}';

	/// az: 'Heç nə tapılmadı'
	String get nothingFound => 'Heç nə tapılmadı';

	/// az: 'Başqa kateqoriya və ya axtarış sözü sınayın.'
	String get tryDifferentSearch => 'Başqa kateqoriya və ya axtarış sözü sınayın.';

	/// az: 'Yaxınlıqda'
	String get nearMe => 'Yaxınlıqda';

	/// az: 'Yerinizi axtarırıq…'
	String get locating => 'Yerinizi axtarırıq…';

	/// az: 'Yerinizi müəyyən etmək olmadı. Parametrlərdə məkana icazə verin.'
	String get nearMeFailed => 'Yerinizi müəyyən etmək olmadı. Parametrlərdə məkana icazə verin.';
}

// Path: bookings
class Translations$bookings$az {
	Translations$bookings$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Aktiv'
	String get active => 'Aktiv';

	/// az: 'Tamamlanıb'
	String get completed => 'Tamamlanıb';

	/// az: 'Ləğv edilib'
	String get cancelled => 'Ləğv edilib';

	/// az: 'Alıram'
	String get buying => 'Alıram';

	/// az: 'Satıram'
	String get selling => 'Satıram';

	/// az: 'Hələ heç nə yoxdur'
	String get nothingHereYet => 'Hələ heç nə yoxdur';

	/// az: 'Sifariş və bron­larınız burada görünəcək.'
	String get ordersWillAppear => 'Sifariş və bron­larınız burada görünəcək.';

	/// az: 'Bu filtrə uyğun sifariş yoxdur'
	String get noneForFilter => 'Bu filtrə uyğun sifariş yoxdur';
}

// Path: listing
class Translations$listing$az {
	Translations$listing$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Bunu sifariş et'
	String get orderThis => 'Bunu sifariş et';

	/// az: 'Bunu istə'
	String get requestThis => 'Bunu istə';

	/// az: 'Admin kimi baxa bilərsiniz, lakin sifariş verə bilməzsiniz.'
	String get adminBrowseOnly => 'Admin kimi baxa bilərsiniz, lakin sifariş verə bilməzsiniz.';

	/// az: 'Qiymət'
	String get price => 'Qiymət';

	/// az: 'Təfərrüatlar'
	String get details => 'Təfərrüatlar';

	/// az: 'Növ'
	String get type => 'Növ';

	/// az: 'Kateqoriya'
	String get category => 'Kateqoriya';

	/// az: 'Mövcuddur'
	String get available => 'Mövcuddur';

	/// az: 'Xidmət radiusu'
	String get serviceRadius => 'Xidmət radiusu';

	/// az: 'Yer'
	String get city => 'Yer';

	/// az: 'Məsafə'
	String get distance => 'Məsafə';

	/// az: 'Xüsusiyyətlər'
	String get specs => 'Xüsusiyyətlər';

	/// az: 'Haqqında'
	String get about => 'Haqqında';

	/// az: 'Bu elan yoxlanılır və təsdiqlənənə qədər ictimai deyil.'
	String get pendingReviewNote => 'Bu elan yoxlanılır və təsdiqlənənə qədər ictimai deyil.';

	/// az: 'Elan rədd edildi'
	String get rejectedTitle => 'Elan rədd edildi';

	/// az: 'Səbəb göstərilməyib.'
	String get rejectedNoReason => 'Səbəb göstərilməyib.';

	/// az: 'Təchizatçı'
	String get provider => 'Təchizatçı';

	/// az: 'Qiymət sorğu ilə'
	String get priceOnRequest => 'Qiymət sorğu ilə';

	/// az: 'km uzaqda'
	String get kmAway => 'km uzaqda';

	/// az: 'İcarə'
	String get typeRental => 'İcarə';

	/// az: 'Xidmət'
	String get typeService => 'Xidmət';

	/// az: 'Mallar'
	String get typeGoods => 'Mallar';

	/// az: 'Bənzər elanlar'
	String get similar => 'Bənzər elanlar';
}

// Path: myListings
class Translations$myListings$az {
	Translations$myListings$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hələ elan yoxdur'
	String get noListingsYet => 'Hələ elan yoxdur';

	/// az: 'Texnika, xidmət və ya ləvazimat yerləşdirin ki, başqaları onları tapıb sifariş edə bilsin.'
	String get listSomething => 'Texnika, xidmət və ya ləvazimat yerləşdirin ki, başqaları onları tapıb sifariş edə bilsin.';

	/// az: 'Status'
	String get status => 'Status';

	/// az: 'Qiymət'
	String get pricing => 'Qiymət';

	/// az: 'Elanı sil'
	String get deleteListing => 'Elanı sil';

	/// az: 'Elanı redaktə et'
	String get editListing => 'Elanı redaktə et';

	/// az: 'Bu, elanı bazardan silir. Davam edilsin?'
	String get deleteListingConfirm => 'Bu, elanı bazardan silir. Davam edilsin?';

	/// az: 'Silmək mümkün olmadı'
	String get couldNotDelete => 'Silmək mümkün olmadı';
}

// Path: premium
class Translations$premium$az {
	Translations$premium$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Premium'
	String get badge => 'Premium';

	/// az: 'Premium et'
	String get make => 'Premium et';

	/// az: 'Premiumu uzat'
	String get extend => 'Premiumu uzat';

	/// az: 'Elanını bazarın yuxarısında göstər'
	String get subtitle => 'Elanını bazarın yuxarısında göstər';

	/// az: '5 ₼ / ay'
	String get priceMonthly => '5 ₼ / ay';

	/// az: 'Premium {date} tarixinədək aktivdir'
	String activeUntil({required Object date}) => 'Premium ${date} tarixinədək aktivdir';

	/// az: 'Elanı premium et'
	String get confirmTitle => 'Elanı premium et';

	/// az: '30 gün üçün 5 ₼. Elanın kəşfin yuxarısında görünəcək.'
	String get confirmBody => '30 gün üçün 5 ₼. Elanın kəşfin yuxarısında görünəcək.';

	/// az: 'Ödə və irəli çək'
	String get confirm => 'Ödə və irəli çək';

	/// az: 'Elan indi premiumdur'
	String get success => 'Elan indi premiumdur';

	/// az: 'Əməliyyat alınmadı'
	String get failed => 'Əməliyyat alınmadı';
}

// Path: attribute
class Translations$attribute$az {
	Translations$attribute$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Marka'
	String get brand => 'Marka';

	/// az: 'Ölçü'
	String get pack_size => 'Ölçü';

	/// az: 'İstehsalçı ölkə'
	String get production_country => 'İstehsalçı ölkə';

	/// az: 'İstehsal ili'
	String get production_year => 'İstehsal ili';

	/// az: 'At gücü'
	String get horsepower => 'At gücü';

	/// az: 'Marka'
	String get make => 'Marka';

	/// az: 'Model'
	String get model => 'Model';

	/// az: 'İl'
	String get year => 'İl';

	/// az: 'Mühərrik'
	String get engine_type => 'Mühərrik';

	/// az: 'Yürüş'
	String get mileage => 'Yürüş';

	/// az: 'Yeni'
	String get kNew => 'Yeni';

	/// az: 'Sort'
	String get variety => 'Sort';

	/// az: 'Dərəcə'
	String get grade => 'Dərəcə';

	/// az: 'MKT kodu'
	String get mkt_code => 'MKT kodu';

	/// az: 'Barkod'
	String get barcode => 'Barkod';
}

// Path: external
class Translations$external$az {
	Translations$external$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Əlaqə məlumatları'
	String get showContact => 'Əlaqə məlumatları';

	/// az: 'Satıcı ilə birbaşa əlaqə saxlayın.'
	String get contactHint => 'Satıcı ilə birbaşa əlaqə saxlayın.';

	/// az: 'Bu satıcı üçün əlaqə məlumatı yoxdur.'
	String get noContact => 'Bu satıcı üçün əlaqə məlumatı yoxdur.';

	/// az: 'Nəsə səhv getdi. Yenidən cəhd edin.'
	String get somethingWrong => 'Nəsə səhv getdi. Yenidən cəhd edin.';
}

// Path: listingStatus
class Translations$listingStatus$az {
	Translations$listingStatus$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Mövcuddur'
	String get available => 'Mövcuddur';

	/// az: 'Məşğuldur'
	String get busy => 'Məşğuldur';

	/// az: 'Təmirdə'
	String get maintenance => 'Təmirdə';

	/// az: 'Qeyri-aktiv'
	String get inactive => 'Qeyri-aktiv';

	/// az: 'Stokda yoxdur'
	String get out_of_stock => 'Stokda yoxdur';
}

// Path: newListing
class Translations$newListing$az {
	Translations$newListing$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Texnika'
	String get rentalLabel => 'Texnika';

	/// az: 'Texnikanı icarəyə verin'
	String get rentalHint => 'Texnikanı icarəyə verin';

	/// az: 'Xidmət'
	String get serviceLabel => 'Xidmət';

	/// az: 'Sahə işi təklif edin'
	String get serviceHint => 'Sahə işi təklif edin';

	/// az: 'Ləvazimat'
	String get goodsLabel => 'Ləvazimat';

	/// az: 'Toxum, yem satın…'
	String get goodsHint => 'Toxum, yem satın…';

	/// az: 'Nə yerləşdirirsiniz?'
	String get whatAreYouListing => 'Nə yerləşdirirsiniz?';

	/// az: 'Kateqoriya'
	String get category => 'Kateqoriya';

	/// az: 'Kateqoriya seçin'
	String get pickCategory => 'Kateqoriya seçin';

	/// az: 'Kateqoriya axtar…'
	String get categorySearch => 'Kateqoriya axtar…';

	/// az: 'Hamısı: {name}'
	String categoryAll({required Object name}) => 'Hamısı: ${name}';

	/// az: 'Uyğun kateqoriya tapılmadı.'
	String get categoryNoMatch => 'Uyğun kateqoriya tapılmadı.';

	/// az: 'Təfərrüatlar'
	String get details => 'Təfərrüatlar';

	/// az: 'Başlıq'
	String get title => 'Başlıq';

	/// az: 'məs. Buğda toxumu (50kq)'
	String get titlePlaceholderGoods => 'məs. Buğda toxumu (50kq)';

	/// az: 'məs. John Deere 6155M'
	String get titlePlaceholderEquip => 'məs. John Deere 6155M';

	/// az: 'Şəkil'
	String get photo => 'Şəkil';

	/// az: 'Şəkillər'
	String get photos => 'Şəkillər';

	/// az: 'Yoxlamaya göndərildi'
	String get submittedTitle => 'Yoxlamaya göndərildi';

	/// az: 'Elan admin təsdiqindən sonra yayımlanacaq.'
	String get submittedBody => 'Elan admin təsdiqindən sonra yayımlanacaq.';

	/// az: 'Təsvir'
	String get description => 'Təsvir';

	/// az: 'İstəyə bağlı təfərrüatlar…'
	String get descriptionPlaceholder => 'İstəyə bağlı təfərrüatlar…';

	/// az: 'Qiymət (AZN)'
	String get priceAzn => 'Qiymət (AZN)';

	/// az: 'Qiymət'
	String get price => 'Qiymət';

	/// az: 'məs. 40'
	String get pricePlaceholder => 'məs. 40';

	/// az: 'Vahid'
	String get unit => 'Vahid';

	/// az: 'Ehtiyat'
	String get stock => 'Ehtiyat';

	/// az: 'Mövcud miqdar'
	String get quantityAvailable => 'Mövcud miqdar';

	/// az: 'kq, kisə, ədəd…'
	String get unitPlaceholder => 'kq, kisə, ədəd…';

	/// az: 'Digər'
	String get unitOther => 'Digər';

	/// az: 'Xüsusiyyətlər'
	String get specs => 'Xüsusiyyətlər';

	/// az: 'Marka'
	String get make => 'Marka';

	/// az: 'Model'
	String get model => 'Model';

	/// az: 'At gücü'
	String get horsepower => 'At gücü';

	/// az: 'Əsas məkan'
	String get baseLocation => 'Əsas məkan';

	/// az: 'Şəhər / rayon'
	String get cityLabel => 'Şəhər / rayon';

	/// az: 'Harada yerləşir'
	String get goodsCityLabel => 'Harada yerləşir';

	/// az: 'Şəhər seçin'
	String get cityPick => 'Şəhər seçin';

	/// az: 'Şəhər və ya rayon axtar'
	String get citySearch => 'Şəhər və ya rayon axtar';

	/// az: 'Yerimi təyin et'
	String get cityUseMine => 'Yerimi təyin et';

	/// az: 'Yer müəyyən edilir...'
	String get cityLocating => 'Yer müəyyən edilir...';

	/// az: 'Yerinizi tapmaq olmadı. Siyahıdan seçin.'
	String get cityNoFix => 'Yerinizi tapmaq olmadı. Siyahıdan seçin.';

	/// az: 'Heç nə tapılmadı'
	String get cityNone => 'Heç nə tapılmadı';

	/// az: 'Dəqiq yer'
	String get cityExact => 'Dəqiq yer';

	/// az: 'Koordinatlar'
	String get coordinates => 'Koordinatlar';

	/// az: 'Elan yarat'
	String get createListing => 'Elan yarat';

	/// az: 'Dəyişiklikləri yadda saxla'
	String get saveChanges => 'Dəyişiklikləri yadda saxla';

	/// az: 'Elanı redaktə et'
	String get editNavTitle => 'Elanı redaktə et';

	/// az: 'Elan yeniləndi'
	String get updatedTitle => 'Elan yeniləndi';

	/// az: 'Dəyişikliklər yenidən təsdiq üçün göndərildi.'
	String get updatedBody => 'Dəyişikliklər yenidən təsdiq üçün göndərildi.';
}

// Path: imagePicker
class Translations$imagePicker$az {
	Translations$imagePicker$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Şəkil əlavə et'
	String get addPhoto => 'Şəkil əlavə et';

	/// az: 'İstəyə bağlı, lakin elanların şəkillə daha yaxşı görünüşü olur'
	String get optionalHint => 'İstəyə bağlı, lakin elanların şəkillə daha yaxşı görünüşü olur';

	/// az: 'Maksimum {count} şəkil'
	String maxReached({required Object count}) => 'Maksimum ${count} şəkil';

	/// az: '{count}-ə qədər şəkil əlavə et. Birincisi üz qabığıdır.'
	String photosHint({required Object count}) => '${count}-ə qədər şəkil əlavə et. Birincisi üz qabığıdır.';

	/// az: 'Üz qabığı'
	String get cover => 'Üz qabığı';

	/// az: 'Qalereyadan seç'
	String get chooseFromLibrary => 'Qalereyadan seç';

	/// az: 'Şəkil çək'
	String get takePhoto => 'Şəkil çək';

	/// az: 'Şəkli tənzimləyin'
	String get cropTitle => 'Şəkli tənzimləyin';

	/// az: 'Dairəyə sığdırmaq üçün sürüşdürün və yaxınlaşdırın.'
	String get cropHint => 'Dairəyə sığdırmaq üçün sürüşdürün və yaxınlaşdırın.';

	/// az: 'Dəyiş'
	String get replace => 'Dəyiş';

	/// az: 'Sil'
	String get remove => 'Sil';

	/// az: 'Şəkli silmək?'
	String get removePhoto => 'Şəkli silmək?';

	/// az: 'Yükləmə alınmadı'
	String get uploadFailed => 'Yükləmə alınmadı';

	/// az: 'İcazə lazımdır'
	String get permissionNeeded => 'İcazə lazımdır';

	/// az: 'Şəkil seçmək üçün qalereyaya giriş icazəsi verin.'
	String get libraryPermission => 'Şəkil seçmək üçün qalereyaya giriş icazəsi verin.';

	/// az: 'Şəkil çəkmək üçün kameraya giriş icazəsi verin.'
	String get cameraPermission => 'Şəkil çəkmək üçün kameraya giriş icazəsi verin.';
}

// Path: video
class Translations$video$az {
	Translations$video$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Video'
	String get sectionTitle => 'Video';

	/// az: 'Video əlavə et'
	String get add => 'Video əlavə et';

	/// az: 'Yüklənir...'
	String get uploading => 'Yüklənir...';

	/// az: 'Video əlavə edildi'
	String get attached => 'Video əlavə edildi';

	/// az: 'Sil'
	String get remove => 'Sil';

	/// az: 'Video yüklənmədi'
	String get uploadFailed => 'Video yüklənmədi';

	/// az: 'Qısa məhsul videosu, maksimum 50 MB.'
	String get hint => 'Qısa məhsul videosu, maksimum 50 MB.';
}

// Path: book
class Translations$book$az {
	Translations$book$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Nə lazımdır?'
	String get whatDoYouNeed => 'Nə lazımdır?';

	/// az: 'Hazırda mövcud elan yoxdur.'
	String get noListingsAvailable => 'Hazırda mövcud elan yoxdur.';

	/// az: 'Miqdar'
	String get quantity => 'Miqdar';

	/// az: 'məs. 10'
	String get quantityPlaceholder => 'məs. 10';

	/// az: 'mövcuddur'
	String get available => 'mövcuddur';

	/// az: 'Hansı təsərrüfat?'
	String get whichFarm => 'Hansı təsərrüfat?';

	/// az: 'Məkan təyin edilib'
	String get locationSet => 'Məkan təyin edilib';

	/// az: 'Hələ təsərrüfatınız yoxdur. Bunu istəmək üçün bir təsərrüfat əlavə edin.'
	String get noFarmsYet => 'Hələ təsərrüfatınız yoxdur. Bunu istəmək üçün bir təsərrüfat əlavə edin.';

	/// az: 'Təsərrüfat əlavə et'
	String get addAFarm => 'Təsərrüfat əlavə et';

	/// az: 'Nə vaxt?'
	String get when => 'Nə vaxt?';

	/// az: 'Tarix'
	String get date => 'Tarix';

	/// az: 'Vaxt'
	String get time => 'Vaxt';

	/// az: 'Bu gün'
	String get today => 'Bu gün';

	/// az: 'Hazır'
	String get done => 'Hazır';

	/// az: 'Təxmini ölçü (hektar)'
	String get estimatedSize => 'Təxmini ölçü (hektar)';

	/// az: 'məs. 12'
	String get estimatedSizePlaceholder => 'məs. 12';

	/// az: 'Qiymət təxmini üçün istifadə olunur. Qiymət iş başlamazdan əvvəl razılaşdırılır.'
	String get estimatedSizeHint => 'Qiymət təxmini üçün istifadə olunur. Qiymət iş başlamazdan əvvəl razılaşdırılır.';

	/// az: 'Təsərrüfatınızın sahəsindən avtomatik götürüldü – lazım olsa dəyişin.'
	String get farmSizePrefilled => 'Təsərrüfatınızın sahəsindən avtomatik götürüldü – lazım olsa dəyişin.';

	/// az: 'Təchizatçı üçün qeydlər'
	String get notesForProvider => 'Təchizatçı üçün qeydlər';

	/// az: 'Bilməli olduqları nə varsa…'
	String get notesPlaceholder => 'Bilməli olduqları nə varsa…';

	/// az: 'Təxmini cəm'
	String get estimatedTotal => 'Təxmini cəm';

	/// az: 'Sifariş ver'
	String get placeOrder => 'Sifariş ver';

	/// az: 'Sorğu göndər'
	String get sendRequest => 'Sorğu göndər';

	/// az: 'Sifariş edilir'
	String get ordering => 'Sifariş edilir';

	/// az: 'İstənilir'
	String get requesting => 'İstənilir';

	/// az: 'Bu sifarişi vermək mümkün olmadı.'
	String get couldNotPlaceOrder => 'Bu sifarişi vermək mümkün olmadı.';

	/// az: 'Əvvəlcə bir elan seçin.'
	String get pickListingFirst => 'Əvvəlcə bir elan seçin.';

	/// az: 'Miqdar daxil edin.'
	String get enterQuantity => 'Miqdar daxil edin.';

	/// az: 'Əvvəlcə təsərrüfat əlavə edin, sonra geri qayıdıb bron edin.'
	String get addFarmFirst => 'Əvvəlcə təsərrüfat əlavə edin, sonra geri qayıdıb bron edin.';

	/// az: 'Sabah'
	String get tomorrow => 'Sabah';

	/// az: '{n} gün sonra'
	String inDays({required Object n}) => '${n} gün sonra';

	/// az: 'Gələn həftə'
	String get nextWeek => 'Gələn həftə';

	/// az: 'Elan sifariş et'
	String get modeBookListing => 'Elan sifariş et';

	/// az: 'Admin kimi baxa bilərsiniz, lakin sifariş verə bilməzsiniz.'
	String get adminBrowseOnly => 'Admin kimi baxa bilərsiniz, lakin sifariş verə bilməzsiniz.';

	/// az: 'Sorğu göndər'
	String get modePostRequest => 'Sorğu göndər';

	/// az: 'Təfərrüatlar'
	String get stepDetails => 'Təfərrüatlar';

	/// az: 'Yoxla və təsdiqlə'
	String get stepConfirm => 'Yoxla və təsdiqlə';

	/// az: 'Harada və nə vaxt?'
	String get whereAndWhen => 'Harada və nə vaxt?';

	/// az: 'Təsərrüfat'
	String get farm => 'Təsərrüfat';

	/// az: 'Sorğu göndər'
	String get postRequest => 'Sorğu göndər';

	/// az: 'Kateqoriya seçin və təchizatçıların təklif etməsi üçün sorğunuzu yerləşdirin.'
	String get postRequestHint => 'Kateqoriya seçin və təchizatçıların təklif etməsi üçün sorğunuzu yerləşdirin.';

	/// az: 'Kateqoriya seçin'
	String get chooseCategory => 'Kateqoriya seçin';

	/// az: 'Əvvəlcə kateqoriya seçin.'
	String get pickCategoryFirst => 'Əvvəlcə kateqoriya seçin.';

	/// az: 'Məkan'
	String get locationLabel => 'Məkan';

	/// az: 'Təsərrüfatlarım'
	String get useMyFarm => 'Təsərrüfatlarım';

	/// az: 'Xəritədə seç'
	String get dropPin => 'Xəritədə seç';

	/// az: 'Əvvəlcə məkan seçin.'
	String get pickLocationFirst => 'Əvvəlcə məkan seçin.';

	/// az: 'Sorğu yerləşdirildi'
	String get requestPosted => 'Sorğu yerləşdirildi';

	/// az: 'Sorğunu yerləşdirmək mümkün olmadı.'
	String get couldNotPostRequest => 'Sorğunu yerləşdirmək mümkün olmadı.';

	/// az: 'Təxmini saat'
	String get estHours => 'Təxmini saat';

	/// az: 'Saatı daxil edin (1–240).'
	String get enterHours => 'Saatı daxil edin (1–240).';
}

// Path: requests
class Translations$requests$az {
	Translations$requests$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Yaxınlıqdakı sorğular'
	String get title => 'Yaxınlıqdakı sorğular';

	/// az: 'Sizə yaxın açıq sorğular. Birini götürün, sonra müştəri ilə qiyməti razılaşdırın.'
	String get subtitle => 'Sizə yaxın açıq sorğular. Birini götürün, sonra müştəri ilə qiyməti razılaşdırın.';

	/// az: 'Yaxınlıqdakı sorğular'
	String get nearbyRequests => 'Yaxınlıqdakı sorğular';

	/// az: 'Bütün sorğular'
	String get allRequests => 'Bütün sorğular';

	/// az: 'Bütün açıq sorğular, ən yenidən başlayaraq.'
	String get allRequestsHint => 'Bütün açıq sorğular, ən yenidən başlayaraq.';

	/// az: 'Yaxınlıqda'
	String get nearMe => 'Yaxınlıqda';

	/// az: 'Radius'
	String get radius => 'Radius';

	/// az: 'Açıq sorğu yoxdur'
	String get noRequests => 'Açıq sorğu yoxdur';

	/// az: 'Yaxınlıqda açıq sorğu yoxdur. Sonra yenidən yoxlayın.'
	String get noRequestsHint => 'Yaxınlıqda açıq sorğu yoxdur. Sonra yenidən yoxlayın.';

	/// az: 'Götür'
	String get claim => 'Götür';

	/// az: 'Götürüldü'
	String get claimed => 'Götürüldü';

	/// az: 'Sorğunu götürmək mümkün olmadı.'
	String get couldNotClaim => 'Sorğunu götürmək mümkün olmadı.';

	/// az: 'Yaxınlıqdakı sorğuları görmək üçün ev məkanınızı təyin edin.'
	String get needHomeLocation => 'Yaxınlıqdakı sorğuları görmək üçün ev məkanınızı təyin edin.';

	/// az: 'Yaxınlıqdakı sorğular'
	String get open => 'Yaxınlıqdakı sorğular';
}

// Path: booking
class Translations$booking$az {
	Translations$booking$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Bronu yükləmək mümkün olmadı.'
	String get couldNotLoad => 'Bronu yükləmək mümkün olmadı.';

	/// az: 'Sifarişi ləğv et'
	String get cancelOrder => 'Sifarişi ləğv et';

	/// az: 'Sorğunu ləğv et'
	String get cancelRequest => 'Sorğunu ləğv et';

	/// az: 'İndi ödə'
	String get payNow => 'İndi ödə';

	/// az: 'Təhlükəsiz ödə'
	String get payIntoEscrow => 'Təhlükəsiz ödə';

	/// az: 'Saxlanılır'
	String get inEscrow => 'Saxlanılır';

	/// az: 'Ödənilib'
	String get released => 'Ödənilib';

	/// az: 'İş bitdi'
	String get markDone => 'İş bitdi';

	/// az: 'İşi təsdiqlə'
	String get confirmDone => 'İşi təsdiqlə';

	/// az: 'İşi təsdiqlə'
	String get confirmDoneCta => 'İşi təsdiqlə';

	/// az: 'İş bitibsə təsdiqlə. Saxlanılan pul ödəniləcək.'
	String get confirmDoneBody => 'İş bitibsə təsdiqlə. Saxlanılan pul ödəniləcək.';

	/// az: 'İş bitdi? Təsdiqləyin və ödənişi buraxın.'
	String get confirmDonePrompt => 'İş bitdi? Təsdiqləyin və ödənişi buraxın.';

	/// az: 'Müştərinin təsdiqi gözlənilir. Təsdiqdən sonra ödəniş sizə köçürüləcək.'
	String get awaitingCustomerConfirm => 'Müştərinin təsdiqi gözlənilir. Təsdiqdən sonra ödəniş sizə köçürüləcək.';

	/// az: 'Satıcının sifarişi qəbul etməsini gözləyin.'
	String get nextWaitingAccept => 'Satıcının sifarişi qəbul etməsini gözləyin.';

	/// az: 'Davam etmək üçün qiyməti razılaşdırın.'
	String get nextAgreePrice => 'Davam etmək üçün qiyməti razılaşdırın.';

	/// az: 'Sənin növbən: ödə'
	String get nextFund => 'Sənin növbən: ödə';

	/// az: 'Sənin növbən: işi təsdiqlə'
	String get nextConfirm => 'Sənin növbən: işi təsdiqlə';

	/// az: 'Pul qorunur. İş görülür.'
	String get nextWaitingWork => 'Pul qorunur. İş görülür.';

	/// az: 'Sifarişə baxın, sonra qəbul edin və ya qiymət təklif edin.'
	String get nextReviewRequest => 'Sifarişə baxın, sonra qəbul edin və ya qiymət təklif edin.';

	/// az: 'Fermerin ödənişi gözlənilir.'
	String get nextWaitingPayment => 'Fermerin ödənişi gözlənilir.';

	/// az: 'Fermerin təsdiqi gözlənilir.'
	String get nextWaitingCustomerConfirm => 'Fermerin təsdiqi gözlənilir.';

	/// az: 'İşi gör, sonra "İş bitdi" de.'
	String get nextDoWork => 'İşi gör, sonra "İş bitdi" de.';

	/// az: 'Təsdiqləmək mümkün olmadı'
	String get couldNotConfirm => 'Təsdiqləmək mümkün olmadı';

	/// az: 'Ödənişiniz təhlükəsiz saxlanılır və yalnız hər iki tərəf işi təsdiqləyəndən sonra təchizatçıya köçürülür.'
	String get escrowNote => 'Ödənişiniz təhlükəsiz saxlanılır və yalnız hər iki tərəf işi təsdiqləyəndən sonra təchizatçıya köçürülür.';

	/// az: 'Ödəniş saxlanılır'
	String get escrowHeldTitle => 'Ödəniş saxlanılır';

	/// az: 'Vəsait eskrouda saxlanılır. İş bitdikdə təsdiqləyin ki, təchizatçıya köçürülsün.'
	String get escrowHeldBody => 'Vəsait eskrouda saxlanılır. İş bitdikdə təsdiqləyin ki, təchizatçıya köçürülsün.';

	/// az: 'Rəy yaz'
	String get leaveReview => 'Rəy yaz';

	/// az: 'Qəbul et'
	String get accept => 'Qəbul et';

	/// az: 'İmtina et'
	String get decline => 'İmtina et';

	/// az: 'İşə başla'
	String get startJob => 'İşə başla';

	/// az: 'Yerinə yetirildi kimi işarələ'
	String get markFulfilled => 'Yerinə yetirildi kimi işarələ';

	/// az: 'Tamamla və faktura ver'
	String get completeAndInvoice => 'Tamamla və faktura ver';

	/// az: 'Başlamaq mümkün olmadı'
	String get couldNotStart => 'Başlamaq mümkün olmadı';

	/// az: 'Sifariş təfərrüatları'
	String get orderDetails => 'Sifariş təfərrüatları';

	/// az: 'İş təfərrüatları'
	String get jobDetails => 'İş təfərrüatları';

	/// az: 'Kateqoriya'
	String get category => 'Kateqoriya';

	/// az: 'Miqdar'
	String get quantity => 'Miqdar';

	/// az: 'Vahid qiymət'
	String get unitPrice => 'Vahid qiymət';

	/// az: 'Təsərrüfat'
	String get farm => 'Təsərrüfat';

	/// az: 'Ünvan'
	String get address => 'Ünvan';

	/// az: 'Planlaşdırılıb'
	String get scheduled => 'Planlaşdırılıb';

	/// az: 'Təx. ölçü'
	String get estSize => 'Təx. ölçü';

	/// az: 'Faktiki ölçü'
	String get actualSize => 'Faktiki ölçü';

	/// az: 'Qeydlər'
	String get notes => 'Qeydlər';

	/// az: 'Tamamlama qeydləri'
	String get completionNotes => 'Tamamlama qeydləri';

	/// az: 'Səbəb'
	String get reason => 'Səbəb';

	/// az: 'Son qiymət'
	String get finalPrice => 'Son qiymət';

	/// az: 'Təklif edilən qiymət'
	String get quotedPrice => 'Təklif edilən qiymət';

	/// az: 'Elan'
	String get listing => 'Elan';

	/// az: 'Təchizatçı'
	String get provider => 'Təchizatçı';

	/// az: 'Müştəri'
	String get customer => 'Müştəri';

	/// az: 'Mesaj'
	String get message => 'Mesaj';

	/// az: 'Vaxt qrafiki'
	String get timeline => 'Vaxt qrafiki';

	/// az: 'Sorğu edildi'
	String get requested => 'Sorğu edildi';

	/// az: 'Başladı'
	String get started => 'Başladı';

	/// az: 'Tamamlandı'
	String get completed => 'Tamamlandı';

	/// az: 'Ləğv edildi'
	String get cancelledAt => 'Ləğv edildi';

	/// az: 'Sifariş'
	String get order => 'Sifariş';

	/// az: 'Bron'
	String get booking => 'Bron';

	/// az: 'Sifarişi qəbul et'
	String get acceptOrder => 'Sifarişi qəbul et';

	/// az: 'Sorğunu qəbul et'
	String get acceptRequest => 'Sorğunu qəbul et';

	/// az: 'Mövcud qiymətlə qəbul edin və ya öz qiymətinizi yazın. Fərqli qiymət müştərinin razılığını tələb edir.'
	String get setQuoteHint => 'Mövcud qiymətlə qəbul edin və ya öz qiymətinizi yazın. Fərqli qiymət müştərinin razılığını tələb edir.';

	/// az: 'Təklif edilən qiymət (AZN)'
	String get quotedPriceAzn => 'Təklif edilən qiymət (AZN)';

	/// az: 'Qəbul etmək mümkün olmadı'
	String get couldNotAccept => 'Qəbul etmək mümkün olmadı';

	/// az: 'Sifarişi yerinə yetir'
	String get fulfillOrder => 'Sifarişi yerinə yetir';

	/// az: 'Son qiymət (AZN)'
	String get finalPriceAzn => 'Son qiymət (AZN)';

	/// az: 'məs. 480'
	String get finalPricePlaceholder => 'məs. 480';

	/// az: 'Verilən miqdar'
	String get quantitySupplied => 'Verilən miqdar';

	/// az: 'Qiymət razılaşması'
	String get priceAgreement => 'Qiymət razılaşması';

	/// az: 'Razılaşdırılmış qiymət'
	String get agreedPrice => 'Razılaşdırılmış qiymət';

	/// az: 'Qiymət razılaşdırılıb'
	String get priceAgreedOn => 'Qiymət razılaşdırılıb';

	/// az: 'Sizin təklifiniz'
	String get yourProposal => 'Sizin təklifiniz';

	/// az: 'Qarşı tərəfin təklifi'
	String get theirProposal => 'Qarşı tərəfin təklifi';

	/// az: 'Qarşı tərəfin razılığı gözlənilir.'
	String get waitingForTheirAgreement => 'Qarşı tərəfin razılığı gözlənilir.';

	/// az: 'Qiymətə razıyam'
	String get agreeToPrice => 'Qiymətə razıyam';

	/// az: 'Qarşı təklif ver'
	String get counterOffer => 'Qarşı təklif ver';

	/// az: 'Qiymət təklif et'
	String get proposePrice => 'Qiymət təklif et';

	/// az: 'Qiymət təklifi'
	String get proposePriceTitle => 'Qiymət təklifi';

	/// az: 'Bu iş üçün qiymətinizi yazın. Qarşı tərəf razılaşandan sonra qiymət dəyişməz.'
	String get proposePriceHint => 'Bu iş üçün qiymətinizi yazın. Qarşı tərəf razılaşandan sonra qiymət dəyişməz.';

	/// az: 'Qiymət (AZN)'
	String get priceAzn => 'Qiymət (AZN)';

	/// az: 'Qiymət hələ razılaşdırılmayıb'
	String get noPriceYet => 'Qiymət hələ razılaşdırılmayıb';

	/// az: 'İş başlamazdan əvvəl hər iki tərəf qiymətə razı olmalıdır. Razılaşmasanız, sifarişçi işə ən az 6 saat qalmış sifarişi ləğv edə bilər.'
	String get negotiationExplainer => 'İş başlamazdan əvvəl hər iki tərəf qiymətə razı olmalıdır. Razılaşmasanız, sifarişçi işə ən az 6 saat qalmış sifarişi ləğv edə bilər.';

	/// az: 'Təklifi göndərmək mümkün olmadı'
	String get couldNotPropose => 'Təklifi göndərmək mümkün olmadı';

	/// az: 'Razılaşmaq mümkün olmadı'
	String get couldNotAgree => 'Razılaşmaq mümkün olmadı';

	/// az: 'Qiymət əvvəlcədən razılaşdırılıb – faktura bu məbləğlə kəsiləcək.'
	String get priceLockedHint => 'Qiymət əvvəlcədən razılaşdırılıb – faktura bu məbləğlə kəsiləcək.';

	/// az: 'Təsərrüfat sahəsi'
	String get farmSize => 'Təsərrüfat sahəsi';

	/// az: 'Ləğv üçün son vaxt'
	String get cancelDeadline => 'Ləğv üçün son vaxt';

	/// az: 'İşin başlamasına 6 saatdan az qalıb – artıq ləğv etmək mümkün deyil.'
	String get cancelTooLate => 'İşin başlamasına 6 saatdan az qalıb – artıq ləğv etmək mümkün deyil.';

	/// az: 'Söhbətdə müzakirə et'
	String get discussInChat => 'Söhbətdə müzakirə et';

	/// az: 'Ödənilib'
	String get paid => 'Ödənilib';

	/// az: 'Rəy yazılıb'
	String get reviewed => 'Rəy yazılıb';

	/// az: 'Sifarişdən imtina et'
	String get withdraw => 'Sifarişdən imtina et';

	/// az: 'İş başlamazdan əvvəl imtina edə bilərsiniz. Açıq sorğu digər təchizatçılara yenidən açılacaq.'
	String get withdrawHint => 'İş başlamazdan əvvəl imtina edə bilərsiniz. Açıq sorğu digər təchizatçılara yenidən açılacaq.';

	/// az: 'İmtina etmək mümkün olmadı'
	String get couldNotWithdraw => 'İmtina etmək mümkün olmadı';

	/// az: 'Təklif edilən yeni vaxt'
	String get proposedNewTime => 'Təklif edilən yeni vaxt';

	/// az: 'Vaxtı da dəyiş'
	String get changeTimeToo => 'Vaxtı da dəyiş';

	/// az: 'İşi planlaşdırılan vaxta yaxın (ən tezi 2 saat əvvəl) başlada bilərsiniz.'
	String get startWindowHint => 'İşi planlaşdırılan vaxta yaxın (ən tezi 2 saat əvvəl) başlada bilərsiniz.';

	/// az: 'Müddəti bitib'
	String get expired => 'Müddəti bitib';

	/// az: 'Sorğu planlaşdırılan vaxtadək qəbul edilmədi. Yeni sorğu yerləşdirə bilərsiniz.'
	String get expiredHint => 'Sorğu planlaşdırılan vaxtadək qəbul edilmədi. Yeni sorğu yerləşdirə bilərsiniz.';

	/// az: 'Çatdırılma'
	String get delivery => 'Çatdırılma';

	/// az: 'Özüm götürəcəm'
	String get deliveryPickup => 'Özüm götürəcəm';

	/// az: 'Satıcı çatdırsın'
	String get deliverySeller => 'Satıcı çatdırsın';

	/// az: 'Fermachi çatdırsın'
	String get deliveryPlatform => 'Fermachi çatdırsın';

	/// az: 'Tezliklə'
	String get comingSoon => 'Tezliklə';

	/// az: 'Çatdırılma haqqı'
	String get deliveryFee => 'Çatdırılma haqqı';

	/// az: 'Çatdırılma haqqı (AZN)'
	String get deliveryFeeAzn => 'Çatdırılma haqqı (AZN)';

	/// az: 'Götürmə pulsuzdur'
	String get deliveryFreePickup => 'Götürmə pulsuzdur';

	/// az: 'Ödəniləcək cəm'
	String get totalDue => 'Ödəniləcək cəm';

	/// az: 'Pulsuz ləğv müddəti keçib – razılaşdırılmış qiymətin 15%-i həcmində ləğvetmə haqqı tutulacaq.'
	String get lateCancelWarning => 'Pulsuz ləğv müddəti keçib – razılaşdırılmış qiymətin 15%-i həcmində ləğvetmə haqqı tutulacaq.';

	/// az: 'Pulsuz ləğv'
	String get freeCancelUntil => 'Pulsuz ləğv';

	/// az: 'Ləğvetmə haqqı'
	String get cancellationFee => 'Ləğvetmə haqqı';

	/// az: 'Ləğvetmə haqqını ödə'
	String get payCancellationFee => 'Ləğvetmə haqqını ödə';

	/// az: 'Platforma komissiyası'
	String get commission => 'Platforma komissiyası';

	/// az: 'Siz alacaqsınız'
	String get youReceive => 'Siz alacaqsınız';

	/// az: '{rate}% Fermachi komissiyası çıxıldıqdan sonra'
	String commissionNote({required Object rate}) => '${rate}% Fermachi komissiyası çıxıldıqdan sonra';

	/// az: 'Xidmət haqqı ({rate}%)'
	String serviceFee({required Object rate}) => 'Xidmət haqqı (${rate}%)';

	/// az: 'Faktiki hektar'
	String get actualHectares => 'Faktiki hektar';

	/// az: 'Tamamlandı kimi işarələ'
	String get markCompleted => 'Tamamlandı kimi işarələ';

	/// az: 'Tamamlamaq mümkün olmadı'
	String get couldNotComplete => 'Tamamlamaq mümkün olmadı';

	/// az: 'Rəy yaz'
	String get leaveReviewTitle => 'Rəy yaz';

	/// az: 'Şərh'
	String get comment => 'Şərh';

	/// az: 'Necə keçdi?'
	String get commentPlaceholder => 'Necə keçdi?';

	/// az: 'Rəyi göndər'
	String get submitReview => 'Rəyi göndər';

	/// az: 'Rəyi göndərmək mümkün olmadı'
	String get couldNotSubmitReview => 'Rəyi göndərmək mümkün olmadı';

	/// az: 'Ödə'
	String get pay => 'Ödə';

	/// az: 'Ödəniş üsulunu seçin.'
	String get choosePaymentMethod => 'Ödəniş üsulunu seçin.';

	/// az: 'Ödəniş tamamlandı'
	String get paymentComplete => 'Ödəniş tamamlandı';

	/// az: 'Təşəkkürlər! Ödənişiniz qeydə alındı.'
	String get paymentRecorded => 'Təşəkkürlər! Ödənişiniz qeydə alındı.';

	/// az: 'Ödəniş alınmadı'
	String get paymentFailed => 'Ödəniş alınmadı';

	/// az: 'Ödəniş tamamlanır'
	String get completingPayment => 'Ödəniş tamamlanır';

	/// az: 'Ödənişi brauzerdə tamamlayın, sonra bura qayıdın.'
	String get completePaymentInBrowser => 'Ödənişi brauzerdə tamamlayın, sonra bura qayıdın.';

	/// az: 'Ödədim, statusu yoxla'
	String get iPaidCheckStatus => 'Ödədim, statusu yoxla';

	/// az: 'Ödəniş rədd edildi. Yenidən cəhd edin.'
	String get paymentDeclined => 'Ödəniş rədd edildi. Yenidən cəhd edin.';

	/// az: 'Ödəniş hələ emal olunur. Bir azdan yenidən yoxlayın.'
	String get paymentStillProcessing => 'Ödəniş hələ emal olunur. Bir azdan yenidən yoxlayın.';

	/// az: 'Nağd'
	String get methodCash => 'Nağd';

	/// az: 'Kart'
	String get methodCard => 'Kart';

	/// az: 'Mobil'
	String get methodMobile => 'Mobil';

	/// az: 'Bank'
	String get methodBank => 'Bank';

	/// az: 'Sorğuya imtina et'
	String get declineRequest => 'Sorğuya imtina et';

	/// az: 'Ləğv et'
	String get cancel => 'Ləğv et';

	/// az: 'Müştəriyə imtina səbəbinizi bildirin.'
	String get declineReasonHint => 'Müştəriyə imtina səbəbinizi bildirin.';

	/// az: 'Bu, bronu sərbəst buraxacaq. Sonra yenidən sifariş edə bilərsiniz.'
	String get cancelHint => 'Bu, bronu sərbəst buraxacaq. Sonra yenidən sifariş edə bilərsiniz.';

	/// az: 'Səbəb (istəyə bağlı)'
	String get reasonOptional => 'Səbəb (istəyə bağlı)';

	/// az: 'Səbəb…'
	String get reasonPlaceholder => 'Səbəb…';

	/// az: 'Əməliyyat alınmadı'
	String get actionFailed => 'Əməliyyat alınmadı';

	/// az: 'Təchizatçı gözlənilir'
	String get waitingForProvider => 'Təchizatçı gözlənilir';

	/// az: 'Qəbul edildi'
	String get accepted => 'Qəbul edildi';

	/// az: 'Planlaşdırılıb'
	String get scheduledStatus => 'Planlaşdırılıb';

	/// az: 'İcrada'
	String get inProgress => 'İcrada';

	/// az: 'Yerinə yetirildi'
	String get fulfilled => 'Yerinə yetirildi';

	/// az: 'Tamamlandı'
	String get completedStatus => 'Tamamlandı';

	/// az: 'Ləğv edildi'
	String get cancelledStatus => 'Ləğv edildi';

	/// az: 'İmtina edildi'
	String get declined => 'İmtina edildi';
}

// Path: farms
class Translations$farms$az {
	Translations$farms$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hələ təsərrüfat yoxdur'
	String get noFarmsYet => 'Hələ təsərrüfat yoxdur';

	/// az: 'Sahələrinizi əlavə edin ki, onlar üçün xidmət istəyə biləsiniz.'
	String get addPlots => 'Sahələrinizi əlavə edin ki, onlar üçün xidmət istəyə biləsiniz.';

	/// az: 'Təsərrüfat əlavə et'
	String get addAFarm => 'Təsərrüfat əlavə et';

	/// az: 'Təsərrüfatın adı'
	String get farmName => 'Təsərrüfatın adı';

	/// az: 'məs. Şirvan sahəsi'
	String get farmNamePlaceholder => 'məs. Şirvan sahəsi';

	/// az: 'Ad və yer'
	String get stepLocationTitle => 'Ad və yer';

	/// az: 'Təfərrüat'
	String get stepDetailsTitle => 'Təfərrüat';

	/// az: 'Region'
	String get region => 'Region';

	/// az: 'Koordinatlar'
	String get coordinates => 'Koordinatlar';

	/// az: 'Ölçü (hektar)'
	String get sizeHectares => 'Ölçü (hektar)';

	/// az: 'məs. 24'
	String get sizePlaceholder => 'məs. 24';

	/// az: 'Hektarla ölçü daxil edin'
	String get enterSize => 'Hektarla ölçü daxil edin';

	/// az: 'Əsas məhsul'
	String get primaryCrop => 'Əsas məhsul';

	/// az: 'buğda, pambıq, üzüm…'
	String get cropPlaceholder => 'buğda, pambıq, üzüm…';

	/// az: 'Torpaq növü'
	String get soilType => 'Torpaq növü';

	/// az: 'gilli, qumlu…'
	String get soilTypePlaceholder => 'gilli, qumlu…';

	/// az: 'Qeydlər'
	String get notes => 'Qeydlər';

	/// az: 'Bu təsərrüfat haqqında qeydlər…'
	String get notesPlaceholder => 'Bu təsərrüfat haqqında qeydlər…';

	/// az: 'Təsərrüfatı yadda saxla'
	String get saveFarm => 'Təsərrüfatı yadda saxla';

	/// az: 'Dəyişiklikləri yadda saxla'
	String get saveChanges => 'Dəyişiklikləri yadda saxla';

	/// az: 'Təsərrüfatı redaktə et'
	String get editFarm => 'Təsərrüfatı redaktə et';

	/// az: 'Təsərrüfatı sil'
	String get deleteFarm => 'Təsərrüfatı sil';

	/// az: 'Bu təsərrüfat silinsin? Bunu geri qaytarmaq olmaz.'
	String get deleteFarmConfirm => 'Bu təsərrüfat silinsin? Bunu geri qaytarmaq olmaz.';

	/// az: 'Silmək mümkün olmadı'
	String get couldNotDelete => 'Silmək mümkün olmadı';

	/// az: 'Sahənin sərhədi'
	String get boundary => 'Sahənin sərhədi';

	/// az: 'Sahənizi xəritədə çəkin. Mərkəz və ölçü avtomatik təyin olunur.'
	String get boundaryHint => 'Sahənizi xəritədə çəkin. Mərkəz və ölçü avtomatik təyin olunur.';

	/// az: 'Təsərrüfatın yerini seçmək üçün xəritəyə toxunun.'
	String get pointHint => 'Təsərrüfatın yerini seçmək üçün xəritəyə toxunun.';

	/// az: 'Sahə sərhədini çək'
	String get drawFieldBoundary => 'Sahə sərhədini çək';

	/// az: 'Əvvəlcə xəritədə məkanı seçin.'
	String get pickLocationFirst => 'Əvvəlcə xəritədə məkanı seçin.';

	/// az: 'Məkan əlçatan deyil. Yeri seçmək üçün xəritəyə toxunun.'
	String get locationUnavailable => 'Məkan əlçatan deyil. Yeri seçmək üçün xəritəyə toxunun.';

	/// az: 'Çəkilmiş sahə'
	String get drawnArea => 'Çəkilmiş sahə';

	/// az: 'Əvvəlcə sahənin sərhədini çəkin və ya ölçü daxil edin.'
	String get drawBoundaryFirst => 'Əvvəlcə sahənin sərhədini çəkin və ya ölçü daxil edin.';
}

// Path: messages
class Translations$messages$az {
	Translations$messages$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Söhbət yoxdur'
	String get noConversations => 'Söhbət yoxdur';

	/// az: 'Söhbətlər bron qəbul edildikdən sonra açılır.'
	String get chatsOpenUp => 'Söhbətlər bron qəbul edildikdən sonra açılır.';

	/// az: 'Söhbət'
	String get conversation => 'Söhbət';

	/// az: 'Mesaj…'
	String get messagePlaceholder => 'Mesaj…';

	/// az: 'Bu gün'
	String get today => 'Bu gün';

	/// az: 'Dünən'
	String get yesterday => 'Dünən';

	/// az: 'Sifarişə bax'
	String get viewBooking => 'Sifarişə bax';

	/// az: 'Sən: {text}'
	String mine({required Object text}) => 'Sən: ${text}';

	/// az: 'Şəkil'
	String get photo => 'Şəkil';
}

// Path: profile
class Translations$profile$az {
	Translations$profile$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Bildirişlər'
	String get notifications => 'Bildirişlər';

	/// az: 'Təkliflərim'
	String get myListings => 'Təkliflərim';

	/// az: 'Təsərrüfatlarım'
	String get myFarms => 'Təsərrüfatlarım';

	/// az: 'Veb paneli aç'
	String get openWebDashboard => 'Veb paneli aç';

	/// az: 'Əlaqə'
	String get contact => 'Əlaqə';

	/// az: 'Yadda saxlanıldı.'
	String get contactSaved => 'Yadda saxlanıldı.';

	/// az: 'Bağlantı'
	String get connection => 'Bağlantı';

	/// az: 'API ünvanı'
	String get apiEndpoint => 'API ünvanı';

	/// az: 'Dil'
	String get language => 'Dil';

	/// az: 'Çıxış'
	String get signOut => 'Çıxış';

	/// az: 'Çıxmaq istədiyinizə əminsiniz?'
	String get signOutConfirm => 'Çıxmaq istədiyinizə əminsiniz?';

	/// az: 'Fermachi · v1.0.0'
	String get version => 'Fermachi · v1.0.0';

	/// az: 'Ödənişlər'
	String get billing => 'Ödənişlər';

	/// az: 'Hələ ödəniş yoxdur.'
	String get billingEmpty => 'Hələ ödəniş yoxdur.';

	/// az: 'Təhlükəli zona'
	String get dangerZone => 'Təhlükəli zona';

	/// az: 'Hesabı sil'
	String get deleteAccount => 'Hesabı sil';

	/// az: 'Hesabınız bağlanacaq və şəxsi məlumatlarınız anonimləşdiriləcək. Bunu geri qaytarmaq olmaz. Davam edilsin?'
	String get deleteAccountConfirm => 'Hesabınız bağlanacaq və şəxsi məlumatlarınız anonimləşdiriləcək. Bunu geri qaytarmaq olmaz. Davam edilsin?';

	/// az: 'Hesabı silmək mümkün olmadı.'
	String get deleteAccountFailed => 'Hesabı silmək mümkün olmadı.';

	/// az: 'Sifariş ödənişi'
	String get chargeBooking => 'Sifariş ödənişi';

	/// az: 'Elan premium'
	String get chargePremium => 'Elan premium';

	/// az: 'FermachiAI abunə'
	String get chargeAi => 'FermachiAI abunə';

	/// az: 'Ləğv haqqı'
	String get chargeCancel => 'Ləğv haqqı';

	/// az: 'Ödəniş'
	String get chargeOther => 'Ödəniş';

	/// az: 'Hesab'
	String get account => 'Hesab';

	/// az: 'Tam ad'
	String get name => 'Tam ad';

	/// az: 'Adınız və soyadınız'
	String get namePlaceholder => 'Adınız və soyadınız';

	/// az: 'Adınızı yazın.'
	String get nameRequired => 'Adınızı yazın.';

	/// az: 'Region'
	String get region => 'Region';

	/// az: 'Şəhər / rayon'
	String get regionPlaceholder => 'Şəhər / rayon';

	/// az: 'Ölkə'
	String get country => 'Ölkə';

	/// az: 'Üzvlük tarixi'
	String get memberSince => 'Üzvlük tarixi';

	/// az: 'Üzv'
	String get roleMember => 'Üzv';

	/// az: 'Operator'
	String get roleOperator => 'Operator';

	/// az: 'Admin'
	String get roleAdmin => 'Admin';

	/// az: 'Görünüş'
	String get appearance => 'Görünüş';

	/// az: 'Sistem'
	String get themeSystem => 'Sistem';

	/// az: 'Açıq'
	String get themeLight => 'Açıq';

	/// az: 'Tünd'
	String get themeDark => 'Tünd';

	/// az: 'Tənzimləmələr'
	String get settings => 'Tənzimləmələr';
}

// Path: notifications
class Translations$notifications$az {
	Translations$notifications$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Bildirişlər'
	String get title => 'Bildirişlər';

	/// az: 'Hamısını oxunmuş et'
	String get markAllRead => 'Hamısını oxunmuş et';

	/// az: 'Bildiriş yoxdur'
	String get noNotifications => 'Bildiriş yoxdur';

	/// az: 'Hər şey qaydasındadır.'
	String get allCaughtUp => 'Hər şey qaydasındadır.';

	/// az: 'Bron {ref}'
	String bookingRef({required Object ref}) => 'Bron ${ref}';

	/// az: 'Yaxınlıqda yeni sorğu'
	String get typeOpenRequestTitle => 'Yaxınlıqda yeni sorğu';

	/// az: 'Yaxınlıqda yeni sorğu: {category}. Baxın və işi götürün.'
	String typeOpenRequestBody({required Object category}) => 'Yaxınlıqda yeni sorğu: ${category}. Baxın və işi götürün.';

	/// az: 'Sorğunuz qəbul edildi'
	String get typeRequestClaimedTitle => 'Sorğunuz qəbul edildi';

	/// az: '{ref} sorğunuzu bir təchizatçı götürdü. İndi qiyməti razılaşdırın.'
	String typeRequestClaimedBody({required Object ref}) => '${ref} sorğunuzu bir təchizatçı götürdü. İndi qiyməti razılaşdırın.';

	/// az: 'Yeni sifariş sorğusu'
	String get typeBookingRequestedTitle => 'Yeni sifariş sorğusu';

	/// az: '{ref} – sizə yeni sifariş sorğusu gəldi.'
	String typeBookingRequestedBody({required Object ref}) => '${ref} – sizə yeni sifariş sorğusu gəldi.';

	/// az: 'Sifarişiniz qəbul edildi'
	String get typeBookingAcceptedTitle => 'Sifarişiniz qəbul edildi';

	/// az: '{ref} qəbul edildi.'
	String typeBookingAcceptedBody({required Object ref}) => '${ref} qəbul edildi.';

	/// az: 'Yeni qiymət təklifi'
	String get typePriceProposedTitle => 'Yeni qiymət təklifi';

	/// az: '{ref} üçün təklif: {price} {currency}. Razılaşın və ya qarşı təklif verin.'
	String typePriceProposedBody({required Object ref, required Object price, required Object currency}) => '${ref} üçün təklif: ${price} ${currency}. Razılaşın və ya qarşı təklif verin.';

	/// az: 'Qiymət razılaşdırıldı'
	String get typePriceAgreedTitle => 'Qiymət razılaşdırıldı';

	/// az: '{ref} üçün qiymət: {price} {currency}.'
	String typePriceAgreedBody({required Object ref, required Object price, required Object currency}) => '${ref} üçün qiymət: ${price} ${currency}.';

	/// az: 'Sifariş ləğv edildi'
	String get typeBookingCancelledTitle => 'Sifariş ləğv edildi';

	/// az: '{ref} müştəri tərəfindən ləğv edildi.'
	String typeBookingCancelledBody({required Object ref}) => '${ref} müştəri tərəfindən ləğv edildi.';

	/// az: 'İş tamamlandı'
	String get typeBookingCompletedTitle => 'İş tamamlandı';

	/// az: '{ref} tamamlandı. Ödəniləcək məbləğ: {price} {currency}.'
	String typeBookingCompletedBody({required Object ref, required Object price, required Object currency}) => '${ref} tamamlandı. Ödəniləcək məbləğ: ${price} ${currency}.';

	/// az: 'Təchizatçı imtina etdi'
	String get typeBookingWithdrawnTitle => 'Təchizatçı imtina etdi';

	/// az: 'Təchizatçı {ref} sifarişindən imtina etdi.'
	String typeBookingWithdrawnBody({required Object ref}) => 'Təchizatçı ${ref} sifarişindən imtina etdi.';

	/// az: 'Sorğunun vaxtı keçdi'
	String get typeBookingExpiredTitle => 'Sorğunun vaxtı keçdi';

	/// az: '{ref} vaxtında qəbul edilmədi və qüvvədən düşdü.'
	String typeBookingExpiredBody({required Object ref}) => '${ref} vaxtında qəbul edilmədi və qüvvədən düşdü.';

	/// az: 'Təsdiq gözləyən elan'
	String get typeListingSubmittedTitle => 'Təsdiq gözləyən elan';

	/// az: '"{title}" yoxlanılmağı gözləyir.'
	String typeListingSubmittedBody({required Object title}) => '"${title}" yoxlanılmağı gözləyir.';

	/// az: 'Elan təsdiqləndi'
	String get typeListingApprovedTitle => 'Elan təsdiqləndi';

	/// az: '"{title}" artıq yayımdadır.'
	String typeListingApprovedBody({required Object title}) => '"${title}" artıq yayımdadır.';

	/// az: 'Elan rədd edildi'
	String get typeListingRejectedTitle => 'Elan rədd edildi';

	/// az: '"{title}" rədd edildi. Düzəliş edib yenidən göndərin.'
	String typeListingRejectedBody({required Object title}) => '"${title}" rədd edildi. Düzəliş edib yenidən göndərin.';
}

// Path: nav
class Translations$nav$az {
	Translations$nav$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Elan'
	String get listing => 'Elan';

	/// az: 'Bron'
	String get booking => 'Bron';

	/// az: 'Sifariş ver'
	String get placeAnOrder => 'Sifariş ver';

	/// az: 'Təsərrüfat əlavə et'
	String get addFarm => 'Təsərrüfat əlavə et';

	/// az: 'Təsərrüfatı redaktə et'
	String get editFarm => 'Təsərrüfatı redaktə et';

	/// az: 'Yeni elan'
	String get newListing => 'Yeni elan';

	/// az: 'Söhbət'
	String get conversation => 'Söhbət';

	/// az: 'Bildirişlər'
	String get notifications => 'Bildirişlər';

	/// az: 'Yaxınlıqdakı sorğular'
	String get requests => 'Yaxınlıqdakı sorğular';

	/// az: 'FermachiAI'
	String get ai => 'FermachiAI';

	/// az: 'FermachiAI'
	String get aiChat => 'FermachiAI';
}

// Path: ai
class Translations$ai$az {
	Translations$ai$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'FermachiAI'
	String get title => 'FermachiAI';

	/// az: 'Təsərrüfatınız üçün AI köməkçi'
	String get subtitle => 'Təsərrüfatınız üçün AI köməkçi';

	/// az: 'FermachiAI-nı aç'
	String get open => 'FermachiAI-nı aç';

	/// az: 'Yeni söhbət'
	String get newChat => 'Yeni söhbət';

	/// az: 'Hələ söhbət yoxdur'
	String get noChats => 'Hələ söhbət yoxdur';

	/// az: 'Təsərrüfatçılıq sualları vermək üçün yeni söhbətə başlayın.'
	String get noChatsHint => 'Təsərrüfatçılıq sualları vermək üçün yeni söhbətə başlayın.';

	/// az: 'Yeni söhbət'
	String get untitled => 'Yeni söhbət';

	/// az: 'İstifadə'
	String get usage => 'İstifadə';

	/// az: '(one) {{count} mesaj} (other) {{count} mesaj}'
	String messageCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(count,
		one: '${count} mesaj',
		other: '${count} mesaj',
	);

	/// az: 'FermachiAI-dan soruşun…'
	String get placeholder => 'FermachiAI-dan soruşun…';

	/// az: 'Göndər'
	String get send => 'Göndər';

	/// az: 'Şəkil əlavə et'
	String get attachImage => 'Şəkil əlavə et';

	/// az: 'Düşünür…'
	String get thinking => 'Düşünür…';

	/// az: 'Söhbəti sil'
	String get delete => 'Söhbəti sil';

	/// az: 'Bu söhbət silinsin?'
	String get deleteConfirm => 'Bu söhbət silinsin?';

	/// az: 'Cavab alınmadı. Yenidən cəhd edin.'
	String get sendFailed => 'Cavab alınmadı. Yenidən cəhd edin.';

	/// az: 'Yenidən cəhd et'
	String get retry => 'Yenidən cəhd et';

	/// az: 'FermachiAI səhv edə bilər. Vacib məsələləri yoxlayın.'
	String get disclaimer => 'FermachiAI səhv edə bilər. Vacib məsələləri yoxlayın.';

	/// az: 'Salam, {name}'
	String greeting({required Object name}) => 'Salam, ${name}';

	/// az: 'Salam!'
	String get greetingAnon => 'Salam!';

	/// az: 'Təsərrüfatınız haqqında nə soruşmaq istəyirsiniz?'
	String get welcomeHint => 'Təsərrüfatınız haqqında nə soruşmaq istəyirsiniz?';

	/// az: 'Gübrələmə'
	String get topicFertilizer => 'Gübrələmə';

	/// az: 'Xəstəliklər'
	String get topicDisease => 'Xəstəliklər';

	/// az: 'Suvarma'
	String get topicIrrigation => 'Suvarma';

	/// az: 'Əkin vaxtı'
	String get topicPlanting => 'Əkin vaxtı';

	/// az: 'Bu gün'
	String get topicToday => 'Bu gün';

	/// az: 'Buğda üçün gübrələmə məsləhəti'
	String get exampleFertilizer => 'Buğda üçün gübrələmə məsləhəti';

	/// az: 'Pomidorda yarpaq xəstəliklərini necə müəyyən edim?'
	String get exampleDisease => 'Pomidorda yarpaq xəstəliklərini necə müəyyən edim?';

	/// az: 'Təsərrüfatım üçün suvarma cədvəli hazırla'
	String get exampleIrrigation => 'Təsərrüfatım üçün suvarma cədvəli hazırla';

	/// az: 'İndiki mövsümdə nə əkmək sərfəlidir?'
	String get examplePlanting => 'İndiki mövsümdə nə əkmək sərfəlidir?';

	/// az: 'Hava proqnozu: "{advice}" Bu hava ilə təsərrüfatımda nə etməliyəm?'
	String weatherPrompt({required Object advice}) => 'Hava proqnozu: "${advice}" Bu hava ilə təsərrüfatımda nə etməliyəm?';

	/// az: 'Bu gün'
	String get historyToday => 'Bu gün';

	/// az: 'Dünən'
	String get historyYesterday => 'Dünən';

	/// az: 'Bu həftə'
	String get historyWeek => 'Bu həftə';

	/// az: 'Əvvəl'
	String get historyEarlier => 'Əvvəl';
}

// Path: equipment
class Translations$equipment$az {
	Translations$equipment$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Texnika'
	String get navTitle => 'Texnika';

	/// az: 'Texnika əlavə et'
	String get navNew => 'Texnika əlavə et';

	/// az: 'Texnikanı redaktə et'
	String get navEdit => 'Texnikanı redaktə et';

	/// az: 'Mənim texnikam'
	String get myEquipment => 'Mənim texnikam';

	/// az: 'Mənim texnikam'
	String get title => 'Mənim texnikam';

	/// az: 'İşləri qəbul etmək üçün texnikanızı qeydiyyatdan keçirin'
	String get subtitle => 'İşləri qəbul etmək üçün texnikanızı qeydiyyatdan keçirin';

	/// az: 'Texnika əlavə et'
	String get add => 'Texnika əlavə et';

	/// az: 'İlk texnikanı əlavə et'
	String get addFirst => 'İlk texnikanı əlavə et';

	/// az: 'Hələ texnika yoxdur'
	String get empty => 'Hələ texnika yoxdur';

	/// az: 'Traktor, dron və ya digər texnikanızı əlavə edin – yalnız uyğun texnikası olanlar həmin işi qəbul edə bilər.'
	String get emptyHint => 'Traktor, dron və ya digər texnikanızı əlavə edin – yalnız uyğun texnikası olanlar həmin işi qəbul edə bilər.';

	/// az: 'Texnikanın növü'
	String get typeLabel => 'Texnikanın növü';

	/// az: 'Növ seçin'
	String get pickType => 'Növ seçin';

	/// az: 'Bu hansı texnikadır?'
	String get typeStepTitle => 'Bu hansı texnikadır?';

	/// az: 'Texnikanın məlumatları'
	String get detailsStepTitle => 'Texnikanın məlumatları';

	/// az: 'Digər'
	String get typeOther => 'Digər';

	/// az: 'Növün adı'
	String get otherTypeLabel => 'Növün adı';

	/// az: 'məs. Kotan, Yük maşını'
	String get otherTypePlaceholder => 'məs. Kotan, Yük maşını';

	/// az: 'Ad / Model'
	String get nameLabel => 'Ad / Model';

	/// az: 'məs. MTZ Belarus 1221.3'
	String get namePlaceholder => 'məs. MTZ Belarus 1221.3';

	/// az: 'Ad tələb olunur'
	String get nameRequired => 'Ad tələb olunur';

	/// az: 'Seriya nömrəsi'
	String get serialLabel => 'Seriya nömrəsi';

	/// az: 'məs. MTZ-1221-0007'
	String get serialPlaceholder => 'məs. MTZ-1221-0007';

	/// az: 'Funksiyalar'
	String get functionsLabel => 'Funksiyalar';

	/// az: 'Bu texnikanın görə biləcəyi işlər'
	String get functionsHint => 'Bu texnikanın görə biləcəyi işlər';

	/// az: '{count} funksiya'
	String functionsCount({required Object count}) => '${count} funksiya';

	/// az: 'GPS izləmə'
	String get trackingLabel => 'GPS izləmə';

	/// az: 'Tezliklə'
	String get trackingComingSoon => 'Tezliklə';

	/// az: 'Canlı GPS izləmə hazırlanır. İndilik məkan əl ilə qeyd olunur.'
	String get trackingNote => 'Canlı GPS izləmə hazırlanır. İndilik məkan əl ilə qeyd olunur.';

	/// az: 'Qeydlər'
	String get notesLabel => 'Qeydlər';

	/// az: 'İstəyə bağlı qeydlər'
	String get notesPlaceholder => 'İstəyə bağlı qeydlər';

	/// az: 'Yadda saxla'
	String get save => 'Yadda saxla';

	/// az: 'Texnikanı sil'
	String get remove => 'Texnikanı sil';

	/// az: 'Bu texnika silinsin?'
	String get deleteConfirm => 'Bu texnika silinsin?';

	/// az: 'Texnika saxlanılmadı'
	String get saveFailed => 'Texnika saxlanılmadı';

	/// az: 'Yalnız {type} sahibləri bu işi qəbul edə bilər'
	String requiresType({required Object type}) => 'Yalnız ${type} sahibləri bu işi qəbul edə bilər';

	/// az: '{type} əlavə et'
	String addToClaim({required Object type}) => '${type} əlavə et';

	/// az: 'Redaktə et'
	String get edit => 'Redaktə et';

	/// az: 'Texpasport'
	String get texpasport => 'Texpasport';

	/// az: 'Traktorun texpasportunu əlavə et.'
	String get texpasportRequired => 'Traktorun texpasportunu əlavə et.';

	/// az: 'Texpasport əlavə et'
	String get addTexpasport => 'Texpasport əlavə et';

	/// az: 'Yoxlanılır'
	String get statusPending => 'Yoxlanılır';

	/// az: 'Rədd edildi'
	String get statusRejected => 'Rədd edildi';

	/// az: 'Təsdiqləndi'
	String get statusApproved => 'Təsdiqləndi';

	/// az: 'Traktorunu yoxlayırıq. Təsdiqlənəndə xəbər verəcəyik.'
	String get checking => 'Traktorunu yoxlayırıq. Təsdiqlənəndə xəbər verəcəyik.';

	/// az: 'Texpasport, ön tərəf'
	String get texpasportFront => 'Texpasport, ön tərəf';

	/// az: 'Texpasport, arxa tərəf'
	String get texpasportBack => 'Texpasport, arxa tərəf';

	/// az: 'Həm ön, həm arxa tərəfin şəklini əlavə et.'
	String get bothSides => 'Həm ön, həm arxa tərəfin şəklini əlavə et.';

	/// az: 'Texpasportun arxa tərəfinin şəklini əlavə et.'
	String get texpasportBackRequired => 'Texpasportun arxa tərəfinin şəklini əlavə et.';

	/// az: 'Ön tərəf'
	String get front => 'Ön tərəf';

	/// az: 'Arxa tərəf'
	String get back => 'Arxa tərəf';
}

// Path: weather
class Translations$weather$az {
	Translations$weather$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hava'
	String get title => 'Hava';

	/// az: '{name} üçün'
	String forFarm({required Object name}) => '${name} üçün';

	/// az: 'Sizin ərazi'
	String get nearYou => 'Sizin ərazi';

	/// az: 'Hiss olunan {t}°'
	String feelsLike({required Object t}) => 'Hiss olunan ${t}°';

	/// az: 'Külək {kmh} km/s'
	String wind({required Object kmh}) => 'Külək ${kmh} km/s';

	/// az: 'Rütubət {pct}%'
	String humidity({required Object pct}) => 'Rütubət ${pct}%';

	/// az: 'Yağış ehtimalı {pct}%'
	String rainChance({required Object pct}) => 'Yağış ehtimalı ${pct}%';

	/// az: 'Gecə {t}°'
	String nightLow({required Object t}) => 'Gecə ${t}°';

	/// az: 'Növbəti günlər'
	String get outlook => 'Növbəti günlər';

	/// az: 'Bu gün'
	String get today => 'Bu gün';

	/// az: 'Sabah'
	String get tomorrow => 'Sabah';

	/// az: 'Təsərrüfat əlavə edin ki, hava proqnozunu göstərək.'
	String get noLocation => 'Təsərrüfat əlavə edin ki, hava proqnozunu göstərək.';

	/// az: 'Hava proqnozu'
	String get askTitle => 'Hava proqnozu';

	/// az: 'Təsərrüfatınız yoxdur. Cihazın yerini istifadə edək?'
	String get askBlurb => 'Təsərrüfatınız yoxdur. Cihazın yerini istifadə edək?';

	/// az: 'Yerimi göstər'
	String get askAction => 'Yerimi göstər';

	/// az: 'Yer icazəsi verilmədi. Təsərrüfat əlavə edə bilərsiniz.'
	String get askDenied => 'Yer icazəsi verilmədi. Təsərrüfat əlavə edə bilərsiniz.';

	/// az: 'Hava məlumatı hazırda əlçatan deyil.'
	String get unavailable => 'Hava məlumatı hazırda əlçatan deyil.';

	/// az: 'Mənbə: OpenWeather'
	String get attribution => 'Mənbə: OpenWeather';

	/// az: 'Aydın'
	String get conditionClear => 'Aydın';

	/// az: 'Az buludlu'
	String get conditionPartlyCloudy => 'Az buludlu';

	/// az: 'Buludlu'
	String get conditionCloudy => 'Buludlu';

	/// az: 'Yağışlı'
	String get conditionRain => 'Yağışlı';

	/// az: 'Tufanlı'
	String get conditionStorm => 'Tufanlı';

	/// az: 'Qarlı'
	String get conditionSnow => 'Qarlı';

	/// az: 'Dumanlı'
	String get conditionFog => 'Dumanlı';
}

// Path: auction
class Translations$auction$az {
	Translations$auction$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hərrac'
	String get title => 'Hərrac';

	/// az: 'Texnika, məhsul və mal-qara lotları'
	String get subtitle => 'Texnika, məhsul və mal-qara lotları';

	/// az: 'Hərraclar'
	String get sales => 'Hərraclar';

	/// az: 'Hərrac'
	String get saleTitle => 'Hərrac';

	/// az: 'Növbəti hərrac'
	String get upcomingSale => 'Növbəti hərrac';

	/// az: 'Planlaşdırılmış hərrac yoxdur.'
	String get salesEmpty => 'Planlaşdırılmış hərrac yoxdur.';

	/// az: 'Hərraca qalıb'
	String get saleStartsIn => 'Hərraca qalıb';

	/// az: 'Bağlanmasına qalıb'
	String get saleEndsIn => 'Bağlanmasına qalıb';

	/// az: '(one) {{n} lot} (other) {{n} lot}'
	String saleLots({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} lot',
		other: '${n} lot',
	);

	/// az: 'Yer'
	String get saleLocation => 'Yer';

	/// az: 'Baxış'
	String get saleInspection => 'Baxış';

	/// az: 'Kataloq'
	String get saleCatalogue => 'Kataloq';

	/// az: 'Hərrac bitib'
	String get saleClosed => 'Hərrac bitib';

	/// az: 'Hərrac gedir'
	String get saleOpen => 'Hərrac gedir';

	/// az: 'Hərraca bax'
	String get viewSale => 'Hərraca bax';

	/// az: 'Lotlara bax'
	String get viewLots => 'Lotlara bax';

	/// az: 'Lot {n}'
	String lotNumber({required Object n}) => 'Lot ${n}';

	/// az: 'Hərracda'
	String get inSale => 'Hərracda';

	/// az: 'Lotlar növbə ilə, hər biri bir neçə dəqiqə arayla bağlanır.'
	String get closesInOrder => 'Lotlar növbə ilə, hər biri bir neçə dəqiqə arayla bağlanır.';

	/// az: 'Dərhal al'
	String get buyNow => 'Dərhal al';

	/// az: 'Dərhal al qiyməti'
	String get buyNowPrice => 'Dərhal al qiyməti';

	/// az: 'Hərracı gözləmədən indi götürün. İlk təklif veriləndən sonra bu təklif qalxır.'
	String get buyNowHint => 'Hərracı gözləmədən indi götürün. İlk təklif veriləndən sonra bu təklif qalxır.';

	/// az: 'Lot {price} qiymətinə alınsın? Sifariş dərhal yaradılacaq.'
	String buyNowConfirm({required Object price}) => 'Lot ${price} qiymətinə alınsın? Sifariş dərhal yaradılacaq.';

	/// az: 'Dərhal alındı'
	String get bought => 'Dərhal alındı';

	/// az: 'Lotun vəziyyəti'
	String get grade => 'Lotun vəziyyəti';

	/// az: 'İşlək / təmir olunan'
	String get gradeReparable => 'İşlək / təmir olunan';

	/// az: 'Hissələr üçün'
	String get gradeParts => 'Hissələr üçün';

	/// az: 'Metal qırıntı'
	String get gradeScrap => 'Metal qırıntı';

	/// az: 'İşləyir və ya kiçik təmirlə işləyəcək.'
	String get gradeReparableHint => 'İşləyir və ya kiçik təmirlə işləyəcək.';

	/// az: 'İşləmir, sökülmə üçün donor.'
	String get gradePartsHint => 'İşləmir, sökülmə üçün donor.';

	/// az: 'Bərpa olunmur, çəki ilə satılır.'
	String get gradeScrapHint => 'Bərpa olunmur, çəki ilə satılır.';

	/// az: 'Texnika məlumatları'
	String get machine => 'Texnika məlumatları';

	/// az: 'Marka'
	String get make => 'Marka';

	/// az: 'Model'
	String get model => 'Model';

	/// az: 'Buraxılış ili'
	String get year => 'Buraxılış ili';

	/// az: 'Motosaat'
	String get hours => 'Motosaat';

	/// az: 'Seriya nömrəsi'
	String get serialNumber => 'Seriya nömrəsi';

	/// az: 'Texniki xidmət tarixçəsi'
	String get maintenance => 'Texniki xidmət tarixçəsi';

	/// az: 'Əsas qovşaqların vəziyyəti'
	String get condition => 'Əsas qovşaqların vəziyyəti';

	/// az: 'Lot müstəqil baxışdan keçib.'
	String get conditionHint => 'Lot müstəqil baxışdan keçib.';

	/// az: 'Mühərrik'
	String get componentEngine => 'Mühərrik';

	/// az: 'Transmissiya'
	String get componentTransmission => 'Transmissiya';

	/// az: 'Hidravlika'
	String get componentHydraulics => 'Hidravlika';

	/// az: 'Xodovoy hissə'
	String get componentUndercarriage => 'Xodovoy hissə';

	/// az: 'Kabin və elektrik'
	String get componentCabElectrics => 'Kabin və elektrik';

	/// az: 'Təkərlər'
	String get componentTyres => 'Təkərlər';

	/// az: 'İşləyir'
	String get ratingWorks => 'İşləyir';

	/// az: 'Təmir tələb edir'
	String get ratingRepair => 'Təmir tələb edir';

	/// az: 'İşləmir'
	String get ratingBroken => 'İşləmir';

	/// az: 'Yoxlanılmayıb'
	String get ratingUnknown => 'Yoxlanılmayıb';

	/// az: 'SIMA ilə təsdiq'
	String get simaTitle => 'SIMA ilə təsdiq';

	/// az: 'Təklif vermək üçün şəxsiyyətinizi SIMA ilə təsdiqləyin. Qeydiyyat və baxış üçün lazım deyil.'
	String get simaWhy => 'Təklif vermək üçün şəxsiyyətinizi SIMA ilə təsdiqləyin. Qeydiyyat və baxış üçün lazım deyil.';

	/// az: 'SIMA ilə təsdiqlə'
	String get simaStart => 'SIMA ilə təsdiqlə';

	/// az: 'SIMA tətbiqində təsdiqləyin'
	String get simaWaiting => 'SIMA tətbiqində təsdiqləyin';

	/// az: 'Təsdiq kodu: {code}'
	String simaCode({required Object code}) => 'Təsdiq kodu: ${code}';

	/// az: 'Təsdiqlədim'
	String get simaConfirm => 'Təsdiqlədim';

	/// az: 'Şəxsiyyət təsdiqləndi'
	String get simaDone => 'Şəxsiyyət təsdiqləndi';

	/// az: 'Təsdiq alınmadı. Yenidən cəhd edin.'
	String get simaFailed => 'Təsdiq alınmadı. Yenidən cəhd edin.';

	/// az: 'SIMA ilə təsdiqlənib'
	String get simaVerified => 'SIMA ilə təsdiqlənib';

	/// az: 'Alış alınmadı'
	String get couldNotBuy => 'Alış alınmadı';

	/// az: 'Hərraclarım'
	String get mine => 'Hərraclarım';

	/// az: 'Lot'
	String get lot => 'Lot';

	/// az: 'Gedir'
	String get tabLive => 'Gedir';

	/// az: 'Başlayacaq'
	String get tabScheduled => 'Başlayacaq';

	/// az: 'Bitmiş'
	String get tabEnded => 'Bitmiş';

	/// az: 'Tezliklə bitir'
	String get sortEnding => 'Tezliklə bitir';

	/// az: 'Yeni'
	String get sortNewest => 'Yeni';

	/// az: 'Ucuzdan'
	String get sortPriceAsc => 'Ucuzdan';

	/// az: 'Bahadan'
	String get sortPriceDesc => 'Bahadan';

	/// az: 'Lot axtarın'
	String get searchPlaceholder => 'Lot axtarın';

	/// az: 'Lot tapılmadı'
	String get nothingFound => 'Lot tapılmadı';

	/// az: 'Başqa kateqoriya və ya axtarış sözü sınayın.'
	String get tryDifferent => 'Başqa kateqoriya və ya axtarış sözü sınayın.';

	/// az: 'Cari təklif'
	String get currentBid => 'Cari təklif';

	/// az: 'Başlanğıc qiymət'
	String get startingPrice => 'Başlanğıc qiymət';

	/// az: 'Hələ təklif yoxdur'
	String get noBidsYet => 'Hələ təklif yoxdur';

	/// az: '(one) {{n} təklif} (other) {{n} təklif}'
	String bids({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} təklif',
		other: '${n} təklif',
	);

	/// az: '(one) {{n} təklifçi} (other) {{n} təklifçi}'
	String bidders({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} təklifçi',
		other: '${n} təklifçi',
	);

	/// az: 'Bitir'
	String get endsIn => 'Bitir';

	/// az: 'Başlayır'
	String get startsIn => 'Başlayır';

	/// az: 'Bitdi'
	String get ended => 'Bitdi';

	/// az: 'Vaxt uzadıldı'
	String get extended => 'Vaxt uzadıldı';

	/// az: 'g'
	String get dayShort => 'g';

	/// az: 's'
	String get hourShort => 's';

	/// az: 'd'
	String get minuteShort => 'd';

	/// az: 'Rezerv qiymətə çatıb'
	String get reserveMet => 'Rezerv qiymətə çatıb';

	/// az: 'Rezerv qiymətə çatmayıb'
	String get reserveNotMet => 'Rezerv qiymətə çatmayıb';

	/// az: 'Rezerv qiymət'
	String get reservePrice => 'Rezerv qiymət';

	/// az: 'Təklif ver'
	String get placeBid => 'Təklif ver';

	/// az: 'Maksimum təklifiniz (₼)'
	String get yourMax => 'Maksimum təklifiniz (₼)';

	/// az: 'Sistem sizin üçün yalnız lazım olan minimumu təklif edir.'
	String get yourMaxHint => 'Sistem sizin üçün yalnız lazım olan minimumu təklif edir.';

	/// az: 'Minimum: {price}'
	String minNext({required Object price}) => 'Minimum: ${price}';

	/// az: 'Siz öndəsiniz'
	String get youLead => 'Siz öndəsiniz';

	/// az: 'Təklifiniz keçildi'
	String get outbid => 'Təklifiniz keçildi';

	/// az: 'Eyni məbləğ daha əvvəl verilib'
	String get tieLost => 'Eyni məbləğ daha əvvəl verilib';

	/// az: 'Maksimumunuz artırıldı'
	String get raised => 'Maksimumunuz artırıldı';

	/// az: 'Maksimumunuz: {price}'
	String yourMaxIs({required Object price}) => 'Maksimumunuz: ${price}';

	/// az: 'Təkliflər qətidir və geri götürülmür.'
	String get bidsFinal => 'Təkliflər qətidir və geri götürülmür.';

	/// az: 'Təklifçi {n}'
	String bidderAlias({required Object n}) => 'Təklifçi ${n}';

	/// az: 'Siz'
	String get you => 'Siz';

	/// az: 'avto'
	String get auto => 'avto';

	/// az: 'Təklif tarixçəsi'
	String get history => 'Təklif tarixçəsi';

	/// az: 'Hələ təklif verilməyib.'
	String get noHistory => 'Hələ təklif verilməyib.';

	/// az: 'Hamısını göstər'
	String get showAll => 'Hamısını göstər';

	/// az: 'İzlə'
	String get watch => 'İzlə';

	/// az: 'İzlənilir'
	String get watching => 'İzlənilir';

	/// az: 'Admin kimi baxa bilərsiniz, təklif verə bilməzsiniz.'
	String get adminBrowseOnly => 'Admin kimi baxa bilərsiniz, təklif verə bilməzsiniz.';

	/// az: 'Öz lotunuza təklif verə bilməzsiniz.'
	String get sellerCannotBid => 'Öz lotunuza təklif verə bilməzsiniz.';

	/// az: 'Satıcı'
	String get seller => 'Satıcı';

	/// az: 'Son qiymət'
	String get hammer => 'Son qiymət';

	/// az: '(one) {{n} canlı lot} (other) {{n} canlı lot}'
	String liveCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} canlı lot',
		other: '${n} canlı lot',
	);

	/// az: 'Hərraclara bax'
	String get browse => 'Hərraclara bax';

	/// az: 'Hərracı qazandınız'
	String get won => 'Hərracı qazandınız';

	/// az: 'Lot başqa təklifçiyə satıldı'
	String get lost => 'Lot başqa təklifçiyə satıldı';

	/// az: 'Lot satıldı'
	String get soldTitle => 'Lot satıldı';

	/// az: 'Ödəniş müddəti: {date}'
	String payBy({required Object date}) => 'Ödəniş müddəti: ${date}';

	/// az: 'Ödənişə keç'
	String get goToOrder => 'Ödənişə keç';

	/// az: 'Hərrac sifarişi'
	String get orderFromAuction => 'Hərrac sifarişi';

	/// az: 'Ödəniş müddəti'
	String get paymentDue => 'Ödəniş müddəti';

	/// az: 'Ən yüksək təklifi qəbul edirsiniz?'
	String get sellerDecision => 'Ən yüksək təklifi qəbul edirsiniz?';

	/// az: 'Qərar müddəti: {date}'
	String decisionUntil({required Object date}) => 'Qərar müddəti: ${date}';

	/// az: 'Təklifi qəbul et'
	String get acceptTopBid => 'Təklifi qəbul et';

	/// az: 'Ən yüksək təklif qəbul edilsin? Sifariş yaradılacaq.'
	String get acceptConfirm => 'Ən yüksək təklif qəbul edilsin? Sifariş yaradılacaq.';

	/// az: 'İmtina et'
	String get declineTopBid => 'İmtina et';

	/// az: 'Təklifdən imtina edilsin? Lot satılmamış qalacaq.'
	String get declineConfirm => 'Təklifdən imtina edilsin? Lot satılmamış qalacaq.';

	/// az: 'Hərracı ləğv et'
	String get cancel => 'Hərracı ləğv et';

	/// az: 'Hərrac ləğv edilsin?'
	String get cancelConfirm => 'Hərrac ləğv edilsin?';

	/// az: 'Yenidən hərraca çıxar'
	String get relist => 'Yenidən hərraca çıxar';

	/// az: 'Cəhd {used} / {allowed}'
	String attempts({required Object used, required Object allowed}) => 'Cəhd ${used} / ${allowed}';

	/// az: '{n} cəhd qalıb'
	String attemptsLeft({required Object n}) => '${n} cəhd qalıb';

	/// az: 'Cəhdlər bitib'
	String get attemptsNone => 'Cəhdlər bitib';

	/// az: 'Lot yenidən hərraca çıxarılsın?'
	String get relistConfirm => 'Lot yenidən hərraca çıxarılsın?';

	/// az: 'Təklif göndərilmədi'
	String get couldNotBid => 'Təklif göndərilmədi';

	/// az: 'Təsdiq gözləyir'
	String get statusDraft => 'Təsdiq gözləyir';

	/// az: 'Planlaşdırılıb'
	String get statusScheduled => 'Planlaşdırılıb';

	/// az: 'Gedir'
	String get statusLive => 'Gedir';

	/// az: 'Satıldı'
	String get statusSold => 'Satıldı';

	/// az: 'Rezervə çatmadı'
	String get statusReserveNotMet => 'Rezervə çatmadı';

	/// az: 'Satılmadı'
	String get statusUnsold => 'Satılmadı';

	/// az: 'Ləğv edildi'
	String get statusCancelled => 'Ləğv edildi';

	/// az: 'Ödənilmədi'
	String get statusUnpaid => 'Ödənilmədi';

	/// az: 'Satıram'
	String get mineSelling => 'Satıram';

	/// az: 'Təklif verirəm'
	String get mineBidding => 'Təklif verirəm';

	/// az: 'İzləyirəm'
	String get mineWatching => 'İzləyirəm';

	/// az: 'Burada hələ lot yoxdur.'
	String get mineEmpty => 'Burada hələ lot yoxdur.';

	/// az: 'Satış üsulu'
	String get saleMode => 'Satış üsulu';

	/// az: 'Sabit qiymət'
	String get saleFixed => 'Sabit qiymət';

	/// az: 'Hərrac'
	String get saleAuction => 'Hərrac';

	/// az: 'Alıcılar təklif verir, ən yüksək təklif qazanır.'
	String get saleAuctionHint => 'Alıcılar təklif verir, ən yüksək təklif qazanır.';

	/// az: 'Başlanğıc qiymət (₼)'
	String get formStartingPrice => 'Başlanğıc qiymət (₼)';

	/// az: 'Rezerv qiymət (₼)'
	String get formReservePrice => 'Rezerv qiymət (₼)';

	/// az: 'Gizli minimum. Çatılmasa satmaya bilərsiniz. Boş qalsa rezerv yoxdur.'
	String get formReserveHint => 'Gizli minimum. Çatılmasa satmaya bilərsiniz. Boş qalsa rezerv yoxdur.';

	/// az: 'Müddət'
	String get formDuration => 'Müddət';

	/// az: '{n} gün'
	String formDays({required Object n}) => '${n} gün';

	/// az: 'Komissiya: satış qiymətinin 5%-i, satıcıdan tutulur.'
	String get formCommission => 'Komissiya: satış qiymətinin 5%-i, satıcıdan tutulur.';

	/// az: 'Hərrac admin təsdiqindən sonra başlayacaq.'
	String get formStartsAfterApproval => 'Hərrac admin təsdiqindən sonra başlayacaq.';

	/// az: 'Hərrac gedərkən elan dəyişdirilə bilməz.'
	String get formLocked => 'Hərrac gedərkən elan dəyişdirilə bilməz.';

	/// az: 'Lot miqdarı'
	String get lotQuantity => 'Lot miqdarı';

	/// az: 'Hərraca çıxar'
	String get sellByAuction => 'Hərraca çıxar';

	/// az: 'Başlama vaxtı'
	String get formScheduledStart => 'Başlama vaxtı';

	/// az: 'Təsdiqdən sonra'
	String get formAfterApproval => 'Təsdiqdən sonra';

	/// az: 'Vaxt seç'
	String get formPickTime => 'Vaxt seç';

	/// az: 'Ayrıca'
	String get formOwnTiming => 'Ayrıca';
}

// Path: priceUnitOption
class Translations$priceUnitOption$az {
	Translations$priceUnitOption$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Saatlıq'
	String get per_hour => 'Saatlıq';

	/// az: 'Günlük'
	String get per_day => 'Günlük';

	/// az: 'Hektara görə'
	String get per_hectare => 'Hektara görə';

	/// az: 'Reysə görə'
	String get per_trip => 'Reysə görə';

	/// az: 'Ədədə görə'
	String get per_item => 'Ədədə görə';

	/// az: 'Kiloqrama görə'
	String get per_kg => 'Kiloqrama görə';
}

// Path: card
class Translations$card$az {
	Translations$card$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Sifariş'
	String get order => 'Sifariş';
}

// Path: news
class Translations$news$az {
	Translations$news$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Aqrar xəbərlər'
	String get title => 'Aqrar xəbərlər';

	/// az: 'Kənd təsərrüfatı xəbərləri'
	String get subtitle => 'Kənd təsərrüfatı xəbərləri';

	/// az: 'Hələ xəbər yoxdur.'
	String get empty => 'Hələ xəbər yoxdur.';

	/// az: 'Xəbər tapılmadı.'
	String get notFound => 'Xəbər tapılmadı.';

	/// az: 'Mənbə'
	String get source => 'Mənbə';

	/// az: 'Digər xəbərlər'
	String get more => 'Digər xəbərlər';
}

// Path: accountTypes
class Translations$accountTypes$az {
	Translations$accountTypes$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hesab növləri'
	String get title => 'Hesab növləri';

	/// az: 'Bir neçəsini seçə bilərsiniz.'
	String get hint => 'Bir neçəsini seçə bilərsiniz.';

	/// az: 'Sənədlər lazımdır'
	String get statusNone => 'Sənədlər lazımdır';

	/// az: 'Yoxlanılır'
	String get statusPending => 'Yoxlanılır';

	/// az: 'Təsdiqləndi'
	String get statusApproved => 'Təsdiqləndi';

	/// az: 'Rədd edildi'
	String get statusRejected => 'Rədd edildi';

	/// az: 'Tamamla'
	String get complete => 'Tamamla';

	/// az: 'Düzəlt'
	String get edit => 'Düzəlt';

	/// az: 'Səbəb: {reason}'
	String reason({required Object reason}) => 'Səbəb: ${reason}';

	/// az: 'Ən azı bir hesab növü seçin.'
	String get atLeastOne => 'Ən azı bir hesab növü seçin.';

	/// az: 'Özüm sürürəm'
	String get drivesSelf => 'Özüm sürürəm';
}

// Path: ownerSetup
class Translations$ownerSetup$az {
	Translations$ownerSetup$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hesabını tamamla'
	String get title => 'Hesabını tamamla';

	/// az: 'Yoxlayıb təsdiqləyək, sonra yaxın işləri görəcəksiniz.'
	String get intro => 'Yoxlayıb təsdiqləyək, sonra yaxın işləri görəcəksiniz.';

	/// az: 'Şirkətin adı'
	String get businessName => 'Şirkətin adı';

	/// az: 'Məsələn, Aqro Park MMC'
	String get businessNamePlaceholder => 'Məsələn, Aqro Park MMC';

	/// az: 'VÖEN'
	String get voen => 'VÖEN';

	/// az: 'Yoxlamaya göndər'
	String get submit => 'Yoxlamaya göndər';

	/// az: 'Göndərildi. Yoxlanılır.'
	String get sent => 'Göndərildi. Yoxlanılır.';

	/// az: 'Traktorunu əlavə et'
	String get addTractor => 'Traktorunu əlavə et';

	/// az: 'Traktorlarım'
	String get myTractors => 'Traktorlarım';

	/// az: 'Kim kimi işləyirsiniz?'
	String get kindLabel => 'Kim kimi işləyirsiniz?';

	/// az: 'Şirkət'
	String get kindCompany => 'Şirkət';

	/// az: 'Fərdi şəxs'
	String get kindPerson => 'Fərdi şəxs';

	/// az: 'FİN kod'
	String get fin => 'FİN kod';

	/// az: 'Şəxsiyyət vəsiqəsində 7 simvol'
	String get finHint => 'Şəxsiyyət vəsiqəsində 7 simvol';

	/// az: 'Şəxsiyyət vəsiqəsinin şəkli'
	String get idPhoto => 'Şəxsiyyət vəsiqəsinin şəkli';

	/// az: 'Traktoru özüm sürürəm'
	String get drivesSelf => 'Traktoru özüm sürürəm';

	/// az: 'Söndürün, əgər işi sürücünüz görəcək.'
	String get drivesSelfHint => 'Söndürün, əgər işi sürücünüz görəcək.';

	/// az: 'Traktor sürücülük vəsiqəsinin şəkli'
	String get licencePhoto => 'Traktor sürücülük vəsiqəsinin şəkli';

	/// az: 'Şəkil əlavə et'
	String get addPhoto => 'Şəkil əlavə et';

	/// az: 'Şəkli dəyiş'
	String get changePhoto => 'Şəkli dəyiş';

	/// az: 'Sənədləri yalnız Fermachi komandası görür.'
	String get privacy => 'Sənədləri yalnız Fermachi komandası görür.';

	/// az: 'Şəxsiyyət vəsiqəsinin şəklini əlavə edin.'
	String get needId => 'Şəxsiyyət vəsiqəsinin şəklini əlavə edin.';

	/// az: 'Sürücülük vəsiqəsinin şəklini əlavə edin.'
	String get needLicence => 'Sürücülük vəsiqəsinin şəklini əlavə edin.';

	/// az: 'Göndərildi'
	String get sentTitle => 'Göndərildi';

	/// az: 'Yoxlayırıq. Təsdiqləyəndə bildiriş gələcək. Bu vaxt traktorunuzu əlavə edin.'
	String get sentBody => 'Yoxlayırıq. Təsdiqləyəndə bildiriş gələcək. Bu vaxt traktorunuzu əlavə edin.';

	/// az: 'Sonra'
	String get later => 'Sonra';
}

// Path: operatorSetup
class Translations$operatorSetup$az {
	Translations$operatorSetup$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Operator profili'
	String get title => 'Operator profili';

	/// az: 'Yoxlandıqdan sonra sahiblər sizi işlərə dəvət edə biləcək.'
	String get intro => 'Yoxlandıqdan sonra sahiblər sizi işlərə dəvət edə biləcək.';

	/// az: 'Hansı texnikanı sürürsünüz?'
	String get machines => 'Hansı texnikanı sürürsünüz?';

	/// az: 'Təcrübə (il)'
	String get experience => 'Təcrübə (il)';

	/// az: 'Traktor sürücülük vəsiqəsinin seriya və nömrəsi'
	String get licenceNumber => 'Traktor sürücülük vəsiqəsinin seriya və nömrəsi';

	/// az: 'Kənd Təsərrüfatı Nazirliyinin verdiyi vəsiqə, məs. SV 123456'
	String get licenceNumberHint => 'Kənd Təsərrüfatı Nazirliyinin verdiyi vəsiqə, məs. SV 123456';

	/// az: 'Traktor sürücülük vəsiqəsinin şəkli'
	String get licencePhoto => 'Traktor sürücülük vəsiqəsinin şəkli';

	/// az: 'Şəkil əlavə et'
	String get addPhoto => 'Şəkil əlavə et';

	/// az: 'Şəkli dəyiş'
	String get changePhoto => 'Şəkli dəyiş';

	/// az: 'Nə qədər uzağa gedə bilərsiniz (km)'
	String get radius => 'Nə qədər uzağa gedə bilərsiniz (km)';

	/// az: 'İş qəbul edirəm'
	String get available => 'İş qəbul edirəm';

	/// az: 'Minimum haqq (₼/ha)'
	String get minRate => 'Minimum haqq (₼/ha)';

	/// az: 'Özünüz haqqında'
	String get bio => 'Özünüz haqqında';

	/// az: 'Yadda saxla və göndər'
	String get save => 'Yadda saxla və göndər';

	/// az: 'Yadda saxlandı'
	String get saved => 'Yadda saxlandı';

	/// az: 'Vəsiqənin şəklini əlavə edin.'
	String get needPhoto => 'Vəsiqənin şəklini əlavə edin.';

	/// az: 'Vəsiqənin seriya və nömrəsini yazın.'
	String get needLicenceNumber => 'Vəsiqənin seriya və nömrəsini yazın.';

	/// az: 'Ən azı bir texnika növü seçin.'
	String get needMachine => 'Ən azı bir texnika növü seçin.';

	/// az: 'Sonra'
	String get later => 'Sonra';
}

// Path: tractorForm
class Translations$tractorForm$az {
	Translations$tractorForm$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Traktorun məlumatları'
	String get details => 'Traktorun məlumatları';

	/// az: 'Marka'
	String get make => 'Marka';

	/// az: 'Model'
	String get model => 'Model';

	/// az: 'Buraxılış ili'
	String get year => 'Buraxılış ili';

	/// az: 'At gücü'
	String get horsepower => 'At gücü';

	/// az: 'Dövlət nömrəsi'
	String get plate => 'Dövlət nömrəsi';

	/// az: 'Baza yeri'
	String get base => 'Baza yeri';

	/// az: 'Traktor işə buradan çıxır.'
	String get baseHint => 'Traktor işə buradan çıxır.';

	/// az: 'Xidmət radiusu (km)'
	String get radius => 'Xidmət radiusu (km)';

	/// az: 'İşlər və qiymətlər'
	String get works => 'İşlər və qiymətlər';

	/// az: 'Gördüyü işləri seçin və qiymət yazın.'
	String get worksHint => 'Gördüyü işləri seçin və qiymət yazın.';

	/// az: '₼/ha'
	String get pricePerHa => '₼/ha';

	/// az: 'ha/gün'
	String get haPerDay => 'ha/gün';

	/// az: 'Orta qiymət {price} ₼/ha'
	String reference({required Object price}) => 'Orta qiymət ${price} ₼/ha';

	/// az: '(one) {{n} iş} (other) {{n} iş}'
	String worksCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} iş',
		other: '${n} iş',
	);
}

// Path: tractorJob
class Translations$tractorJob$az {
	Translations$tractorJob$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Traktor sifariş et'
	String get orderTitle => 'Traktor sifariş et';

	/// az: 'Traktor sifarişi'
	String get orderShort => 'Traktor sifarişi';

	/// az: 'Hansı iş?'
	String get stepWork => 'Hansı iş?';

	/// az: 'Orta qiymət {price} ₼/ha'
	String referencePrice({required Object price}) => 'Orta qiymət ${price} ₼/ha';

	/// az: 'Təsərrüfat'
	String get farm => 'Təsərrüfat';

	/// az: 'Xəritədə yer seçin'
	String get pickOnMap => 'Xəritədə yer seçin';

	/// az: 'və ya xəritədə yer seçin'
	String get orPickOnMap => 'və ya xəritədə yer seçin';

	/// az: 'Sahə (ha)'
	String get hectares => 'Sahə (ha)';

	/// az: 'Təsərrüfatdan götürüldü, dəyişə bilərsiniz.'
	String get hectaresHint => 'Təsərrüfatdan götürüldü, dəyişə bilərsiniz.';

	/// az: 'Tarix aralığı'
	String get window => 'Tarix aralığı';

	/// az: 'İş bu müddətdə görülməlidir. Ən çox 60 gün.'
	String get windowHint => 'İş bu müddətdə görülməlidir. Ən çox 60 gün.';

	/// az: 'Tarixləri seçin'
	String get pickDates => 'Tarixləri seçin';

	/// az: 'Hektara qiymət aralığı (₼)'
	String get priceRange => 'Hektara qiymət aralığı (₼)';

	/// az: 'Ən az'
	String get priceMin => 'Ən az';

	/// az: 'Ən çox'
	String get priceMax => 'Ən çox';

	/// az: 'Orta qiymətə görə dolduruldu.'
	String get priceHint => 'Orta qiymətə görə dolduruldu.';

	/// az: 'Qeyd'
	String get notes => 'Qeyd';

	/// az: 'Torpaq, giriş yolu və ya başqa vacib məlumat'
	String get notesPlaceholder => 'Torpaq, giriş yolu və ya başqa vacib məlumat';

	/// az: 'Sifarişi göndər'
	String get submit => 'Sifarişi göndər';

	/// az: 'Sifariş göndərildi. Təkliflər gələcək.'
	String get posted => 'Sifariş göndərildi. Təkliflər gələcək.';

	/// az: 'Təsərrüfat seçin və ya xəritədə yer göstərin.'
	String get needFarmOrPin => 'Təsərrüfat seçin və ya xəritədə yer göstərin.';

	/// az: 'Sahəni yazın.'
	String get needHectares => 'Sahəni yazın.';

	/// az: 'Tarix aralığını seçin.'
	String get needWindow => 'Tarix aralığını seçin.';

	/// az: 'Traktor sifarişi tezliklə açılacaq.'
	String get notOpen => 'Traktor sifarişi tezliklə açılacaq.';

	Map<String, String> get stage => {
		'open': 'Traktor axtarılır',
		'needs_operator': 'Sürücü seçilir',
		'awaiting_funding': 'Ödəniş gözlənilir',
		'ready': 'Hazırdır',
		'in_progress': 'İş gedir',
		'awaiting_confirmation': 'Təsdiq gözlənilir',
		'completed': 'Tamamlandı',
		'cancelled': 'Ləğv edildi',
		'awaiting_bank': 'Köçürmə yoxlanılır',
	};

	/// az: 'Təkliflər'
	String get offers => 'Təkliflər';

	/// az: 'Hələ təklif yoxdur. Yaxınlıqdakı traktor sahiblərinə xəbər verdik.'
	String get noOffers => 'Hələ təklif yoxdur. Yaxınlıqdakı traktor sahiblərinə xəbər verdik.';

	/// az: 'Qiymət'
	String get sortPrice => 'Qiymət';

	/// az: 'Tez başlayan'
	String get sortDate => 'Tez başlayan';

	/// az: 'Reytinq'
	String get sortRating => 'Reytinq';

	/// az: 'Aralıqdan kənar'
	String get outsideRange => 'Aralıqdan kənar';

	/// az: 'Cəmi'
	String get total => 'Cəmi';

	/// az: '{price} ₼/ha'
	String perHa({required Object price}) => '${price} ₼/ha';

	/// az: 'Qəbul et'
	String get accept => 'Qəbul et';

	/// az: 'Bu təklifi qəbul edirsiniz?'
	String get acceptTitle => 'Bu təklifi qəbul edirsiniz?';

	/// az: 'Digər təkliflər rədd ediləcək.'
	String get acceptBody => 'Digər təkliflər rədd ediləcək.';

	/// az: 'Sahə'
	String get area => 'Sahə';

	/// az: 'Razılaşdırılan qiymət'
	String get agreed => 'Razılaşdırılan qiymət';

	/// az: 'İş günləri'
	String get workDays => 'İş günləri';

	/// az: 'Traktor'
	String get tractor => 'Traktor';

	/// az: 'Traktor sahibi'
	String get owner => 'Traktor sahibi';

	/// az: 'Fermer'
	String get farmer => 'Fermer';

	/// az: 'Tarixi dəyiş'
	String get proposeDates => 'Tarixi dəyiş';

	/// az: 'Yeni tarix təklifi: {dates}'
	String proposedDates({required Object dates}) => 'Yeni tarix təklifi: ${dates}';

	/// az: 'Razıyam'
	String get agreeDates => 'Razıyam';

	/// az: 'Cavab gözlənilir'
	String get waitingDates => 'Cavab gözlənilir';

	/// az: 'Ödəniş son tarixi: {date}'
	String fundingDue({required Object date}) => 'Ödəniş son tarixi: ${date}';

	/// az: 'İşlər'
	String get nearbyTitle => 'İşlər';

	/// az: 'Hələ açıq iş yoxdur.'
	String get nearbyEmpty => 'Hələ açıq iş yoxdur.';

	/// az: 'Hesabın təsdiqlənəndən sonra işləri görəcəksən.'
	String get notApprovedOwner => 'Hesabın təsdiqlənəndən sonra işləri görəcəksən.';

	/// az: 'Hamısı'
	String get allServices => 'Hamısı';

	/// az: '{km} km'
	String distance({required Object km}) => '${km} km';

	/// az: 'Fermer: {min}–{max} ₼/ha'
	String farmerRange({required Object min, required Object max}) => 'Fermer: ${min}–${max} ₼/ha';

	/// az: 'Sizin qiymət: {price} ₼/ha'
	String myRate({required Object price}) => 'Sizin qiymət: ${price} ₼/ha';

	/// az: '(one) {{n} təklif} (other) {{n} təklif}'
	String offersSoFar({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} təklif',
		other: '${n} təklif',
	);

	/// az: 'Təklif göndər'
	String get sendOffer => 'Təklif göndər';

	/// az: 'Təklifi dəyiş'
	String get editOffer => 'Təklifi dəyiş';

	/// az: 'Geri götür'
	String get withdrawOffer => 'Geri götür';

	/// az: 'Təklifin: {price} ₼/ha'
	String myOffer({required Object price}) => 'Təklifin: ${price} ₼/ha';

	/// az: 'Traktor'
	String get offerTractor => 'Traktor';

	/// az: 'Məşğul'
	String get tractorBusy => 'Məşğul';

	/// az: 'Qiymət (₼/ha)'
	String get offerPrice => 'Qiymət (₼/ha)';

	/// az: 'İş günləri'
	String get offerDates => 'İş günləri';

	/// az: 'Özüm sürəcəyəm'
	String get selfOperated => 'Özüm sürəcəyəm';

	/// az: 'Qeyd'
	String get offerNote => 'Qeyd';

	/// az: 'Təklif göndərildi'
	String get offerSent => 'Təklif göndərildi';

	/// az: 'Bu tarixlərdə boş traktorun yoxdur.'
	String get noFreeTractor => 'Bu tarixlərdə boş traktorun yoxdur.';

	/// az: 'Sürücü'
	String get operator => 'Sürücü';

	/// az: 'Sürücü seç'
	String get findOperator => 'Sürücü seç';

	/// az: 'Özüm sürürəm'
	String get driveMyself => 'Özüm sürürəm';

	/// az: 'Bu günlərə yaxınlıqda boş operator yoxdur.'
	String get operatorsEmpty => 'Bu günlərə yaxınlıqda boş operator yoxdur.';

	/// az: 'Operatoru dəvət et'
	String get inviteTitle => 'Operatoru dəvət et';

	/// az: 'Operator haqqı (₼/ha)'
	String get operatorPayPerHa => 'Operator haqqı (₼/ha)';

	/// az: 'Tövsiyə: {price} ₼/ha'
	String suggestedPay({required Object price}) => 'Tövsiyə: ${price} ₼/ha';

	/// az: 'Cəmi {total} ₼'
	String payTotal({required Object total}) => 'Cəmi ${total} ₼';

	/// az: 'Dəvət göndər'
	String get sendInvite => 'Dəvət göndər';

	/// az: 'Dəvət göndərildi'
	String get inviteSent => 'Dəvət göndərildi';

	/// az: 'Dəvət: {name}, {price} ₼/ha'
	String invitedOperator({required Object name, required Object price}) => 'Dəvət: ${name}, ${price} ₼/ha';

	/// az: 'Cavab gözlənilir, {time} qədər'
	String inviteExpires({required Object time}) => 'Cavab gözlənilir, ${time} qədər';

	/// az: 'Dəvəti ləğv et'
	String get cancelInvite => 'Dəvəti ləğv et';

	/// az: '(one) {{n} il təcrübə} (other) {{n} il təcrübə}'
	String experienceYears({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} il təcrübə',
		other: '${n} il təcrübə',
	);

	/// az: 'Ən az {price} ₼/ha'
	String minRate({required Object price}) => 'Ən az ${price} ₼/ha';

	/// az: 'Operator haqqı'
	String get operatorPay => 'Operator haqqı';

	/// az: 'Sənin haqqın'
	String get yourPay => 'Sənin haqqın';

	/// az: 'İşdən çıx'
	String get withdrawOperator => 'İşdən çıx';

	/// az: 'İşdən çıxırsınız?'
	String get withdrawOperatorTitle => 'İşdən çıxırsınız?';

	/// az: 'Traktor sahibi yeni operator axtaracaq.'
	String get withdrawOperatorBody => 'Traktor sahibi yeni operator axtaracaq.';

	/// az: 'Dəvətlər'
	String get invitesTitle => 'Dəvətlər';

	/// az: 'Hələ dəvət yoxdur.'
	String get invitesEmpty => 'Hələ dəvət yoxdur.';

	/// az: 'Hesabın təsdiqlənəndən sonra dəvətlər gələcək.'
	String get notApprovedOperator => 'Hesabın təsdiqlənəndən sonra dəvətlər gələcək.';

	/// az: 'İmtina et'
	String get decline => 'İmtina et';

	/// az: 'İş sənindir'
	String get inviteAccepted => 'İş sənindir';

	/// az: 'Telefon ödənişdən sonra görünəcək.'
	String get phoneAfterFunding => 'Telefon ödənişdən sonra görünəcək.';

	/// az: 'Zəng et'
	String get call => 'Zəng et';

	Map<String, String> get inviteStatus => {
		'pending': 'Cavab gözləyir',
		'accepted': 'Qəbul edildi',
		'declined': 'İmtina edildi',
		'expired': 'Vaxtı keçdi',
		'cancelled': 'Ləğv edildi',
	};

	/// az: 'Sənin növbən: təklif seç.'
	String get hintPickOffer => 'Sənin növbən: təklif seç.';

	/// az: 'Sənin növbən: sürücü seç.'
	String get hintFindOperator => 'Sənin növbən: sürücü seç.';

	/// az: 'Traktor sahibi sürücünü seçir.'
	String get hintWaitOperator => 'Traktor sahibi sürücünü seçir.';

	/// az: 'Hamısı'
	String get roleAll => 'Hamısı';

	/// az: 'Sifarişlərim'
	String get roleMine => 'Sifarişlərim';

	/// az: 'Texnika işlərim'
	String get roleOwner => 'Texnika işlərim';

	/// az: 'Operator işlərim'
	String get roleOperator => 'Operator işlərim';

	/// az: '{date} tarixindən başlamaq olar'
	String canStartOn({required Object date}) => '${date} tarixindən başlamaq olar';

	/// az: 'Ödənilən sahədən çox hesablanmır.'
	String get capHint => 'Ödənilən sahədən çox hesablanmır.';

	/// az: 'Görülən iş'
	String get worked => 'Görülən iş';

	/// az: 'Hesab'
	String get bill => 'Hesab';

	/// az: 'Geri qaytarılır'
	String get refundBack => 'Geri qaytarılır';

	/// az: 'Qaytarıldı'
	String get refunded => 'Qaytarıldı';

	/// az: 'Hesablaşma'
	String get settlement => 'Hesablaşma';

	/// az: 'Sahibə qalır'
	String get ownerNet => 'Sahibə qalır';

	/// az: 'Fermachi komissiyası'
	String get commission => 'Fermachi komissiyası';

	/// az: 'İşi təsdiqlə'
	String get confirmWork => 'İşi təsdiqlə';

	/// az: 'Rəy yaz: {name}'
	String reviewPerson({required Object name}) => 'Rəy yaz: ${name}';

	/// az: 'İşdən imtina et'
	String get withdrawJob => 'İşdən imtina et';

	/// az: 'İş yenidən təkliflərə açılacaq. İşə 7 gündən az qalıbsa, bu xəbərdarlıq kimi qeyd olunur.'
	String get withdrawJobHint => 'İş yenidən təkliflərə açılacaq. İşə 7 gündən az qalıbsa, bu xəbərdarlıq kimi qeyd olunur.';

	/// az: 'Fermerə zəng et'
	String get callFarmer => 'Fermerə zəng et';

	/// az: 'Məşğul günlər: {dates}'
	String busyDays({required Object dates}) => 'Məşğul günlər: ${dates}';

	/// az: 'Adətən {price} ₼/ha verilir. Az haqqa operator imtina edə bilər.'
	String payLow({required Object price}) => 'Adətən ${price} ₼/ha verilir. Az haqqa operator imtina edə bilər.';

	/// az: '{name} ən az {price} ₼/ha istəyir.'
	String payBelowMin({required Object name, required Object price}) => '${name} ən az ${price} ₼/ha istəyir.';

	/// az: 'Hansı iş lazımdır?'
	String get wizStep1 => 'Hansı iş lazımdır?';

	/// az: 'Qiymət bazar ortalamasıdır, hektar üçün.'
	String get wizStep1Sub => 'Qiymət bazar ortalamasıdır, hektar üçün.';

	/// az: 'Harada və nə vaxt?'
	String get wizStep2 => 'Harada və nə vaxt?';

	/// az: 'Hektara nə qədər?'
	String get wizStep3 => 'Hektara nə qədər?';

	/// az: '{range}. Geniş pəncərə, daha çox təklif.'
	String wideWindow({required Object range}) => '${range}. Geniş pəncərə, daha çox təklif.';

	/// az: 'Dəyiş'
	String get change => 'Dəyiş';

	/// az: 'Orta {price}'
	String avgTag({required Object price}) => 'Orta ${price}';

	/// az: 'Təxmini'
	String get estimate => 'Təxmini';

	/// az: 'İşdən əvvəl ödəyirsən. Pul iş bitənə qədər qorunur.'
	String get escrowNote => 'İşdən əvvəl ödəyirsən. Pul iş bitənə qədər qorunur.';

	/// az: '(one) {{n} təklif. Birini seç.} (other) {{n} təklif. Birini seç.}'
	String pickOne({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} təklif. Birini seç.',
		other: '${n} təklif. Birini seç.',
	);

	/// az: 'ən tez'
	String get tagEarliest => 'ən tez';

	/// az: 'ən ucuz'
	String get tagCheapest => 'ən ucuz';

	/// az: '{price} ₼ baha'
	String tagAbove({required Object price}) => '${price} ₼ baha';

	/// az: '{name} ilə razılaş'
	String agreeWith({required Object name}) => '${name} ilə razılaş';

	/// az: '{ha} ha × {price} ₼'
	String haTimes({required Object ha, required Object price}) => '${ha} ha × ${price} ₼';

	/// az: '{date} başlayır'
	String startsOn({required Object date}) => '${date} başlayır';

	/// az: '{total} qorunur'
	String moneyHeld({required Object total}) => '${total} qorunur';

	/// az: 'İşi təsdiqləyəndən sonra ödənilir.'
	String get moneyHeldHint => 'İşi təsdiqləyəndən sonra ödənilir.';

	/// az: 'Traktor sahibi götürdü'
	String get tlOffer => 'Traktor sahibi götürdü';

	/// az: 'Sürücü təyin edildi'
	String get tlOperator => 'Sürücü təyin edildi';

	/// az: 'Ödəniş edildi'
	String get tlPaid => 'Ödəniş edildi';

	/// az: 'İş başlayır'
	String get tlStart => 'İş başlayır';

	/// az: 'İş gedir'
	String get tlWorking => 'İş gedir';

	/// az: 'Fermer təsdiqlədi'
	String get tlConfirm => 'Fermer təsdiqlədi';

	/// az: 'Bitdi'
	String get tlDone => 'Bitdi';

	/// az: 'Traktor sahibi'
	String get ownerEyebrow => 'Traktor sahibi';

	/// az: '(one) {{n} açıq iş} (other) {{n} açıq iş}'
	String nearbySub({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} açıq iş',
		other: '${n} açıq iş',
	);

	/// az: 'Yeni'
	String get newTag => 'Yeni';

	/// az: 'Sənin {price} ₼ aralıqda'
	String inRange({required Object price}) => 'Sənin ${price} ₼ aralıqda';

	/// az: 'Sənin {price} ₼, {diff} ₼ baha'
	String overRange({required Object price, required Object diff}) => 'Sənin ${price} ₼, ${diff} ₼ baha';

	/// az: 'Ətraflı'
	String get details => 'Ətraflı';

	/// az: '{name} səni çağırır'
	String invitedBy({required Object name}) => '${name} səni çağırır';

	/// az: '(one) {{n} saat qalıb} (other) {{n} saat qalıb}'
	String hoursLeft({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} saat qalıb',
		other: '${n} saat qalıb',
	);

	/// az: 'Qazancın'
	String get earnings => 'Qazancın';

	/// az: 'Pul qorunur'
	String get moneySafe => 'Pul qorunur';

	/// az: 'Nömrən fermerə ödənişdən sonra görünür.'
	String get phonePrivate => 'Nömrən fermerə ödənişdən sonra görünür.';

	/// az: 'İş'
	String get workLabel => 'İş';

	/// az: 'Nə vaxt'
	String get whenLabel => 'Nə vaxt';
}

// Path: adminTractor
class Translations$adminTractor$az {
	Translations$adminTractor$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Hesab təsdiqləri'
	String get approvalsTitle => 'Hesab təsdiqləri';

	/// az: 'Gözləyən müraciət yoxdur'
	String get approvalsEmpty => 'Gözləyən müraciət yoxdur';

	/// az: 'Traktor sahibi'
	String get owner => 'Traktor sahibi';

	/// az: 'Operator'
	String get operator => 'Operator';

	/// az: 'Şirkət'
	String get company => 'Şirkət';

	/// az: 'VÖEN'
	String get voen => 'VÖEN';

	/// az: 'Traktorlar'
	String get tractors => 'Traktorlar';

	/// az: 'Vəsiqə'
	String get licence => 'Vəsiqə';

	/// az: 'Vəsiqənin nömrəsi'
	String get licenceNumber => 'Vəsiqənin nömrəsi';

	/// az: 'Təcrübə'
	String get experience => 'Təcrübə';

	/// az: '{n} il'
	String years({required Object n}) => '${n} il';

	/// az: 'Sürdüyü texnika'
	String get machines => 'Sürdüyü texnika';

	/// az: 'Radius'
	String get radius => 'Radius';

	/// az: 'Ən az haqq'
	String get minRate => 'Ən az haqq';

	/// az: 'Təsdiqlə'
	String get approve => 'Təsdiqlə';

	/// az: 'Rədd et'
	String get reject => 'Rədd et';

	/// az: 'Rədd səbəbi'
	String get rejectReason => 'Rədd səbəbi';

	/// az: 'Məsələn, VÖEN uyğun gəlmir'
	String get rejectPlaceholder => 'Məsələn, VÖEN uyğun gəlmir';

	/// az: 'Gecikmiş imtinalar'
	String get strikes => 'Gecikmiş imtinalar';

	/// az: 'Traktor tərəfi'
	String get tractorSide => 'Traktor tərəfi';

	/// az: 'Gözləyir'
	String get waiting => 'Gözləyir';

	/// az: 'Növ'
	String get kind => 'Növ';

	/// az: 'FİN'
	String get fin => 'FİN';

	/// az: 'Özü sürür'
	String get drivesSelf => 'Özü sürür';

	/// az: 'Bəli'
	String get yes => 'Bəli';

	/// az: 'Xeyr'
	String get no => 'Xeyr';

	/// az: 'Şəxsiyyət vəsiqəsi'
	String get idDocument => 'Şəxsiyyət vəsiqəsi';

	/// az: 'Traktor vəsiqəsi'
	String get licenceDocument => 'Traktor vəsiqəsi';

	/// az: 'Hər ikisini təsdiqlə'
	String get approveBoth => 'Hər ikisini təsdiqlə';

	/// az: 'Texpasport'
	String get texpasport => 'Texpasport';

	/// az: 'Texpasport yoxdur'
	String get noTexpasport => 'Texpasport yoxdur';

	/// az: 'Aktiv deyil'
	String get inactive => 'Aktiv deyil';

	/// az: 'Traktor'
	String get filterTractor => 'Traktor';

	/// az: 'Traktoru düzəlt'
	String get editTractor => 'Traktoru düzəlt';

	/// az: 'Aktiv'
	String get active => 'Aktiv';

	/// az: 'Yadda saxlandı'
	String get saved => 'Yadda saxlandı';

	/// az: 'Traktor yoxdur'
	String get noTractors => 'Traktor yoxdur';

	/// az: 'Ön tərəf'
	String get texpasportFront => 'Ön tərəf';

	/// az: 'Arxa tərəf'
	String get texpasportBack => 'Arxa tərəf';

	/// az: 'Arxa tərəf yoxdur'
	String get noTexpasportBack => 'Arxa tərəf yoxdur';
}

// Path: planning
class Translations$planning$az {
	Translations$planning$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Planlama'
	String get title => 'Planlama';

	/// az: 'Hektar başına'
	String get perHa => 'Hektar başına';

	/// az: 'Qiymət'
	String get price => 'Qiymət';

	/// az: 'Yanacaq'
	String get fuel => 'Yanacaq';

	/// az: 'Operator'
	String get operator => 'Operator';

	/// az: 'Komissiya'
	String get commission => 'Komissiya';

	/// az: 'Sizə qalır'
	String get net => 'Sizə qalır';

	/// az: 'Yanacağın qiyməti (₼/l)'
	String get fuelPrice => 'Yanacağın qiyməti (₼/l)';

	/// az: 'Qiymətiniz yoxdur, orta qiymət götürülüb.'
	String get usingReference => 'Qiymətiniz yoxdur, orta qiymət götürülüb.';

	/// az: 'Yaxın tələb, ha'
	String get demand => 'Yaxın tələb, ha';

	/// az: 'Sizin işlər'
	String get mine => 'Sizin işlər';

	/// az: 'Başqaları götürüb'
	String get others => 'Başqaları götürüb';

	/// az: 'Açıq sifarişlər'
	String get open => 'Açıq sifarişlər';

	/// az: 'Keçən il'
	String get lastYear => 'Keçən il';

	/// az: 'Proqnoz'
	String get forecast => 'Proqnoz';

	/// az: 'Açıq tələbin {pct}%-ni götürsəniz'
	String share({required Object pct}) => 'Açıq tələbin ${pct}%-ni götürsəniz';

	/// az: 'İl üzrə sahə'
	String get forecastHa => 'İl üzrə sahə';

	/// az: 'İl üzrə gəlir'
	String get forecastNet => 'İl üzrə gəlir';

	/// az: 'Traktorların yüklənməsi'
	String get capacity => 'Traktorların yüklənməsi';

	/// az: '{ha} ha/ay'
	String perMonth({required Object ha}) => '${ha} ha/ay';

	/// az: 'təxmini'
	String get estimated => 'təxmini';

	/// az: 'Planlama üçün traktor əlavə edin.'
	String get noTractors => 'Planlama üçün traktor əlavə edin.';

	/// az: 'Bu il yaxınlıqda tələb yoxdur.'
	String get noDemand => 'Bu il yaxınlıqda tələb yoxdur.';

	/// az: 'Hesabınız təsdiqləndikdən sonra planlama açılacaq.'
	String get notApproved => 'Hesabınız təsdiqləndikdən sonra planlama açılacaq.';
}

// Path: kiss
class Translations$kiss$az {
	Translations$kiss$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Traktor çağır'
	String get orderCta => 'Traktor çağır';

	/// az: 'Yaxınlıqdakı traktor sahibi qəbul edən kimi gəlir.'
	String get heroSub => 'Yaxınlıqdakı traktor sahibi qəbul edən kimi gəlir.';

	/// az: 'Sənin işlərin'
	String get yourJobs => 'Sənin işlərin';

	/// az: 'Traktor çağır, işin burada görünəcək.'
	String get jobsEmptyFarmer => 'Traktor çağır, işin burada görünəcək.';

	/// az: 'İşlərin burada görünəcək.'
	String get jobsEmpty => 'İşlərin burada görünəcək.';

	/// az: 'Yaxınlıqda hələ iş yoxdur'
	String get nearbyNone => 'Yaxınlıqda hələ iş yoxdur';

	/// az: 'İlk qəbul edən işi götürür.'
	String get ownerHeroSub => 'İlk qəbul edən işi götürür.';

	/// az: 'Traktorunu əlavə et'
	String get addTractorTitle => 'Traktorunu əlavə et';

	/// az: 'Yaxınlıqdakı işləri görmək üçün traktorunu yaz.'
	String get addTractorBody => 'Yaxınlıqdakı işləri görmək üçün traktorunu yaz.';

	/// az: 'Traktor əlavə et'
	String get addTractor => 'Traktor əlavə et';

	/// az: 'Sənədlərin yoxlanılır'
	String get checkingTitle => 'Sənədlərin yoxlanılır';

	/// az: 'Adətən bir gün çəkir. Təsdiqlənəndə xəbər verəcəyik.'
	String get checkingBody => 'Adətən bir gün çəkir. Təsdiqlənəndə xəbər verəcəyik.';

	/// az: 'Sənədlər qəbul olunmadı'
	String get rejectedTitle => 'Sənədlər qəbul olunmadı';

	/// az: 'Yenidən göndər'
	String get resend => 'Yenidən göndər';

	/// az: 'Hesabını tamamla'
	String get finishTitle => 'Hesabını tamamla';

	/// az: 'Sənədlərini göndər, işə başla.'
	String get finishBody => 'Sənədlərini göndər, işə başla.';

	/// az: 'Tamamla'
	String get finish => 'Tamamla';

	/// az: 'Traktor sür, qazan.'
	String get driverHero => 'Traktor sür, qazan.';

	/// az: 'Dəvətlər'
	String get invites => 'Dəvətlər';

	/// az: 'Hələ dəvət yoxdur'
	String get noInvites => 'Hələ dəvət yoxdur';

	/// az: 'Nə lazımdır?'
	String get whatNeeded => 'Nə lazımdır?';

	/// az: 'Harada, neçə hektar?'
	String get where => 'Harada, neçə hektar?';

	/// az: 'Nə vaxt?'
	String get when => 'Nə vaxt?';

	/// az: 'Bu həftə'
	String get thisWeek => 'Bu həftə';

	/// az: 'Gələn həftə'
	String get nextWeek => 'Gələn həftə';

	/// az: 'Tarix seç'
	String get pickDates => 'Tarix seç';

	/// az: 'Başlanğıc gününü seç'
	String get rangeStart => 'Başlanğıc gününü seç';

	/// az: 'Son günü seç'
	String get rangeEnd => 'Son günü seç';

	/// az: 'Ən çox {n} gün'
	String rangeMax({required Object n}) => 'Ən çox ${n} gün';

	/// az: 'Seç'
	String get choose => 'Seç';

	/// az: 'Əvvəlki ay'
	String get prevMonth => 'Əvvəlki ay';

	/// az: 'Növbəti ay'
	String get nextMonth => 'Növbəti ay';

	/// az: 'Adi qiymət: {p} ₼/ha · təxminən {total} ₼'
	String usualPrice({required Object p, required Object total}) => 'Adi qiymət: ${p} ₼/ha · təxminən ${total} ₼';

	/// az: 'İlk qəbul edən traktor sahibi bu qiymətə işləyir. Pul iş bitənə qədər qorunur.'
	String get priceInfo => 'İlk qəbul edən traktor sahibi bu qiymətə işləyir. Pul iş bitənə qədər qorunur.';

	/// az: 'Göndər'
	String get send => 'Göndər';

	/// az: 'Dəyiş'
	String get change => 'Dəyiş';

	/// az: 'Xəritədə seç'
	String get onMap => 'Xəritədə seç';

	/// az: 'Yeni yer'
	String get newPlace => 'Yeni yer';

	/// az: 'Sahəni çək (istəyə bağlı)'
	String get drawField => 'Sahəni çək (istəyə bağlı)';

	/// az: 'Xəritədə seçilən yer'
	String get pinnedPlace => 'Xəritədə seçilən yer';

	/// az: 'Xəritədə aç'
	String get openInMaps => 'Xəritədə aç';

	/// az: 'Yer'
	String get place => 'Yer';

	/// az: 'Sənin növbən'
	String get yourTurn => 'Sənin növbən';

	/// az: 'Aktiv'
	String get active => 'Aktiv';

	/// az: 'Keçmiş'
	String get past => 'Keçmiş';

	/// az: 'Ödə {amount}'
	String payCard({required Object amount}) => 'Ödə ${amount}';

	/// az: 'Pul iş bitənə qədər qorunur.'
	String get payCardNote => 'Pul iş bitənə qədər qorunur.';

	/// az: 'Necə keçdi?'
	String get reviewTitle => 'Necə keçdi?';

	/// az: 'Rəyin göndərildi'
	String get reviewSent => 'Rəyin göndərildi';

	/// az: 'Rolum'
	String get myRole => 'Rolum';

	/// az: 'Kimsən?'
	String get roleQuestion => 'Kimsən?';

	/// az: 'Birini seç. Sonra Profildə dəyişə bilərsən.'
	String get roleHint => 'Birini seç. Sonra Profildə dəyişə bilərsən.';

	/// az: 'Fermer'
	String get roleFarmer => 'Fermer';

	/// az: 'Traktor çağırıram'
	String get roleFarmerDesc => 'Traktor çağırıram';

	/// az: 'Traktor sahibi'
	String get roleOwner => 'Traktor sahibi';

	/// az: 'Traktorum var'
	String get roleOwnerDesc => 'Traktorum var';

	/// az: 'Sürücü'
	String get roleDriver => 'Sürücü';

	/// az: 'Traktor sürürəm'
	String get roleDriverDesc => 'Traktor sürürəm';

	/// az: 'Birini seç'
	String get rolePick => 'Birini seç';

	/// az: 'Traktoru özün sürürsən?'
	String get drivesQuestion => 'Traktoru özün sürürsən?';

	/// az: 'Bəli'
	String get yes => 'Bəli';

	/// az: 'Xeyr'
	String get no => 'Xeyr';

	/// az: 'Rolu dəyiş?'
	String get switchRoleTitle => 'Rolu dəyiş?';

	/// az: 'Əsas ekran yeni rola görə dəyişəcək.'
	String get switchRoleBody => 'Əsas ekran yeni rola görə dəyişəcək.';

	/// az: 'Traktorlarım'
	String get myTractors => 'Traktorlarım';

	/// az: 'Yaxında {works} işi var, amma traktorun bu işi görmür.'
	String missedWorks({required Object works}) => 'Yaxında ${works} işi var, amma traktorun bu işi görmür.';

	/// az: 'Traktoruna əlavə et'
	String get addWork => 'Traktoruna əlavə et';

	/// az: 'Traktorların işlərdə görünmür'
	String get notOwner => 'Traktorların işlərdə görünmür';

	/// az: 'İşləri yalnız traktor sahibləri görür. Sənin rolun: {role}.'
	String notOwnerSub({required Object role}) => 'İşləri yalnız traktor sahibləri görür. Sənin rolun: ${role}.';

	/// az: 'Traktor sahibi ol'
	String get becomeOwner => 'Traktor sahibi ol';

	/// az: 'Xəbərlər'
	String get news => 'Xəbərlər';

	/// az: 'Hava'
	String get weather => 'Hava';

	/// az: 'Növbəti addım'
	String get nextStep => 'Növbəti addım';

	/// az: 'Traktor sahibi gözlənilir. Qəbul edən kimi xəbər verəcəyik.'
	String get waitingOffers => 'Traktor sahibi gözlənilir. Qəbul edən kimi xəbər verəcəyik.';

	/// az: 'Pul qorunur. Sürücü {date} gələcək.'
	String driverComes({required Object date}) => 'Pul qorunur. Sürücü ${date} gələcək.';

	/// az: 'İş gedir.'
	String get workGoing => 'İş gedir.';

	/// az: '{date} işə başla.'
	String startOn({required Object date}) => '${date} işə başla.';

	/// az: 'İşi bitirəndə bas.'
	String get finishWork => 'İşi bitirəndə bas.';

	/// az: 'İş bitdi. Rəy yaz.'
	String get doneThanks => 'İş bitdi. Rəy yaz.';

	/// az: 'İş bitdi. Təşəkkürlər!'
	String get allDone => 'İş bitdi. Təşəkkürlər!';

	/// az: 'Bu iş ləğv edilib.'
	String get cancelled => 'Bu iş ləğv edilib.';

	/// az: 'İştirakçılar'
	String get people => 'İştirakçılar';

	/// az: 'Fermer'
	String get farmer => 'Fermer';

	/// az: 'Sürücü'
	String get driver => 'Sürücü';

	/// az: 'Zəng et'
	String get call => 'Zəng et';

	/// az: 'Yaz'
	String get chat => 'Yaz';

	/// az: '(one) {{n} iş yaxınlıqda} (other) {{n} iş yaxınlıqda}'
	String nearbyHero({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} iş yaxınlıqda',
		other: '${n} iş yaxınlıqda',
	);

	/// az: 'İndi'
	String get now => 'İndi';

	/// az: 'Göndər · {total}'
	String sendTotal({required Object total}) => 'Göndər · ${total}';

	/// az: 'Qəbul et'
	String get take => 'Qəbul et';

	/// az: 'Bu işi artıq başqası götürdü.'
	String get takenByOther => 'Bu işi artıq başqası götürdü.';

	/// az: 'İş sənindir. Fermer ödəyəndən sonra başlayırsan.'
	String get takenYours => 'İş sənindir. Fermer ödəyəndən sonra başlayırsan.';

	/// az: 'Uzaqdır: {distance} km. Traktorun {reach} km-ə qədər gedir.'
	String reasonTooFar({required Object distance, required Object reach}) => 'Uzaqdır: ${distance} km. Traktorun ${reach} km-ə qədər gedir.';

	/// az: 'Traktorun bu işi görmür.'
	String get reasonWork => 'Traktorun bu işi görmür.';

	/// az: 'Əvvəlcə traktor əlavə et.'
	String get reasonNoTractor => 'Əvvəlcə traktor əlavə et.';

	/// az: 'Hesabın təsdiq gözləyir.'
	String get reasonNotApproved => 'Hesabın təsdiq gözləyir.';

	/// az: 'Bu işi götürmək istəyirsənsə, bizə WhatsApp-da yaz'
	String get whatsappAsk => 'Bu işi götürmək istəyirsənsə, bizə WhatsApp-da yaz';

	/// az: 'WhatsApp-da yaz'
	String get whatsappShort => 'WhatsApp-da yaz';

	/// az: 'Traktor sahibi gözlənilir'
	String get waitingOwner => 'Traktor sahibi gözlənilir';

	/// az: 'İlk qəbul edən traktor sahibi gələcək, sənə bildiriş gələcək.'
	String get waitingOwnerBody => 'İlk qəbul edən traktor sahibi gələcək, sənə bildiriş gələcək.';

	/// az: 'Qiymət'
	String get price => 'Qiymət';

	/// az: 'Rayon'
	String get region => 'Rayon';

	/// az: 'Rayonu seç'
	String get regionPick => 'Rayonu seç';

	/// az: 'Traktorun yoxlanılır.'
	String get reasonTractorPending => 'Traktorun yoxlanılır.';
}

// Path: payMethod
class Translations$payMethod$az {
	Translations$payMethod$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Necə ödəyəcəksən?'
	String get title => 'Necə ödəyəcəksən?';

	/// az: 'Ödəniş üsulu'
	String get method => 'Ödəniş üsulu';

	Map<String, String> get name => {
		'cash': 'Nağd',
		'bank_transfer': 'Bank köçürməsi',
		'card': 'Kartla',
		'farm_card': 'Ferma kartı ilə',
	};

	/// az: 'İşdən sonra sahibə'
	String get cashSub => 'İşdən sonra sahibə';

	/// az: 'Fermachi hesabına'
	String get bankSub => 'Fermachi hesabına';

	/// az: 'Tezliklə'
	String get soon => 'Tezliklə';

	/// az: 'İş bitəndən sonra traktor sahibinə nağd verirsən.'
	String get cashNote => 'İş bitəndən sonra traktor sahibinə nağd verirsən.';

	/// az: 'Nağd ödəyəcəm'
	String get cashCta => 'Nağd ödəyəcəm';

	/// az: 'Nağd seçildi. İş hazırdır.'
	String get cashDone => 'Nağd seçildi. İş hazırdır.';

	/// az: 'Bu hesaba köçür, sonra Köçürdüm düyməsini bas.'
	String get bankNote => 'Bu hesaba köçür, sonra Köçürdüm düyməsini bas.';

	/// az: 'Köçürdüm'
	String get bankCta => 'Köçürdüm';

	/// az: 'Köçürmən yoxlanılır. Təsdiqlənəndə xəbər verəcəyik.'
	String get bankDone => 'Köçürmən yoxlanılır. Təsdiqlənəndə xəbər verəcəyik.';

	/// az: 'Bank məlumatı hələ əlavə edilməyib. Bizə yaz.'
	String get bankMissing => 'Bank məlumatı hələ əlavə edilməyib. Bizə yaz.';

	/// az: 'Bank'
	String get bankName => 'Bank';

	/// az: 'IBAN'
	String get iban => 'IBAN';

	/// az: 'Alıcı'
	String get recipient => 'Alıcı';

	/// az: 'VÖEN'
	String get voen => 'VÖEN';

	/// az: 'Məbləğ'
	String get amount => 'Məbləğ';

	/// az: 'Kopyala'
	String get copy => 'Kopyala';

	/// az: 'Kopyalandı'
	String get copied => 'Kopyalandı';

	/// az: 'Köçürmən yoxlanılır. Təsdiqlənəndə iş hazır olacaq.'
	String get awaitingBank => 'Köçürmən yoxlanılır. Təsdiqlənəndə iş hazır olacaq.';

	/// az: 'Fermerin köçürməsi yoxlanılır.'
	String get awaitingBankOther => 'Fermerin köçürməsi yoxlanılır.';

	/// az: 'İş bitəndən sonra traktor sahibinə nağd ödə.'
	String get farmerCash => 'İş bitəndən sonra traktor sahibinə nağd ödə.';

	/// az: 'Fermer işdən sonra sənə nağd ödəyir. {rate}% komissiyanı Fermachi-yə ödəyirsən.'
	String ownerCash({required Object rate}) => 'Fermer işdən sonra sənə nağd ödəyir. ${rate}% komissiyanı Fermachi-yə ödəyirsən.';
}

// Path: crew
class Translations$crew$az {
	Translations$crew$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Operatorlar'
	String get title => 'Operatorlar';

	/// az: 'Operator əlavə et'
	String get add => 'Operator əlavə et';

	/// az: 'Traktorlarınızı sürəcək operatorları əlavə edin.'
	String get empty => 'Traktorlarınızı sürəcək operatorları əlavə edin.';

	/// az: '(one) {{n} traktor} (other) {{n} traktor}'
	String tractors({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n,
		one: '${n} traktor',
		other: '${n} traktor',
	);

	/// az: 'Bütün traktorlar'
	String get allTractors => 'Bütün traktorlar';

	/// az: 'Hesab var'
	String get hasAccount => 'Hesab var';

	/// az: 'Ad'
	String get name => 'Ad';

	/// az: 'Soyad'
	String get surname => 'Soyad';

	/// az: 'Yeni hesab yaradılacaq, SMS gedəcək.'
	String get newAccount => 'Yeni hesab yaradılacaq, SMS gedəcək.';

	/// az: 'Traktorlar'
	String get tractorsLabel => 'Traktorlar';

	/// az: 'Hamısına təyin et'
	String get assignAll => 'Hamısına təyin et';

	/// az: 'Operatoru sil'
	String get remove => 'Operatoru sil';

	/// az: 'Operator silinsin?'
	String get removeTitle => 'Operator silinsin?';

	/// az: '{name} traktorlarınızı daha sürə bilməyəcək.'
	String removeBody({required Object name}) => '${name} traktorlarınızı daha sürə bilməyəcək.';

	/// az: 'Operator: {names}'
	String operators({required Object names}) => 'Operator: ${names}';

	/// az: 'Operator yoxdur'
	String get noOperator => 'Operator yoxdur';

	/// az: 'Təyin et'
	String get assign => 'Təyin et';

	/// az: 'Şirkət: {name}'
	String company({required Object name}) => 'Şirkət: ${name}';

	/// az: 'Tərk et'
	String get leave => 'Tərk et';

	/// az: 'Traktoru tərk edirsiniz?'
	String get leaveTitle => 'Traktoru tərk edirsiniz?';

	/// az: 'Bu traktorla daha iş götürə bilməyəcəksiniz.'
	String get leaveBody => 'Bu traktorla daha iş götürə bilməyəcəksiniz.';

	/// az: 'Yadda saxlanıldı'
	String get saved => 'Yadda saxlanıldı';
}

// Path: admin.tabs
class Translations$admin$tabs$az {
	Translations$admin$tabs$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'İşlər'
	String get inbox => 'İşlər';

	/// az: 'Elanlar'
	String get listings => 'Elanlar';

	/// az: 'Dəstək'
	String get support => 'Dəstək';

	/// az: 'Axtar'
	String get lookup => 'Axtar';

	/// az: 'Daha çox'
	String get more => 'Daha çox';
}

// Path: admin.inbox
class Translations$admin$inbox$az {
	Translations$admin$inbox$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Gözləyən işlər'
	String get title => 'Gözləyən işlər';

	/// az: 'Təsdiq gözləyən elanlar'
	String get listings => 'Təsdiq gözləyən elanlar';

	/// az: 'Cavab gözləyən müraciətlər'
	String get support => 'Cavab gözləyən müraciətlər';

	/// az: 'Problemli sifarişlər'
	String get bookings => 'Problemli sifarişlər';

	/// az: 'Hərrac: diqqət tələb edir'
	String get auctions => 'Hərrac: diqqət tələb edir';

	/// az: 'Hamısı qaydasındadır'
	String get allClear => 'Hamısı qaydasındadır';

	/// az: 'Gözləyən yoxdur'
	String get nothing => 'Gözləyən yoxdur';

	/// az: 'Son fəaliyyət'
	String get recent => 'Son fəaliyyət';

	/// az: 'Hamısı'
	String get seeAll => 'Hamısı';

	/// az: 'Hərrac'
	String get sale => 'Hərrac';

	/// az: 'Hələ heç nə edilməyib'
	String get noActivity => 'Hələ heç nə edilməyib';

	/// az: 'Hesab təsdiqləri'
	String get approvals => 'Hesab təsdiqləri';
}

// Path: admin.history
class Translations$admin$history$az {
	Translations$admin$history$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Tarixçə'
	String get title => 'Tarixçə';

	/// az: 'Hələ qeyd yoxdur'
	String get empty => 'Hələ qeyd yoxdur';

	/// az: 'Səbəb'
	String get reason => 'Səbəb';

	/// az: 'Qeyd'
	String get note => 'Qeyd';

	/// az: 'Dəyişənlər'
	String get fields => 'Dəyişənlər';

	/// az: '{n} şəkil silindi'
	String photosRemoved({required Object n}) => '${n} şəkil silindi';

	/// az: 'standart'
	String get houseLimit => 'standart';
}

// Path: admin.activity
class Translations$admin$activity$az {
	Translations$admin$activity$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Fəaliyyət'
	String get title => 'Fəaliyyət';

	/// az: 'Hamısı'
	String get groupAll => 'Hamısı';

	/// az: 'Elanlar'
	String get groupListings => 'Elanlar';

	/// az: 'İstifadəçilər'
	String get groupUsers => 'İstifadəçilər';

	/// az: 'Dəstək'
	String get groupSupport => 'Dəstək';

	/// az: 'Hərraclar'
	String get groupAuctions => 'Hərraclar';

	/// az: 'Məzmun'
	String get groupContent => 'Məzmun';

	/// az: 'Sifarişlər'
	String get groupBookings => 'Sifarişlər';
}

// Path: admin.lookup
class Translations$admin$lookup$az {
	Translations$admin$lookup$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Axtar'
	String get title => 'Axtar';

	/// az: 'İstifadəçilər'
	String get users => 'İstifadəçilər';

	/// az: 'Sifarişlər'
	String get bookings => 'Sifarişlər';

	/// az: 'Ödənişlər'
	String get payments => 'Ödənişlər';

	/// az: 'Ad, telefon və ya e-poçt'
	String get searchUsers => 'Ad, telefon və ya e-poçt';

	/// az: 'Kod, ad və ya elan'
	String get searchBookings => 'Kod, ad və ya elan';

	/// az: 'Kod, sifariş və ya ad'
	String get searchPayments => 'Kod, sifariş və ya ad';

	/// az: 'Heç nə tapılmadı'
	String get noResults => 'Heç nə tapılmadı';

	/// az: 'Gözləyən köçürmələr'
	String get pendingTransfers => 'Gözləyən köçürmələr';
}

// Path: admin.user
class Translations$admin$user$az {
	Translations$admin$user$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Telefon'
	String get phone => 'Telefon';

	/// az: 'E-poçt'
	String get email => 'E-poçt';

	/// az: 'Region'
	String get region => 'Region';

	/// az: 'Qoşulub'
	String get joined => 'Qoşulub';

	/// az: 'Status'
	String get status => 'Status';

	/// az: 'Aktiv'
	String get active => 'Aktiv';

	/// az: 'Dayandırılıb'
	String get suspended => 'Dayandırılıb';

	/// az: 'Silinib'
	String get deleted => 'Silinib';

	/// az: 'Dayandır'
	String get suspend => 'Dayandır';

	/// az: 'Bərpa et'
	String get reactivate => 'Bərpa et';

	/// az: 'İstifadəçini dayandırmaq?'
	String get suspendTitle => 'İstifadəçini dayandırmaq?';

	/// az: 'Hesabdan çıxarılacaq və daxil ola bilməyəcək.'
	String get suspendBody => 'Hesabdan çıxarılacaq və daxil ola bilməyəcək.';

	/// az: 'İstifadəçini bərpa etmək?'
	String get reactivateTitle => 'İstifadəçini bərpa etmək?';

	/// az: 'Verdiyi sifarişlər'
	String get ordersPlaced => 'Verdiyi sifarişlər';

	/// az: 'Aldığı işlər'
	String get jobsTaken => 'Aldığı işlər';

	/// az: 'Xərclədi'
	String get spent => 'Xərclədi';

	/// az: 'Qazandı'
	String get earned => 'Qazandı';

	/// az: 'Son sifarişlər'
	String get recentBookings => 'Son sifarişlər';

	/// az: 'Sifariş yoxdur'
	String get noBookings => 'Sifariş yoxdur';

	/// az: 'Redaktə et'
	String get edit => 'Redaktə et';

	/// az: 'İstifadəçini düzəlt'
	String get editTitle => 'İstifadəçini düzəlt';

	/// az: 'Ad'
	String get name => 'Ad';

	/// az: 'Hesab növləri'
	String get types => 'Hesab növləri';

	/// az: 'Fermer'
	String get farmer => 'Fermer';

	/// az: 'Təcrübə (il)'
	String get experienceYears => 'Təcrübə (il)';

	/// az: 'Radius (km)'
	String get radiusKm => 'Radius (km)';

	/// az: 'Ən az haqq (₼/ha)'
	String get minRate => 'Ən az haqq (₼/ha)';

	/// az: 'Yadda saxlandı'
	String get saved => 'Yadda saxlandı';
}

// Path: admin.booking
class Translations$admin$booking$az {
	Translations$admin$booking$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Sifariş'
	String get title => 'Sifariş';

	/// az: 'Tərəflər'
	String get parties => 'Tərəflər';

	/// az: 'Alıcı'
	String get customer => 'Alıcı';

	/// az: 'Satıcı / icraçı'
	String get provider => 'Satıcı / icraçı';

	/// az: 'Elan'
	String get listing => 'Elan';

	/// az: 'Təfərrüatlar'
	String get details => 'Təfərrüatlar';

	/// az: 'Sifariş verilib'
	String get requested => 'Sifariş verilib';

	/// az: 'Plan tarixi'
	String get scheduled => 'Plan tarixi';

	/// az: 'Miqdar'
	String get quantity => 'Miqdar';

	/// az: 'Təklif olunan qiymət'
	String get quoted => 'Təklif olunan qiymət';

	/// az: 'Razılaşdırılan qiymət'
	String get agreed => 'Razılaşdırılan qiymət';

	/// az: 'Yekun qiymət'
	String get kFinal => 'Yekun qiymət';

	/// az: 'Ödənişlər'
	String get payments => 'Ödənişlər';

	/// az: 'Ödəniş yoxdur'
	String get noPayments => 'Ödəniş yoxdur';

	/// az: 'Yazışmaya bax'
	String get openChat => 'Yazışmaya bax';

	/// az: 'Statusu dəyiş'
	String get changeStatus => 'Statusu dəyiş';

	/// az: 'Mərhələ'
	String get stage => 'Mərhələ';

	/// az: 'Qeyd'
	String get note => 'Qeyd';

	/// az: 'Səbəbi yaz. Hər iki tərəf görəcək.'
	String get notePlaceholder => 'Səbəbi yaz. Hər iki tərəf görəcək.';

	/// az: 'Qeyd yaz.'
	String get noteRequired => 'Qeyd yaz.';

	/// az: 'Status dəyişdi'
	String get statusChanged => 'Status dəyişdi';

	Map<String, String> get target => {
		'open': 'Açıq',
		'ready': 'Hazır',
		'in_progress': 'İcrada',
		'completed': 'Tamamlandı',
		'cancelled': 'Ləğv edildi',
	};

	/// az: 'Ödəniş alındı'
	String get received => 'Ödəniş alındı';

	/// az: 'Köçürmə hesaba gəlib?'
	String get receivedTitle => 'Köçürmə hesaba gəlib?';

	/// az: 'İş hazır olacaq.'
	String get receivedBody => 'İş hazır olacaq.';

	/// az: 'Köçürmə gözləyir'
	String get bankPending => 'Köçürmə gözləyir';

	/// az: 'Komissiya borcu'
	String get commissionOwed => 'Komissiya borcu';
}

// Path: admin.supportFilter
class Translations$admin$supportFilter$az {
	Translations$admin$supportFilter$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Cavab gözləyir'
	String get awaiting => 'Cavab gözləyir';

	/// az: 'Açıq'
	String get open => 'Açıq';

	/// az: 'Həll olunub'
	String get resolved => 'Həll olunub';

	/// az: 'Hamısı'
	String get all => 'Hamısı';
}

// Path: admin.more
class Translations$admin$more$az {
	Translations$admin$more$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Daha çox'
	String get title => 'Daha çox';

	/// az: 'Bazara keç'
	String get goMarket => 'Bazara keç';

	/// az: 'Profil'
	String get profile => 'Profil';

	/// az: 'Əlaqə və bank'
	String get contact => 'Əlaqə və bank';
}

// Path: admin.contact
class Translations$admin$contact$az {
	Translations$admin$contact$az.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// az: 'Əlaqə və bank'
	String get title => 'Əlaqə və bank';

	/// az: 'Telefon'
	String get phone => 'Telefon';

	/// az: 'E-poçt'
	String get email => 'E-poçt';

	/// az: 'WhatsApp'
	String get whatsapp => 'WhatsApp';

	/// az: 'Ünvan'
	String get address => 'Ünvan';

	/// az: 'Bank hesabı'
	String get bank => 'Bank hesabı';

	/// az: 'Fermerlər bank köçürməsi üçün bu hesabı görür.'
	String get bankHint => 'Fermerlər bank köçürməsi üçün bu hesabı görür.';

	/// az: 'Bank adı'
	String get bankName => 'Bank adı';

	/// az: 'IBAN'
	String get iban => 'IBAN';

	/// az: 'Alıcı'
	String get recipient => 'Alıcı';

	/// az: 'VÖEN'
	String get voen => 'VÖEN';

	/// az: 'Yadda saxlandı'
	String get saved => 'Yadda saxlandı';
}

/// The flat map containing all translations for locale <az>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'onboarding.skip' => 'Ötür',
			'onboarding.next' => 'Növbəti',
			'onboarding.getStarted' => 'Başlayaq',
			'onboarding.s1Title' => 'Traktor lazımdır? Çağır.',
			'onboarding.s1Body' => 'Sabit qiymətə sifariş ver. İlk qəbul edən traktor sahibi gəlir.',
			'onboarding.s2Title' => 'Traktorun var? Qazan.',
			'onboarding.s2Body' => 'Bütün işləri gör, yaxındakını qəbul et. Traktorunu özün sür.',
			'onboarding.s3Title' => 'Pul qorunur',
			'onboarding.s3Body' => 'Kartla ödəyirsən, pul iş bitənə qədər qorunur.',
			'onboarding.s4Title' => 'FermachiAI köməkçin',
			'onboarding.s4Body' => 'Təsərrüfatınla bağlı sual ver, öz dilində məsləhət al.',
			'tour.welcomeTitle' => 'Gəlin tanış olaq',
			'tour.welcomeBody' => 'Tətbiqi qısaca gəzək. İstənilən vaxt "Ötür" ilə dayandır.',
			'tour.aiTitle' => 'FermachiAI köməkçisi',
			'tour.aiBody' => 'Təsərrüfatınızla bağlı soruşun, dərhal cavab alın.',
			'tour.weatherTitle' => 'Hava və məsləhət',
			'tour.weatherBody' => 'Yerinizə görə hava proqnozu və sahə işləri üçün məsləhət.',
			'tour.auctionsTitle' => 'Hərrac',
			'tour.auctionsBody' => 'Canlı lotlara baxın və təklif verin.',
			'tour.searchTitle' => 'Axtarış',
			'tour.searchBody' => 'Texnika, xidmət və ya ləvazimatı adı ilə tapın.',
			'tour.nearMeTitle' => 'Yaxınlıqda',
			'tour.nearMeBody' => 'Bunu açın, elanlar sizə ən yaxından başlasın.',
			'tour.shelvesTitle' => 'Bölmələr',
			'tour.shelvesBody' => 'Texnika, xidmətlər və ləvazimat arasında keçin.',
			'tour.cardTitle' => 'Elanlar',
			'tour.cardBody' => 'Elana toxunun: təfərrüatlar, qiymət və sifariş.',
			'tour.messagesTitle' => 'Mesajlar',
			'tour.messagesBody' => 'Fermer, traktor sahibi və sürücü burada yazışır.',
			'tour.notificationsTitle' => 'Bildirişlər',
			'tour.notificationsBody' => 'Təklif və işlərlə bağlı yeniliklər burada görünür.',
			'tour.whatsappTitle' => 'Bizə yazın',
			'tour.whatsappBody' => 'Sualınız varsa, WhatsApp-da bizə birbaşa yazın.',
			'tour.createTitle' => '"+" düyməsi',
			'tour.createBody' => 'Bütün əməliyyatların menyusu buradan açılır.',
			'tour.servicesCreateTitle' => 'Sifariş, sorğu, elan',
			'tour.servicesCreateBody' => 'Texnika sifariş edin, iş üçün sorğu yerləşdirin və ya öz elanınızı paylaşın.',
			'tour.servicesMoreTitle' => 'Digər xidmətlər',
			'tour.servicesMoreBody' => 'Hərrac, hava, FermachiAI, sahələriniz, texnikanız və dəstək.',
			'tour.listingsTitle' => 'Elanlarım',
			'tour.listingsBody' => 'Öz elanlarınız burada. Yenisini bu düymə ilə əlavə edin.',
			'tour.requestsTitle' => 'Yaxınlıqdakı sorğular',
			'tour.requestsBody' => 'Ətrafdakı açıq işləri görün və özünüzə götürün.',
			'tour.ordersTitle' => 'İşlərim',
			'tour.ordersBody' => 'Bütün işlərin burada. Sənin növbən olanlar yuxarıdadır.',
			'tour.languageTitle' => 'Dil',
			'tour.languageBody' => 'Tətbiqin dilini istənilən vaxt dəyiş: Azərbaycan, İngilis, Rus.',
			'tour.profileLinksTitle' => 'Hesabınız',
			'tour.profileLinksBody' => 'Sahələr, texnika, ödənişlər və bildiriş ayarları.',
			'tour.supportTitle' => 'Dəstək',
			'tour.supportBody' => 'Suala görə bizə yazın. Bu turu da buradan yenidən baxa bilərsiniz.',
			'tour.doneTitle' => 'Hazırdır',
			'tour.doneBody' => 'Hamısı budur. Turu istənilən vaxt Profildən yenidən başlada bilərsən.',
			'tour.welcomeStart' => 'Başlayaq',
			'tour.next' => 'Növbəti',
			'tour.skip' => 'Ötür',
			'tour.done' => 'Bitir',
			'tour.replay' => 'Tətbiq turunu yenidən göstər',
			'tour.demoReplay' => 'İlk açılış təqdimatına bax',
			'tour.demoSeeSignup' => 'Qeydiyyata bax',
			'tour.demoSignupTitle' => 'Qeydiyyat',
			'tour.demoSignupNote' => 'Yeni istifadəçi belə qeydiyyatdan keçir. Bu yalnız nümayişdir.',
			'tour.demoClose' => 'Bağla',
			'tour.newsTitle' => 'Aqrar xəbərlər',
			'tour.newsBody' => 'Nazirlik və sektor xəbərləri, hər gün yenilənir.',
			'tour.homeTitle' => 'Əsas',
			'tour.homeBody' => 'Növbəti addımın həmişə buradadır.',
			'listingModeration.pending' => 'Gözləyir',
			'listingModeration.approved' => 'Təsdiqləndi',
			'listingModeration.rejected' => 'Rədd edildi',
			'admin.title' => 'Admin paneli',
			'admin.panel' => 'Admin paneli',
			'admin.moderation' => 'Təsdiqlər',
			'admin.pendingListings' => 'Təsdiq gözləyən elanlar',
			'admin.pendingCount' => ({required Object count}) => '${count} elan gözləyir',
			'admin.overview' => 'Ümumi baxış',
			'admin.users' => 'İstifadəçilər',
			'admin.listingsTotal' => 'Elanlar',
			'admin.bookings' => 'Sifarişlər',
			'admin.suspended' => 'Dayandırılmış',
			'admin.revenue' => 'Gəlir',
			'admin.inEscrow' => 'Gözləmədə',
			'admin.approve' => 'Təsdiqlə',
			'admin.reject' => 'Rədd et',
			'admin.queueEmptyTitle' => 'Hər şey təmizdir',
			'admin.queueEmptyBody' => 'Təsdiq gözləyən elan yoxdur.',
			'admin.rejectTitle' => 'Elanı rədd et',
			'admin.rejectReason' => 'Səbəb (istəyə bağlı)',
			'admin.rejectReasonPlaceholder' => 'Satıcıya səbəbi izah et',
			'admin.byProvider' => ({required Object name}) => 'Satıcı: ${name}',
			'admin.support' => 'Dəstək',
			'admin.supportOpenCount' => ({required Object count}) => '${count} açıq müraciət',
			'admin.conversations' => 'İstifadəçi yazışmaları',
			'admin.conversationsSub' => 'Təhlükəsizlik üçün yazışmalara bax (yalnız oxu)',
			'admin.conversationsEmpty' => 'Hələ yazışma yoxdur',
			'admin.supportEmptyTitle' => 'Müraciət yoxdur',
			'admin.supportEmptyBody' => 'Açıq dəstək müraciəti yoxdur.',
			'admin.supportThreadTitle' => 'Dəstək',
			'admin.resolve' => 'Həll edildi',
			'admin.supportResolvedNote' => 'Bu müraciət bağlanıb.',
			'admin.ratingLabel' => 'İstifadəçi qiyməti',
			'admin.filterPending' => 'Gözləyən',
			'admin.filterApproved' => 'Təsdiqlənmiş',
			'admin.filterRejected' => 'Rədd edilmiş',
			'admin.details' => 'Təfərrüatlar',
			'admin.seller' => 'Satıcı',
			'admin.photos' => 'Şəkillər',
			'admin.photosHint' => 'Silmək üçün şəklə toxun',
			'admin.removed' => 'Silinəcək',
			'admin.message' => 'Mesaj (istəyə bağlı)',
			'admin.messagePlaceholder' => 'Satıcıya qeyd əlavə et',
			'admin.photosReason' => 'Şəkillərin silinmə səbəbi',
			'admin.photosReasonPlaceholder' => 'Bu şəkilləri niyə silirsiniz? Satıcı bunu görəcək.',
			'admin.needPhotosReason' => 'Şəkilləri silmək üçün səbəb yazın.',
			'admin.needRejectMessage' => 'Rədd səbəbini yazın. Satıcı bunu bildiriş kimi görəcək.',
			'admin.tabs.inbox' => 'İşlər',
			'admin.tabs.listings' => 'Elanlar',
			'admin.tabs.support' => 'Dəstək',
			'admin.tabs.lookup' => 'Axtar',
			'admin.tabs.more' => 'Daha çox',
			'admin.inbox.title' => 'Gözləyən işlər',
			'admin.inbox.listings' => 'Təsdiq gözləyən elanlar',
			'admin.inbox.support' => 'Cavab gözləyən müraciətlər',
			'admin.inbox.bookings' => 'Problemli sifarişlər',
			'admin.inbox.auctions' => 'Hərrac: diqqət tələb edir',
			'admin.inbox.allClear' => 'Hamısı qaydasındadır',
			'admin.inbox.nothing' => 'Gözləyən yoxdur',
			'admin.inbox.recent' => 'Son fəaliyyət',
			'admin.inbox.seeAll' => 'Hamısı',
			'admin.inbox.sale' => 'Hərrac',
			'admin.inbox.noActivity' => 'Hələ heç nə edilməyib',
			'admin.inbox.approvals' => 'Hesab təsdiqləri',
			'admin.attentionBooking.payment_failed' => 'Ödəniş alınmadı',
			'admin.attentionBooking.overdue_start' => 'Ödənilib, başlanmayıb',
			'admin.attentionBooking.unfunded_past_start' => 'Vaxtı keçib, ödənilməyib',
			'admin.attentionBooking.awaiting_confirmation' => 'Alıcı təsdiqləmir',
			'admin.attentionBooking.stale' => 'Uzun müddət açıqdır',
			'admin.attentionBooking.tractor_no_operator' => 'Operator yoxdur',
			'admin.attentionBooking.tractor_unfunded' => 'Ödənilməyib',
			'admin.attentionBooking.tractor_no_offers' => 'Təklif yoxdur',
			'admin.attentionBooking.bank_transfer_pending' => 'Köçürmə yoxlanılmalıdır',
			'admin.attentionAuction.payment_overdue_soon' => 'Ödəniş vaxtı bitir',
			'admin.attentionAuction.stuck_draft' => 'Başlamayıb',
			'admin.attentionAuction.relist_candidate' => 'Yenidən çıxarıla bilər',
			'admin.attentionAuction.sale_unpublished' => 'Hərrac dərc olunmayıb',
			'admin.action.listing_approved' => 'Elan təsdiqləndi',
			'admin.action.listing_rejected' => 'Elan rədd edildi',
			'admin.action.listing_auction_runs_set' => 'Hərrac cəhdləri dəyişdi',
			'admin.action.listing_created' => 'Elan yerləşdirildi',
			'admin.action.listing_edited' => 'Elan düzəldildi',
			'admin.action.auction_cancelled' => 'Hərrac ləğv edildi',
			'admin.action.auction_event_created' => 'Hərrac yaradıldı',
			'admin.action.auction_event_updated' => 'Hərrac dəyişdirildi',
			'admin.action.auction_event_published' => 'Hərrac dərc edildi',
			'admin.action.user_suspended' => 'İstifadəçi dayandırıldı',
			'admin.action.user_reactivated' => 'İstifadəçi bərpa edildi',
			'admin.action.user_restored' => 'Hesab geri qaytarıldı',
			'admin.action.support_replied' => 'Dəstəyə cavab verildi',
			'admin.action.support_resolved' => 'Müraciət həll edildi',
			'admin.action.conversation_replied' => 'Fermachi adından cavab',
			'admin.action.banner_created' => 'Banner əlavə edildi',
			'admin.action.banner_updated' => 'Banner dəyişdirildi',
			'admin.action.banner_deleted' => 'Banner silindi',
			'admin.action.legal_updated' => 'Hüquqi sənəd yeniləndi',
			'admin.action.settings_contact_updated' => 'Əlaqə məlumatı yeniləndi',
			'admin.action.user_owner_approved' => 'Traktor sahibi təsdiqləndi',
			'admin.action.user_owner_rejected' => 'Traktor sahibi rədd edildi',
			'admin.action.user_operator_approved' => 'Operator təsdiqləndi',
			'admin.action.user_operator_rejected' => 'Operator rədd edildi',
			'admin.action.tractor_service_updated' => 'Traktor qiyməti dəyişdi',
			'admin.action.settings_tractor_updated' => 'Yanacaq qiyməti dəyişdi',
			'admin.action.user_document_viewed' => 'Sənədə baxıldı',
			'admin.action.user_updated' => 'İstifadəçi düzəldildi',
			'admin.action.equipment_approved' => 'Traktor təsdiqləndi',
			'admin.action.equipment_rejected' => 'Traktor rədd edildi',
			'admin.action.equipment_updated' => 'Traktor düzəldildi',
			'admin.action.booking_status_changed' => 'Sifarişin statusu dəyişdi',
			'admin.action.payment_received' => 'Ödəniş alındı',
			'admin.field.title' => 'ad',
			'admin.field.description' => 'təsvir',
			'admin.field.location' => 'yer',
			'admin.field.starts_at' => 'açılış',
			'admin.field.ends_at' => 'bağlanma',
			'admin.field.lot_interval_seconds' => 'fasilə',
			'admin.field.inspection_note' => 'baxış qeydi',
			'admin.field.photo_url' => 'şəkil',
			'admin.field.photos' => 'şəkillər',
			'admin.field.price' => 'qiymət',
			'admin.field.lot_grade' => 'vəziyyət',
			'admin.field.is_active' => 'aktivlik',
			'admin.field.image_url' => 'şəkil',
			'admin.field.link_url' => 'keçid',
			'admin.field.sort_order' => 'sıra',
			'admin.field.show_title' => 'başlıq',
			'admin.field.phone' => 'telefon',
			'admin.field.email' => 'e-poçt',
			'admin.field.whatsapp' => 'WhatsApp',
			'admin.field.address' => 'ünvan',
			'admin.field.socials' => 'sosial şəbəkələr',
			'admin.field.bank_name' => 'bank',
			'admin.field.bank_iban' => 'IBAN',
			'admin.field.bank_recipient' => 'alıcı',
			'admin.field.bank_voen' => 'VÖEN',
			'admin.history.title' => 'Tarixçə',
			'admin.history.empty' => 'Hələ qeyd yoxdur',
			'admin.history.reason' => 'Səbəb',
			'admin.history.note' => 'Qeyd',
			'admin.history.fields' => 'Dəyişənlər',
			'admin.history.photosRemoved' => ({required Object n}) => '${n} şəkil silindi',
			'admin.history.houseLimit' => 'standart',
			'admin.activity.title' => 'Fəaliyyət',
			'admin.activity.groupAll' => 'Hamısı',
			'admin.activity.groupListings' => 'Elanlar',
			'admin.activity.groupUsers' => 'İstifadəçilər',
			'admin.activity.groupSupport' => 'Dəstək',
			'admin.activity.groupAuctions' => 'Hərraclar',
			'admin.activity.groupContent' => 'Məzmun',
			'admin.activity.groupBookings' => 'Sifarişlər',
			'admin.lookup.title' => 'Axtar',
			'admin.lookup.users' => 'İstifadəçilər',
			'admin.lookup.bookings' => 'Sifarişlər',
			'admin.lookup.payments' => 'Ödənişlər',
			'admin.lookup.searchUsers' => 'Ad, telefon və ya e-poçt',
			'admin.lookup.searchBookings' => 'Kod, ad və ya elan',
			'admin.lookup.searchPayments' => 'Kod, sifariş və ya ad',
			'admin.lookup.noResults' => 'Heç nə tapılmadı',
			'admin.lookup.pendingTransfers' => 'Gözləyən köçürmələr',
			'admin.user.phone' => 'Telefon',
			'admin.user.email' => 'E-poçt',
			'admin.user.region' => 'Region',
			'admin.user.joined' => 'Qoşulub',
			'admin.user.status' => 'Status',
			'admin.user.active' => 'Aktiv',
			'admin.user.suspended' => 'Dayandırılıb',
			'admin.user.deleted' => 'Silinib',
			'admin.user.suspend' => 'Dayandır',
			'admin.user.reactivate' => 'Bərpa et',
			'admin.user.suspendTitle' => 'İstifadəçini dayandırmaq?',
			'admin.user.suspendBody' => 'Hesabdan çıxarılacaq və daxil ola bilməyəcək.',
			'admin.user.reactivateTitle' => 'İstifadəçini bərpa etmək?',
			'admin.user.ordersPlaced' => 'Verdiyi sifarişlər',
			'admin.user.jobsTaken' => 'Aldığı işlər',
			'admin.user.spent' => 'Xərclədi',
			'admin.user.earned' => 'Qazandı',
			'admin.user.recentBookings' => 'Son sifarişlər',
			'admin.user.noBookings' => 'Sifariş yoxdur',
			'admin.user.edit' => 'Redaktə et',
			'admin.user.editTitle' => 'İstifadəçini düzəlt',
			'admin.user.name' => 'Ad',
			'admin.user.types' => 'Hesab növləri',
			'admin.user.farmer' => 'Fermer',
			'admin.user.experienceYears' => 'Təcrübə (il)',
			'admin.user.radiusKm' => 'Radius (km)',
			'admin.user.minRate' => 'Ən az haqq (₼/ha)',
			'admin.user.saved' => 'Yadda saxlandı',
			'admin.booking.title' => 'Sifariş',
			'admin.booking.parties' => 'Tərəflər',
			'admin.booking.customer' => 'Alıcı',
			'admin.booking.provider' => 'Satıcı / icraçı',
			'admin.booking.listing' => 'Elan',
			'admin.booking.details' => 'Təfərrüatlar',
			'admin.booking.requested' => 'Sifariş verilib',
			'admin.booking.scheduled' => 'Plan tarixi',
			'admin.booking.quantity' => 'Miqdar',
			'admin.booking.quoted' => 'Təklif olunan qiymət',
			'admin.booking.agreed' => 'Razılaşdırılan qiymət',
			'admin.booking.kFinal' => 'Yekun qiymət',
			'admin.booking.payments' => 'Ödənişlər',
			'admin.booking.noPayments' => 'Ödəniş yoxdur',
			'admin.booking.openChat' => 'Yazışmaya bax',
			'admin.booking.changeStatus' => 'Statusu dəyiş',
			'admin.booking.stage' => 'Mərhələ',
			'admin.booking.note' => 'Qeyd',
			'admin.booking.notePlaceholder' => 'Səbəbi yaz. Hər iki tərəf görəcək.',
			'admin.booking.noteRequired' => 'Qeyd yaz.',
			'admin.booking.statusChanged' => 'Status dəyişdi',
			'admin.booking.target.open' => 'Açıq',
			'admin.booking.target.ready' => 'Hazır',
			'admin.booking.target.in_progress' => 'İcrada',
			'admin.booking.target.completed' => 'Tamamlandı',
			'admin.booking.target.cancelled' => 'Ləğv edildi',
			'admin.booking.received' => 'Ödəniş alındı',
			'admin.booking.receivedTitle' => 'Köçürmə hesaba gəlib?',
			'admin.booking.receivedBody' => 'İş hazır olacaq.',
			'admin.booking.bankPending' => 'Köçürmə gözləyir',
			'admin.booking.commissionOwed' => 'Komissiya borcu',
			'admin.approveNext' => 'Təsdiqlə və növbəti',
			'admin.rejectNext' => 'Rədd et və növbəti',
			'admin.position' => ({required Object n, required Object total}) => '${n} / ${total}',
			'admin.submitted' => ({required Object ago}) => '${ago} göndərilib',
			'admin.searchListings' => 'Elan adı və ya satıcı',
			'admin.supportFilter.awaiting' => 'Cavab gözləyir',
			'admin.supportFilter.open' => 'Açıq',
			'admin.supportFilter.resolved' => 'Həll olunub',
			'admin.supportFilter.all' => 'Hamısı',
			'admin.searchSupport' => 'Ad, telefon və ya e-poçt',
			'admin.quickReplies.0' => 'Salam! Necə kömək edə bilərəm?',
			'admin.quickReplies.1' => 'Təşəkkürlər, yoxlayırıq.',
			'admin.quickReplies.2' => 'Zəhmət olmasa sifariş kodunu göndərin.',
			'admin.quickReplies.3' => 'Bir az gözləyin, tezliklə cavab verəcəyik.',
			'admin.quickReplies.4' => 'Məsələ həll olundu. Başqa sualınız var?',
			'admin.more.title' => 'Daha çox',
			'admin.more.goMarket' => 'Bazara keç',
			'admin.more.profile' => 'Profil',
			'admin.more.contact' => 'Əlaqə və bank',
			'admin.contact.title' => 'Əlaqə və bank',
			'admin.contact.phone' => 'Telefon',
			'admin.contact.email' => 'E-poçt',
			'admin.contact.whatsapp' => 'WhatsApp',
			'admin.contact.address' => 'Ünvan',
			'admin.contact.bank' => 'Bank hesabı',
			'admin.contact.bankHint' => 'Fermerlər bank köçürməsi üçün bu hesabı görür.',
			'admin.contact.bankName' => 'Bank adı',
			'admin.contact.iban' => 'IBAN',
			'admin.contact.recipient' => 'Alıcı',
			'admin.contact.voen' => 'VÖEN',
			'admin.contact.saved' => 'Yadda saxlandı',
			'support.title' => 'Dəstək',
			'support.inputPlaceholder' => 'Mesaj yazın…',
			'support.emptyHint' => 'Sualınızı yazın, komandamız cavab verəcək.',
			'support.faqTab' => 'Suallar',
			'support.chatTab' => 'Canlı söhbət',
			'support.contactTitle' => 'Bizimlə əlaqə',
			'support.askUs' => 'Cavab tapmadın? Bizə yaz',
			'support.askUsHint' => 'Komandamız canlı söhbətdə cavab verir',
			'support.rateTitle' => 'Bu dəstək sessiyası bağlandı',
			'support.rateSubtitle' => 'Sessiyanı qiymətləndirin, istəsəniz rəy yazın.',
			'support.rateFeedbackPlaceholder' => 'Rəyiniz (istəyə bağlı)',
			'support.rateSubmit' => 'Göndər',
			'support.rateLater' => 'Sonra',
			'support.rateThanks' => 'Təşəkkürlər! Rəyiniz qeydə alındı.',
			'support.resolvedBanner' => 'Bu dəstək sessiyası bağlandı.',
			'support.faq1q' => 'Sifariş necə verilir?',
			'support.faq1a' => 'Əsas səhifədə \'+\' düyməsinə bas, \'Sifariş ver\' seç. Elanı seç, təsərrüfatını və vaxtı göstər, təsdiqlə. Üç addımdır.',
			'support.faq2q' => 'Ödəniş necə işləyir?',
			'support.faq2a' => 'Qiymət razılaşandan sonra ödəniş tutulur, amma qorumada saxlanılır. Satıcıya yalnız hər iki tərəf işin bitdiyini təsdiqləyəndə keçir. İş baş tutmasa, pul geri qayıdır.',
			'support.faq3q' => 'Komissiya nə qədərdir?',
			'support.faq3a' => 'Alıcı heç bir komissiya ödəmir. Satıcıdan tamamlanan satışdan 20% tutulur. Qoşulmaq, elan yerləşdirmək, sorğu göndərmək və yazışmaq pulsuzdur.',
			'support.faq4q' => 'Elanı necə yerləşdirim?',
			'support.faq4a' => '\'+\' düyməsindən \'Elan yerləşdir\' seç. Növü seç, şəkil və ad əlavə et, qiyməti yaz, təsdiqlə. Elan yoxlamadan sonra dərc olunur.',
			'support.faq5q' => 'Açıq sorğu nədir?',
			'support.faq5a' => 'Konkret elan seçmək istəmirsənsə, işi təsvir et: nə lazımdır, harada, nə vaxt. Uyğun texnikası olan təchizatçılara bildiriş gedir və onlar təklif göndərir.',
			'support.faq6q' => 'Qiyməti kim müəyyən edir?',
			'support.faq6a' => 'Tərəflər özləri. Satıcı təklif edir, sən qəbul edirsən və ya öz qiymətini yazırsan. Razılaşana qədər iş başlamır.',
			'common.all' => 'Hamısı',
			'common.tryAgain' => 'Yenidən cəhd et',
			'common.somethingWentWrong' => 'Nəsə səhv getdi',
			'common.cancel' => 'Ləğv et',
			'common.delete' => 'Sil',
			'common.save' => 'Yadda saxla',
			'common.seeAll' => 'Hamısına bax',
			'common.back' => 'Geri',
			'common.kContinue' => 'Davam et',
			'common.optional' => '(istəyə bağlı)',
			'common.required' => 'Tələb olunur',
			'common.error' => 'Xəta',
			'common.failed' => 'Alınmadı',
			'common.notFound' => 'Tapılmadı',
			'common.km' => 'km',
			'common.ha' => 'ha',
			'common.location' => 'Məkan',
			'common.ok' => 'Oldu',
			'common.share' => 'Paylaş',
			'common.showPassword' => 'Şifrəni göstər',
			'common.hidePassword' => 'Şifrəni gizlət',
			'common.close' => 'Bağla',
			'common.remove' => 'Sil',
			'common.stars' => ({required Object n}) => 'Qiymət: ${n}',
			'common.networkError' => 'Bağlantı yoxdur. İnterneti yoxlayıb yenidən cəhd edin.',
			'common.serverError' => 'Nəsə alınmadı. Bir az sonra yenidən cəhd edin.',
			'brand.tagline' => 'Fermer bazarı',
			'legal.privacy' => 'Məxfilik siyasəti',
			'legal.terms' => 'İstifadə şərtləri',
			'legal.agreePrefix' => 'Davam etməklə',
			'legal.agreeAnd' => 'və',
			'legal.agreeSuffix' => ' ilə razılaşırsınız.',
			'legal.acceptPrefix' => '',
			'legal.acceptSuffix' => ' ilə razıyam.',
			'legal.mustAccept' => 'Davam etmək üçün şərtləri qəbul edin.',
			'map.finish' => 'Bitir',
			'map.clear' => 'Təmizlə',
			'map.undo' => 'Geri al',
			'map.tapToDraw' => 'Sahənin künclərini əlavə etmək üçün toxunun',
			'map.tapToDrop' => 'Məkanı seçmək üçün xəritəyə toxunun',
			'map.search' => 'Yer axtar…',
			'map.drawYourFarm' => 'Təsərrüfatınızı çəkin',
			'map.drawHint' => 'Sahənin künclərinə toxunaraq sərhədi çəkin. Sahə avtomatik hesablanır.',
			'map.pickLocation' => 'Məkanı seçin',
			'map.pickLocationHint' => 'Sorğunuzun yerini seçmək üçün xəritəyə toxunun.',
			'map.boundary' => 'Sərhəd',
			'map.locationSelected' => 'Məkan seçildi',
			'map.noBoundary' => 'Sərhəd çəkilməyib',
			'map.zoomIn' => 'Yaxınlaşdır',
			'map.zoomOut' => 'Uzaqlaşdır',
			'auth.intro' => 'Fermerlər traktor çağırır, traktor sahibləri iş tapır.',
			'auth.signIn' => 'Daxil ol',
			'auth.password' => 'Şifrə',
			'auth.enterCredentials' => 'Nömrənizi və şifrənizi daxil edin.',
			'auth.couldNotSignIn' => 'Daxil olmaq mümkün olmadı. Bağlantınızı yoxlayın.',
			'auth.newHere' => 'Burada yenisiniz?',
			'auth.createAccount' => 'Hesab yaradın',
			'auth.forgotPassword' => 'Şifrəni unutmusunuz?',
			'auth.demoAccounts' => 'Demo hesablar – şifrə “password”',
			'auth.apiHint' => 'API: cihazınız üçün EXPO_PUBLIC_API_BASE_URL təyin edin.',
			'auth.roleMember' => 'İstifadəçi',
			'auth.roleSeller' => 'Üzv · satıcı',
			'auth.roleBuyer' => 'Üzv · alıcı',
			'auth.countryLabel' => 'Ölkə',
			'auth.sectorsTitle' => 'Nə yetişdirirsiniz?',
			'auth.sectorsHint' => 'Uyğun olanların hamısını seçin',
			'auth.roleTitle' => 'Siz kimsiniz?',
			'auth.roleHint' => 'Bir və ya bir neçəsini seçin',
			'auth.roleFarmer' => 'Fermer',
			'auth.roleFarmerDesc' => 'Torpaq becərirəm, məhsul yetişdirirəm',
			'auth.roleSupplier' => 'Təchizatçı',
			'auth.roleSupplierDesc' => 'Məhsul, gübrə və ya ləvazimat satıram',
			'auth.rolePickOne' => 'Ən azı birini seçin',
			'auth.sellerTitle' => 'Satıcı məlumatları',
			'auth.sellerHint' => 'Alıcılar sizi tanısın',
			'auth.businessName' => 'Ad / şirkət adı',
			'auth.voen' => 'VÖEN',
			'auth.voenHint' => '10 rəqəm. Satışa başlamazdan əvvəl lazımdır, indi boş buraxa bilərsiniz.',
			'auth.voenNeededToSell' => 'Məhsul satmaq üçün VÖEN lazımdır.',
			'auth.productTypes' => 'Nə satırsınız?',
			'auth.locationTitle' => 'Təsərrüfatınız haradadır?',
			'auth.locationHint' => 'Sizi tapdıq. Lazım olsa, nişanı sürüşdürün.',
			'auth.locating' => 'Yeriniz müəyyən edilir…',
			'auth.farmNameAuto' => ({required Object name}) => '${name} təsərrüfatı',
			'auth.roleOperator' => 'Traktor sürürəm',
			'auth.roleAdmin' => 'Admin',
			'auth.createYourAccount' => 'Hesabınızı yaradın',
			'auth.registerIntro' => 'Traktor çağırmaq və ya traktorunuzla iş tapmaq üçün bir hesab.',
			'auth.fullName' => 'Ad və soyad',
			'auth.firstName' => 'Ad',
			'auth.lastName' => 'Soyad',
			'auth.firstNamePlaceholder' => 'Aysel',
			'auth.lastNamePlaceholder' => 'Məmmədova',
			'auth.nameHint' => 'Şəxsiyyət vəsiqəsində olduğu kimi yazın.',
			'auth.phone' => 'Telefon',
			'auth.phoneHint' => 'Nömrənizə təsdiq kodu göndərəcəyik.',
			'auth.phoneCountry' => 'Ölkə seçin',
			'auth.phoneSearch' => 'Ölkə axtar…',
			'auth.photoTitle' => 'Profil şəkli',
			'auth.photoHint' => 'İstəyə bağlı. Sizi tanınan edir.',
			'auth.confirmPassword' => 'Şifrəni təsdiqləyin',
			'auth.minPassword' => 'Ən azı 8 simvol',
			'auth.passwordsDontMatch' => 'Şifrələr uyğun gəlmir',
			'auth.couldNotRegister' => 'Qeydiyyat mümkün olmadı.',
			'auth.alreadyHaveAccount' => 'Artıq hesabınız var?',
			'auth.otpTitle' => 'Nömrənizi təsdiqləyin',
			'auth.otpSentTo' => ({required Object phone}) => 'Kodu ${phone} nömrəsinə göndərdik.',
			'auth.otpConfirm' => 'Təsdiqlə',
			'auth.otpResend' => 'Kodu yenidən göndər',
			'auth.otpResendIn' => ({required Object seconds}) => 'Yeni kod ${seconds} saniyə sonra',
			'auth.otpInvalid' => 'Kod yanlışdır.',
			'auth.otpWrongNumber' => 'Nömrəni dəyişdirin',
			'auth.resetTitle' => 'Şifrəni bərpa edin',
			'auth.resetIntro' => 'Nömrənizi daxil edin, kod göndərək.',
			'auth.resetNewPassword' => 'Yeni şifrə',
			'auth.resetSubmit' => 'Şifrəni yenilə',
			'auth.resetDone' => 'Şifrəniz yeniləndi. Daxil ola bilərsiniz.',
			'auth.emailOptional' => 'E-poçt (istəyə bağlı)',
			'auth.emailOptionalHint' => 'Bildirişlər üçün. Tələb olunmur.',
			'auth.roleOwner' => 'Traktorum var',
			'auth.roleOwnerDesc' => 'Öz traktorumla iş görürəm, sürücüm də ola bilər',
			'auth.roleOperatorDesc' => 'Traktorum yoxdur, başqalarının traktorunu sürürəm',
			'tabs.home' => 'Əsas',
			'tabs.discover' => 'Bazar',
			'tabs.jobs' => 'İşlərim',
			'tabs.orders' => 'Sifarişlərim',
			'tabs.listings' => 'Elanlarım',
			'tabs.messages' => 'Mesajlar',
			'tabs.profile' => 'Profil',
			'tabs.farms' => 'Təsərrüfatlarım',
			'tabs.create' => 'Yarat',
			'home.subtitle' => 'Sizin fermer bazarınız.',
			'home.goodMorning' => 'Sabahınız xeyir',
			'home.goodAfternoon' => 'Günortanız xeyir',
			'home.goodEvening' => 'Axşamınız xeyir',
			'home.there' => 'dostum',
			'home.services' => 'Xidmətlər',
			'home.rentMachinery' => 'Texnika icarəsi',
			'home.fieldServices' => 'Sahə xidmətləri',
			'home.buySupplies' => 'Məhsul və ləvazimat',
			'home.sellAndEarn' => 'Sat və qazan',
			'home.activeOrders' => 'Aktiv sifarişlər',
			'home.ordersHint' => 'Davam edən işlərinə bax',
			'home.noActiveOrders' => 'Hələ aktiv sifariş yoxdur',
			'home.placeAnOrder' => 'Sifariş ver',
			'home.postRequest' => 'Açıq sorğu göndər',
			'home.postListing' => 'Elan yerləşdir',
			'home.nearbyRequests' => 'Yaxınlıqdakı sorğular',
			'home.nearbyRequestsHint' => 'Yaxınlıqdakı açıq sorğulara baxın və iş götürün',
			'home.heroTitle' => 'Torpaq hazırdır. Traktor gəlsin.',
			'home.newListings' => 'Yeni elanlar',
			'home.tileRequest' => 'Sorğu',
			'home.seasonTitle' => 'Mövsümün işləri',
			'home.yourOrder' => 'Sənin sifarişin',
			'home.avgPerHa' => ({required Object price}) => 'orta ${price} ₼/ha',
			'home.allN' => ({required Object n}) => 'Hamısı (${n})',
			'home.offersIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} təklif gəlib. Birini seç.', other: '${n} təklif gəlib. Birini seç.', ), 
			'discover.locationUnavailable' => 'Yeriniz tapılmadı. Telefonda məkan icazəsini yoxlayın.',
			'discover.searchPlaceholder' => 'Texnika, xidmət və ləvazimat axtarın',
			'discover.equipment' => 'Texnika',
			'discover.services' => 'Xidmətlər',
			'discover.supplies' => 'Ləvazimat',
			'discover.allCategories' => 'Bütün kateqoriyalar',
			'discover.wholeCategory' => ({required Object name}) => 'Bütün ${name}',
			'discover.nothingFound' => 'Heç nə tapılmadı',
			'discover.tryDifferentSearch' => 'Başqa kateqoriya və ya axtarış sözü sınayın.',
			'discover.nearMe' => 'Yaxınlıqda',
			'discover.locating' => 'Yerinizi axtarırıq…',
			_ => null,
		} ?? switch (path) {
			'discover.nearMeFailed' => 'Yerinizi müəyyən etmək olmadı. Parametrlərdə məkana icazə verin.',
			'bookings.active' => 'Aktiv',
			'bookings.completed' => 'Tamamlanıb',
			'bookings.cancelled' => 'Ləğv edilib',
			'bookings.buying' => 'Alıram',
			'bookings.selling' => 'Satıram',
			'bookings.nothingHereYet' => 'Hələ heç nə yoxdur',
			'bookings.ordersWillAppear' => 'Sifariş və bron­larınız burada görünəcək.',
			'bookings.noneForFilter' => 'Bu filtrə uyğun sifariş yoxdur',
			'listing.orderThis' => 'Bunu sifariş et',
			'listing.requestThis' => 'Bunu istə',
			'listing.adminBrowseOnly' => 'Admin kimi baxa bilərsiniz, lakin sifariş verə bilməzsiniz.',
			'listing.price' => 'Qiymət',
			'listing.details' => 'Təfərrüatlar',
			'listing.type' => 'Növ',
			'listing.category' => 'Kateqoriya',
			'listing.available' => 'Mövcuddur',
			'listing.serviceRadius' => 'Xidmət radiusu',
			'listing.city' => 'Yer',
			'listing.distance' => 'Məsafə',
			'listing.specs' => 'Xüsusiyyətlər',
			'listing.about' => 'Haqqında',
			'listing.pendingReviewNote' => 'Bu elan yoxlanılır və təsdiqlənənə qədər ictimai deyil.',
			'listing.rejectedTitle' => 'Elan rədd edildi',
			'listing.rejectedNoReason' => 'Səbəb göstərilməyib.',
			'listing.provider' => 'Təchizatçı',
			'listing.priceOnRequest' => 'Qiymət sorğu ilə',
			'listing.kmAway' => 'km uzaqda',
			'listing.typeRental' => 'İcarə',
			'listing.typeService' => 'Xidmət',
			'listing.typeGoods' => 'Mallar',
			'listing.similar' => 'Bənzər elanlar',
			'myListings.noListingsYet' => 'Hələ elan yoxdur',
			'myListings.listSomething' => 'Texnika, xidmət və ya ləvazimat yerləşdirin ki, başqaları onları tapıb sifariş edə bilsin.',
			'myListings.status' => 'Status',
			'myListings.pricing' => 'Qiymət',
			'myListings.deleteListing' => 'Elanı sil',
			'myListings.editListing' => 'Elanı redaktə et',
			'myListings.deleteListingConfirm' => 'Bu, elanı bazardan silir. Davam edilsin?',
			'myListings.couldNotDelete' => 'Silmək mümkün olmadı',
			'premium.badge' => 'Premium',
			'premium.make' => 'Premium et',
			'premium.extend' => 'Premiumu uzat',
			'premium.subtitle' => 'Elanını bazarın yuxarısında göstər',
			'premium.priceMonthly' => '5 ₼ / ay',
			'premium.activeUntil' => ({required Object date}) => 'Premium ${date} tarixinədək aktivdir',
			'premium.confirmTitle' => 'Elanı premium et',
			'premium.confirmBody' => '30 gün üçün 5 ₼. Elanın kəşfin yuxarısında görünəcək.',
			'premium.confirm' => 'Ödə və irəli çək',
			'premium.success' => 'Elan indi premiumdur',
			'premium.failed' => 'Əməliyyat alınmadı',
			'attribute.brand' => 'Marka',
			'attribute.pack_size' => 'Ölçü',
			'attribute.production_country' => 'İstehsalçı ölkə',
			'attribute.production_year' => 'İstehsal ili',
			'attribute.horsepower' => 'At gücü',
			'attribute.make' => 'Marka',
			'attribute.model' => 'Model',
			'attribute.year' => 'İl',
			'attribute.engine_type' => 'Mühərrik',
			'attribute.mileage' => 'Yürüş',
			'attribute.kNew' => 'Yeni',
			'attribute.variety' => 'Sort',
			'attribute.grade' => 'Dərəcə',
			'attribute.mkt_code' => 'MKT kodu',
			'attribute.barcode' => 'Barkod',
			'external.showContact' => 'Əlaqə məlumatları',
			'external.contactHint' => 'Satıcı ilə birbaşa əlaqə saxlayın.',
			'external.noContact' => 'Bu satıcı üçün əlaqə məlumatı yoxdur.',
			'external.somethingWrong' => 'Nəsə səhv getdi. Yenidən cəhd edin.',
			'listingStatus.available' => 'Mövcuddur',
			'listingStatus.busy' => 'Məşğuldur',
			'listingStatus.maintenance' => 'Təmirdə',
			'listingStatus.inactive' => 'Qeyri-aktiv',
			'listingStatus.out_of_stock' => 'Stokda yoxdur',
			'newListing.rentalLabel' => 'Texnika',
			'newListing.rentalHint' => 'Texnikanı icarəyə verin',
			'newListing.serviceLabel' => 'Xidmət',
			'newListing.serviceHint' => 'Sahə işi təklif edin',
			'newListing.goodsLabel' => 'Ləvazimat',
			'newListing.goodsHint' => 'Toxum, yem satın…',
			'newListing.whatAreYouListing' => 'Nə yerləşdirirsiniz?',
			'newListing.category' => 'Kateqoriya',
			'newListing.pickCategory' => 'Kateqoriya seçin',
			'newListing.categorySearch' => 'Kateqoriya axtar…',
			'newListing.categoryAll' => ({required Object name}) => 'Hamısı: ${name}',
			'newListing.categoryNoMatch' => 'Uyğun kateqoriya tapılmadı.',
			'newListing.details' => 'Təfərrüatlar',
			'newListing.title' => 'Başlıq',
			'newListing.titlePlaceholderGoods' => 'məs. Buğda toxumu (50kq)',
			'newListing.titlePlaceholderEquip' => 'məs. John Deere 6155M',
			'newListing.photo' => 'Şəkil',
			'newListing.photos' => 'Şəkillər',
			'newListing.submittedTitle' => 'Yoxlamaya göndərildi',
			'newListing.submittedBody' => 'Elan admin təsdiqindən sonra yayımlanacaq.',
			'newListing.description' => 'Təsvir',
			'newListing.descriptionPlaceholder' => 'İstəyə bağlı təfərrüatlar…',
			'newListing.priceAzn' => 'Qiymət (AZN)',
			'newListing.price' => 'Qiymət',
			'newListing.pricePlaceholder' => 'məs. 40',
			'newListing.unit' => 'Vahid',
			'newListing.stock' => 'Ehtiyat',
			'newListing.quantityAvailable' => 'Mövcud miqdar',
			'newListing.unitPlaceholder' => 'kq, kisə, ədəd…',
			'newListing.unitOther' => 'Digər',
			'newListing.specs' => 'Xüsusiyyətlər',
			'newListing.make' => 'Marka',
			'newListing.model' => 'Model',
			'newListing.horsepower' => 'At gücü',
			'newListing.baseLocation' => 'Əsas məkan',
			'newListing.cityLabel' => 'Şəhər / rayon',
			'newListing.goodsCityLabel' => 'Harada yerləşir',
			'newListing.cityPick' => 'Şəhər seçin',
			'newListing.citySearch' => 'Şəhər və ya rayon axtar',
			'newListing.cityUseMine' => 'Yerimi təyin et',
			'newListing.cityLocating' => 'Yer müəyyən edilir...',
			'newListing.cityNoFix' => 'Yerinizi tapmaq olmadı. Siyahıdan seçin.',
			'newListing.cityNone' => 'Heç nə tapılmadı',
			'newListing.cityExact' => 'Dəqiq yer',
			'newListing.coordinates' => 'Koordinatlar',
			'newListing.createListing' => 'Elan yarat',
			'newListing.saveChanges' => 'Dəyişiklikləri yadda saxla',
			'newListing.editNavTitle' => 'Elanı redaktə et',
			'newListing.updatedTitle' => 'Elan yeniləndi',
			'newListing.updatedBody' => 'Dəyişikliklər yenidən təsdiq üçün göndərildi.',
			'imagePicker.addPhoto' => 'Şəkil əlavə et',
			'imagePicker.optionalHint' => 'İstəyə bağlı, lakin elanların şəkillə daha yaxşı görünüşü olur',
			'imagePicker.maxReached' => ({required Object count}) => 'Maksimum ${count} şəkil',
			'imagePicker.photosHint' => ({required Object count}) => '${count}-ə qədər şəkil əlavə et. Birincisi üz qabığıdır.',
			'imagePicker.cover' => 'Üz qabığı',
			'imagePicker.chooseFromLibrary' => 'Qalereyadan seç',
			'imagePicker.takePhoto' => 'Şəkil çək',
			'imagePicker.cropTitle' => 'Şəkli tənzimləyin',
			'imagePicker.cropHint' => 'Dairəyə sığdırmaq üçün sürüşdürün və yaxınlaşdırın.',
			'imagePicker.replace' => 'Dəyiş',
			'imagePicker.remove' => 'Sil',
			'imagePicker.removePhoto' => 'Şəkli silmək?',
			'imagePicker.uploadFailed' => 'Yükləmə alınmadı',
			'imagePicker.permissionNeeded' => 'İcazə lazımdır',
			'imagePicker.libraryPermission' => 'Şəkil seçmək üçün qalereyaya giriş icazəsi verin.',
			'imagePicker.cameraPermission' => 'Şəkil çəkmək üçün kameraya giriş icazəsi verin.',
			'video.sectionTitle' => 'Video',
			'video.add' => 'Video əlavə et',
			'video.uploading' => 'Yüklənir...',
			'video.attached' => 'Video əlavə edildi',
			'video.remove' => 'Sil',
			'video.uploadFailed' => 'Video yüklənmədi',
			'video.hint' => 'Qısa məhsul videosu, maksimum 50 MB.',
			'book.whatDoYouNeed' => 'Nə lazımdır?',
			'book.noListingsAvailable' => 'Hazırda mövcud elan yoxdur.',
			'book.quantity' => 'Miqdar',
			'book.quantityPlaceholder' => 'məs. 10',
			'book.available' => 'mövcuddur',
			'book.whichFarm' => 'Hansı təsərrüfat?',
			'book.locationSet' => 'Məkan təyin edilib',
			'book.noFarmsYet' => 'Hələ təsərrüfatınız yoxdur. Bunu istəmək üçün bir təsərrüfat əlavə edin.',
			'book.addAFarm' => 'Təsərrüfat əlavə et',
			'book.when' => 'Nə vaxt?',
			'book.date' => 'Tarix',
			'book.time' => 'Vaxt',
			'book.today' => 'Bu gün',
			'book.done' => 'Hazır',
			'book.estimatedSize' => 'Təxmini ölçü (hektar)',
			'book.estimatedSizePlaceholder' => 'məs. 12',
			'book.estimatedSizeHint' => 'Qiymət təxmini üçün istifadə olunur. Qiymət iş başlamazdan əvvəl razılaşdırılır.',
			'book.farmSizePrefilled' => 'Təsərrüfatınızın sahəsindən avtomatik götürüldü – lazım olsa dəyişin.',
			'book.notesForProvider' => 'Təchizatçı üçün qeydlər',
			'book.notesPlaceholder' => 'Bilməli olduqları nə varsa…',
			'book.estimatedTotal' => 'Təxmini cəm',
			'book.placeOrder' => 'Sifariş ver',
			'book.sendRequest' => 'Sorğu göndər',
			'book.ordering' => 'Sifariş edilir',
			'book.requesting' => 'İstənilir',
			'book.couldNotPlaceOrder' => 'Bu sifarişi vermək mümkün olmadı.',
			'book.pickListingFirst' => 'Əvvəlcə bir elan seçin.',
			'book.enterQuantity' => 'Miqdar daxil edin.',
			'book.addFarmFirst' => 'Əvvəlcə təsərrüfat əlavə edin, sonra geri qayıdıb bron edin.',
			'book.tomorrow' => 'Sabah',
			'book.inDays' => ({required Object n}) => '${n} gün sonra',
			'book.nextWeek' => 'Gələn həftə',
			'book.modeBookListing' => 'Elan sifariş et',
			'book.adminBrowseOnly' => 'Admin kimi baxa bilərsiniz, lakin sifariş verə bilməzsiniz.',
			'book.modePostRequest' => 'Sorğu göndər',
			'book.stepDetails' => 'Təfərrüatlar',
			'book.stepConfirm' => 'Yoxla və təsdiqlə',
			'book.whereAndWhen' => 'Harada və nə vaxt?',
			'book.farm' => 'Təsərrüfat',
			'book.postRequest' => 'Sorğu göndər',
			'book.postRequestHint' => 'Kateqoriya seçin və təchizatçıların təklif etməsi üçün sorğunuzu yerləşdirin.',
			'book.chooseCategory' => 'Kateqoriya seçin',
			'book.pickCategoryFirst' => 'Əvvəlcə kateqoriya seçin.',
			'book.locationLabel' => 'Məkan',
			'book.useMyFarm' => 'Təsərrüfatlarım',
			'book.dropPin' => 'Xəritədə seç',
			'book.pickLocationFirst' => 'Əvvəlcə məkan seçin.',
			'book.requestPosted' => 'Sorğu yerləşdirildi',
			'book.couldNotPostRequest' => 'Sorğunu yerləşdirmək mümkün olmadı.',
			'book.estHours' => 'Təxmini saat',
			'book.enterHours' => 'Saatı daxil edin (1–240).',
			'requests.title' => 'Yaxınlıqdakı sorğular',
			'requests.subtitle' => 'Sizə yaxın açıq sorğular. Birini götürün, sonra müştəri ilə qiyməti razılaşdırın.',
			'requests.nearbyRequests' => 'Yaxınlıqdakı sorğular',
			'requests.allRequests' => 'Bütün sorğular',
			'requests.allRequestsHint' => 'Bütün açıq sorğular, ən yenidən başlayaraq.',
			'requests.nearMe' => 'Yaxınlıqda',
			'requests.radius' => 'Radius',
			'requests.noRequests' => 'Açıq sorğu yoxdur',
			'requests.noRequestsHint' => 'Yaxınlıqda açıq sorğu yoxdur. Sonra yenidən yoxlayın.',
			'requests.claim' => 'Götür',
			'requests.claimed' => 'Götürüldü',
			'requests.couldNotClaim' => 'Sorğunu götürmək mümkün olmadı.',
			'requests.needHomeLocation' => 'Yaxınlıqdakı sorğuları görmək üçün ev məkanınızı təyin edin.',
			'requests.open' => 'Yaxınlıqdakı sorğular',
			'booking.couldNotLoad' => 'Bronu yükləmək mümkün olmadı.',
			'booking.cancelOrder' => 'Sifarişi ləğv et',
			'booking.cancelRequest' => 'Sorğunu ləğv et',
			'booking.payNow' => 'İndi ödə',
			'booking.payIntoEscrow' => 'Təhlükəsiz ödə',
			'booking.inEscrow' => 'Saxlanılır',
			'booking.released' => 'Ödənilib',
			'booking.markDone' => 'İş bitdi',
			'booking.confirmDone' => 'İşi təsdiqlə',
			'booking.confirmDoneCta' => 'İşi təsdiqlə',
			'booking.confirmDoneBody' => 'İş bitibsə təsdiqlə. Saxlanılan pul ödəniləcək.',
			'booking.confirmDonePrompt' => 'İş bitdi? Təsdiqləyin və ödənişi buraxın.',
			'booking.awaitingCustomerConfirm' => 'Müştərinin təsdiqi gözlənilir. Təsdiqdən sonra ödəniş sizə köçürüləcək.',
			'booking.nextWaitingAccept' => 'Satıcının sifarişi qəbul etməsini gözləyin.',
			'booking.nextAgreePrice' => 'Davam etmək üçün qiyməti razılaşdırın.',
			'booking.nextFund' => 'Sənin növbən: ödə',
			'booking.nextConfirm' => 'Sənin növbən: işi təsdiqlə',
			'booking.nextWaitingWork' => 'Pul qorunur. İş görülür.',
			'booking.nextReviewRequest' => 'Sifarişə baxın, sonra qəbul edin və ya qiymət təklif edin.',
			'booking.nextWaitingPayment' => 'Fermerin ödənişi gözlənilir.',
			'booking.nextWaitingCustomerConfirm' => 'Fermerin təsdiqi gözlənilir.',
			'booking.nextDoWork' => 'İşi gör, sonra "İş bitdi" de.',
			'booking.couldNotConfirm' => 'Təsdiqləmək mümkün olmadı',
			'booking.escrowNote' => 'Ödənişiniz təhlükəsiz saxlanılır və yalnız hər iki tərəf işi təsdiqləyəndən sonra təchizatçıya köçürülür.',
			'booking.escrowHeldTitle' => 'Ödəniş saxlanılır',
			'booking.escrowHeldBody' => 'Vəsait eskrouda saxlanılır. İş bitdikdə təsdiqləyin ki, təchizatçıya köçürülsün.',
			'booking.leaveReview' => 'Rəy yaz',
			'booking.accept' => 'Qəbul et',
			'booking.decline' => 'İmtina et',
			'booking.startJob' => 'İşə başla',
			'booking.markFulfilled' => 'Yerinə yetirildi kimi işarələ',
			'booking.completeAndInvoice' => 'Tamamla və faktura ver',
			'booking.couldNotStart' => 'Başlamaq mümkün olmadı',
			'booking.orderDetails' => 'Sifariş təfərrüatları',
			'booking.jobDetails' => 'İş təfərrüatları',
			'booking.category' => 'Kateqoriya',
			'booking.quantity' => 'Miqdar',
			'booking.unitPrice' => 'Vahid qiymət',
			'booking.farm' => 'Təsərrüfat',
			'booking.address' => 'Ünvan',
			'booking.scheduled' => 'Planlaşdırılıb',
			'booking.estSize' => 'Təx. ölçü',
			'booking.actualSize' => 'Faktiki ölçü',
			'booking.notes' => 'Qeydlər',
			'booking.completionNotes' => 'Tamamlama qeydləri',
			'booking.reason' => 'Səbəb',
			'booking.finalPrice' => 'Son qiymət',
			'booking.quotedPrice' => 'Təklif edilən qiymət',
			'booking.listing' => 'Elan',
			'booking.provider' => 'Təchizatçı',
			'booking.customer' => 'Müştəri',
			'booking.message' => 'Mesaj',
			'booking.timeline' => 'Vaxt qrafiki',
			'booking.requested' => 'Sorğu edildi',
			'booking.started' => 'Başladı',
			'booking.completed' => 'Tamamlandı',
			'booking.cancelledAt' => 'Ləğv edildi',
			'booking.order' => 'Sifariş',
			'booking.booking' => 'Bron',
			'booking.acceptOrder' => 'Sifarişi qəbul et',
			'booking.acceptRequest' => 'Sorğunu qəbul et',
			'booking.setQuoteHint' => 'Mövcud qiymətlə qəbul edin və ya öz qiymətinizi yazın. Fərqli qiymət müştərinin razılığını tələb edir.',
			'booking.quotedPriceAzn' => 'Təklif edilən qiymət (AZN)',
			'booking.couldNotAccept' => 'Qəbul etmək mümkün olmadı',
			'booking.fulfillOrder' => 'Sifarişi yerinə yetir',
			'booking.finalPriceAzn' => 'Son qiymət (AZN)',
			'booking.finalPricePlaceholder' => 'məs. 480',
			'booking.quantitySupplied' => 'Verilən miqdar',
			'booking.priceAgreement' => 'Qiymət razılaşması',
			'booking.agreedPrice' => 'Razılaşdırılmış qiymət',
			'booking.priceAgreedOn' => 'Qiymət razılaşdırılıb',
			'booking.yourProposal' => 'Sizin təklifiniz',
			'booking.theirProposal' => 'Qarşı tərəfin təklifi',
			'booking.waitingForTheirAgreement' => 'Qarşı tərəfin razılığı gözlənilir.',
			'booking.agreeToPrice' => 'Qiymətə razıyam',
			'booking.counterOffer' => 'Qarşı təklif ver',
			'booking.proposePrice' => 'Qiymət təklif et',
			'booking.proposePriceTitle' => 'Qiymət təklifi',
			'booking.proposePriceHint' => 'Bu iş üçün qiymətinizi yazın. Qarşı tərəf razılaşandan sonra qiymət dəyişməz.',
			'booking.priceAzn' => 'Qiymət (AZN)',
			'booking.noPriceYet' => 'Qiymət hələ razılaşdırılmayıb',
			'booking.negotiationExplainer' => 'İş başlamazdan əvvəl hər iki tərəf qiymətə razı olmalıdır. Razılaşmasanız, sifarişçi işə ən az 6 saat qalmış sifarişi ləğv edə bilər.',
			'booking.couldNotPropose' => 'Təklifi göndərmək mümkün olmadı',
			'booking.couldNotAgree' => 'Razılaşmaq mümkün olmadı',
			'booking.priceLockedHint' => 'Qiymət əvvəlcədən razılaşdırılıb – faktura bu məbləğlə kəsiləcək.',
			'booking.farmSize' => 'Təsərrüfat sahəsi',
			'booking.cancelDeadline' => 'Ləğv üçün son vaxt',
			'booking.cancelTooLate' => 'İşin başlamasına 6 saatdan az qalıb – artıq ləğv etmək mümkün deyil.',
			'booking.discussInChat' => 'Söhbətdə müzakirə et',
			'booking.paid' => 'Ödənilib',
			'booking.reviewed' => 'Rəy yazılıb',
			'booking.withdraw' => 'Sifarişdən imtina et',
			'booking.withdrawHint' => 'İş başlamazdan əvvəl imtina edə bilərsiniz. Açıq sorğu digər təchizatçılara yenidən açılacaq.',
			'booking.couldNotWithdraw' => 'İmtina etmək mümkün olmadı',
			'booking.proposedNewTime' => 'Təklif edilən yeni vaxt',
			'booking.changeTimeToo' => 'Vaxtı da dəyiş',
			'booking.startWindowHint' => 'İşi planlaşdırılan vaxta yaxın (ən tezi 2 saat əvvəl) başlada bilərsiniz.',
			'booking.expired' => 'Müddəti bitib',
			'booking.expiredHint' => 'Sorğu planlaşdırılan vaxtadək qəbul edilmədi. Yeni sorğu yerləşdirə bilərsiniz.',
			'booking.delivery' => 'Çatdırılma',
			'booking.deliveryPickup' => 'Özüm götürəcəm',
			'booking.deliverySeller' => 'Satıcı çatdırsın',
			'booking.deliveryPlatform' => 'Fermachi çatdırsın',
			'booking.comingSoon' => 'Tezliklə',
			'booking.deliveryFee' => 'Çatdırılma haqqı',
			'booking.deliveryFeeAzn' => 'Çatdırılma haqqı (AZN)',
			'booking.deliveryFreePickup' => 'Götürmə pulsuzdur',
			'booking.totalDue' => 'Ödəniləcək cəm',
			'booking.lateCancelWarning' => 'Pulsuz ləğv müddəti keçib – razılaşdırılmış qiymətin 15%-i həcmində ləğvetmə haqqı tutulacaq.',
			'booking.freeCancelUntil' => 'Pulsuz ləğv',
			'booking.cancellationFee' => 'Ləğvetmə haqqı',
			'booking.payCancellationFee' => 'Ləğvetmə haqqını ödə',
			'booking.commission' => 'Platforma komissiyası',
			'booking.youReceive' => 'Siz alacaqsınız',
			'booking.commissionNote' => ({required Object rate}) => '${rate}% Fermachi komissiyası çıxıldıqdan sonra',
			'booking.serviceFee' => ({required Object rate}) => 'Xidmət haqqı (${rate}%)',
			'booking.actualHectares' => 'Faktiki hektar',
			'booking.markCompleted' => 'Tamamlandı kimi işarələ',
			'booking.couldNotComplete' => 'Tamamlamaq mümkün olmadı',
			'booking.leaveReviewTitle' => 'Rəy yaz',
			'booking.comment' => 'Şərh',
			'booking.commentPlaceholder' => 'Necə keçdi?',
			'booking.submitReview' => 'Rəyi göndər',
			'booking.couldNotSubmitReview' => 'Rəyi göndərmək mümkün olmadı',
			'booking.pay' => 'Ödə',
			'booking.choosePaymentMethod' => 'Ödəniş üsulunu seçin.',
			'booking.paymentComplete' => 'Ödəniş tamamlandı',
			'booking.paymentRecorded' => 'Təşəkkürlər! Ödənişiniz qeydə alındı.',
			'booking.paymentFailed' => 'Ödəniş alınmadı',
			'booking.completingPayment' => 'Ödəniş tamamlanır',
			'booking.completePaymentInBrowser' => 'Ödənişi brauzerdə tamamlayın, sonra bura qayıdın.',
			'booking.iPaidCheckStatus' => 'Ödədim, statusu yoxla',
			'booking.paymentDeclined' => 'Ödəniş rədd edildi. Yenidən cəhd edin.',
			'booking.paymentStillProcessing' => 'Ödəniş hələ emal olunur. Bir azdan yenidən yoxlayın.',
			'booking.methodCash' => 'Nağd',
			'booking.methodCard' => 'Kart',
			'booking.methodMobile' => 'Mobil',
			'booking.methodBank' => 'Bank',
			'booking.declineRequest' => 'Sorğuya imtina et',
			'booking.cancel' => 'Ləğv et',
			'booking.declineReasonHint' => 'Müştəriyə imtina səbəbinizi bildirin.',
			'booking.cancelHint' => 'Bu, bronu sərbəst buraxacaq. Sonra yenidən sifariş edə bilərsiniz.',
			'booking.reasonOptional' => 'Səbəb (istəyə bağlı)',
			'booking.reasonPlaceholder' => 'Səbəb…',
			'booking.actionFailed' => 'Əməliyyat alınmadı',
			'booking.waitingForProvider' => 'Təchizatçı gözlənilir',
			'booking.accepted' => 'Qəbul edildi',
			'booking.scheduledStatus' => 'Planlaşdırılıb',
			'booking.inProgress' => 'İcrada',
			'booking.fulfilled' => 'Yerinə yetirildi',
			'booking.completedStatus' => 'Tamamlandı',
			'booking.cancelledStatus' => 'Ləğv edildi',
			'booking.declined' => 'İmtina edildi',
			'farms.noFarmsYet' => 'Hələ təsərrüfat yoxdur',
			'farms.addPlots' => 'Sahələrinizi əlavə edin ki, onlar üçün xidmət istəyə biləsiniz.',
			'farms.addAFarm' => 'Təsərrüfat əlavə et',
			'farms.farmName' => 'Təsərrüfatın adı',
			'farms.farmNamePlaceholder' => 'məs. Şirvan sahəsi',
			'farms.stepLocationTitle' => 'Ad və yer',
			'farms.stepDetailsTitle' => 'Təfərrüat',
			'farms.region' => 'Region',
			'farms.coordinates' => 'Koordinatlar',
			'farms.sizeHectares' => 'Ölçü (hektar)',
			'farms.sizePlaceholder' => 'məs. 24',
			'farms.enterSize' => 'Hektarla ölçü daxil edin',
			'farms.primaryCrop' => 'Əsas məhsul',
			'farms.cropPlaceholder' => 'buğda, pambıq, üzüm…',
			'farms.soilType' => 'Torpaq növü',
			'farms.soilTypePlaceholder' => 'gilli, qumlu…',
			'farms.notes' => 'Qeydlər',
			'farms.notesPlaceholder' => 'Bu təsərrüfat haqqında qeydlər…',
			'farms.saveFarm' => 'Təsərrüfatı yadda saxla',
			'farms.saveChanges' => 'Dəyişiklikləri yadda saxla',
			'farms.editFarm' => 'Təsərrüfatı redaktə et',
			'farms.deleteFarm' => 'Təsərrüfatı sil',
			'farms.deleteFarmConfirm' => 'Bu təsərrüfat silinsin? Bunu geri qaytarmaq olmaz.',
			'farms.couldNotDelete' => 'Silmək mümkün olmadı',
			'farms.boundary' => 'Sahənin sərhədi',
			'farms.boundaryHint' => 'Sahənizi xəritədə çəkin. Mərkəz və ölçü avtomatik təyin olunur.',
			'farms.pointHint' => 'Təsərrüfatın yerini seçmək üçün xəritəyə toxunun.',
			'farms.drawFieldBoundary' => 'Sahə sərhədini çək',
			'farms.pickLocationFirst' => 'Əvvəlcə xəritədə məkanı seçin.',
			'farms.locationUnavailable' => 'Məkan əlçatan deyil. Yeri seçmək üçün xəritəyə toxunun.',
			'farms.drawnArea' => 'Çəkilmiş sahə',
			'farms.drawBoundaryFirst' => 'Əvvəlcə sahənin sərhədini çəkin və ya ölçü daxil edin.',
			'messages.noConversations' => 'Söhbət yoxdur',
			'messages.chatsOpenUp' => 'Söhbətlər bron qəbul edildikdən sonra açılır.',
			'messages.conversation' => 'Söhbət',
			'messages.messagePlaceholder' => 'Mesaj…',
			'messages.today' => 'Bu gün',
			'messages.yesterday' => 'Dünən',
			'messages.viewBooking' => 'Sifarişə bax',
			'messages.mine' => ({required Object text}) => 'Sən: ${text}',
			'messages.photo' => 'Şəkil',
			'profile.notifications' => 'Bildirişlər',
			'profile.myListings' => 'Təkliflərim',
			'profile.myFarms' => 'Təsərrüfatlarım',
			'profile.openWebDashboard' => 'Veb paneli aç',
			'profile.contact' => 'Əlaqə',
			'profile.contactSaved' => 'Yadda saxlanıldı.',
			'profile.connection' => 'Bağlantı',
			'profile.apiEndpoint' => 'API ünvanı',
			'profile.language' => 'Dil',
			'profile.signOut' => 'Çıxış',
			'profile.signOutConfirm' => 'Çıxmaq istədiyinizə əminsiniz?',
			'profile.version' => 'Fermachi · v1.0.0',
			'profile.billing' => 'Ödənişlər',
			'profile.billingEmpty' => 'Hələ ödəniş yoxdur.',
			'profile.dangerZone' => 'Təhlükəli zona',
			'profile.deleteAccount' => 'Hesabı sil',
			'profile.deleteAccountConfirm' => 'Hesabınız bağlanacaq və şəxsi məlumatlarınız anonimləşdiriləcək. Bunu geri qaytarmaq olmaz. Davam edilsin?',
			'profile.deleteAccountFailed' => 'Hesabı silmək mümkün olmadı.',
			'profile.chargeBooking' => 'Sifariş ödənişi',
			'profile.chargePremium' => 'Elan premium',
			'profile.chargeAi' => 'FermachiAI abunə',
			'profile.chargeCancel' => 'Ləğv haqqı',
			'profile.chargeOther' => 'Ödəniş',
			'profile.account' => 'Hesab',
			'profile.name' => 'Tam ad',
			'profile.namePlaceholder' => 'Adınız və soyadınız',
			'profile.nameRequired' => 'Adınızı yazın.',
			'profile.region' => 'Region',
			'profile.regionPlaceholder' => 'Şəhər / rayon',
			'profile.country' => 'Ölkə',
			'profile.memberSince' => 'Üzvlük tarixi',
			'profile.roleMember' => 'Üzv',
			'profile.roleOperator' => 'Operator',
			'profile.roleAdmin' => 'Admin',
			'profile.appearance' => 'Görünüş',
			'profile.themeSystem' => 'Sistem',
			'profile.themeLight' => 'Açıq',
			'profile.themeDark' => 'Tünd',
			'profile.settings' => 'Tənzimləmələr',
			'notifications.title' => 'Bildirişlər',
			'notifications.markAllRead' => 'Hamısını oxunmuş et',
			'notifications.noNotifications' => 'Bildiriş yoxdur',
			'notifications.allCaughtUp' => 'Hər şey qaydasındadır.',
			'notifications.bookingRef' => ({required Object ref}) => 'Bron ${ref}',
			'notifications.typeOpenRequestTitle' => 'Yaxınlıqda yeni sorğu',
			'notifications.typeOpenRequestBody' => ({required Object category}) => 'Yaxınlıqda yeni sorğu: ${category}. Baxın və işi götürün.',
			'notifications.typeRequestClaimedTitle' => 'Sorğunuz qəbul edildi',
			'notifications.typeRequestClaimedBody' => ({required Object ref}) => '${ref} sorğunuzu bir təchizatçı götürdü. İndi qiyməti razılaşdırın.',
			'notifications.typeBookingRequestedTitle' => 'Yeni sifariş sorğusu',
			'notifications.typeBookingRequestedBody' => ({required Object ref}) => '${ref} – sizə yeni sifariş sorğusu gəldi.',
			'notifications.typeBookingAcceptedTitle' => 'Sifarişiniz qəbul edildi',
			'notifications.typeBookingAcceptedBody' => ({required Object ref}) => '${ref} qəbul edildi.',
			'notifications.typePriceProposedTitle' => 'Yeni qiymət təklifi',
			'notifications.typePriceProposedBody' => ({required Object ref, required Object price, required Object currency}) => '${ref} üçün təklif: ${price} ${currency}. Razılaşın və ya qarşı təklif verin.',
			'notifications.typePriceAgreedTitle' => 'Qiymət razılaşdırıldı',
			'notifications.typePriceAgreedBody' => ({required Object ref, required Object price, required Object currency}) => '${ref} üçün qiymət: ${price} ${currency}.',
			'notifications.typeBookingCancelledTitle' => 'Sifariş ləğv edildi',
			'notifications.typeBookingCancelledBody' => ({required Object ref}) => '${ref} müştəri tərəfindən ləğv edildi.',
			'notifications.typeBookingCompletedTitle' => 'İş tamamlandı',
			'notifications.typeBookingCompletedBody' => ({required Object ref, required Object price, required Object currency}) => '${ref} tamamlandı. Ödəniləcək məbləğ: ${price} ${currency}.',
			'notifications.typeBookingWithdrawnTitle' => 'Təchizatçı imtina etdi',
			'notifications.typeBookingWithdrawnBody' => ({required Object ref}) => 'Təchizatçı ${ref} sifarişindən imtina etdi.',
			'notifications.typeBookingExpiredTitle' => 'Sorğunun vaxtı keçdi',
			'notifications.typeBookingExpiredBody' => ({required Object ref}) => '${ref} vaxtında qəbul edilmədi və qüvvədən düşdü.',
			'notifications.typeListingSubmittedTitle' => 'Təsdiq gözləyən elan',
			'notifications.typeListingSubmittedBody' => ({required Object title}) => '"${title}" yoxlanılmağı gözləyir.',
			'notifications.typeListingApprovedTitle' => 'Elan təsdiqləndi',
			'notifications.typeListingApprovedBody' => ({required Object title}) => '"${title}" artıq yayımdadır.',
			'notifications.typeListingRejectedTitle' => 'Elan rədd edildi',
			'notifications.typeListingRejectedBody' => ({required Object title}) => '"${title}" rədd edildi. Düzəliş edib yenidən göndərin.',
			'nav.listing' => 'Elan',
			'nav.booking' => 'Bron',
			'nav.placeAnOrder' => 'Sifariş ver',
			'nav.addFarm' => 'Təsərrüfat əlavə et',
			'nav.editFarm' => 'Təsərrüfatı redaktə et',
			'nav.newListing' => 'Yeni elan',
			'nav.conversation' => 'Söhbət',
			'nav.notifications' => 'Bildirişlər',
			'nav.requests' => 'Yaxınlıqdakı sorğular',
			'nav.ai' => 'FermachiAI',
			'nav.aiChat' => 'FermachiAI',
			'ai.title' => 'FermachiAI',
			'ai.subtitle' => 'Təsərrüfatınız üçün AI köməkçi',
			'ai.open' => 'FermachiAI-nı aç',
			'ai.newChat' => 'Yeni söhbət',
			'ai.noChats' => 'Hələ söhbət yoxdur',
			'ai.noChatsHint' => 'Təsərrüfatçılıq sualları vermək üçün yeni söhbətə başlayın.',
			'ai.untitled' => 'Yeni söhbət',
			'ai.usage' => 'İstifadə',
			'ai.messageCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(count, one: '${count} mesaj', other: '${count} mesaj', ), 
			'ai.placeholder' => 'FermachiAI-dan soruşun…',
			'ai.send' => 'Göndər',
			'ai.attachImage' => 'Şəkil əlavə et',
			'ai.thinking' => 'Düşünür…',
			'ai.delete' => 'Söhbəti sil',
			'ai.deleteConfirm' => 'Bu söhbət silinsin?',
			'ai.sendFailed' => 'Cavab alınmadı. Yenidən cəhd edin.',
			'ai.retry' => 'Yenidən cəhd et',
			'ai.disclaimer' => 'FermachiAI səhv edə bilər. Vacib məsələləri yoxlayın.',
			'ai.greeting' => ({required Object name}) => 'Salam, ${name}',
			'ai.greetingAnon' => 'Salam!',
			'ai.welcomeHint' => 'Təsərrüfatınız haqqında nə soruşmaq istəyirsiniz?',
			'ai.topicFertilizer' => 'Gübrələmə',
			'ai.topicDisease' => 'Xəstəliklər',
			'ai.topicIrrigation' => 'Suvarma',
			_ => null,
		} ?? switch (path) {
			'ai.topicPlanting' => 'Əkin vaxtı',
			'ai.topicToday' => 'Bu gün',
			'ai.exampleFertilizer' => 'Buğda üçün gübrələmə məsləhəti',
			'ai.exampleDisease' => 'Pomidorda yarpaq xəstəliklərini necə müəyyən edim?',
			'ai.exampleIrrigation' => 'Təsərrüfatım üçün suvarma cədvəli hazırla',
			'ai.examplePlanting' => 'İndiki mövsümdə nə əkmək sərfəlidir?',
			'ai.weatherPrompt' => ({required Object advice}) => 'Hava proqnozu: "${advice}" Bu hava ilə təsərrüfatımda nə etməliyəm?',
			'ai.historyToday' => 'Bu gün',
			'ai.historyYesterday' => 'Dünən',
			'ai.historyWeek' => 'Bu həftə',
			'ai.historyEarlier' => 'Əvvəl',
			'equipment.navTitle' => 'Texnika',
			'equipment.navNew' => 'Texnika əlavə et',
			'equipment.navEdit' => 'Texnikanı redaktə et',
			'equipment.myEquipment' => 'Mənim texnikam',
			'equipment.title' => 'Mənim texnikam',
			'equipment.subtitle' => 'İşləri qəbul etmək üçün texnikanızı qeydiyyatdan keçirin',
			'equipment.add' => 'Texnika əlavə et',
			'equipment.addFirst' => 'İlk texnikanı əlavə et',
			'equipment.empty' => 'Hələ texnika yoxdur',
			'equipment.emptyHint' => 'Traktor, dron və ya digər texnikanızı əlavə edin – yalnız uyğun texnikası olanlar həmin işi qəbul edə bilər.',
			'equipment.typeLabel' => 'Texnikanın növü',
			'equipment.pickType' => 'Növ seçin',
			'equipment.typeStepTitle' => 'Bu hansı texnikadır?',
			'equipment.detailsStepTitle' => 'Texnikanın məlumatları',
			'equipment.typeOther' => 'Digər',
			'equipment.otherTypeLabel' => 'Növün adı',
			'equipment.otherTypePlaceholder' => 'məs. Kotan, Yük maşını',
			'equipment.nameLabel' => 'Ad / Model',
			'equipment.namePlaceholder' => 'məs. MTZ Belarus 1221.3',
			'equipment.nameRequired' => 'Ad tələb olunur',
			'equipment.serialLabel' => 'Seriya nömrəsi',
			'equipment.serialPlaceholder' => 'məs. MTZ-1221-0007',
			'equipment.functionsLabel' => 'Funksiyalar',
			'equipment.functionsHint' => 'Bu texnikanın görə biləcəyi işlər',
			'equipment.functionsCount' => ({required Object count}) => '${count} funksiya',
			'equipment.trackingLabel' => 'GPS izləmə',
			'equipment.trackingComingSoon' => 'Tezliklə',
			'equipment.trackingNote' => 'Canlı GPS izləmə hazırlanır. İndilik məkan əl ilə qeyd olunur.',
			'equipment.notesLabel' => 'Qeydlər',
			'equipment.notesPlaceholder' => 'İstəyə bağlı qeydlər',
			'equipment.save' => 'Yadda saxla',
			'equipment.remove' => 'Texnikanı sil',
			'equipment.deleteConfirm' => 'Bu texnika silinsin?',
			'equipment.saveFailed' => 'Texnika saxlanılmadı',
			'equipment.requiresType' => ({required Object type}) => 'Yalnız ${type} sahibləri bu işi qəbul edə bilər',
			'equipment.addToClaim' => ({required Object type}) => '${type} əlavə et',
			'equipment.edit' => 'Redaktə et',
			'equipment.texpasport' => 'Texpasport',
			'equipment.texpasportRequired' => 'Traktorun texpasportunu əlavə et.',
			'equipment.addTexpasport' => 'Texpasport əlavə et',
			'equipment.statusPending' => 'Yoxlanılır',
			'equipment.statusRejected' => 'Rədd edildi',
			'equipment.statusApproved' => 'Təsdiqləndi',
			'equipment.checking' => 'Traktorunu yoxlayırıq. Təsdiqlənəndə xəbər verəcəyik.',
			'equipment.texpasportFront' => 'Texpasport, ön tərəf',
			'equipment.texpasportBack' => 'Texpasport, arxa tərəf',
			'equipment.bothSides' => 'Həm ön, həm arxa tərəfin şəklini əlavə et.',
			'equipment.texpasportBackRequired' => 'Texpasportun arxa tərəfinin şəklini əlavə et.',
			'equipment.front' => 'Ön tərəf',
			'equipment.back' => 'Arxa tərəf',
			'weather.title' => 'Hava',
			'weather.forFarm' => ({required Object name}) => '${name} üçün',
			'weather.nearYou' => 'Sizin ərazi',
			'weather.feelsLike' => ({required Object t}) => 'Hiss olunan ${t}°',
			'weather.wind' => ({required Object kmh}) => 'Külək ${kmh} km/s',
			'weather.humidity' => ({required Object pct}) => 'Rütubət ${pct}%',
			'weather.rainChance' => ({required Object pct}) => 'Yağış ehtimalı ${pct}%',
			'weather.nightLow' => ({required Object t}) => 'Gecə ${t}°',
			'weather.outlook' => 'Növbəti günlər',
			'weather.today' => 'Bu gün',
			'weather.tomorrow' => 'Sabah',
			'weather.noLocation' => 'Təsərrüfat əlavə edin ki, hava proqnozunu göstərək.',
			'weather.askTitle' => 'Hava proqnozu',
			'weather.askBlurb' => 'Təsərrüfatınız yoxdur. Cihazın yerini istifadə edək?',
			'weather.askAction' => 'Yerimi göstər',
			'weather.askDenied' => 'Yer icazəsi verilmədi. Təsərrüfat əlavə edə bilərsiniz.',
			'weather.unavailable' => 'Hava məlumatı hazırda əlçatan deyil.',
			'weather.attribution' => 'Mənbə: OpenWeather',
			'weather.conditionClear' => 'Aydın',
			'weather.conditionPartlyCloudy' => 'Az buludlu',
			'weather.conditionCloudy' => 'Buludlu',
			'weather.conditionRain' => 'Yağışlı',
			'weather.conditionStorm' => 'Tufanlı',
			'weather.conditionSnow' => 'Qarlı',
			'weather.conditionFog' => 'Dumanlı',
			'auction.title' => 'Hərrac',
			'auction.subtitle' => 'Texnika, məhsul və mal-qara lotları',
			'auction.sales' => 'Hərraclar',
			'auction.saleTitle' => 'Hərrac',
			'auction.upcomingSale' => 'Növbəti hərrac',
			'auction.salesEmpty' => 'Planlaşdırılmış hərrac yoxdur.',
			'auction.saleStartsIn' => 'Hərraca qalıb',
			'auction.saleEndsIn' => 'Bağlanmasına qalıb',
			'auction.saleLots' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} lot', other: '${n} lot', ), 
			'auction.saleLocation' => 'Yer',
			'auction.saleInspection' => 'Baxış',
			'auction.saleCatalogue' => 'Kataloq',
			'auction.saleClosed' => 'Hərrac bitib',
			'auction.saleOpen' => 'Hərrac gedir',
			'auction.viewSale' => 'Hərraca bax',
			'auction.viewLots' => 'Lotlara bax',
			'auction.lotNumber' => ({required Object n}) => 'Lot ${n}',
			'auction.inSale' => 'Hərracda',
			'auction.closesInOrder' => 'Lotlar növbə ilə, hər biri bir neçə dəqiqə arayla bağlanır.',
			'auction.buyNow' => 'Dərhal al',
			'auction.buyNowPrice' => 'Dərhal al qiyməti',
			'auction.buyNowHint' => 'Hərracı gözləmədən indi götürün. İlk təklif veriləndən sonra bu təklif qalxır.',
			'auction.buyNowConfirm' => ({required Object price}) => 'Lot ${price} qiymətinə alınsın? Sifariş dərhal yaradılacaq.',
			'auction.bought' => 'Dərhal alındı',
			'auction.grade' => 'Lotun vəziyyəti',
			'auction.gradeReparable' => 'İşlək / təmir olunan',
			'auction.gradeParts' => 'Hissələr üçün',
			'auction.gradeScrap' => 'Metal qırıntı',
			'auction.gradeReparableHint' => 'İşləyir və ya kiçik təmirlə işləyəcək.',
			'auction.gradePartsHint' => 'İşləmir, sökülmə üçün donor.',
			'auction.gradeScrapHint' => 'Bərpa olunmur, çəki ilə satılır.',
			'auction.machine' => 'Texnika məlumatları',
			'auction.make' => 'Marka',
			'auction.model' => 'Model',
			'auction.year' => 'Buraxılış ili',
			'auction.hours' => 'Motosaat',
			'auction.serialNumber' => 'Seriya nömrəsi',
			'auction.maintenance' => 'Texniki xidmət tarixçəsi',
			'auction.condition' => 'Əsas qovşaqların vəziyyəti',
			'auction.conditionHint' => 'Lot müstəqil baxışdan keçib.',
			'auction.componentEngine' => 'Mühərrik',
			'auction.componentTransmission' => 'Transmissiya',
			'auction.componentHydraulics' => 'Hidravlika',
			'auction.componentUndercarriage' => 'Xodovoy hissə',
			'auction.componentCabElectrics' => 'Kabin və elektrik',
			'auction.componentTyres' => 'Təkərlər',
			'auction.ratingWorks' => 'İşləyir',
			'auction.ratingRepair' => 'Təmir tələb edir',
			'auction.ratingBroken' => 'İşləmir',
			'auction.ratingUnknown' => 'Yoxlanılmayıb',
			'auction.simaTitle' => 'SIMA ilə təsdiq',
			'auction.simaWhy' => 'Təklif vermək üçün şəxsiyyətinizi SIMA ilə təsdiqləyin. Qeydiyyat və baxış üçün lazım deyil.',
			'auction.simaStart' => 'SIMA ilə təsdiqlə',
			'auction.simaWaiting' => 'SIMA tətbiqində təsdiqləyin',
			'auction.simaCode' => ({required Object code}) => 'Təsdiq kodu: ${code}',
			'auction.simaConfirm' => 'Təsdiqlədim',
			'auction.simaDone' => 'Şəxsiyyət təsdiqləndi',
			'auction.simaFailed' => 'Təsdiq alınmadı. Yenidən cəhd edin.',
			'auction.simaVerified' => 'SIMA ilə təsdiqlənib',
			'auction.couldNotBuy' => 'Alış alınmadı',
			'auction.mine' => 'Hərraclarım',
			'auction.lot' => 'Lot',
			'auction.tabLive' => 'Gedir',
			'auction.tabScheduled' => 'Başlayacaq',
			'auction.tabEnded' => 'Bitmiş',
			'auction.sortEnding' => 'Tezliklə bitir',
			'auction.sortNewest' => 'Yeni',
			'auction.sortPriceAsc' => 'Ucuzdan',
			'auction.sortPriceDesc' => 'Bahadan',
			'auction.searchPlaceholder' => 'Lot axtarın',
			'auction.nothingFound' => 'Lot tapılmadı',
			'auction.tryDifferent' => 'Başqa kateqoriya və ya axtarış sözü sınayın.',
			'auction.currentBid' => 'Cari təklif',
			'auction.startingPrice' => 'Başlanğıc qiymət',
			'auction.noBidsYet' => 'Hələ təklif yoxdur',
			'auction.bids' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} təklif', other: '${n} təklif', ), 
			'auction.bidders' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} təklifçi', other: '${n} təklifçi', ), 
			'auction.endsIn' => 'Bitir',
			'auction.startsIn' => 'Başlayır',
			'auction.ended' => 'Bitdi',
			'auction.extended' => 'Vaxt uzadıldı',
			'auction.dayShort' => 'g',
			'auction.hourShort' => 's',
			'auction.minuteShort' => 'd',
			'auction.reserveMet' => 'Rezerv qiymətə çatıb',
			'auction.reserveNotMet' => 'Rezerv qiymətə çatmayıb',
			'auction.reservePrice' => 'Rezerv qiymət',
			'auction.placeBid' => 'Təklif ver',
			'auction.yourMax' => 'Maksimum təklifiniz (₼)',
			'auction.yourMaxHint' => 'Sistem sizin üçün yalnız lazım olan minimumu təklif edir.',
			'auction.minNext' => ({required Object price}) => 'Minimum: ${price}',
			'auction.youLead' => 'Siz öndəsiniz',
			'auction.outbid' => 'Təklifiniz keçildi',
			'auction.tieLost' => 'Eyni məbləğ daha əvvəl verilib',
			'auction.raised' => 'Maksimumunuz artırıldı',
			'auction.yourMaxIs' => ({required Object price}) => 'Maksimumunuz: ${price}',
			'auction.bidsFinal' => 'Təkliflər qətidir və geri götürülmür.',
			'auction.bidderAlias' => ({required Object n}) => 'Təklifçi ${n}',
			'auction.you' => 'Siz',
			'auction.auto' => 'avto',
			'auction.history' => 'Təklif tarixçəsi',
			'auction.noHistory' => 'Hələ təklif verilməyib.',
			'auction.showAll' => 'Hamısını göstər',
			'auction.watch' => 'İzlə',
			'auction.watching' => 'İzlənilir',
			'auction.adminBrowseOnly' => 'Admin kimi baxa bilərsiniz, təklif verə bilməzsiniz.',
			'auction.sellerCannotBid' => 'Öz lotunuza təklif verə bilməzsiniz.',
			'auction.seller' => 'Satıcı',
			'auction.hammer' => 'Son qiymət',
			'auction.liveCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} canlı lot', other: '${n} canlı lot', ), 
			'auction.browse' => 'Hərraclara bax',
			'auction.won' => 'Hərracı qazandınız',
			'auction.lost' => 'Lot başqa təklifçiyə satıldı',
			'auction.soldTitle' => 'Lot satıldı',
			'auction.payBy' => ({required Object date}) => 'Ödəniş müddəti: ${date}',
			'auction.goToOrder' => 'Ödənişə keç',
			'auction.orderFromAuction' => 'Hərrac sifarişi',
			'auction.paymentDue' => 'Ödəniş müddəti',
			'auction.sellerDecision' => 'Ən yüksək təklifi qəbul edirsiniz?',
			'auction.decisionUntil' => ({required Object date}) => 'Qərar müddəti: ${date}',
			'auction.acceptTopBid' => 'Təklifi qəbul et',
			'auction.acceptConfirm' => 'Ən yüksək təklif qəbul edilsin? Sifariş yaradılacaq.',
			'auction.declineTopBid' => 'İmtina et',
			'auction.declineConfirm' => 'Təklifdən imtina edilsin? Lot satılmamış qalacaq.',
			'auction.cancel' => 'Hərracı ləğv et',
			'auction.cancelConfirm' => 'Hərrac ləğv edilsin?',
			'auction.relist' => 'Yenidən hərraca çıxar',
			'auction.attempts' => ({required Object used, required Object allowed}) => 'Cəhd ${used} / ${allowed}',
			'auction.attemptsLeft' => ({required Object n}) => '${n} cəhd qalıb',
			'auction.attemptsNone' => 'Cəhdlər bitib',
			'auction.relistConfirm' => 'Lot yenidən hərraca çıxarılsın?',
			'auction.couldNotBid' => 'Təklif göndərilmədi',
			'auction.statusDraft' => 'Təsdiq gözləyir',
			'auction.statusScheduled' => 'Planlaşdırılıb',
			'auction.statusLive' => 'Gedir',
			'auction.statusSold' => 'Satıldı',
			'auction.statusReserveNotMet' => 'Rezervə çatmadı',
			'auction.statusUnsold' => 'Satılmadı',
			'auction.statusCancelled' => 'Ləğv edildi',
			'auction.statusUnpaid' => 'Ödənilmədi',
			'auction.mineSelling' => 'Satıram',
			'auction.mineBidding' => 'Təklif verirəm',
			'auction.mineWatching' => 'İzləyirəm',
			'auction.mineEmpty' => 'Burada hələ lot yoxdur.',
			'auction.saleMode' => 'Satış üsulu',
			'auction.saleFixed' => 'Sabit qiymət',
			'auction.saleAuction' => 'Hərrac',
			'auction.saleAuctionHint' => 'Alıcılar təklif verir, ən yüksək təklif qazanır.',
			'auction.formStartingPrice' => 'Başlanğıc qiymət (₼)',
			'auction.formReservePrice' => 'Rezerv qiymət (₼)',
			'auction.formReserveHint' => 'Gizli minimum. Çatılmasa satmaya bilərsiniz. Boş qalsa rezerv yoxdur.',
			'auction.formDuration' => 'Müddət',
			'auction.formDays' => ({required Object n}) => '${n} gün',
			'auction.formCommission' => 'Komissiya: satış qiymətinin 5%-i, satıcıdan tutulur.',
			'auction.formStartsAfterApproval' => 'Hərrac admin təsdiqindən sonra başlayacaq.',
			'auction.formLocked' => 'Hərrac gedərkən elan dəyişdirilə bilməz.',
			'auction.lotQuantity' => 'Lot miqdarı',
			'auction.sellByAuction' => 'Hərraca çıxar',
			'auction.formScheduledStart' => 'Başlama vaxtı',
			'auction.formAfterApproval' => 'Təsdiqdən sonra',
			'auction.formPickTime' => 'Vaxt seç',
			'auction.formOwnTiming' => 'Ayrıca',
			'priceUnitOption.per_hour' => 'Saatlıq',
			'priceUnitOption.per_day' => 'Günlük',
			'priceUnitOption.per_hectare' => 'Hektara görə',
			'priceUnitOption.per_trip' => 'Reysə görə',
			'priceUnitOption.per_item' => 'Ədədə görə',
			'priceUnitOption.per_kg' => 'Kiloqrama görə',
			'card.order' => 'Sifariş',
			'news.title' => 'Aqrar xəbərlər',
			'news.subtitle' => 'Kənd təsərrüfatı xəbərləri',
			'news.empty' => 'Hələ xəbər yoxdur.',
			'news.notFound' => 'Xəbər tapılmadı.',
			'news.source' => 'Mənbə',
			'news.more' => 'Digər xəbərlər',
			'accountTypes.title' => 'Hesab növləri',
			'accountTypes.hint' => 'Bir neçəsini seçə bilərsiniz.',
			'accountTypes.statusNone' => 'Sənədlər lazımdır',
			'accountTypes.statusPending' => 'Yoxlanılır',
			'accountTypes.statusApproved' => 'Təsdiqləndi',
			'accountTypes.statusRejected' => 'Rədd edildi',
			'accountTypes.complete' => 'Tamamla',
			'accountTypes.edit' => 'Düzəlt',
			'accountTypes.reason' => ({required Object reason}) => 'Səbəb: ${reason}',
			'accountTypes.atLeastOne' => 'Ən azı bir hesab növü seçin.',
			'accountTypes.drivesSelf' => 'Özüm sürürəm',
			'ownerSetup.title' => 'Hesabını tamamla',
			'ownerSetup.intro' => 'Yoxlayıb təsdiqləyək, sonra yaxın işləri görəcəksiniz.',
			'ownerSetup.businessName' => 'Şirkətin adı',
			'ownerSetup.businessNamePlaceholder' => 'Məsələn, Aqro Park MMC',
			'ownerSetup.voen' => 'VÖEN',
			'ownerSetup.submit' => 'Yoxlamaya göndər',
			'ownerSetup.sent' => 'Göndərildi. Yoxlanılır.',
			'ownerSetup.addTractor' => 'Traktorunu əlavə et',
			'ownerSetup.myTractors' => 'Traktorlarım',
			'ownerSetup.kindLabel' => 'Kim kimi işləyirsiniz?',
			'ownerSetup.kindCompany' => 'Şirkət',
			'ownerSetup.kindPerson' => 'Fərdi şəxs',
			'ownerSetup.fin' => 'FİN kod',
			'ownerSetup.finHint' => 'Şəxsiyyət vəsiqəsində 7 simvol',
			'ownerSetup.idPhoto' => 'Şəxsiyyət vəsiqəsinin şəkli',
			'ownerSetup.drivesSelf' => 'Traktoru özüm sürürəm',
			'ownerSetup.drivesSelfHint' => 'Söndürün, əgər işi sürücünüz görəcək.',
			'ownerSetup.licencePhoto' => 'Traktor sürücülük vəsiqəsinin şəkli',
			'ownerSetup.addPhoto' => 'Şəkil əlavə et',
			'ownerSetup.changePhoto' => 'Şəkli dəyiş',
			'ownerSetup.privacy' => 'Sənədləri yalnız Fermachi komandası görür.',
			'ownerSetup.needId' => 'Şəxsiyyət vəsiqəsinin şəklini əlavə edin.',
			'ownerSetup.needLicence' => 'Sürücülük vəsiqəsinin şəklini əlavə edin.',
			'ownerSetup.sentTitle' => 'Göndərildi',
			'ownerSetup.sentBody' => 'Yoxlayırıq. Təsdiqləyəndə bildiriş gələcək. Bu vaxt traktorunuzu əlavə edin.',
			'ownerSetup.later' => 'Sonra',
			'operatorSetup.title' => 'Operator profili',
			'operatorSetup.intro' => 'Yoxlandıqdan sonra sahiblər sizi işlərə dəvət edə biləcək.',
			'operatorSetup.machines' => 'Hansı texnikanı sürürsünüz?',
			'operatorSetup.experience' => 'Təcrübə (il)',
			'operatorSetup.licenceNumber' => 'Traktor sürücülük vəsiqəsinin seriya və nömrəsi',
			'operatorSetup.licenceNumberHint' => 'Kənd Təsərrüfatı Nazirliyinin verdiyi vəsiqə, məs. SV 123456',
			'operatorSetup.licencePhoto' => 'Traktor sürücülük vəsiqəsinin şəkli',
			'operatorSetup.addPhoto' => 'Şəkil əlavə et',
			'operatorSetup.changePhoto' => 'Şəkli dəyiş',
			'operatorSetup.radius' => 'Nə qədər uzağa gedə bilərsiniz (km)',
			'operatorSetup.available' => 'İş qəbul edirəm',
			'operatorSetup.minRate' => 'Minimum haqq (₼/ha)',
			'operatorSetup.bio' => 'Özünüz haqqında',
			'operatorSetup.save' => 'Yadda saxla və göndər',
			'operatorSetup.saved' => 'Yadda saxlandı',
			'operatorSetup.needPhoto' => 'Vəsiqənin şəklini əlavə edin.',
			'operatorSetup.needLicenceNumber' => 'Vəsiqənin seriya və nömrəsini yazın.',
			'operatorSetup.needMachine' => 'Ən azı bir texnika növü seçin.',
			'operatorSetup.later' => 'Sonra',
			'tractorForm.details' => 'Traktorun məlumatları',
			'tractorForm.make' => 'Marka',
			'tractorForm.model' => 'Model',
			'tractorForm.year' => 'Buraxılış ili',
			'tractorForm.horsepower' => 'At gücü',
			'tractorForm.plate' => 'Dövlət nömrəsi',
			'tractorForm.base' => 'Baza yeri',
			'tractorForm.baseHint' => 'Traktor işə buradan çıxır.',
			'tractorForm.radius' => 'Xidmət radiusu (km)',
			'tractorForm.works' => 'İşlər və qiymətlər',
			'tractorForm.worksHint' => 'Gördüyü işləri seçin və qiymət yazın.',
			'tractorForm.pricePerHa' => '₼/ha',
			'tractorForm.haPerDay' => 'ha/gün',
			'tractorForm.reference' => ({required Object price}) => 'Orta qiymət ${price} ₼/ha',
			'tractorForm.worksCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} iş', other: '${n} iş', ), 
			'tractorJob.orderTitle' => 'Traktor sifariş et',
			'tractorJob.orderShort' => 'Traktor sifarişi',
			'tractorJob.stepWork' => 'Hansı iş?',
			'tractorJob.referencePrice' => ({required Object price}) => 'Orta qiymət ${price} ₼/ha',
			'tractorJob.farm' => 'Təsərrüfat',
			'tractorJob.pickOnMap' => 'Xəritədə yer seçin',
			'tractorJob.orPickOnMap' => 'və ya xəritədə yer seçin',
			'tractorJob.hectares' => 'Sahə (ha)',
			'tractorJob.hectaresHint' => 'Təsərrüfatdan götürüldü, dəyişə bilərsiniz.',
			'tractorJob.window' => 'Tarix aralığı',
			'tractorJob.windowHint' => 'İş bu müddətdə görülməlidir. Ən çox 60 gün.',
			'tractorJob.pickDates' => 'Tarixləri seçin',
			'tractorJob.priceRange' => 'Hektara qiymət aralığı (₼)',
			'tractorJob.priceMin' => 'Ən az',
			'tractorJob.priceMax' => 'Ən çox',
			'tractorJob.priceHint' => 'Orta qiymətə görə dolduruldu.',
			'tractorJob.notes' => 'Qeyd',
			'tractorJob.notesPlaceholder' => 'Torpaq, giriş yolu və ya başqa vacib məlumat',
			'tractorJob.submit' => 'Sifarişi göndər',
			'tractorJob.posted' => 'Sifariş göndərildi. Təkliflər gələcək.',
			'tractorJob.needFarmOrPin' => 'Təsərrüfat seçin və ya xəritədə yer göstərin.',
			'tractorJob.needHectares' => 'Sahəni yazın.',
			'tractorJob.needWindow' => 'Tarix aralığını seçin.',
			'tractorJob.notOpen' => 'Traktor sifarişi tezliklə açılacaq.',
			'tractorJob.stage.open' => 'Traktor axtarılır',
			'tractorJob.stage.needs_operator' => 'Sürücü seçilir',
			'tractorJob.stage.awaiting_funding' => 'Ödəniş gözlənilir',
			'tractorJob.stage.ready' => 'Hazırdır',
			'tractorJob.stage.in_progress' => 'İş gedir',
			'tractorJob.stage.awaiting_confirmation' => 'Təsdiq gözlənilir',
			'tractorJob.stage.completed' => 'Tamamlandı',
			'tractorJob.stage.cancelled' => 'Ləğv edildi',
			'tractorJob.stage.awaiting_bank' => 'Köçürmə yoxlanılır',
			'tractorJob.offers' => 'Təkliflər',
			'tractorJob.noOffers' => 'Hələ təklif yoxdur. Yaxınlıqdakı traktor sahiblərinə xəbər verdik.',
			'tractorJob.sortPrice' => 'Qiymət',
			'tractorJob.sortDate' => 'Tez başlayan',
			'tractorJob.sortRating' => 'Reytinq',
			'tractorJob.outsideRange' => 'Aralıqdan kənar',
			'tractorJob.total' => 'Cəmi',
			'tractorJob.perHa' => ({required Object price}) => '${price} ₼/ha',
			'tractorJob.accept' => 'Qəbul et',
			'tractorJob.acceptTitle' => 'Bu təklifi qəbul edirsiniz?',
			'tractorJob.acceptBody' => 'Digər təkliflər rədd ediləcək.',
			'tractorJob.area' => 'Sahə',
			'tractorJob.agreed' => 'Razılaşdırılan qiymət',
			'tractorJob.workDays' => 'İş günləri',
			'tractorJob.tractor' => 'Traktor',
			'tractorJob.owner' => 'Traktor sahibi',
			'tractorJob.farmer' => 'Fermer',
			'tractorJob.proposeDates' => 'Tarixi dəyiş',
			'tractorJob.proposedDates' => ({required Object dates}) => 'Yeni tarix təklifi: ${dates}',
			'tractorJob.agreeDates' => 'Razıyam',
			'tractorJob.waitingDates' => 'Cavab gözlənilir',
			'tractorJob.fundingDue' => ({required Object date}) => 'Ödəniş son tarixi: ${date}',
			'tractorJob.nearbyTitle' => 'İşlər',
			'tractorJob.nearbyEmpty' => 'Hələ açıq iş yoxdur.',
			'tractorJob.notApprovedOwner' => 'Hesabın təsdiqlənəndən sonra işləri görəcəksən.',
			'tractorJob.allServices' => 'Hamısı',
			'tractorJob.distance' => ({required Object km}) => '${km} km',
			'tractorJob.farmerRange' => ({required Object min, required Object max}) => 'Fermer: ${min}–${max} ₼/ha',
			'tractorJob.myRate' => ({required Object price}) => 'Sizin qiymət: ${price} ₼/ha',
			'tractorJob.offersSoFar' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} təklif', other: '${n} təklif', ), 
			'tractorJob.sendOffer' => 'Təklif göndər',
			'tractorJob.editOffer' => 'Təklifi dəyiş',
			'tractorJob.withdrawOffer' => 'Geri götür',
			'tractorJob.myOffer' => ({required Object price}) => 'Təklifin: ${price} ₼/ha',
			'tractorJob.offerTractor' => 'Traktor',
			'tractorJob.tractorBusy' => 'Məşğul',
			'tractorJob.offerPrice' => 'Qiymət (₼/ha)',
			'tractorJob.offerDates' => 'İş günləri',
			'tractorJob.selfOperated' => 'Özüm sürəcəyəm',
			'tractorJob.offerNote' => 'Qeyd',
			'tractorJob.offerSent' => 'Təklif göndərildi',
			'tractorJob.noFreeTractor' => 'Bu tarixlərdə boş traktorun yoxdur.',
			'tractorJob.operator' => 'Sürücü',
			'tractorJob.findOperator' => 'Sürücü seç',
			'tractorJob.driveMyself' => 'Özüm sürürəm',
			'tractorJob.operatorsEmpty' => 'Bu günlərə yaxınlıqda boş operator yoxdur.',
			'tractorJob.inviteTitle' => 'Operatoru dəvət et',
			'tractorJob.operatorPayPerHa' => 'Operator haqqı (₼/ha)',
			'tractorJob.suggestedPay' => ({required Object price}) => 'Tövsiyə: ${price} ₼/ha',
			'tractorJob.payTotal' => ({required Object total}) => 'Cəmi ${total} ₼',
			'tractorJob.sendInvite' => 'Dəvət göndər',
			'tractorJob.inviteSent' => 'Dəvət göndərildi',
			'tractorJob.invitedOperator' => ({required Object name, required Object price}) => 'Dəvət: ${name}, ${price} ₼/ha',
			'tractorJob.inviteExpires' => ({required Object time}) => 'Cavab gözlənilir, ${time} qədər',
			'tractorJob.cancelInvite' => 'Dəvəti ləğv et',
			'tractorJob.experienceYears' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} il təcrübə', other: '${n} il təcrübə', ), 
			'tractorJob.minRate' => ({required Object price}) => 'Ən az ${price} ₼/ha',
			'tractorJob.operatorPay' => 'Operator haqqı',
			'tractorJob.yourPay' => 'Sənin haqqın',
			'tractorJob.withdrawOperator' => 'İşdən çıx',
			'tractorJob.withdrawOperatorTitle' => 'İşdən çıxırsınız?',
			'tractorJob.withdrawOperatorBody' => 'Traktor sahibi yeni operator axtaracaq.',
			'tractorJob.invitesTitle' => 'Dəvətlər',
			'tractorJob.invitesEmpty' => 'Hələ dəvət yoxdur.',
			'tractorJob.notApprovedOperator' => 'Hesabın təsdiqlənəndən sonra dəvətlər gələcək.',
			'tractorJob.decline' => 'İmtina et',
			'tractorJob.inviteAccepted' => 'İş sənindir',
			'tractorJob.phoneAfterFunding' => 'Telefon ödənişdən sonra görünəcək.',
			'tractorJob.call' => 'Zəng et',
			'tractorJob.inviteStatus.pending' => 'Cavab gözləyir',
			'tractorJob.inviteStatus.accepted' => 'Qəbul edildi',
			'tractorJob.inviteStatus.declined' => 'İmtina edildi',
			'tractorJob.inviteStatus.expired' => 'Vaxtı keçdi',
			'tractorJob.inviteStatus.cancelled' => 'Ləğv edildi',
			'tractorJob.hintPickOffer' => 'Sənin növbən: təklif seç.',
			'tractorJob.hintFindOperator' => 'Sənin növbən: sürücü seç.',
			'tractorJob.hintWaitOperator' => 'Traktor sahibi sürücünü seçir.',
			'tractorJob.roleAll' => 'Hamısı',
			'tractorJob.roleMine' => 'Sifarişlərim',
			'tractorJob.roleOwner' => 'Texnika işlərim',
			'tractorJob.roleOperator' => 'Operator işlərim',
			'tractorJob.canStartOn' => ({required Object date}) => '${date} tarixindən başlamaq olar',
			'tractorJob.capHint' => 'Ödənilən sahədən çox hesablanmır.',
			'tractorJob.worked' => 'Görülən iş',
			'tractorJob.bill' => 'Hesab',
			'tractorJob.refundBack' => 'Geri qaytarılır',
			'tractorJob.refunded' => 'Qaytarıldı',
			'tractorJob.settlement' => 'Hesablaşma',
			'tractorJob.ownerNet' => 'Sahibə qalır',
			'tractorJob.commission' => 'Fermachi komissiyası',
			'tractorJob.confirmWork' => 'İşi təsdiqlə',
			'tractorJob.reviewPerson' => ({required Object name}) => 'Rəy yaz: ${name}',
			'tractorJob.withdrawJob' => 'İşdən imtina et',
			'tractorJob.withdrawJobHint' => 'İş yenidən təkliflərə açılacaq. İşə 7 gündən az qalıbsa, bu xəbərdarlıq kimi qeyd olunur.',
			'tractorJob.callFarmer' => 'Fermerə zəng et',
			'tractorJob.busyDays' => ({required Object dates}) => 'Məşğul günlər: ${dates}',
			'tractorJob.payLow' => ({required Object price}) => 'Adətən ${price} ₼/ha verilir. Az haqqa operator imtina edə bilər.',
			'tractorJob.payBelowMin' => ({required Object name, required Object price}) => '${name} ən az ${price} ₼/ha istəyir.',
			'tractorJob.wizStep1' => 'Hansı iş lazımdır?',
			'tractorJob.wizStep1Sub' => 'Qiymət bazar ortalamasıdır, hektar üçün.',
			'tractorJob.wizStep2' => 'Harada və nə vaxt?',
			'tractorJob.wizStep3' => 'Hektara nə qədər?',
			'tractorJob.wideWindow' => ({required Object range}) => '${range}. Geniş pəncərə, daha çox təklif.',
			'tractorJob.change' => 'Dəyiş',
			'tractorJob.avgTag' => ({required Object price}) => 'Orta ${price}',
			'tractorJob.estimate' => 'Təxmini',
			'tractorJob.escrowNote' => 'İşdən əvvəl ödəyirsən. Pul iş bitənə qədər qorunur.',
			'tractorJob.pickOne' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} təklif. Birini seç.', other: '${n} təklif. Birini seç.', ), 
			'tractorJob.tagEarliest' => 'ən tez',
			'tractorJob.tagCheapest' => 'ən ucuz',
			'tractorJob.tagAbove' => ({required Object price}) => '${price} ₼ baha',
			'tractorJob.agreeWith' => ({required Object name}) => '${name} ilə razılaş',
			'tractorJob.haTimes' => ({required Object ha, required Object price}) => '${ha} ha × ${price} ₼',
			'tractorJob.startsOn' => ({required Object date}) => '${date} başlayır',
			'tractorJob.moneyHeld' => ({required Object total}) => '${total} qorunur',
			'tractorJob.moneyHeldHint' => 'İşi təsdiqləyəndən sonra ödənilir.',
			'tractorJob.tlOffer' => 'Traktor sahibi götürdü',
			'tractorJob.tlOperator' => 'Sürücü təyin edildi',
			'tractorJob.tlPaid' => 'Ödəniş edildi',
			'tractorJob.tlStart' => 'İş başlayır',
			'tractorJob.tlWorking' => 'İş gedir',
			'tractorJob.tlConfirm' => 'Fermer təsdiqlədi',
			'tractorJob.tlDone' => 'Bitdi',
			'tractorJob.ownerEyebrow' => 'Traktor sahibi',
			'tractorJob.nearbySub' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} açıq iş', other: '${n} açıq iş', ), 
			'tractorJob.newTag' => 'Yeni',
			'tractorJob.inRange' => ({required Object price}) => 'Sənin ${price} ₼ aralıqda',
			'tractorJob.overRange' => ({required Object price, required Object diff}) => 'Sənin ${price} ₼, ${diff} ₼ baha',
			'tractorJob.details' => 'Ətraflı',
			'tractorJob.invitedBy' => ({required Object name}) => '${name} səni çağırır',
			'tractorJob.hoursLeft' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} saat qalıb', other: '${n} saat qalıb', ), 
			'tractorJob.earnings' => 'Qazancın',
			'tractorJob.moneySafe' => 'Pul qorunur',
			'tractorJob.phonePrivate' => 'Nömrən fermerə ödənişdən sonra görünür.',
			'tractorJob.workLabel' => 'İş',
			'tractorJob.whenLabel' => 'Nə vaxt',
			'adminTractor.approvalsTitle' => 'Hesab təsdiqləri',
			'adminTractor.approvalsEmpty' => 'Gözləyən müraciət yoxdur',
			'adminTractor.owner' => 'Traktor sahibi',
			'adminTractor.operator' => 'Operator',
			'adminTractor.company' => 'Şirkət',
			'adminTractor.voen' => 'VÖEN',
			'adminTractor.tractors' => 'Traktorlar',
			'adminTractor.licence' => 'Vəsiqə',
			'adminTractor.licenceNumber' => 'Vəsiqənin nömrəsi',
			'adminTractor.experience' => 'Təcrübə',
			'adminTractor.years' => ({required Object n}) => '${n} il',
			_ => null,
		} ?? switch (path) {
			'adminTractor.machines' => 'Sürdüyü texnika',
			'adminTractor.radius' => 'Radius',
			'adminTractor.minRate' => 'Ən az haqq',
			'adminTractor.approve' => 'Təsdiqlə',
			'adminTractor.reject' => 'Rədd et',
			'adminTractor.rejectReason' => 'Rədd səbəbi',
			'adminTractor.rejectPlaceholder' => 'Məsələn, VÖEN uyğun gəlmir',
			'adminTractor.strikes' => 'Gecikmiş imtinalar',
			'adminTractor.tractorSide' => 'Traktor tərəfi',
			'adminTractor.waiting' => 'Gözləyir',
			'adminTractor.kind' => 'Növ',
			'adminTractor.fin' => 'FİN',
			'adminTractor.drivesSelf' => 'Özü sürür',
			'adminTractor.yes' => 'Bəli',
			'adminTractor.no' => 'Xeyr',
			'adminTractor.idDocument' => 'Şəxsiyyət vəsiqəsi',
			'adminTractor.licenceDocument' => 'Traktor vəsiqəsi',
			'adminTractor.approveBoth' => 'Hər ikisini təsdiqlə',
			'adminTractor.texpasport' => 'Texpasport',
			'adminTractor.noTexpasport' => 'Texpasport yoxdur',
			'adminTractor.inactive' => 'Aktiv deyil',
			'adminTractor.filterTractor' => 'Traktor',
			'adminTractor.editTractor' => 'Traktoru düzəlt',
			'adminTractor.active' => 'Aktiv',
			'adminTractor.saved' => 'Yadda saxlandı',
			'adminTractor.noTractors' => 'Traktor yoxdur',
			'adminTractor.texpasportFront' => 'Ön tərəf',
			'adminTractor.texpasportBack' => 'Arxa tərəf',
			'adminTractor.noTexpasportBack' => 'Arxa tərəf yoxdur',
			'planning.title' => 'Planlama',
			'planning.perHa' => 'Hektar başına',
			'planning.price' => 'Qiymət',
			'planning.fuel' => 'Yanacaq',
			'planning.operator' => 'Operator',
			'planning.commission' => 'Komissiya',
			'planning.net' => 'Sizə qalır',
			'planning.fuelPrice' => 'Yanacağın qiyməti (₼/l)',
			'planning.usingReference' => 'Qiymətiniz yoxdur, orta qiymət götürülüb.',
			'planning.demand' => 'Yaxın tələb, ha',
			'planning.mine' => 'Sizin işlər',
			'planning.others' => 'Başqaları götürüb',
			'planning.open' => 'Açıq sifarişlər',
			'planning.lastYear' => 'Keçən il',
			'planning.forecast' => 'Proqnoz',
			'planning.share' => ({required Object pct}) => 'Açıq tələbin ${pct}%-ni götürsəniz',
			'planning.forecastHa' => 'İl üzrə sahə',
			'planning.forecastNet' => 'İl üzrə gəlir',
			'planning.capacity' => 'Traktorların yüklənməsi',
			'planning.perMonth' => ({required Object ha}) => '${ha} ha/ay',
			'planning.estimated' => 'təxmini',
			'planning.noTractors' => 'Planlama üçün traktor əlavə edin.',
			'planning.noDemand' => 'Bu il yaxınlıqda tələb yoxdur.',
			'planning.notApproved' => 'Hesabınız təsdiqləndikdən sonra planlama açılacaq.',
			'kiss.orderCta' => 'Traktor çağır',
			'kiss.heroSub' => 'Yaxınlıqdakı traktor sahibi qəbul edən kimi gəlir.',
			'kiss.yourJobs' => 'Sənin işlərin',
			'kiss.jobsEmptyFarmer' => 'Traktor çağır, işin burada görünəcək.',
			'kiss.jobsEmpty' => 'İşlərin burada görünəcək.',
			'kiss.nearbyNone' => 'Yaxınlıqda hələ iş yoxdur',
			'kiss.ownerHeroSub' => 'İlk qəbul edən işi götürür.',
			'kiss.addTractorTitle' => 'Traktorunu əlavə et',
			'kiss.addTractorBody' => 'Yaxınlıqdakı işləri görmək üçün traktorunu yaz.',
			'kiss.addTractor' => 'Traktor əlavə et',
			'kiss.checkingTitle' => 'Sənədlərin yoxlanılır',
			'kiss.checkingBody' => 'Adətən bir gün çəkir. Təsdiqlənəndə xəbər verəcəyik.',
			'kiss.rejectedTitle' => 'Sənədlər qəbul olunmadı',
			'kiss.resend' => 'Yenidən göndər',
			'kiss.finishTitle' => 'Hesabını tamamla',
			'kiss.finishBody' => 'Sənədlərini göndər, işə başla.',
			'kiss.finish' => 'Tamamla',
			'kiss.driverHero' => 'Traktor sür, qazan.',
			'kiss.invites' => 'Dəvətlər',
			'kiss.noInvites' => 'Hələ dəvət yoxdur',
			'kiss.whatNeeded' => 'Nə lazımdır?',
			'kiss.where' => 'Harada, neçə hektar?',
			'kiss.when' => 'Nə vaxt?',
			'kiss.thisWeek' => 'Bu həftə',
			'kiss.nextWeek' => 'Gələn həftə',
			'kiss.pickDates' => 'Tarix seç',
			'kiss.rangeStart' => 'Başlanğıc gününü seç',
			'kiss.rangeEnd' => 'Son günü seç',
			'kiss.rangeMax' => ({required Object n}) => 'Ən çox ${n} gün',
			'kiss.choose' => 'Seç',
			'kiss.prevMonth' => 'Əvvəlki ay',
			'kiss.nextMonth' => 'Növbəti ay',
			'kiss.usualPrice' => ({required Object p, required Object total}) => 'Adi qiymət: ${p} ₼/ha · təxminən ${total} ₼',
			'kiss.priceInfo' => 'İlk qəbul edən traktor sahibi bu qiymətə işləyir. Pul iş bitənə qədər qorunur.',
			'kiss.send' => 'Göndər',
			'kiss.change' => 'Dəyiş',
			'kiss.onMap' => 'Xəritədə seç',
			'kiss.newPlace' => 'Yeni yer',
			'kiss.drawField' => 'Sahəni çək (istəyə bağlı)',
			'kiss.pinnedPlace' => 'Xəritədə seçilən yer',
			'kiss.openInMaps' => 'Xəritədə aç',
			'kiss.place' => 'Yer',
			'kiss.yourTurn' => 'Sənin növbən',
			'kiss.active' => 'Aktiv',
			'kiss.past' => 'Keçmiş',
			'kiss.payCard' => ({required Object amount}) => 'Ödə ${amount}',
			'kiss.payCardNote' => 'Pul iş bitənə qədər qorunur.',
			'kiss.reviewTitle' => 'Necə keçdi?',
			'kiss.reviewSent' => 'Rəyin göndərildi',
			'kiss.myRole' => 'Rolum',
			'kiss.roleQuestion' => 'Kimsən?',
			'kiss.roleHint' => 'Birini seç. Sonra Profildə dəyişə bilərsən.',
			'kiss.roleFarmer' => 'Fermer',
			'kiss.roleFarmerDesc' => 'Traktor çağırıram',
			'kiss.roleOwner' => 'Traktor sahibi',
			'kiss.roleOwnerDesc' => 'Traktorum var',
			'kiss.roleDriver' => 'Sürücü',
			'kiss.roleDriverDesc' => 'Traktor sürürəm',
			'kiss.rolePick' => 'Birini seç',
			'kiss.drivesQuestion' => 'Traktoru özün sürürsən?',
			'kiss.yes' => 'Bəli',
			'kiss.no' => 'Xeyr',
			'kiss.switchRoleTitle' => 'Rolu dəyiş?',
			'kiss.switchRoleBody' => 'Əsas ekran yeni rola görə dəyişəcək.',
			'kiss.myTractors' => 'Traktorlarım',
			'kiss.missedWorks' => ({required Object works}) => 'Yaxında ${works} işi var, amma traktorun bu işi görmür.',
			'kiss.addWork' => 'Traktoruna əlavə et',
			'kiss.notOwner' => 'Traktorların işlərdə görünmür',
			'kiss.notOwnerSub' => ({required Object role}) => 'İşləri yalnız traktor sahibləri görür. Sənin rolun: ${role}.',
			'kiss.becomeOwner' => 'Traktor sahibi ol',
			'kiss.news' => 'Xəbərlər',
			'kiss.weather' => 'Hava',
			'kiss.nextStep' => 'Növbəti addım',
			'kiss.waitingOffers' => 'Traktor sahibi gözlənilir. Qəbul edən kimi xəbər verəcəyik.',
			'kiss.driverComes' => ({required Object date}) => 'Pul qorunur. Sürücü ${date} gələcək.',
			'kiss.workGoing' => 'İş gedir.',
			'kiss.startOn' => ({required Object date}) => '${date} işə başla.',
			'kiss.finishWork' => 'İşi bitirəndə bas.',
			'kiss.doneThanks' => 'İş bitdi. Rəy yaz.',
			'kiss.allDone' => 'İş bitdi. Təşəkkürlər!',
			'kiss.cancelled' => 'Bu iş ləğv edilib.',
			'kiss.people' => 'İştirakçılar',
			'kiss.farmer' => 'Fermer',
			'kiss.driver' => 'Sürücü',
			'kiss.call' => 'Zəng et',
			'kiss.chat' => 'Yaz',
			'kiss.nearbyHero' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} iş yaxınlıqda', other: '${n} iş yaxınlıqda', ), 
			'kiss.now' => 'İndi',
			'kiss.sendTotal' => ({required Object total}) => 'Göndər · ${total}',
			'kiss.take' => 'Qəbul et',
			'kiss.takenByOther' => 'Bu işi artıq başqası götürdü.',
			'kiss.takenYours' => 'İş sənindir. Fermer ödəyəndən sonra başlayırsan.',
			'kiss.reasonTooFar' => ({required Object distance, required Object reach}) => 'Uzaqdır: ${distance} km. Traktorun ${reach} km-ə qədər gedir.',
			'kiss.reasonWork' => 'Traktorun bu işi görmür.',
			'kiss.reasonNoTractor' => 'Əvvəlcə traktor əlavə et.',
			'kiss.reasonNotApproved' => 'Hesabın təsdiq gözləyir.',
			'kiss.whatsappAsk' => 'Bu işi götürmək istəyirsənsə, bizə WhatsApp-da yaz',
			'kiss.whatsappShort' => 'WhatsApp-da yaz',
			'kiss.waitingOwner' => 'Traktor sahibi gözlənilir',
			'kiss.waitingOwnerBody' => 'İlk qəbul edən traktor sahibi gələcək, sənə bildiriş gələcək.',
			'kiss.price' => 'Qiymət',
			'kiss.region' => 'Rayon',
			'kiss.regionPick' => 'Rayonu seç',
			'kiss.reasonTractorPending' => 'Traktorun yoxlanılır.',
			'payMethod.title' => 'Necə ödəyəcəksən?',
			'payMethod.method' => 'Ödəniş üsulu',
			'payMethod.name.cash' => 'Nağd',
			'payMethod.name.bank_transfer' => 'Bank köçürməsi',
			'payMethod.name.card' => 'Kartla',
			'payMethod.name.farm_card' => 'Ferma kartı ilə',
			'payMethod.cashSub' => 'İşdən sonra sahibə',
			'payMethod.bankSub' => 'Fermachi hesabına',
			'payMethod.soon' => 'Tezliklə',
			'payMethod.cashNote' => 'İş bitəndən sonra traktor sahibinə nağd verirsən.',
			'payMethod.cashCta' => 'Nağd ödəyəcəm',
			'payMethod.cashDone' => 'Nağd seçildi. İş hazırdır.',
			'payMethod.bankNote' => 'Bu hesaba köçür, sonra Köçürdüm düyməsini bas.',
			'payMethod.bankCta' => 'Köçürdüm',
			'payMethod.bankDone' => 'Köçürmən yoxlanılır. Təsdiqlənəndə xəbər verəcəyik.',
			'payMethod.bankMissing' => 'Bank məlumatı hələ əlavə edilməyib. Bizə yaz.',
			'payMethod.bankName' => 'Bank',
			'payMethod.iban' => 'IBAN',
			'payMethod.recipient' => 'Alıcı',
			'payMethod.voen' => 'VÖEN',
			'payMethod.amount' => 'Məbləğ',
			'payMethod.copy' => 'Kopyala',
			'payMethod.copied' => 'Kopyalandı',
			'payMethod.awaitingBank' => 'Köçürmən yoxlanılır. Təsdiqlənəndə iş hazır olacaq.',
			'payMethod.awaitingBankOther' => 'Fermerin köçürməsi yoxlanılır.',
			'payMethod.farmerCash' => 'İş bitəndən sonra traktor sahibinə nağd ödə.',
			'payMethod.ownerCash' => ({required Object rate}) => 'Fermer işdən sonra sənə nağd ödəyir. ${rate}% komissiyanı Fermachi-yə ödəyirsən.',
			'crew.title' => 'Operatorlar',
			'crew.add' => 'Operator əlavə et',
			'crew.empty' => 'Traktorlarınızı sürəcək operatorları əlavə edin.',
			'crew.tractors' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('az'))(n, one: '${n} traktor', other: '${n} traktor', ), 
			'crew.allTractors' => 'Bütün traktorlar',
			'crew.hasAccount' => 'Hesab var',
			'crew.name' => 'Ad',
			'crew.surname' => 'Soyad',
			'crew.newAccount' => 'Yeni hesab yaradılacaq, SMS gedəcək.',
			'crew.tractorsLabel' => 'Traktorlar',
			'crew.assignAll' => 'Hamısına təyin et',
			'crew.remove' => 'Operatoru sil',
			'crew.removeTitle' => 'Operator silinsin?',
			'crew.removeBody' => ({required Object name}) => '${name} traktorlarınızı daha sürə bilməyəcək.',
			'crew.operators' => ({required Object names}) => 'Operator: ${names}',
			'crew.noOperator' => 'Operator yoxdur',
			'crew.assign' => 'Təyin et',
			'crew.company' => ({required Object name}) => 'Şirkət: ${name}',
			'crew.leave' => 'Tərk et',
			'crew.leaveTitle' => 'Traktoru tərk edirsiniz?',
			'crew.leaveBody' => 'Bu traktorla daha iş götürə bilməyəcəksiniz.',
			'crew.saved' => 'Yadda saxlanıldı',
			_ => null,
		};
	}
}
