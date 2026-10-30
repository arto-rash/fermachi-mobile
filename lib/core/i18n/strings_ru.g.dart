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
class TranslationsRu extends Translations with BaseTranslations<SlangLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [SlangLocale.build] is preferred.
	TranslationsRu({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<SlangLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: SlangLocale.ru,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ru>.
	final TranslationMetadata<SlangLocale, Translations> _meta;
	@override TranslationMetadata<SlangLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsRu _root = this; // ignore: unused_field

	@override 
	TranslationsRu $copyWith({TranslationMetadata<SlangLocale, Translations>? meta}) => TranslationsRu(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$onboarding$ru onboarding = _Translations$onboarding$ru._(_root);
	@override late final _Translations$tour$ru tour = _Translations$tour$ru._(_root);
	@override late final _Translations$listingModeration$ru listingModeration = _Translations$listingModeration$ru._(_root);
	@override late final _Translations$admin$ru admin = _Translations$admin$ru._(_root);
	@override late final _Translations$support$ru support = _Translations$support$ru._(_root);
	@override late final _Translations$common$ru common = _Translations$common$ru._(_root);
	@override late final _Translations$brand$ru brand = _Translations$brand$ru._(_root);
	@override late final _Translations$legal$ru legal = _Translations$legal$ru._(_root);
	@override late final _Translations$map$ru map = _Translations$map$ru._(_root);
	@override late final _Translations$auth$ru auth = _Translations$auth$ru._(_root);
	@override late final _Translations$tabs$ru tabs = _Translations$tabs$ru._(_root);
	@override late final _Translations$home$ru home = _Translations$home$ru._(_root);
	@override late final _Translations$discover$ru discover = _Translations$discover$ru._(_root);
	@override late final _Translations$bookings$ru bookings = _Translations$bookings$ru._(_root);
	@override late final _Translations$listing$ru listing = _Translations$listing$ru._(_root);
	@override late final _Translations$myListings$ru myListings = _Translations$myListings$ru._(_root);
	@override late final _Translations$premium$ru premium = _Translations$premium$ru._(_root);
	@override late final _Translations$attribute$ru attribute = _Translations$attribute$ru._(_root);
	@override late final _Translations$external$ru external = _Translations$external$ru._(_root);
	@override late final _Translations$listingStatus$ru listingStatus = _Translations$listingStatus$ru._(_root);
	@override late final _Translations$newListing$ru newListing = _Translations$newListing$ru._(_root);
	@override late final _Translations$imagePicker$ru imagePicker = _Translations$imagePicker$ru._(_root);
	@override late final _Translations$video$ru video = _Translations$video$ru._(_root);
	@override late final _Translations$book$ru book = _Translations$book$ru._(_root);
	@override late final _Translations$requests$ru requests = _Translations$requests$ru._(_root);
	@override late final _Translations$booking$ru booking = _Translations$booking$ru._(_root);
	@override late final _Translations$farms$ru farms = _Translations$farms$ru._(_root);
	@override late final _Translations$messages$ru messages = _Translations$messages$ru._(_root);
	@override late final _Translations$profile$ru profile = _Translations$profile$ru._(_root);
	@override late final _Translations$notifications$ru notifications = _Translations$notifications$ru._(_root);
	@override late final _Translations$nav$ru nav = _Translations$nav$ru._(_root);
	@override late final _Translations$ai$ru ai = _Translations$ai$ru._(_root);
	@override late final _Translations$equipment$ru equipment = _Translations$equipment$ru._(_root);
	@override late final _Translations$weather$ru weather = _Translations$weather$ru._(_root);
	@override late final _Translations$auction$ru auction = _Translations$auction$ru._(_root);
	@override late final _Translations$priceUnitOption$ru priceUnitOption = _Translations$priceUnitOption$ru._(_root);
	@override late final _Translations$card$ru card = _Translations$card$ru._(_root);
	@override late final _Translations$news$ru news = _Translations$news$ru._(_root);
	@override late final _Translations$accountTypes$ru accountTypes = _Translations$accountTypes$ru._(_root);
	@override late final _Translations$ownerSetup$ru ownerSetup = _Translations$ownerSetup$ru._(_root);
	@override late final _Translations$operatorSetup$ru operatorSetup = _Translations$operatorSetup$ru._(_root);
	@override late final _Translations$tractorForm$ru tractorForm = _Translations$tractorForm$ru._(_root);
	@override late final _Translations$tractorJob$ru tractorJob = _Translations$tractorJob$ru._(_root);
	@override late final _Translations$adminTractor$ru adminTractor = _Translations$adminTractor$ru._(_root);
	@override late final _Translations$planning$ru planning = _Translations$planning$ru._(_root);
	@override late final _Translations$kiss$ru kiss = _Translations$kiss$ru._(_root);
	@override late final _Translations$payMethod$ru payMethod = _Translations$payMethod$ru._(_root);
	@override late final _Translations$crew$ru crew = _Translations$crew$ru._(_root);
}

// Path: onboarding
class _Translations$onboarding$ru extends Translations$onboarding$az {
	_Translations$onboarding$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get skip => 'Пропустить';
	@override String get next => 'Далее';
	@override String get getStarted => 'Начать';
	@override String get s1Title => 'Нужен трактор? Вызови.';
	@override String get s1Body => 'Закажите по фиксированной цене. Приедет первый владелец, принявший заказ.';
	@override String get s2Title => 'Есть трактор? Зарабатывай.';
	@override String get s2Body => 'Смотрите все работы и принимайте те, что рядом. Работаете на своём тракторе.';
	@override String get s3Title => 'Деньги в сохранности';
	@override String get s3Body => 'Ты платишь картой, деньги хранятся до конца работы.';
	@override String get s4Title => 'Помощник FermachiAI';
	@override String get s4Body => 'Спросите о вашей ферме и получите совет – на вашем языке.';
}

// Path: tour
class _Translations$tour$ru extends Translations$tour$az {
	_Translations$tour$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => 'Давайте начнём';
	@override String get welcomeBody => 'Короткая экскурсия. Нажми «Пропустить» в любой момент.';
	@override String get aiTitle => 'Помощник FermachiAI';
	@override String get aiBody => 'Спросите о вашей ферме и получите мгновенный ответ.';
	@override String get weatherTitle => 'Погода и советы';
	@override String get weatherBody => 'Прогноз для вашего места и советы для полевых работ.';
	@override String get auctionsTitle => 'Аукционы';
	@override String get auctionsBody => 'Смотрите живые лоты и делайте ставки.';
	@override String get searchTitle => 'Поиск';
	@override String get searchBody => 'Ищите технику, услуги или товары по названию.';
	@override String get nearMeTitle => 'Рядом';
	@override String get nearMeBody => 'Включите, чтобы сначала видеть ближайшие объявления.';
	@override String get shelvesTitle => 'Разделы';
	@override String get shelvesBody => 'Переключайтесь между техникой, услугами и товарами.';
	@override String get cardTitle => 'Объявления';
	@override String get cardBody => 'Нажмите на объявление: детали, цена и заказ.';
	@override String get messagesTitle => 'Сообщения';
	@override String get messagesBody => 'Фермеры, владельцы и трактористы переписываются здесь.';
	@override String get notificationsTitle => 'Уведомления';
	@override String get notificationsBody => 'Новости о предложениях и работах появляются здесь.';
	@override String get whatsappTitle => 'Напишите нам';
	@override String get whatsappBody => 'Есть вопросы? Пишите нам прямо в WhatsApp.';
	@override String get createTitle => 'Кнопка «+»';
	@override String get createBody => 'Открывает меню всех действий.';
	@override String get servicesCreateTitle => 'Заказ, заявка, объявление';
	@override String get servicesCreateBody => 'Закажите технику, разместите заявку на работу или своё объявление.';
	@override String get servicesMoreTitle => 'Другие сервисы';
	@override String get servicesMoreBody => 'Аукционы, погода, FermachiAI, ваши поля, техника и поддержка.';
	@override String get listingsTitle => 'Мои объявления';
	@override String get listingsBody => 'Здесь ваши объявления. Новое добавляется этой кнопкой.';
	@override String get requestsTitle => 'Заявки рядом';
	@override String get requestsBody => 'Смотрите открытые работы рядом и берите их.';
	@override String get ordersTitle => 'Мои работы';
	@override String get ordersBody => 'Все твои работы здесь. Те, что ждут тебя, сверху.';
	@override String get languageTitle => 'Язык';
	@override String get languageBody => 'Меняйте язык приложения в любое время: азербайджанский, английский, русский.';
	@override String get profileLinksTitle => 'Ваш аккаунт';
	@override String get profileLinksBody => 'Поля, техника, платежи и настройки уведомлений.';
	@override String get supportTitle => 'Поддержка';
	@override String get supportBody => 'Пишите нам с любым вопросом. Здесь же можно повторить этот тур.';
	@override String get doneTitle => 'Готово';
	@override String get doneBody => 'Это всё. Повторить тур можно в любое время из Профиля.';
	@override String get welcomeStart => 'Начнём';
	@override String get next => 'Далее';
	@override String get skip => 'Пропустить';
	@override String get done => 'Завершить';
	@override String get replay => 'Повторить тур по приложению';
	@override String get demoReplay => 'Посмотреть первый запуск';
	@override String get demoSeeSignup => 'Посмотреть регистрацию';
	@override String get demoSignupTitle => 'Регистрация';
	@override String get demoSignupNote => 'Так регистрируется новый пользователь. Только просмотр.';
	@override String get demoClose => 'Закрыть';
	@override String get newsTitle => 'Аграрные новости';
	@override String get newsBody => 'Новости министерства и отрасли, обновляются каждый день.';
	@override String get homeTitle => 'Главная';
	@override String get homeBody => 'Твой следующий шаг всегда здесь.';
}

// Path: listingModeration
class _Translations$listingModeration$ru extends Translations$listingModeration$az {
	_Translations$listingModeration$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get pending => 'На проверке';
	@override String get approved => 'Одобрено';
	@override String get rejected => 'Отклонено';
}

// Path: admin
class _Translations$admin$ru extends Translations$admin$az {
	_Translations$admin$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Админ';
	@override String get panel => 'Панель админа';
	@override String get moderation => 'Подтверждения';
	@override String get pendingListings => 'Объявления на проверке';
	@override String pendingCount({required Object count}) => '${count} ожидает проверки';
	@override String get overview => 'Обзор';
	@override String get users => 'Пользователи';
	@override String get listingsTotal => 'Объявления';
	@override String get bookings => 'Заказы';
	@override String get suspended => 'Заблокированные';
	@override String get revenue => 'Доход';
	@override String get inEscrow => 'В ожидании';
	@override String get approve => 'Одобрить';
	@override String get reject => 'Отклонить';
	@override String get queueEmptyTitle => 'Всё чисто';
	@override String get queueEmptyBody => 'Нет объявлений на проверке.';
	@override String get rejectTitle => 'Отклонить объявление';
	@override String get rejectReason => 'Причина (необязательно)';
	@override String get rejectReasonPlaceholder => 'Объясните причину продавцу';
	@override String byProvider({required Object name}) => 'Продавец: ${name}';
	@override String get support => 'Поддержка';
	@override String supportOpenCount({required Object count}) => '${count} открытых';
	@override String get conversations => 'Переписки пользователей';
	@override String get conversationsSub => 'Просмотр чатов для безопасности (только чтение)';
	@override String get conversationsEmpty => 'Переписок пока нет';
	@override String get supportEmptyTitle => 'Нет обращений';
	@override String get supportEmptyBody => 'Нет открытых обращений.';
	@override String get supportThreadTitle => 'Поддержка';
	@override String get resolve => 'Закрыть';
	@override String get supportResolvedNote => 'Обращение закрыто.';
	@override String get ratingLabel => 'Оценка пользователя';
	@override String get filterPending => 'На проверке';
	@override String get filterApproved => 'Одобренные';
	@override String get filterRejected => 'Отклонённые';
	@override String get details => 'Детали';
	@override String get seller => 'Продавец';
	@override String get photos => 'Фото';
	@override String get photosHint => 'Нажмите на фото, чтобы удалить';
	@override String get removed => 'Будет удалено';
	@override String get message => 'Сообщение (необязательно)';
	@override String get messagePlaceholder => 'Добавьте заметку продавцу';
	@override String get photosReason => 'Причина удаления фото';
	@override String get photosReasonPlaceholder => 'Почему вы удаляете эти фото? Продавец это увидит.';
	@override String get needPhotosReason => 'Укажите причину удаления фото.';
	@override String get needRejectMessage => 'Напишите причину отклонения. Продавец увидит её как уведомление.';
	@override late final _Translations$admin$tabs$ru tabs = _Translations$admin$tabs$ru._(_root);
	@override late final _Translations$admin$inbox$ru inbox = _Translations$admin$inbox$ru._(_root);
	@override Map<String, String> get attentionBooking => {
		'payment_failed': 'Оплата не прошла',
		'overdue_start': 'Оплачен, не начат',
		'unfunded_past_start': 'Срок прошёл, не оплачен',
		'awaiting_confirmation': 'Покупатель не подтверждает',
		'stale': 'Завис',
		'tractor_no_operator': 'Нет оператора',
		'tractor_unfunded': 'Не оплачено',
		'tractor_no_offers': 'Нет предложений',
		'bank_transfer_pending': 'Проверить перевод',
	};
	@override Map<String, String> get attentionAuction => {
		'payment_overdue_soon': 'Срок оплаты истекает',
		'stuck_draft': 'Не запустился',
		'relist_candidate': 'Можно перевыставить',
		'sale_unpublished': 'Аукцион не опубликован',
	};
	@override Map<String, String> get action => {
		'listing_approved': 'Объявление одобрено',
		'listing_rejected': 'Объявление отклонено',
		'listing_auction_runs_set': 'Изменено число попыток',
		'listing_created': 'Объявление размещено',
		'listing_edited': 'Объявление исправлено',
		'auction_cancelled': 'Аукцион отменён',
		'auction_event_created': 'Аукцион создан',
		'auction_event_updated': 'Аукцион изменён',
		'auction_event_published': 'Аукцион опубликован',
		'user_suspended': 'Пользователь заблокирован',
		'user_reactivated': 'Пользователь разблокирован',
		'user_restored': 'Аккаунт восстановлен',
		'support_replied': 'Ответ в поддержке',
		'support_resolved': 'Обращение закрыто',
		'conversation_replied': 'Ответ от Fermachi',
		'banner_created': 'Баннер добавлен',
		'banner_updated': 'Баннер изменён',
		'banner_deleted': 'Баннер удалён',
		'legal_updated': 'Документ обновлён',
		'settings_contact_updated': 'Контакты обновлены',
		'user_owner_approved': 'Владелец трактора подтверждён',
		'user_owner_rejected': 'Владелец трактора отклонён',
		'user_operator_approved': 'Оператор подтверждён',
		'user_operator_rejected': 'Оператор отклонён',
		'tractor_service_updated': 'Изменена цена работы',
		'settings_tractor_updated': 'Изменена цена топлива',
		'user_document_viewed': 'Просмотрен документ',
		'user_updated': 'Пользователь изменён',
		'equipment_approved': 'Трактор одобрен',
		'equipment_rejected': 'Трактор отклонён',
		'equipment_updated': 'Трактор изменён',
		'booking_status_changed': 'Статус заказа изменён',
		'payment_received': 'Оплата получена',
	};
	@override Map<String, String> get field => {
		'title': 'название',
		'description': 'описание',
		'location': 'место',
		'starts_at': 'открытие',
		'ends_at': 'закрытие',
		'lot_interval_seconds': 'интервал',
		'inspection_note': 'осмотр',
		'photo_url': 'фото',
		'photos': 'фото',
		'price': 'цена',
		'lot_grade': 'состояние',
		'is_active': 'видимость',
		'image_url': 'изображение',
		'link_url': 'ссылка',
		'sort_order': 'порядок',
		'show_title': 'подпись',
		'phone': 'телефон',
		'email': 'почта',
		'whatsapp': 'WhatsApp',
		'address': 'адрес',
		'socials': 'соцсети',
		'bank_name': 'банк',
		'bank_iban': 'IBAN',
		'bank_recipient': 'получатель',
		'bank_voen': 'VÖEN',
	};
	@override late final _Translations$admin$history$ru history = _Translations$admin$history$ru._(_root);
	@override late final _Translations$admin$activity$ru activity = _Translations$admin$activity$ru._(_root);
	@override late final _Translations$admin$lookup$ru lookup = _Translations$admin$lookup$ru._(_root);
	@override late final _Translations$admin$user$ru user = _Translations$admin$user$ru._(_root);
	@override late final _Translations$admin$booking$ru booking = _Translations$admin$booking$ru._(_root);
	@override String get approveNext => 'Одобрить и далее';
	@override String get rejectNext => 'Отклонить и далее';
	@override String position({required Object n, required Object total}) => '${n} / ${total}';
	@override String submitted({required Object ago}) => 'отправлено ${ago}';
	@override String get searchListings => 'Название или продавец';
	@override late final _Translations$admin$supportFilter$ru supportFilter = _Translations$admin$supportFilter$ru._(_root);
	@override String get searchSupport => 'Имя, телефон или почта';
	@override List<String> get quickReplies => [
		'Здравствуйте! Чем могу помочь?',
		'Спасибо, мы проверяем.',
		'Пришлите, пожалуйста, код заказа.',
		'Подождите немного, скоро ответим.',
		'Вопрос решён. Есть ещё вопросы?',
	];
	@override late final _Translations$admin$more$ru more = _Translations$admin$more$ru._(_root);
	@override late final _Translations$admin$contact$ru contact = _Translations$admin$contact$ru._(_root);
}

// Path: support
class _Translations$support$ru extends Translations$support$az {
	_Translations$support$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Поддержка';
	@override String get inputPlaceholder => 'Напишите сообщение…';
	@override String get emptyHint => 'Задайте вопрос, и наша команда ответит.';
	@override String get faqTab => 'Вопросы';
	@override String get chatTab => 'Живой чат';
	@override String get contactTitle => 'Связаться с нами';
	@override String get askUs => 'Не нашли ответ? Напишите нам';
	@override String get askUsHint => 'Наша команда отвечает в живом чате';
	@override String get rateTitle => 'Эта сессия поддержки закрыта';
	@override String get rateSubtitle => 'Оцените сессию и при желании оставьте отзыв.';
	@override String get rateFeedbackPlaceholder => 'Ваш отзыв (необязательно)';
	@override String get rateSubmit => 'Отправить';
	@override String get rateLater => 'Позже';
	@override String get rateThanks => 'Спасибо! Ваша оценка учтена.';
	@override String get resolvedBanner => 'Эта сессия поддержки закрыта.';
	@override String get faq1q => 'Как оформить заказ?';
	@override String get faq1a => 'Нажмите \'+\' на главной и выберите \'Оформить заказ\'. Выберите объявление, укажите хозяйство и время, подтвердите. Три шага.';
	@override String get faq2q => 'Как работает оплата?';
	@override String get faq2a => 'После согласования цены оплата списывается, но хранится в защите. Продавец получает её только когда обе стороны подтвердят работу. Если работа сорвалась, деньги возвращаются.';
	@override String get faq3q => 'Какая комиссия?';
	@override String get faq3a => 'Покупатель не платит комиссию. С продавца удерживается 20% с завершённой продажи. Регистрация, объявления, заявки и переписка бесплатны.';
	@override String get faq4q => 'Как разместить объявление?';
	@override String get faq4a => 'Через кнопку \'+\' выберите \'Разместить объявление\'. Укажите тип, добавьте фото и название, задайте цену, подтвердите. Публикуется после проверки.';
	@override String get faq5q => 'Что такое открытая заявка?';
	@override String get faq5a => 'Если не хотите выбирать объявление, опишите работу: что, где, когда. Поставщики с подходящей техникой получат уведомление и пришлют предложения.';
	@override String get faq6q => 'Кто определяет цену?';
	@override String get faq6a => 'Вы сами, вместе. Продавец предлагает, вы принимаете или называете свою. Работа не начнётся, пока не договоритесь.';
}

// Path: common
class _Translations$common$ru extends Translations$common$az {
	_Translations$common$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get all => 'Все';
	@override String get tryAgain => 'Повторить';
	@override String get somethingWentWrong => 'Что-то пошло не так';
	@override String get cancel => 'Отмена';
	@override String get delete => 'Удалить';
	@override String get save => 'Сохранить';
	@override String get seeAll => 'Смотреть все';
	@override String get back => 'Назад';
	@override String get kContinue => 'Продолжить';
	@override String get optional => '(необязательно)';
	@override String get required => 'Обязательно';
	@override String get error => 'Ошибка';
	@override String get failed => 'Не удалось';
	@override String get notFound => 'Не найдено';
	@override String get km => 'км';
	@override String get ha => 'га';
	@override String get location => 'Местоположение';
	@override String get ok => 'ОК';
	@override String get share => 'Поделиться';
	@override String get showPassword => 'Показать пароль';
	@override String get hidePassword => 'Скрыть пароль';
	@override String get close => 'Закрыть';
	@override String get remove => 'Убрать';
	@override String stars({required Object n}) => 'Оценка: ${n}';
	@override String get networkError => 'Нет соединения. Проверьте интернет и повторите.';
	@override String get serverError => 'Что-то пошло не так. Попробуйте чуть позже.';
}

// Path: brand
class _Translations$brand$ru extends Translations$brand$az {
	_Translations$brand$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get tagline => 'Аграрный маркетплейс';
}

// Path: legal
class _Translations$legal$ru extends Translations$legal$az {
	_Translations$legal$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get privacy => 'Политика конфиденциальности';
	@override String get terms => 'Условия использования';
	@override String get agreePrefix => 'Продолжая, вы соглашаетесь с';
	@override String get agreeAnd => 'и';
	@override String get agreeSuffix => '.';
	@override String get acceptPrefix => 'Я принимаю';
	@override String get acceptSuffix => '.';
	@override String get mustAccept => 'Примите условия, чтобы продолжить.';
}

// Path: map
class _Translations$map$ru extends Translations$map$az {
	_Translations$map$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get finish => 'Готово';
	@override String get clear => 'Очистить';
	@override String get undo => 'Отменить';
	@override String get tapToDraw => 'Нажимайте, чтобы добавить углы поля';
	@override String get tapToDrop => 'Нажмите на карту, чтобы выбрать место';
	@override String get search => 'Поиск места…';
	@override String get drawYourFarm => 'Обведите ваше поле';
	@override String get drawHint => 'Нажимайте на углы поля, чтобы обвести границу. Площадь считается автоматически.';
	@override String get pickLocation => 'Выберите место';
	@override String get pickLocationHint => 'Нажмите на карту, чтобы указать место заявки.';
	@override String get boundary => 'Граница';
	@override String get locationSelected => 'Место выбрано';
	@override String get noBoundary => 'Граница не обведена';
	@override String get zoomIn => 'Приблизить';
	@override String get zoomOut => 'Отдалить';
}

// Path: auth
class _Translations$auth$ru extends Translations$auth$az {
	_Translations$auth$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get intro => 'Фермеры вызывают трактор, владельцы тракторов находят работу.';
	@override String get signIn => 'Войти';
	@override String get password => 'Пароль';
	@override String get enterCredentials => 'Введите номер и пароль.';
	@override String get couldNotSignIn => 'Не удалось войти. Проверьте подключение.';
	@override String get newHere => 'Впервые здесь?';
	@override String get createAccount => 'Создать аккаунт';
	@override String get forgotPassword => 'Забыли пароль?';
	@override String get demoAccounts => 'Демо-аккаунты – пароль «password»';
	@override String get apiHint => 'API: задайте EXPO_PUBLIC_API_BASE_URL для вашего устройства.';
	@override String get roleMember => 'Участник';
	@override String get roleSeller => 'Участник · продавец';
	@override String get roleBuyer => 'Участник · покупатель';
	@override String get countryLabel => 'Страна';
	@override String get sectorsTitle => 'Что вы выращиваете?';
	@override String get sectorsHint => 'Выберите всё подходящее';
	@override String get roleTitle => 'Кто вы?';
	@override String get roleHint => 'Выберите один или несколько';
	@override String get roleFarmer => 'Фермер';
	@override String get roleFarmerDesc => 'Работаю на земле, выращиваю урожай';
	@override String get roleSupplier => 'Поставщик';
	@override String get roleSupplierDesc => 'Продаю продукцию, удобрения или товары';
	@override String get rolePickOne => 'Выберите хотя бы одно';
	@override String get sellerTitle => 'Данные продавца';
	@override String get sellerHint => 'Чтобы покупатели знали вас';
	@override String get businessName => 'Имя / название компании';
	@override String get voen => 'VÖEN';
	@override String get voenHint => '10 цифр. Нужен до начала продаж, сейчас можно оставить пустым.';
	@override String get voenNeededToSell => 'Для продажи товаров нужен VÖEN.';
	@override String get productTypes => 'Что вы продаёте?';
	@override String get locationTitle => 'Где ваша ферма?';
	@override String get locationHint => 'Мы вас нашли. Двигайте метку при необходимости.';
	@override String get locating => 'Определяем местоположение…';
	@override String farmNameAuto({required Object name}) => 'Ферма ${name}';
	@override String get roleOperator => 'Вожу трактор';
	@override String get roleAdmin => 'Админ';
	@override String get createYourAccount => 'Создайте аккаунт';
	@override String get registerIntro => 'Один аккаунт, чтобы заказать трактор или найти работу для своего.';
	@override String get fullName => 'Имя и фамилия';
	@override String get firstName => 'Имя';
	@override String get lastName => 'Фамилия';
	@override String get firstNamePlaceholder => 'Айсель';
	@override String get lastNamePlaceholder => 'Мамедова';
	@override String get nameHint => 'Как в удостоверении личности.';
	@override String get phone => 'Телефон';
	@override String get phoneHint => 'Мы отправим код подтверждения на ваш номер.';
	@override String get phoneCountry => 'Выберите страну';
	@override String get phoneSearch => 'Поиск страны…';
	@override String get photoTitle => 'Фото профиля';
	@override String get photoHint => 'Необязательно. Так вас узнают.';
	@override String get confirmPassword => 'Подтвердите пароль';
	@override String get minPassword => 'Не менее 8 символов';
	@override String get passwordsDontMatch => 'Пароли не совпадают';
	@override String get couldNotRegister => 'Не удалось зарегистрироваться.';
	@override String get alreadyHaveAccount => 'Уже есть аккаунт?';
	@override String get otpTitle => 'Подтвердите номер';
	@override String otpSentTo({required Object phone}) => 'Мы отправили код на ${phone}.';
	@override String get otpConfirm => 'Подтвердить';
	@override String get otpResend => 'Отправить код снова';
	@override String otpResendIn({required Object seconds}) => 'Новый код через ${seconds} с';
	@override String get otpInvalid => 'Неверный код.';
	@override String get otpWrongNumber => 'Изменить номер';
	@override String get resetTitle => 'Сброс пароля';
	@override String get resetIntro => 'Введите номер, мы отправим код.';
	@override String get resetNewPassword => 'Новый пароль';
	@override String get resetSubmit => 'Обновить пароль';
	@override String get resetDone => 'Пароль обновлён. Теперь можно войти.';
	@override String get emailOptional => 'Эл. почта (необязательно)';
	@override String get emailOptionalHint => 'Для уведомлений. Не обязательно.';
	@override String get roleOwner => 'У меня есть трактор';
	@override String get roleOwnerDesc => 'Работаю на своём тракторе или с водителем';
	@override String get roleOperatorDesc => 'Своего трактора нет, вожу чужие';
}

// Path: tabs
class _Translations$tabs$ru extends Translations$tabs$az {
	_Translations$tabs$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get home => 'Главная';
	@override String get discover => 'Рынок';
	@override String get jobs => 'Мои дела';
	@override String get orders => 'Мои заказы';
	@override String get listings => 'Мои объявления';
	@override String get messages => 'Сообщения';
	@override String get profile => 'Профиль';
	@override String get farms => 'Мои хозяйства';
	@override String get create => 'Создать';
}

// Path: home
class _Translations$home$ru extends Translations$home$az {
	_Translations$home$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get subtitle => 'Ваш аграрный маркетплейс.';
	@override String get goodMorning => 'Доброе утро';
	@override String get goodAfternoon => 'Добрый день';
	@override String get goodEvening => 'Добрый вечер';
	@override String get there => 'друг';
	@override String get services => 'Услуги';
	@override String get rentMachinery => 'Аренда техники';
	@override String get fieldServices => 'Полевые услуги';
	@override String get buySupplies => 'Товары и продукция';
	@override String get sellAndEarn => 'Продавай и зарабатывай';
	@override String get activeOrders => 'Активные заказы';
	@override String get ordersHint => 'Посмотрите работу в процессе';
	@override String get noActiveOrders => 'Пока нет активных заказов';
	@override String get placeAnOrder => 'Оформить заказ';
	@override String get postRequest => 'Отправить заявку';
	@override String get postListing => 'Разместить объявление';
	@override String get nearbyRequests => 'Заявки рядом';
	@override String get nearbyRequestsHint => 'Смотрите открытые заявки рядом и берите работу';
	@override String get heroTitle => 'Поле готово. Зовите трактор.';
	@override String get newListings => 'Новые объявления';
	@override String get tileRequest => 'Запрос';
	@override String get seasonTitle => 'Сезонные работы';
	@override String get yourOrder => 'Ваш заказ';
	@override String avgPerHa({required Object price}) => 'в среднем ${price} ₼/га';
	@override String allN({required Object n}) => 'Все (${n})';
	@override String offersIn({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Пришло ${n} предложение. Выберите.',
		few: 'Пришло ${n} предложения. Выберите.',
		many: 'Пришло ${n} предложений. Выберите.',
		other: 'Пришло ${n} предложения. Выберите.',
	);
}

// Path: discover
class _Translations$discover$ru extends Translations$discover$az {
	_Translations$discover$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get locationUnavailable => 'Не удалось определить место. Проверьте доступ к геолокации.';
	@override String get searchPlaceholder => 'Поиск техники, услуг и товаров';
	@override String get equipment => 'Техника';
	@override String get services => 'Услуги';
	@override String get supplies => 'Товары';
	@override String get allCategories => 'Все категории';
	@override String wholeCategory({required Object name}) => 'Все: ${name}';
	@override String get nothingFound => 'Ничего не найдено';
	@override String get tryDifferentSearch => 'Попробуйте другую категорию или запрос.';
	@override String get nearMe => 'Рядом';
	@override String get locating => 'Определяем…';
	@override String get nearMeFailed => 'Не удалось определить место. Разрешите геолокацию в настройках.';
}

// Path: bookings
class _Translations$bookings$ru extends Translations$bookings$az {
	_Translations$bookings$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get active => 'Активные';
	@override String get completed => 'Завершённые';
	@override String get cancelled => 'Отменённые';
	@override String get buying => 'Покупаю';
	@override String get selling => 'Продаю';
	@override String get nothingHereYet => 'Пока ничего нет';
	@override String get ordersWillAppear => 'Ваши заказы и бронирования появятся здесь.';
	@override String get noneForFilter => 'Нет заказов по этому фильтру';
}

// Path: listing
class _Translations$listing$ru extends Translations$listing$az {
	_Translations$listing$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get orderThis => 'Заказать';
	@override String get requestThis => 'Запросить';
	@override String get adminBrowseOnly => 'Как администратор вы можете просматривать, но не заказывать.';
	@override String get price => 'Цена';
	@override String get details => 'Детали';
	@override String get type => 'Тип';
	@override String get category => 'Категория';
	@override String get available => 'Доступно';
	@override String get serviceRadius => 'Радиус обслуживания';
	@override String get city => 'Место';
	@override String get distance => 'Расстояние';
	@override String get specs => 'Характеристики';
	@override String get about => 'Описание';
	@override String get pendingReviewNote => 'Объявление на проверке и не видно публично до одобрения.';
	@override String get rejectedTitle => 'Объявление отклонено';
	@override String get rejectedNoReason => 'Причина не указана.';
	@override String get provider => 'Поставщик';
	@override String get priceOnRequest => 'Цена по запросу';
	@override String get kmAway => 'км';
	@override String get typeRental => 'Аренда';
	@override String get typeService => 'Услуга';
	@override String get typeGoods => 'Товары';
	@override String get similar => 'Похожие объявления';
}

// Path: myListings
class _Translations$myListings$ru extends Translations$myListings$az {
	_Translations$myListings$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get noListingsYet => 'Объявлений пока нет';
	@override String get listSomething => 'Разместите технику, услугу или товары, чтобы другие могли найти и заказать их.';
	@override String get status => 'Статус';
	@override String get pricing => 'Цены';
	@override String get deleteListing => 'Удалить объявление';
	@override String get editListing => 'Редактировать объявление';
	@override String get deleteListingConfirm => 'Объявление будет удалено с маркетплейса. Продолжить?';
	@override String get couldNotDelete => 'Не удалось удалить';
}

// Path: premium
class _Translations$premium$ru extends Translations$premium$az {
	_Translations$premium$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get badge => 'Премиум';
	@override String get make => 'Сделать премиум';
	@override String get extend => 'Продлить премиум';
	@override String get subtitle => 'Показывайте объявление вверху';
	@override String get priceMonthly => '5 ₼ / мес';
	@override String activeUntil({required Object date}) => 'Премиум активен до ${date}';
	@override String get confirmTitle => 'Сделать объявление премиум';
	@override String get confirmBody => '5 ₼ за 30 дней. Объявление будет вверху раздела поиска.';
	@override String get confirm => 'Оплатить и продвинуть';
	@override String get success => 'Объявление теперь премиум';
	@override String get failed => 'Не удалось выполнить';
}

// Path: attribute
class _Translations$attribute$ru extends Translations$attribute$az {
	_Translations$attribute$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get brand => 'Бренд';
	@override String get pack_size => 'Фасовка';
	@override String get production_country => 'Страна происхождения';
	@override String get production_year => 'Год выпуска';
	@override String get horsepower => 'Мощность';
	@override String get make => 'Марка';
	@override String get model => 'Модель';
	@override String get year => 'Год';
	@override String get engine_type => 'Двигатель';
	@override String get mileage => 'Пробег';
	@override String get kNew => 'Новый';
	@override String get variety => 'Сорт';
	@override String get grade => 'Класс';
	@override String get mkt_code => 'Код MKT';
	@override String get barcode => 'Штрихкод';
}

// Path: external
class _Translations$external$ru extends Translations$external$az {
	_Translations$external$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get showContact => 'Показать контакты';
	@override String get contactHint => 'Свяжитесь с продавцом напрямую.';
	@override String get noContact => 'Контактов этого продавца нет.';
	@override String get somethingWrong => 'Что-то пошло не так. Попробуйте снова.';
}

// Path: listingStatus
class _Translations$listingStatus$ru extends Translations$listingStatus$az {
	_Translations$listingStatus$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get available => 'Доступно';
	@override String get busy => 'Занято';
	@override String get maintenance => 'На обслуживании';
	@override String get inactive => 'Неактивно';
	@override String get out_of_stock => 'Нет в наличии';
}

// Path: newListing
class _Translations$newListing$ru extends Translations$newListing$az {
	_Translations$newListing$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get rentalLabel => 'Техника';
	@override String get rentalHint => 'Сдать технику в аренду';
	@override String get serviceLabel => 'Услуга';
	@override String get serviceHint => 'Предложить полевые работы';
	@override String get goodsLabel => 'Товары';
	@override String get goodsHint => 'Продать семена, корма…';
	@override String get whatAreYouListing => 'Что вы размещаете?';
	@override String get category => 'Категория';
	@override String get pickCategory => 'Выберите категорию';
	@override String get categorySearch => 'Поиск категории…';
	@override String categoryAll({required Object name}) => 'Все: ${name}';
	@override String get categoryNoMatch => 'Категория не найдена.';
	@override String get details => 'Детали';
	@override String get title => 'Заголовок';
	@override String get titlePlaceholderGoods => 'напр. Семена пшеницы (50 кг)';
	@override String get titlePlaceholderEquip => 'напр. John Deere 6155M';
	@override String get photo => 'Фото';
	@override String get photos => 'Фото';
	@override String get submittedTitle => 'Отправлено на проверку';
	@override String get submittedBody => 'Объявление опубликуется после одобрения администратором.';
	@override String get description => 'Описание';
	@override String get descriptionPlaceholder => 'Дополнительно…';
	@override String get priceAzn => 'Цена (AZN)';
	@override String get price => 'Цена';
	@override String get pricePlaceholder => 'напр. 40';
	@override String get unit => 'Единица';
	@override String get stock => 'Запас';
	@override String get quantityAvailable => 'Доступное количество';
	@override String get unitPlaceholder => 'кг, мешок, шт…';
	@override String get unitOther => 'Другое';
	@override String get specs => 'Характеристики';
	@override String get make => 'Марка';
	@override String get model => 'Модель';
	@override String get horsepower => 'Мощность (л.с.)';
	@override String get baseLocation => 'Базовое местоположение';
	@override String get cityLabel => 'Город / район';
	@override String get goodsCityLabel => 'Где находится';
	@override String get cityPick => 'Выберите город';
	@override String get citySearch => 'Поиск города или района';
	@override String get cityUseMine => 'Моё местоположение';
	@override String get cityLocating => 'Определяем...';
	@override String get cityNoFix => 'Не удалось определить место. Выберите из списка.';
	@override String get cityNone => 'Ничего не найдено';
	@override String get cityExact => 'Точное место';
	@override String get coordinates => 'Координаты';
	@override String get createListing => 'Создать объявление';
	@override String get saveChanges => 'Сохранить изменения';
	@override String get editNavTitle => 'Редактировать объявление';
	@override String get updatedTitle => 'Объявление обновлено';
	@override String get updatedBody => 'Изменения отправлены на повторную проверку.';
}

// Path: imagePicker
class _Translations$imagePicker$ru extends Translations$imagePicker$az {
	_Translations$imagePicker$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get addPhoto => 'Добавить фото';
	@override String get optionalHint => 'Необязательно, но объявления с фото привлекают больше внимания';
	@override String maxReached({required Object count}) => 'До ${count} фото';
	@override String photosHint({required Object count}) => 'Добавьте до ${count} фото; первое становится обложкой.';
	@override String get cover => 'Обложка';
	@override String get chooseFromLibrary => 'Выбрать из галереи';
	@override String get takePhoto => 'Сделать фото';
	@override String get cropTitle => 'Настройте фото';
	@override String get cropHint => 'Перетащите и увеличьте, чтобы вписать в круг.';
	@override String get replace => 'Заменить';
	@override String get remove => 'Удалить';
	@override String get removePhoto => 'Удалить фото?';
	@override String get uploadFailed => 'Не удалось загрузить';
	@override String get permissionNeeded => 'Требуется разрешение';
	@override String get libraryPermission => 'Разрешите доступ к галерее, чтобы выбрать изображение.';
	@override String get cameraPermission => 'Разрешите доступ к камере, чтобы сделать фото.';
}

// Path: video
class _Translations$video$ru extends Translations$video$az {
	_Translations$video$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get sectionTitle => 'Видео';
	@override String get add => 'Добавить видео';
	@override String get uploading => 'Загрузка...';
	@override String get attached => 'Видео добавлено';
	@override String get remove => 'Удалить';
	@override String get uploadFailed => 'Не удалось загрузить видео';
	@override String get hint => 'Короткое видео товара, до 50 МБ.';
}

// Path: book
class _Translations$book$ru extends Translations$book$az {
	_Translations$book$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get whatDoYouNeed => 'Что вам нужно?';
	@override String get noListingsAvailable => 'Сейчас нет доступных объявлений.';
	@override String get quantity => 'Количество';
	@override String get quantityPlaceholder => 'напр. 10';
	@override String get available => 'доступно';
	@override String get whichFarm => 'Какое хозяйство?';
	@override String get locationSet => 'Местоположение задано';
	@override String get noFarmsYet => 'У вас пока нет хозяйств. Добавьте, чтобы запросить это.';
	@override String get addAFarm => 'Добавить хозяйство';
	@override String get when => 'Когда?';
	@override String get date => 'Дата';
	@override String get time => 'Время';
	@override String get today => 'Сегодня';
	@override String get done => 'Готово';
	@override String get estimatedSize => 'Примерная площадь (гектары)';
	@override String get estimatedSizePlaceholder => 'напр. 12';
	@override String get estimatedSizeHint => 'Используется для оценки. Цена согласовывается до начала работы.';
	@override String get farmSizePrefilled => 'Заполнено по площади вашего хозяйства – измените при необходимости.';
	@override String get notesForProvider => 'Заметки для поставщика';
	@override String get notesPlaceholder => 'Что им нужно знать…';
	@override String get estimatedTotal => 'Примерный итог';
	@override String get placeOrder => 'Оформить заказ';
	@override String get sendRequest => 'Отправить заявку';
	@override String get ordering => 'Заказ';
	@override String get requesting => 'Запрос';
	@override String get couldNotPlaceOrder => 'Не удалось оформить заказ.';
	@override String get pickListingFirst => 'Сначала выберите объявление.';
	@override String get enterQuantity => 'Укажите количество.';
	@override String get addFarmFirst => 'Сначала добавьте хозяйство, затем вернитесь к бронированию.';
	@override String get tomorrow => 'Завтра';
	@override String inDays({required Object n}) => 'Через ${n} дн.';
	@override String get nextWeek => 'На следующей неделе';
	@override String get modeBookListing => 'Заказать объявление';
	@override String get adminBrowseOnly => 'Как администратор вы можете просматривать, но не заказывать.';
	@override String get modePostRequest => 'Оставить заявку';
	@override String get stepDetails => 'Детали';
	@override String get stepConfirm => 'Проверьте и подтвердите';
	@override String get whereAndWhen => 'Где и когда?';
	@override String get farm => 'Хозяйство';
	@override String get postRequest => 'Оставить заявку';
	@override String get postRequestHint => 'Выберите категорию и разместите заявку, чтобы поставщики могли откликнуться.';
	@override String get chooseCategory => 'Выберите категорию';
	@override String get pickCategoryFirst => 'Сначала выберите категорию.';
	@override String get locationLabel => 'Местоположение';
	@override String get useMyFarm => 'Мои хозяйства';
	@override String get dropPin => 'На карте';
	@override String get pickLocationFirst => 'Сначала выберите место.';
	@override String get requestPosted => 'Заявка размещена';
	@override String get couldNotPostRequest => 'Не удалось разместить заявку.';
	@override String get estHours => 'Примерно часов';
	@override String get enterHours => 'Укажите часы (1–240).';
}

// Path: requests
class _Translations$requests$ru extends Translations$requests$az {
	_Translations$requests$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Заявки рядом';
	@override String get subtitle => 'Открытые заявки рядом с вами. Возьмите одну и согласуйте цену с заказчиком.';
	@override String get nearbyRequests => 'Заявки рядом';
	@override String get allRequests => 'Все заявки';
	@override String get allRequestsHint => 'Все открытые заявки, сначала новые.';
	@override String get nearMe => 'Рядом';
	@override String get radius => 'Радиус';
	@override String get noRequests => 'Нет открытых заявок';
	@override String get noRequestsHint => 'Поблизости нет открытых заявок. Загляните позже.';
	@override String get claim => 'Принять';
	@override String get claimed => 'Принято';
	@override String get couldNotClaim => 'Не удалось принять заявку.';
	@override String get needHomeLocation => 'Укажите домашнее местоположение, чтобы видеть заявки рядом.';
	@override String get open => 'Заявки рядом';
}

// Path: booking
class _Translations$booking$ru extends Translations$booking$az {
	_Translations$booking$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get couldNotLoad => 'Не удалось загрузить бронирование.';
	@override String get cancelOrder => 'Отменить заказ';
	@override String get cancelRequest => 'Отменить заявку';
	@override String get payNow => 'Оплатить';
	@override String get payIntoEscrow => 'Оплатить безопасно';
	@override String get inEscrow => 'На удержании';
	@override String get released => 'Выплачено';
	@override String get markDone => 'Работа выполнена';
	@override String get confirmDone => 'Подтвердить работу';
	@override String get confirmDoneCta => 'Подтвердить работу';
	@override String get confirmDoneBody => 'Подтверди, если работа сделана. Деньги будут выплачены.';
	@override String get confirmDonePrompt => 'Работа выполнена? Подтвердите, чтобы выплатить.';
	@override String get awaitingCustomerConfirm => 'Ожидается подтверждение клиента. После него оплата поступит вам.';
	@override String get nextWaitingAccept => 'Ждём, пока продавец примет заказ.';
	@override String get nextAgreePrice => 'Согласуйте цену, чтобы продолжить.';
	@override String get nextFund => 'Ваш ход: оплатите';
	@override String get nextConfirm => 'Ваш ход: подтвердите работу';
	@override String get nextWaitingWork => 'Деньги в сохранности. Работа выполняется.';
	@override String get nextReviewRequest => 'Просмотрите заказ, затем примите его или предложите цену.';
	@override String get nextWaitingPayment => 'Ждём оплату фермера.';
	@override String get nextWaitingCustomerConfirm => 'Ждём подтверждения фермера.';
	@override String get nextDoWork => 'Сделай работу и нажми «Работа выполнена».';
	@override String get couldNotConfirm => 'Не удалось подтвердить';
	@override String get escrowNote => 'Ваш платёж надёжно удерживается и переводится исполнителю только после того, как обе стороны подтвердят выполнение.';
	@override String get escrowHeldTitle => 'Платёж удержан';
	@override String get escrowHeldBody => 'Деньги удерживаются в эскроу. Подтвердите выполнение, чтобы перевести их исполнителю.';
	@override String get leaveReview => 'Оставить отзыв';
	@override String get accept => 'Принять';
	@override String get decline => 'Отклонить';
	@override String get startJob => 'Начать работу';
	@override String get markFulfilled => 'Отметить выполненным';
	@override String get completeAndInvoice => 'Завершить и выставить счёт';
	@override String get couldNotStart => 'Не удалось начать';
	@override String get orderDetails => 'Детали заказа';
	@override String get jobDetails => 'Детали работы';
	@override String get category => 'Категория';
	@override String get quantity => 'Количество';
	@override String get unitPrice => 'Цена за единицу';
	@override String get farm => 'Хозяйство';
	@override String get address => 'Адрес';
	@override String get scheduled => 'Запланировано';
	@override String get estSize => 'Примерн. площадь';
	@override String get actualSize => 'Фактическая площадь';
	@override String get notes => 'Заметки';
	@override String get completionNotes => 'Заметки о завершении';
	@override String get reason => 'Причина';
	@override String get finalPrice => 'Итоговая цена';
	@override String get quotedPrice => 'Предложенная цена';
	@override String get listing => 'Объявление';
	@override String get provider => 'Поставщик';
	@override String get customer => 'Покупатель';
	@override String get message => 'Сообщение';
	@override String get timeline => 'Хронология';
	@override String get requested => 'Запрошено';
	@override String get started => 'Начато';
	@override String get completed => 'Завершено';
	@override String get cancelledAt => 'Отменено';
	@override String get order => 'Заказ';
	@override String get booking => 'Бронирование';
	@override String get acceptOrder => 'Принять заказ';
	@override String get acceptRequest => 'Принять заявку';
	@override String get setQuoteHint => 'Примите по текущей цене или укажите свою. Другая цена требует согласия покупателя.';
	@override String get quotedPriceAzn => 'Предложенная цена (AZN)';
	@override String get couldNotAccept => 'Не удалось принять';
	@override String get fulfillOrder => 'Выполнить заказ';
	@override String get finalPriceAzn => 'Итоговая цена (AZN)';
	@override String get finalPricePlaceholder => 'напр. 480';
	@override String get quantitySupplied => 'Поставленное количество';
	@override String get priceAgreement => 'Согласование цены';
	@override String get agreedPrice => 'Согласованная цена';
	@override String get priceAgreedOn => 'Цена согласована';
	@override String get yourProposal => 'Ваше предложение';
	@override String get theirProposal => 'Предложение другой стороны';
	@override String get waitingForTheirAgreement => 'Ожидается согласие другой стороны.';
	@override String get agreeToPrice => 'Согласиться с ценой';
	@override String get counterOffer => 'Встречное предложение';
	@override String get proposePrice => 'Предложить цену';
	@override String get proposePriceTitle => 'Предложение цены';
	@override String get proposePriceHint => 'Укажите вашу цену за эту работу. После согласия другой стороны цена фиксируется.';
	@override String get priceAzn => 'Цена (AZN)';
	@override String get noPriceYet => 'Цена ещё не согласована';
	@override String get negotiationExplainer => 'Обе стороны должны согласовать цену до начала работы. Если договориться не удалось, заказчик может отменить заказ не позднее чем за 6 часов до начала.';
	@override String get couldNotPropose => 'Не удалось отправить предложение';
	@override String get couldNotAgree => 'Не удалось согласиться';
	@override String get priceLockedHint => 'Цена согласована заранее – счёт будет на эту сумму.';
	@override String get farmSize => 'Площадь хозяйства';
	@override String get cancelDeadline => 'Отмена возможна до';
	@override String get cancelTooLate => 'До начала работы меньше 6 часов – отменить уже нельзя.';
	@override String get discussInChat => 'Обсудить в чате';
	@override String get paid => 'Оплачено';
	@override String get reviewed => 'Отзыв оставлен';
	@override String get withdraw => 'Отказаться от заказа';
	@override String get withdrawHint => 'Можно отказаться до начала работы. Открытая заявка снова станет доступна другим поставщикам.';
	@override String get couldNotWithdraw => 'Не удалось отказаться';
	@override String get proposedNewTime => 'Предложенное новое время';
	@override String get changeTimeToo => 'Изменить и время';
	@override String get startWindowHint => 'Начать работу можно ближе к назначенному времени (максимум за 2 часа).';
	@override String get expired => 'Срок истёк';
	@override String get expiredHint => 'Заявка не была принята до назначенного времени. Вы можете разместить новую.';
	@override String get delivery => 'Доставка';
	@override String get deliveryPickup => 'Заберу сам';
	@override String get deliverySeller => 'Доставит продавец';
	@override String get deliveryPlatform => 'Доставит Fermachi';
	@override String get comingSoon => 'Скоро';
	@override String get deliveryFee => 'Стоимость доставки';
	@override String get deliveryFeeAzn => 'Стоимость доставки (AZN)';
	@override String get deliveryFreePickup => 'Самовывоз бесплатно';
	@override String get totalDue => 'Итого к оплате';
	@override String get lateCancelWarning => 'Период бесплатной отмены прошёл – будет удержан сбор за отмену в размере 15% от согласованной цены.';
	@override String get freeCancelUntil => 'Бесплатная отмена до';
	@override String get cancellationFee => 'Сбор за отмену';
	@override String get payCancellationFee => 'Оплатить сбор за отмену';
	@override String get commission => 'Комиссия платформы';
	@override String get youReceive => 'Вы получите';
	@override String commissionNote({required Object rate}) => 'После комиссии Fermachi ${rate}%';
	@override String serviceFee({required Object rate}) => 'Сервисный сбор (${rate}%)';
	@override String get actualHectares => 'Фактические гектары';
	@override String get markCompleted => 'Отметить завершённым';
	@override String get couldNotComplete => 'Не удалось завершить';
	@override String get leaveReviewTitle => 'Оставить отзыв';
	@override String get comment => 'Комментарий';
	@override String get commentPlaceholder => 'Как всё прошло?';
	@override String get submitReview => 'Отправить отзыв';
	@override String get couldNotSubmitReview => 'Не удалось отправить отзыв';
	@override String get pay => 'Оплатить';
	@override String get choosePaymentMethod => 'Выберите способ оплаты.';
	@override String get paymentComplete => 'Оплата завершена';
	@override String get paymentRecorded => 'Спасибо! Ваш платёж записан.';
	@override String get paymentFailed => 'Платёж не прошёл';
	@override String get completingPayment => 'Завершение оплаты';
	@override String get completePaymentInBrowser => 'Завершите оплату в браузере и вернитесь сюда.';
	@override String get iPaidCheckStatus => 'Я оплатил, проверить статус';
	@override String get paymentDeclined => 'Платёж отклонён. Попробуйте ещё раз.';
	@override String get paymentStillProcessing => 'Платёж ещё обрабатывается. Проверьте позже.';
	@override String get methodCash => 'Наличные';
	@override String get methodCard => 'Карта';
	@override String get methodMobile => 'Моб. платёж';
	@override String get methodBank => 'Банк';
	@override String get declineRequest => 'Отклонить заявку';
	@override String get cancel => 'Отмена';
	@override String get declineReasonHint => 'Сообщите покупателю причину отказа.';
	@override String get cancelHint => 'Бронирование будет освобождено. Вы сможете заказать позже.';
	@override String get reasonOptional => 'Причина (необязательно)';
	@override String get reasonPlaceholder => 'Причина…';
	@override String get actionFailed => 'Действие не выполнено';
	@override String get waitingForProvider => 'Ожидание поставщика';
	@override String get accepted => 'Принято';
	@override String get scheduledStatus => 'Запланировано';
	@override String get inProgress => 'В работе';
	@override String get fulfilled => 'Выполнено';
	@override String get completedStatus => 'Завершено';
	@override String get cancelledStatus => 'Отменено';
	@override String get declined => 'Отклонено';
}

// Path: farms
class _Translations$farms$ru extends Translations$farms$az {
	_Translations$farms$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get noFarmsYet => 'Хозяйств пока нет';
	@override String get addPlots => 'Добавьте свои участки, чтобы запрашивать для них услуги.';
	@override String get addAFarm => 'Добавить хозяйство';
	@override String get farmName => 'Название хозяйства';
	@override String get farmNamePlaceholder => 'напр. участок Şirvan';
	@override String get stepLocationTitle => 'Название и место';
	@override String get stepDetailsTitle => 'Детали';
	@override String get region => 'Регион';
	@override String get coordinates => 'Координаты';
	@override String get sizeHectares => 'Площадь (гектары)';
	@override String get sizePlaceholder => 'напр. 24';
	@override String get enterSize => 'Укажите площадь в гектарах';
	@override String get primaryCrop => 'Основная культура';
	@override String get cropPlaceholder => 'пшеница, хлопок, виноград…';
	@override String get soilType => 'Тип почвы';
	@override String get soilTypePlaceholder => 'глинистая, песчаная…';
	@override String get notes => 'Заметки';
	@override String get notesPlaceholder => 'Заметки об этом хозяйстве…';
	@override String get saveFarm => 'Сохранить хозяйство';
	@override String get saveChanges => 'Сохранить изменения';
	@override String get editFarm => 'Редактировать хозяйство';
	@override String get deleteFarm => 'Удалить хозяйство';
	@override String get deleteFarmConfirm => 'Удалить это хозяйство? Это действие необратимо.';
	@override String get couldNotDelete => 'Не удалось удалить';
	@override String get boundary => 'Граница участка';
	@override String get boundaryHint => 'Обведите участок на карте. Центр и площадь определяются автоматически.';
	@override String get pointHint => 'Нажмите на карту, чтобы указать расположение хозяйства.';
	@override String get drawFieldBoundary => 'Обвести границу поля';
	@override String get pickLocationFirst => 'Сначала выберите место на карте.';
	@override String get locationUnavailable => 'Местоположение недоступно. Нажмите на карту, чтобы указать его.';
	@override String get drawnArea => 'Обведённая площадь';
	@override String get drawBoundaryFirst => 'Сначала обведите границу участка или укажите площадь.';
}

// Path: messages
class _Translations$messages$ru extends Translations$messages$az {
	_Translations$messages$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get noConversations => 'Нет переписок';
	@override String get chatsOpenUp => 'Чаты открываются после принятия бронирования.';
	@override String get conversation => 'Переписка';
	@override String get messagePlaceholder => 'Сообщение…';
	@override String get today => 'Сегодня';
	@override String get yesterday => 'Вчера';
	@override String get viewBooking => 'Открыть заказ';
	@override String mine({required Object text}) => 'Вы: ${text}';
	@override String get photo => 'Фото';
}

// Path: profile
class _Translations$profile$ru extends Translations$profile$az {
	_Translations$profile$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get notifications => 'Уведомления';
	@override String get myListings => 'Мои предложения';
	@override String get myFarms => 'Мои хозяйства';
	@override String get openWebDashboard => 'Открыть веб-панель';
	@override String get contact => 'Контакты';
	@override String get contactSaved => 'Сохранено.';
	@override String get connection => 'Подключение';
	@override String get apiEndpoint => 'Адрес API';
	@override String get language => 'Язык';
	@override String get signOut => 'Выйти';
	@override String get signOutConfirm => 'Вы уверены, что хотите выйти?';
	@override String get version => 'Fermachi · v1.0.0';
	@override String get billing => 'Платежи';
	@override String get billingEmpty => 'Пока нет платежей.';
	@override String get dangerZone => 'Опасная зона';
	@override String get deleteAccount => 'Удалить аккаунт';
	@override String get deleteAccountConfirm => 'Ваш аккаунт будет закрыт, а личные данные обезличены. Это необратимо. Продолжить?';
	@override String get deleteAccountFailed => 'Не удалось удалить аккаунт.';
	@override String get chargeBooking => 'Оплата заказа';
	@override String get chargePremium => 'Премиум объявления';
	@override String get chargeAi => 'Подписка FermachiAI';
	@override String get chargeCancel => 'Плата за отмену';
	@override String get chargeOther => 'Платёж';
	@override String get account => 'Учётная запись';
	@override String get name => 'Полное имя';
	@override String get namePlaceholder => 'Ваше имя';
	@override String get nameRequired => 'Укажите имя.';
	@override String get region => 'Регион';
	@override String get regionPlaceholder => 'Город / район';
	@override String get country => 'Страна';
	@override String get memberSince => 'С нами с';
	@override String get roleMember => 'Участник';
	@override String get roleOperator => 'Оператор';
	@override String get roleAdmin => 'Админ';
	@override String get appearance => 'Оформление';
	@override String get themeSystem => 'Системная';
	@override String get themeLight => 'Светлая';
	@override String get themeDark => 'Тёмная';
	@override String get settings => 'Настройки';
}

// Path: notifications
class _Translations$notifications$ru extends Translations$notifications$az {
	_Translations$notifications$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Уведомления';
	@override String get markAllRead => 'Отметить все';
	@override String get noNotifications => 'Нет уведомлений';
	@override String get allCaughtUp => 'Всё прочитано.';
	@override String bookingRef({required Object ref}) => 'Бронирование ${ref}';
	@override String get typeOpenRequestTitle => 'Новая заявка рядом';
	@override String typeOpenRequestBody({required Object category}) => 'Новая заявка рядом: ${category}. Посмотрите и возьмите работу.';
	@override String get typeRequestClaimedTitle => 'Вашу заявку приняли';
	@override String typeRequestClaimedBody({required Object ref}) => 'Поставщик взял вашу заявку ${ref}. Согласуйте цену.';
	@override String get typeBookingRequestedTitle => 'Новый запрос на заказ';
	@override String typeBookingRequestedBody({required Object ref}) => '${ref} – у вас новый запрос на заказ.';
	@override String get typeBookingAcceptedTitle => 'Ваш заказ принят';
	@override String typeBookingAcceptedBody({required Object ref}) => '${ref} принят.';
	@override String get typePriceProposedTitle => 'Новое предложение цены';
	@override String typePriceProposedBody({required Object ref, required Object price, required Object currency}) => 'Предложение по ${ref}: ${price} ${currency}. Согласитесь или предложите свою.';
	@override String get typePriceAgreedTitle => 'Цена согласована';
	@override String typePriceAgreedBody({required Object ref, required Object price, required Object currency}) => 'Цена по ${ref}: ${price} ${currency}.';
	@override String get typeBookingCancelledTitle => 'Заказ отменён';
	@override String typeBookingCancelledBody({required Object ref}) => '${ref} отменён заказчиком.';
	@override String get typeBookingCompletedTitle => 'Работа завершена';
	@override String typeBookingCompletedBody({required Object ref, required Object price, required Object currency}) => '${ref} завершён. К оплате: ${price} ${currency}.';
	@override String get typeBookingWithdrawnTitle => 'Поставщик отказался';
	@override String typeBookingWithdrawnBody({required Object ref}) => 'Поставщик отказался от ${ref}.';
	@override String get typeBookingExpiredTitle => 'Срок заявки истёк';
	@override String typeBookingExpiredBody({required Object ref}) => '${ref} не был принят вовремя и истёк.';
	@override String get typeListingSubmittedTitle => 'Объявление на проверке';
	@override String typeListingSubmittedBody({required Object title}) => '"${title}" ожидает проверки.';
	@override String get typeListingApprovedTitle => 'Объявление одобрено';
	@override String typeListingApprovedBody({required Object title}) => '"${title}" теперь опубликовано.';
	@override String get typeListingRejectedTitle => 'Объявление отклонено';
	@override String typeListingRejectedBody({required Object title}) => '"${title}" отклонено. Измените и отправьте снова.';
}

// Path: nav
class _Translations$nav$ru extends Translations$nav$az {
	_Translations$nav$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get listing => 'Объявление';
	@override String get booking => 'Бронирование';
	@override String get placeAnOrder => 'Оформить заказ';
	@override String get addFarm => 'Добавить хозяйство';
	@override String get editFarm => 'Редактировать хозяйство';
	@override String get newListing => 'Новое объявление';
	@override String get conversation => 'Переписка';
	@override String get notifications => 'Уведомления';
	@override String get requests => 'Заявки рядом';
	@override String get ai => 'FermachiAI';
	@override String get aiChat => 'FermachiAI';
}

// Path: ai
class _Translations$ai$ru extends Translations$ai$az {
	_Translations$ai$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'FermachiAI';
	@override String get subtitle => 'AI-помощник для вашего хозяйства';
	@override String get open => 'Открыть FermachiAI';
	@override String get newChat => 'Новый чат';
	@override String get noChats => 'Пока нет чатов';
	@override String get noChatsHint => 'Начните новый чат, чтобы задать вопросы о хозяйстве.';
	@override String get untitled => 'Новый чат';
	@override String get usage => 'Использование';
	@override String messageCount({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count,
		one: '${count} сообщение',
		few: '${count} сообщения',
		many: '${count} сообщений',
		other: '${count} сообщения',
	);
	@override String get placeholder => 'Спросите FermachiAI…';
	@override String get send => 'Отправить';
	@override String get attachImage => 'Прикрепить фото';
	@override String get thinking => 'Думает…';
	@override String get delete => 'Удалить чат';
	@override String get deleteConfirm => 'Удалить этот чат?';
	@override String get sendFailed => 'Не удалось получить ответ. Попробуйте ещё раз.';
	@override String get retry => 'Повторить';
	@override String get disclaimer => 'FermachiAI может ошибаться. Проверяйте важные детали.';
	@override String greeting({required Object name}) => 'Здравствуйте, ${name}';
	@override String get greetingAnon => 'Здравствуйте!';
	@override String get welcomeHint => 'Что вы хотите узнать о своём хозяйстве?';
	@override String get topicFertilizer => 'Удобрения';
	@override String get topicDisease => 'Болезни';
	@override String get topicIrrigation => 'Полив';
	@override String get topicPlanting => 'Сроки посева';
	@override String get topicToday => 'Сегодня';
	@override String get exampleFertilizer => 'Совет по удобрению пшеницы';
	@override String get exampleDisease => 'Как распознать болезни листьев у томатов?';
	@override String get exampleIrrigation => 'Составь график полива для моего хозяйства';
	@override String get examplePlanting => 'Что выгодно сажать в этом сезоне?';
	@override String weatherPrompt({required Object advice}) => 'Прогноз погоды: «${advice}» Что мне делать в хозяйстве при такой погоде?';
	@override String get historyToday => 'Сегодня';
	@override String get historyYesterday => 'Вчера';
	@override String get historyWeek => 'На этой неделе';
	@override String get historyEarlier => 'Ранее';
}

// Path: equipment
class _Translations$equipment$ru extends Translations$equipment$az {
	_Translations$equipment$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get navTitle => 'Техника';
	@override String get navNew => 'Добавить технику';
	@override String get navEdit => 'Редактировать технику';
	@override String get myEquipment => 'Моя техника';
	@override String get title => 'Моя техника';
	@override String get subtitle => 'Зарегистрируйте технику, чтобы брать заказы';
	@override String get add => 'Добавить технику';
	@override String get addFirst => 'Добавить первую технику';
	@override String get empty => 'Техники пока нет';
	@override String get emptyHint => 'Добавьте трактор, дрон или другую технику – только владельцы подходящей техники могут взять такой заказ.';
	@override String get typeLabel => 'Тип техники';
	@override String get pickType => 'Выберите тип';
	@override String get typeStepTitle => 'Что за техника?';
	@override String get detailsStepTitle => 'Данные техники';
	@override String get typeOther => 'Другое';
	@override String get otherTypeLabel => 'Название типа';
	@override String get otherTypePlaceholder => 'напр. Плуг, Грузовик';
	@override String get nameLabel => 'Название / Модель';
	@override String get namePlaceholder => 'напр. MTZ Belarus 1221.3';
	@override String get nameRequired => 'Укажите название';
	@override String get serialLabel => 'Серийный номер';
	@override String get serialPlaceholder => 'напр. MTZ-1221-0007';
	@override String get functionsLabel => 'Функции';
	@override String get functionsHint => 'Работы, которые может выполнять эта техника';
	@override String functionsCount({required Object count}) => '${count} функц.';
	@override String get trackingLabel => 'GPS-отслеживание';
	@override String get trackingComingSoon => 'Скоро';
	@override String get trackingNote => 'Живое GPS-отслеживание в разработке. Пока местоположение задаётся вручную.';
	@override String get notesLabel => 'Заметки';
	@override String get notesPlaceholder => 'Необязательные заметки';
	@override String get save => 'Сохранить';
	@override String get remove => 'Удалить технику';
	@override String get deleteConfirm => 'Удалить эту технику?';
	@override String get saveFailed => 'Не удалось сохранить технику';
	@override String requiresType({required Object type}) => 'Только владельцы «${type}» могут взять этот заказ';
	@override String addToClaim({required Object type}) => 'Добавить «${type}»';
	@override String get edit => 'Редактировать';
	@override String get texpasport => 'Техпаспорт';
	@override String get texpasportRequired => 'Добавьте техпаспорт трактора.';
	@override String get addTexpasport => 'Добавить техпаспорт';
	@override String get statusPending => 'Проверяется';
	@override String get statusRejected => 'Отклонён';
	@override String get statusApproved => 'Одобрен';
	@override String get checking => 'Проверяем трактор. Сообщим, когда одобрим.';
	@override String get texpasportFront => 'Техпаспорт, лицевая сторона';
	@override String get texpasportBack => 'Техпаспорт, оборотная сторона';
	@override String get bothSides => 'Добавьте фото обеих сторон.';
	@override String get texpasportBackRequired => 'Добавьте фото оборотной стороны техпаспорта.';
	@override String get front => 'Лицевая';
	@override String get back => 'Оборотная';
}

// Path: weather
class _Translations$weather$ru extends Translations$weather$az {
	_Translations$weather$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Погода';
	@override String forFarm({required Object name}) => 'Для «${name}»';
	@override String get nearYou => 'Ваш район';
	@override String feelsLike({required Object t}) => 'Ощущается как ${t}°';
	@override String wind({required Object kmh}) => 'Ветер ${kmh} км/ч';
	@override String humidity({required Object pct}) => 'Влажность ${pct}%';
	@override String rainChance({required Object pct}) => 'Вероятность дождя ${pct}%';
	@override String nightLow({required Object t}) => 'Ночью ${t}°';
	@override String get outlook => 'Ближайшие дни';
	@override String get today => 'Сегодня';
	@override String get tomorrow => 'Завтра';
	@override String get noLocation => 'Добавьте хозяйство, и мы покажем прогноз.';
	@override String get askTitle => 'Погода';
	@override String get askBlurb => 'Хозяйства пока нет. Использовать местоположение устройства?';
	@override String get askAction => 'Определить местоположение';
	@override String get askDenied => 'Доступ к местоположению не разрешён. Можно добавить хозяйство.';
	@override String get unavailable => 'Прогноз сейчас недоступен.';
	@override String get attribution => 'Источник: OpenWeather';
	@override String get conditionClear => 'Ясно';
	@override String get conditionPartlyCloudy => 'Малооблачно';
	@override String get conditionCloudy => 'Облачно';
	@override String get conditionRain => 'Дождь';
	@override String get conditionStorm => 'Гроза';
	@override String get conditionSnow => 'Снег';
	@override String get conditionFog => 'Туман';
}

// Path: auction
class _Translations$auction$ru extends Translations$auction$az {
	_Translations$auction$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Аукцион';
	@override String get subtitle => 'Лоты техники, урожая и скота';
	@override String get sales => 'Аукционы';
	@override String get saleTitle => 'Аукцион';
	@override String get upcomingSale => 'Ближайший аукцион';
	@override String get salesEmpty => 'Запланированных аукционов нет.';
	@override String get saleStartsIn => 'До аукциона';
	@override String get saleEndsIn => 'До закрытия';
	@override String saleLots({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} лот',
		few: '${n} лота',
		many: '${n} лотов',
		other: '${n} лота',
	);
	@override String get saleLocation => 'Место';
	@override String get saleInspection => 'Осмотр';
	@override String get saleCatalogue => 'Каталог';
	@override String get saleClosed => 'Аукцион завершён';
	@override String get saleOpen => 'Аукцион идёт';
	@override String get viewSale => 'Смотреть аукцион';
	@override String get viewLots => 'Смотреть лоты';
	@override String lotNumber({required Object n}) => 'Лот ${n}';
	@override String get inSale => 'В аукционе';
	@override String get closesInOrder => 'Лоты закрываются по очереди, с интервалом в несколько минут.';
	@override String get buyNow => 'Купить сразу';
	@override String get buyNowPrice => 'Цена «купить сразу»';
	@override String get buyNowHint => 'Заберите сегодня, не дожидаясь аукциона. Предложение снимается после первой ставки.';
	@override String buyNowConfirm({required Object price}) => 'Купить лот за ${price}? Заказ будет создан сразу.';
	@override String get bought => 'Куплен сразу';
	@override String get grade => 'Состояние лота';
	@override String get gradeReparable => 'На ходу / восстановимый';
	@override String get gradeParts => 'На запчасти';
	@override String get gradeScrap => 'Металлолом';
	@override String get gradeReparableHint => 'Работает или заработает после небольшого ремонта.';
	@override String get gradePartsHint => 'Не работает, донор для разбора.';
	@override String get gradeScrapHint => 'Восстановлению не подлежит, продаётся по весу.';
	@override String get machine => 'Данные техники';
	@override String get make => 'Марка';
	@override String get model => 'Модель';
	@override String get year => 'Год выпуска';
	@override String get hours => 'Моточасы';
	@override String get serialNumber => 'Серийный номер';
	@override String get maintenance => 'История обслуживания';
	@override String get condition => 'Состояние основных узлов';
	@override String get conditionHint => 'Лот прошёл независимый осмотр.';
	@override String get componentEngine => 'Двигатель';
	@override String get componentTransmission => 'Трансмиссия';
	@override String get componentHydraulics => 'Гидравлика';
	@override String get componentUndercarriage => 'Ходовая часть';
	@override String get componentCabElectrics => 'Кабина и электрика';
	@override String get componentTyres => 'Шины';
	@override String get ratingWorks => 'Работает';
	@override String get ratingRepair => 'Требует ремонта';
	@override String get ratingBroken => 'Не работает';
	@override String get ratingUnknown => 'Не проверялось';
	@override String get simaTitle => 'Подтверждение через SIMA';
	@override String get simaWhy => 'Подтвердите личность через SIMA, чтобы делать ставки. Для регистрации и просмотра это не нужно.';
	@override String get simaStart => 'Подтвердить через SIMA';
	@override String get simaWaiting => 'Подтвердите в приложении SIMA';
	@override String simaCode({required Object code}) => 'Код подтверждения: ${code}';
	@override String get simaConfirm => 'Я подтвердил';
	@override String get simaDone => 'Личность подтверждена';
	@override String get simaFailed => 'Подтверждение не прошло. Попробуйте ещё раз.';
	@override String get simaVerified => 'Подтверждён через SIMA';
	@override String get couldNotBuy => 'Покупка не прошла';
	@override String get mine => 'Мои аукционы';
	@override String get lot => 'Лот';
	@override String get tabLive => 'Идут';
	@override String get tabScheduled => 'Начнутся';
	@override String get tabEnded => 'Завершённые';
	@override String get sortEnding => 'Скоро завершатся';
	@override String get sortNewest => 'Новые';
	@override String get sortPriceAsc => 'Сначала дешёвые';
	@override String get sortPriceDesc => 'Сначала дорогие';
	@override String get searchPlaceholder => 'Поиск лотов';
	@override String get nothingFound => 'Лоты не найдены';
	@override String get tryDifferent => 'Попробуйте другую категорию или запрос.';
	@override String get currentBid => 'Текущая ставка';
	@override String get startingPrice => 'Начальная цена';
	@override String get noBidsYet => 'Ставок пока нет';
	@override String bids({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} ставка',
		few: '${n} ставки',
		many: '${n} ставок',
		other: '${n} ставки',
	);
	@override String bidders({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} участник',
		few: '${n} участника',
		many: '${n} участников',
		other: '${n} участника',
	);
	@override String get endsIn => 'Завершится через';
	@override String get startsIn => 'Начнётся через';
	@override String get ended => 'Завершён';
	@override String get extended => 'Время продлено';
	@override String get dayShort => 'д';
	@override String get hourShort => 'ч';
	@override String get minuteShort => 'м';
	@override String get reserveMet => 'Резервная цена достигнута';
	@override String get reserveNotMet => 'Резервная цена не достигнута';
	@override String get reservePrice => 'Резервная цена';
	@override String get placeBid => 'Сделать ставку';
	@override String get yourMax => 'Ваш максимум (₼)';
	@override String get yourMaxHint => 'Система ставит только минимум, нужный для лидерства.';
	@override String minNext({required Object price}) => 'Минимум: ${price}';
	@override String get youLead => 'Вы лидируете';
	@override String get outbid => 'Вашу ставку перебили';
	@override String get tieLost => 'Такая же сумма поставлена раньше';
	@override String get raised => 'Ваш максимум повышен';
	@override String yourMaxIs({required Object price}) => 'Ваш максимум: ${price}';
	@override String get bidsFinal => 'Ставки окончательны и не отзываются.';
	@override String bidderAlias({required Object n}) => 'Участник ${n}';
	@override String get you => 'Вы';
	@override String get auto => 'авто';
	@override String get history => 'История ставок';
	@override String get noHistory => 'Ставок пока нет.';
	@override String get showAll => 'Показать все';
	@override String get watch => 'Следить';
	@override String get watching => 'Отслеживается';
	@override String get adminBrowseOnly => 'Администратор может смотреть, но не делать ставки.';
	@override String get sellerCannotBid => 'Нельзя делать ставки на собственный лот.';
	@override String get seller => 'Продавец';
	@override String get hammer => 'Итоговая цена';
	@override String liveCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} активный лот',
		few: '${n} активных лота',
		many: '${n} активных лотов',
		other: '${n} активного лота',
	);
	@override String get browse => 'Смотреть аукционы';
	@override String get won => 'Вы выиграли аукцион';
	@override String get lost => 'Лот продан другому участнику';
	@override String get soldTitle => 'Лот продан';
	@override String payBy({required Object date}) => 'Оплатить до: ${date}';
	@override String get goToOrder => 'Перейти к оплате';
	@override String get orderFromAuction => 'Аукционный заказ';
	@override String get paymentDue => 'Срок оплаты';
	@override String get sellerDecision => 'Принять высшую ставку?';
	@override String decisionUntil({required Object date}) => 'Решение до: ${date}';
	@override String get acceptTopBid => 'Принять ставку';
	@override String get acceptConfirm => 'Принять высшую ставку? Будет создан заказ.';
	@override String get declineTopBid => 'Отклонить';
	@override String get declineConfirm => 'Отклонить ставку? Лот останется непроданным.';
	@override String get cancel => 'Отменить аукцион';
	@override String get cancelConfirm => 'Отменить этот аукцион?';
	@override String get relist => 'Выставить снова';
	@override String attempts({required Object used, required Object allowed}) => 'Попытка ${used} из ${allowed}';
	@override String attemptsLeft({required Object n}) => 'Осталось попыток: ${n}';
	@override String get attemptsNone => 'Попытки закончились';
	@override String get relistConfirm => 'Выставить лот на аукцион снова?';
	@override String get couldNotBid => 'Ставка не принята';
	@override String get statusDraft => 'Ждёт проверки';
	@override String get statusScheduled => 'Запланирован';
	@override String get statusLive => 'Идёт';
	@override String get statusSold => 'Продан';
	@override String get statusReserveNotMet => 'Резерв не достигнут';
	@override String get statusUnsold => 'Не продан';
	@override String get statusCancelled => 'Отменён';
	@override String get statusUnpaid => 'Не оплачен';
	@override String get mineSelling => 'Продаю';
	@override String get mineBidding => 'Участвую';
	@override String get mineWatching => 'Слежу';
	@override String get mineEmpty => 'Здесь пока нет лотов.';
	@override String get saleMode => 'Способ продажи';
	@override String get saleFixed => 'Фиксированная цена';
	@override String get saleAuction => 'Аукцион';
	@override String get saleAuctionHint => 'Покупатели делают ставки, побеждает наибольшая.';
	@override String get formStartingPrice => 'Начальная цена (₼)';
	@override String get formReservePrice => 'Резервная цена (₼)';
	@override String get formReserveHint => 'Скрытый минимум. Оставьте пустым, если резерва нет.';
	@override String get formDuration => 'Длительность';
	@override String formDays({required Object n}) => '${n} дн.';
	@override String get formCommission => 'Комиссия: 5% от цены продажи, с продавца.';
	@override String get formStartsAfterApproval => 'Аукцион начнётся после одобрения администратором.';
	@override String get formLocked => 'Объявление нельзя изменить, пока идёт аукцион.';
	@override String get lotQuantity => 'Размер лота';
	@override String get sellByAuction => 'Продать на аукционе';
	@override String get formScheduledStart => 'Время начала';
	@override String get formAfterApproval => 'После одобрения';
	@override String get formPickTime => 'Выбрать время';
	@override String get formOwnTiming => 'Отдельно';
}

// Path: priceUnitOption
class _Translations$priceUnitOption$ru extends Translations$priceUnitOption$az {
	_Translations$priceUnitOption$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get per_hour => 'За час';
	@override String get per_day => 'За день';
	@override String get per_hectare => 'За гектар';
	@override String get per_trip => 'За рейс';
	@override String get per_item => 'За штуку';
	@override String get per_kg => 'За кг';
}

// Path: card
class _Translations$card$ru extends Translations$card$az {
	_Translations$card$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get order => 'Заказ';
}

// Path: news
class _Translations$news$ru extends Translations$news$az {
	_Translations$news$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Аграрные новости';
	@override String get subtitle => 'Новости сельского хозяйства';
	@override String get empty => 'Новостей пока нет.';
	@override String get notFound => 'Новость не найдена.';
	@override String get source => 'Источник';
	@override String get more => 'Другие новости';
}

// Path: accountTypes
class _Translations$accountTypes$ru extends Translations$accountTypes$az {
	_Translations$accountTypes$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Типы аккаунта';
	@override String get hint => 'Можно выбрать несколько.';
	@override String get statusNone => 'Нужны документы';
	@override String get statusPending => 'На проверке';
	@override String get statusApproved => 'Подтверждён';
	@override String get statusRejected => 'Отклонён';
	@override String get complete => 'Заполнить';
	@override String get edit => 'Изменить';
	@override String reason({required Object reason}) => 'Причина: ${reason}';
	@override String get atLeastOne => 'Выберите хотя бы один тип аккаунта.';
	@override String get drivesSelf => 'Сам вожу';
}

// Path: ownerSetup
class _Translations$ownerSetup$ru extends Translations$ownerSetup$az {
	_Translations$ownerSetup$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Завершите профиль';
	@override String get intro => 'Проверим, и вы увидите работы рядом.';
	@override String get businessName => 'Название компании';
	@override String get businessNamePlaceholder => 'Например, Агро Парк ООО';
	@override String get voen => 'VÖEN (ИНН)';
	@override String get submit => 'Отправить на проверку';
	@override String get sent => 'Отправлено. На проверке.';
	@override String get addTractor => 'Добавить трактор';
	@override String get myTractors => 'Мои тракторы';
	@override String get kindLabel => 'Кем вы работаете?';
	@override String get kindCompany => 'Компания';
	@override String get kindPerson => 'Частное лицо';
	@override String get fin => 'ФИН';
	@override String get finHint => '7 символов в удостоверении личности';
	@override String get idPhoto => 'Фото удостоверения личности';
	@override String get drivesSelf => 'Сам вожу трактор';
	@override String get drivesSelfHint => 'Выключите, если работу делает ваш водитель.';
	@override String get licencePhoto => 'Фото тракторного удостоверения';
	@override String get addPhoto => 'Добавить фото';
	@override String get changePhoto => 'Сменить фото';
	@override String get privacy => 'Документы видит только команда Fermachi.';
	@override String get needId => 'Добавьте фото удостоверения личности.';
	@override String get needLicence => 'Добавьте фото водительского удостоверения.';
	@override String get sentTitle => 'Отправлено';
	@override String get sentBody => 'Проверяем и сообщим. Пока добавьте свой трактор.';
	@override String get later => 'Позже';
}

// Path: operatorSetup
class _Translations$operatorSetup$ru extends Translations$operatorSetup$az {
	_Translations$operatorSetup$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Профиль оператора';
	@override String get intro => 'После проверки владельцы смогут приглашать вас на работы.';
	@override String get machines => 'Какую технику водите?';
	@override String get experience => 'Опыт (лет)';
	@override String get licenceNumber => 'Серия и номер тракторного удостоверения';
	@override String get licenceNumberHint => 'Выдаёт Министерство сельского хозяйства, напр. SV 123456';
	@override String get licencePhoto => 'Фото тракторного удостоверения';
	@override String get addPhoto => 'Добавить фото';
	@override String get changePhoto => 'Сменить фото';
	@override String get radius => 'Как далеко готовы ездить (км)';
	@override String get available => 'Принимаю работу';
	@override String get minRate => 'Минимальная оплата (₼/га)';
	@override String get bio => 'О себе';
	@override String get save => 'Сохранить и отправить';
	@override String get saved => 'Сохранено';
	@override String get needPhoto => 'Добавьте фото удостоверения.';
	@override String get needLicenceNumber => 'Укажите серию и номер удостоверения.';
	@override String get needMachine => 'Выберите хотя бы один вид техники.';
	@override String get later => 'Позже';
}

// Path: tractorForm
class _Translations$tractorForm$ru extends Translations$tractorForm$az {
	_Translations$tractorForm$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get details => 'Данные трактора';
	@override String get make => 'Марка';
	@override String get model => 'Модель';
	@override String get year => 'Год выпуска';
	@override String get horsepower => 'Лошадиные силы';
	@override String get plate => 'Госномер';
	@override String get base => 'База';
	@override String get baseHint => 'Откуда трактор выезжает на работу.';
	@override String get radius => 'Радиус работы (км)';
	@override String get works => 'Работы и цены';
	@override String get worksHint => 'Выберите работы и укажите цену.';
	@override String get pricePerHa => '₼/га';
	@override String get haPerDay => 'га/день';
	@override String reference({required Object price}) => 'Обычно ${price} ₼/га';
	@override String worksCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} работа',
		few: '${n} работы',
		many: '${n} работ',
		other: '${n} работы',
	);
}

// Path: tractorJob
class _Translations$tractorJob$ru extends Translations$tractorJob$az {
	_Translations$tractorJob$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get orderTitle => 'Заказать трактор';
	@override String get orderShort => 'Заказ трактора';
	@override String get stepWork => 'Какая работа?';
	@override String referencePrice({required Object price}) => 'Обычно ${price} ₼/га';
	@override String get farm => 'Хозяйство';
	@override String get pickOnMap => 'Выберите место на карте';
	@override String get orPickOnMap => 'или выберите место на карте';
	@override String get hectares => 'Площадь (га)';
	@override String get hectaresHint => 'Взята из хозяйства, можно изменить.';
	@override String get window => 'Период';
	@override String get windowHint => 'Работа должна быть выполнена в этот период. До 60 дней.';
	@override String get pickDates => 'Выбрать даты';
	@override String get priceRange => 'Цена за гектар (₼)';
	@override String get priceMin => 'От';
	@override String get priceMax => 'До';
	@override String get priceHint => 'Заполнено по обычной цене.';
	@override String get notes => 'Комментарий';
	@override String get notesPlaceholder => 'Почва, подъезд или что-то ещё важное';
	@override String get submit => 'Отправить заказ';
	@override String get posted => 'Заказ отправлен. Предложения придут.';
	@override String get needFarmOrPin => 'Выберите хозяйство или место на карте.';
	@override String get needHectares => 'Укажите площадь.';
	@override String get needWindow => 'Выберите период.';
	@override String get notOpen => 'Заказ трактора скоро откроется.';
	@override Map<String, String> get stage => {
		'open': 'Ищем трактор',
		'needs_operator': 'Выбор тракториста',
		'awaiting_funding': 'Ожидает оплаты',
		'ready': 'Готово',
		'in_progress': 'Идёт работа',
		'awaiting_confirmation': 'Ожидает подтверждения',
		'completed': 'Завершено',
		'cancelled': 'Отменено',
		'awaiting_bank': 'Перевод проверяется',
	};
	@override String get offers => 'Предложения';
	@override String get noOffers => 'Предложений пока нет. Мы сообщили владельцам рядом.';
	@override String get sortPrice => 'Цена';
	@override String get sortDate => 'Раньше';
	@override String get sortRating => 'Рейтинг';
	@override String get outsideRange => 'Вне диапазона';
	@override String get total => 'Итого';
	@override String perHa({required Object price}) => '${price} ₼/га';
	@override String get accept => 'Принять';
	@override String get acceptTitle => 'Принять это предложение?';
	@override String get acceptBody => 'Остальные предложения будут отклонены.';
	@override String get area => 'Площадь';
	@override String get agreed => 'Согласованная цена';
	@override String get workDays => 'Дни работы';
	@override String get tractor => 'Трактор';
	@override String get owner => 'Владелец трактора';
	@override String get farmer => 'Фермер';
	@override String get proposeDates => 'Изменить даты';
	@override String proposedDates({required Object dates}) => 'Предложены новые даты: ${dates}';
	@override String get agreeDates => 'Согласен';
	@override String get waitingDates => 'Ждём ответа';
	@override String fundingDue({required Object date}) => 'Оплатить до: ${date}';
	@override String get nearbyTitle => 'Работы';
	@override String get nearbyEmpty => 'Открытых работ пока нет.';
	@override String get notApprovedOwner => 'Работы появятся после подтверждения аккаунта.';
	@override String get allServices => 'Все';
	@override String distance({required Object km}) => '${km} км';
	@override String farmerRange({required Object min, required Object max}) => 'Фермер: ${min}–${max} ₼/га';
	@override String myRate({required Object price}) => 'Ваша цена: ${price} ₼/га';
	@override String offersSoFar({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} предложение',
		few: '${n} предложения',
		many: '${n} предложений',
		other: '${n} предложения',
	);
	@override String get sendOffer => 'Отправить предложение';
	@override String get editOffer => 'Изменить предложение';
	@override String get withdrawOffer => 'Отозвать';
	@override String myOffer({required Object price}) => 'Твоё предложение: ${price} ₼/га';
	@override String get offerTractor => 'Трактор';
	@override String get tractorBusy => 'Занят';
	@override String get offerPrice => 'Цена (₼/га)';
	@override String get offerDates => 'Дни работы';
	@override String get selfOperated => 'Сам поведу';
	@override String get offerNote => 'Комментарий';
	@override String get offerSent => 'Предложение отправлено';
	@override String get noFreeTractor => 'На эти даты нет свободного трактора.';
	@override String get operator => 'Тракторист';
	@override String get findOperator => 'Выбрать тракториста';
	@override String get driveMyself => 'Поведу сам';
	@override String get operatorsEmpty => 'В эти дни рядом нет свободных операторов.';
	@override String get inviteTitle => 'Пригласить оператора';
	@override String get operatorPayPerHa => 'Оплата оператора (₼/га)';
	@override String suggestedPay({required Object price}) => 'Рекомендуем: ${price} ₼/га';
	@override String payTotal({required Object total}) => 'Итого ${total} ₼';
	@override String get sendInvite => 'Отправить приглашение';
	@override String get inviteSent => 'Приглашение отправлено';
	@override String invitedOperator({required Object name, required Object price}) => 'Приглашён: ${name}, ${price} ₼/га';
	@override String inviteExpires({required Object time}) => 'Ждём ответа до ${time}';
	@override String get cancelInvite => 'Отменить приглашение';
	@override String experienceYears({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Опыт ${n} год',
		few: 'Опыт ${n} года',
		many: 'Опыт ${n} лет',
		other: 'Опыт ${n} года',
	);
	@override String minRate({required Object price}) => 'От ${price} ₼/га';
	@override String get operatorPay => 'Оплата оператора';
	@override String get yourPay => 'Твоя оплата';
	@override String get withdrawOperator => 'Отказаться от работы';
	@override String get withdrawOperatorTitle => 'Отказаться от работы?';
	@override String get withdrawOperatorBody => 'Владелец трактора будет искать нового оператора.';
	@override String get invitesTitle => 'Приглашения';
	@override String get invitesEmpty => 'Приглашений пока нет.';
	@override String get notApprovedOperator => 'Приглашения придут после подтверждения аккаунта.';
	@override String get decline => 'Отказаться';
	@override String get inviteAccepted => 'Работа твоя';
	@override String get phoneAfterFunding => 'Телефон появится после оплаты.';
	@override String get call => 'Позвонить';
	@override Map<String, String> get inviteStatus => {
		'pending': 'Ждёт ответа',
		'accepted': 'Принято',
		'declined': 'Отклонено',
		'expired': 'Истекло',
		'cancelled': 'Отменено',
	};
	@override String get hintPickOffer => 'Твой ход: выбери предложение.';
	@override String get hintFindOperator => 'Твой ход: выбери тракториста.';
	@override String get hintWaitOperator => 'Владелец выбирает тракториста.';
	@override String get roleAll => 'Все';
	@override String get roleMine => 'Мои заказы';
	@override String get roleOwner => 'Работы техники';
	@override String get roleOperator => 'Работы оператора';
	@override String canStartOn({required Object date}) => 'Можно начать с ${date}';
	@override String get capHint => 'Больше оплаченной площади не начисляется.';
	@override String get worked => 'Выполнено';
	@override String get bill => 'Счёт';
	@override String get refundBack => 'Возвращается вам';
	@override String get refunded => 'Возвращено';
	@override String get settlement => 'Расчёт';
	@override String get ownerNet => 'Владельцу';
	@override String get commission => 'Комиссия Fermachi';
	@override String get confirmWork => 'Подтвердить работу';
	@override String reviewPerson({required Object name}) => 'Отзыв: ${name}';
	@override String get withdrawJob => 'Отказаться от работы';
	@override String get withdrawJobHint => 'Работа снова откроется для предложений. Если до начала меньше 7 дней, это засчитается как нарушение.';
	@override String get callFarmer => 'Позвонить фермеру';
	@override String busyDays({required Object dates}) => 'Занят: ${dates}';
	@override String payLow({required Object price}) => 'Обычно платят ${price} ₼/га. За меньшее могут отказаться.';
	@override String payBelowMin({required Object name, required Object price}) => '${name} просит не меньше ${price} ₼/га.';
	@override String get wizStep1 => 'Какая работа нужна?';
	@override String get wizStep1Sub => 'Цены средние по рынку, за гектар.';
	@override String get wizStep2 => 'Где и когда?';
	@override String get wizStep3 => 'Сколько за гектар?';
	@override String wideWindow({required Object range}) => '${range}. Широкое окно, больше предложений.';
	@override String get change => 'Изменить';
	@override String avgTag({required Object price}) => 'Средн. ${price}';
	@override String get estimate => 'Примерно';
	@override String get escrowNote => 'Вы платите до работы. Деньги хранятся, пока она не закончена.';
	@override String pickOne({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} предложение. Выберите.',
		few: '${n} предложения. Выберите.',
		many: '${n} предложений. Выберите.',
		other: '${n} предложения. Выберите.',
	);
	@override String get tagEarliest => 'раньше всех';
	@override String get tagCheapest => 'дешевле всех';
	@override String tagAbove({required Object price}) => 'на ${price} ₼ дороже';
	@override String agreeWith({required Object name}) => 'Договориться: ${name}';
	@override String haTimes({required Object ha, required Object price}) => '${ha} га × ${price} ₼';
	@override String startsOn({required Object date}) => 'Начало ${date}';
	@override String moneyHeld({required Object total}) => '${total} под защитой';
	@override String get moneyHeldHint => 'Выплачивается после вашего подтверждения.';
	@override String get tlOffer => 'Владелец принял';
	@override String get tlOperator => 'Тракторист назначен';
	@override String get tlPaid => 'Оплачено';
	@override String get tlStart => 'Начало работ';
	@override String get tlWorking => 'Работа идёт';
	@override String get tlConfirm => 'Фермер подтвердил';
	@override String get tlDone => 'Готово';
	@override String get ownerEyebrow => 'Владелец техники';
	@override String nearbySub({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} открытая работа',
		few: '${n} открытые работы',
		many: '${n} открытых работ',
		other: '${n} открытой работы',
	);
	@override String get newTag => 'Новое';
	@override String inRange({required Object price}) => 'Ваши ${price} ₼ в диапазоне';
	@override String overRange({required Object price, required Object diff}) => 'Ваши ${price} ₼, на ${diff} ₼ дороже';
	@override String get details => 'Подробнее';
	@override String invitedBy({required Object name}) => '${name} зовёт вас';
	@override String hoursLeft({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: 'Остался ${n} час',
		few: 'Осталось ${n} часа',
		many: 'Осталось ${n} часов',
		other: 'Осталось ${n} часа',
	);
	@override String get earnings => 'Ваш заработок';
	@override String get moneySafe => 'Деньги защищены';
	@override String get phonePrivate => 'Фермер увидит ваш номер после оплаты.';
	@override String get workLabel => 'Работа';
	@override String get whenLabel => 'Когда';
}

// Path: adminTractor
class _Translations$adminTractor$ru extends Translations$adminTractor$az {
	_Translations$adminTractor$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get approvalsTitle => 'Проверка аккаунтов';
	@override String get approvalsEmpty => 'Заявок нет';
	@override String get owner => 'Владелец трактора';
	@override String get operator => 'Оператор';
	@override String get company => 'Компания';
	@override String get voen => 'VÖEN';
	@override String get tractors => 'Тракторы';
	@override String get licence => 'Удостоверение';
	@override String get licenceNumber => 'Номер удостоверения';
	@override String get experience => 'Опыт';
	@override String years({required Object n}) => '${n} г.';
	@override String get machines => 'Водит';
	@override String get radius => 'Радиус';
	@override String get minRate => 'Мин. оплата';
	@override String get approve => 'Подтвердить';
	@override String get reject => 'Отклонить';
	@override String get rejectReason => 'Причина';
	@override String get rejectPlaceholder => 'Например, VÖEN не совпадает';
	@override String get strikes => 'Поздние отказы';
	@override String get tractorSide => 'Тракторная часть';
	@override String get waiting => 'Ожидает';
	@override String get kind => 'Тип';
	@override String get fin => 'ФИН';
	@override String get drivesSelf => 'Водит сам';
	@override String get yes => 'Да';
	@override String get no => 'Нет';
	@override String get idDocument => 'Удостоверение личности';
	@override String get licenceDocument => 'Тракторное удостоверение';
	@override String get approveBoth => 'Подтвердить оба';
	@override String get texpasport => 'Техпаспорт';
	@override String get noTexpasport => 'Нет техпаспорта';
	@override String get inactive => 'Неактивен';
	@override String get filterTractor => 'Трактор';
	@override String get editTractor => 'Изменить трактор';
	@override String get active => 'Активен';
	@override String get saved => 'Сохранено';
	@override String get noTractors => 'Нет тракторов';
	@override String get texpasportFront => 'Лицевая сторона';
	@override String get texpasportBack => 'Оборотная сторона';
	@override String get noTexpasportBack => 'Нет оборотной стороны';
}

// Path: planning
class _Translations$planning$ru extends Translations$planning$az {
	_Translations$planning$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Планирование';
	@override String get perHa => 'На гектар';
	@override String get price => 'Цена';
	@override String get fuel => 'Топливо';
	@override String get operator => 'Оператор';
	@override String get commission => 'Комиссия';
	@override String get net => 'Вам остаётся';
	@override String get fuelPrice => 'Цена топлива (₼/л)';
	@override String get usingReference => 'Своей цены нет, взята обычная.';
	@override String get demand => 'Спрос рядом, га';
	@override String get mine => 'Ваши работы';
	@override String get others => 'Взяли другие';
	@override String get open => 'Открытые заказы';
	@override String get lastYear => 'Прошлый год';
	@override String get forecast => 'Прогноз';
	@override String share({required Object pct}) => 'Если взять ${pct}% открытого спроса';
	@override String get forecastHa => 'Площадь за год';
	@override String get forecastNet => 'Доход за год';
	@override String get capacity => 'Загрузка тракторов';
	@override String perMonth({required Object ha}) => '${ha} га/мес';
	@override String get estimated => 'оценка';
	@override String get noTractors => 'Добавьте трактор для планирования.';
	@override String get noDemand => 'В этом году рядом нет спроса.';
	@override String get notApproved => 'Планирование откроется после подтверждения аккаунта.';
}

// Path: kiss
class _Translations$kiss$ru extends Translations$kiss$az {
	_Translations$kiss$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get orderCta => 'Вызвать трактор';
	@override String get heroSub => 'Владелец трактора рядом примет заказ и приедет.';
	@override String get yourJobs => 'Твои работы';
	@override String get jobsEmptyFarmer => 'Вызови трактор, и работа появится здесь.';
	@override String get jobsEmpty => 'Твои работы появятся здесь.';
	@override String get nearbyNone => 'Рядом пока нет работ';
	@override String get ownerHeroSub => 'Кто первым примет, тот и берёт работу.';
	@override String get addTractorTitle => 'Добавь свой трактор';
	@override String get addTractorBody => 'Добавь трактор, чтобы видеть работы рядом.';
	@override String get addTractor => 'Добавить трактор';
	@override String get checkingTitle => 'Проверяем твои документы';
	@override String get checkingBody => 'Обычно это занимает день. Мы сообщим.';
	@override String get rejectedTitle => 'Документы не приняты';
	@override String get resend => 'Отправить снова';
	@override String get finishTitle => 'Заверши профиль';
	@override String get finishBody => 'Отправь документы, чтобы начать.';
	@override String get finish => 'Завершить';
	@override String get driverHero => 'Води трактор и зарабатывай.';
	@override String get invites => 'Приглашения';
	@override String get noInvites => 'Пока нет приглашений';
	@override String get whatNeeded => 'Что нужно?';
	@override String get where => 'Где и сколько гектаров?';
	@override String get when => 'Когда?';
	@override String get thisWeek => 'На этой неделе';
	@override String get nextWeek => 'На следующей неделе';
	@override String get pickDates => 'Выбрать даты';
	@override String get rangeStart => 'Выберите первый день';
	@override String get rangeEnd => 'Выберите последний день';
	@override String rangeMax({required Object n}) => 'Не больше ${n} дней';
	@override String get choose => 'Выбрать';
	@override String get prevMonth => 'Предыдущий месяц';
	@override String get nextMonth => 'Следующий месяц';
	@override String usualPrice({required Object p, required Object total}) => 'Обычная цена: ${p} ₼/га · около ${total} ₼';
	@override String get priceInfo => 'Первый принявший владелец трактора работает по этой цене. Деньги хранятся, пока работа не закончена.';
	@override String get send => 'Отправить';
	@override String get change => 'Изменить';
	@override String get onMap => 'Выбрать на карте';
	@override String get newPlace => 'Новое место';
	@override String get drawField => 'Обвести поле (по желанию)';
	@override String get pinnedPlace => 'Место на карте';
	@override String get openInMaps => 'Открыть на карте';
	@override String get place => 'Место';
	@override String get yourTurn => 'Твой ход';
	@override String get active => 'Активные';
	@override String get past => 'Прошлые';
	@override String payCard({required Object amount}) => 'Оплатить ${amount}';
	@override String get payCardNote => 'Деньги хранятся, пока работа не завершена.';
	@override String get reviewTitle => 'Как всё прошло?';
	@override String get reviewSent => 'Спасибо за отзыв';
	@override String get myRole => 'Моя роль';
	@override String get roleQuestion => 'Кто ты?';
	@override String get roleHint => 'Выбери одно. Потом можно сменить в Профиле.';
	@override String get roleFarmer => 'Фермер';
	@override String get roleFarmerDesc => 'Мне нужен трактор';
	@override String get roleOwner => 'Владелец трактора';
	@override String get roleOwnerDesc => 'У меня есть трактор';
	@override String get roleDriver => 'Тракторист';
	@override String get roleDriverDesc => 'Я вожу трактор';
	@override String get rolePick => 'Выбери одно';
	@override String get drivesQuestion => 'Водишь трактор сам?';
	@override String get yes => 'Да';
	@override String get no => 'Нет';
	@override String get switchRoleTitle => 'Сменить роль?';
	@override String get switchRoleBody => 'Главный экран изменится под новую роль.';
	@override String get myTractors => 'Мои тракторы';
	@override String missedWorks({required Object works}) => 'Рядом есть работа «${works}», но ваш трактор её не выполняет.';
	@override String get addWork => 'Добавить трактору';
	@override String get notOwner => 'Ваши тракторы не видны в работах';
	@override String notOwnerSub({required Object role}) => 'Работы видят только владельцы тракторов. Ваша роль: ${role}.';
	@override String get becomeOwner => 'Стать владельцем трактора';
	@override String get news => 'Новости';
	@override String get weather => 'Погода';
	@override String get nextStep => 'Следующий шаг';
	@override String get waitingOffers => 'Ждём владельца трактора. Сообщим, когда заказ примут.';
	@override String driverComes({required Object date}) => 'Деньги в сохранности. Тракторист приедет ${date}.';
	@override String get workGoing => 'Работа идёт.';
	@override String startOn({required Object date}) => 'Начни работу ${date}.';
	@override String get finishWork => 'Нажми, когда закончишь.';
	@override String get doneThanks => 'Работа завершена. Оставь отзыв.';
	@override String get allDone => 'Работа завершена. Спасибо!';
	@override String get cancelled => 'Эта работа отменена.';
	@override String get people => 'Участники';
	@override String get farmer => 'Фермер';
	@override String get driver => 'Тракторист';
	@override String get call => 'Позвонить';
	@override String get chat => 'Написать';
	@override String nearbyHero({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} работа рядом',
		few: '${n} работы рядом',
		many: '${n} работ рядом',
		other: '${n} работы рядом',
	);
	@override String get now => 'Сейчас';
	@override String sendTotal({required Object total}) => 'Отправить · ${total}';
	@override String get take => 'Принять';
	@override String get takenByOther => 'Эту работу уже взял другой.';
	@override String get takenYours => 'Работа ваша. Начнёте, когда фермер оплатит.';
	@override String reasonTooFar({required Object distance, required Object reach}) => 'Далеко: ${distance} км. Ваш трактор ездит до ${reach} км.';
	@override String get reasonWork => 'Ваш трактор не выполняет эту работу.';
	@override String get reasonNoTractor => 'Сначала добавьте трактор.';
	@override String get reasonNotApproved => 'Ваш аккаунт ждёт подтверждения.';
	@override String get whatsappAsk => 'Хотите взять эту работу? Напишите нам в WhatsApp';
	@override String get whatsappShort => 'Написать в WhatsApp';
	@override String get waitingOwner => 'Ждём владельца трактора';
	@override String get waitingOwnerBody => 'Приедет первый принявший заказ владелец. Мы сообщим.';
	@override String get price => 'Цена';
	@override String get region => 'Район';
	@override String get regionPick => 'Выберите район';
	@override String get reasonTractorPending => 'Ваш трактор проверяется.';
}

// Path: payMethod
class _Translations$payMethod$ru extends Translations$payMethod$az {
	_Translations$payMethod$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Как будете платить?';
	@override String get method => 'Способ оплаты';
	@override Map<String, String> get name => {
		'cash': 'Наличные',
		'bank_transfer': 'Банковский перевод',
		'card': 'Картой',
		'farm_card': 'Фермерской картой',
	};
	@override String get cashSub => 'Владельцу после работы';
	@override String get bankSub => 'На счёт Fermachi';
	@override String get soon => 'Скоро';
	@override String get cashNote => 'Вы платите владельцу трактора наличными после работы.';
	@override String get cashCta => 'Оплачу наличными';
	@override String get cashDone => 'Выбраны наличные. Работа готова.';
	@override String get bankNote => 'Переведите на этот счёт и нажмите «Я перевёл».';
	@override String get bankCta => 'Я перевёл';
	@override String get bankDone => 'Проверяем перевод. Сообщим, когда подтвердим.';
	@override String get bankMissing => 'Реквизиты ещё не добавлены. Напишите нам.';
	@override String get bankName => 'Банк';
	@override String get iban => 'IBAN';
	@override String get recipient => 'Получатель';
	@override String get voen => 'ИНН (VÖEN)';
	@override String get amount => 'Сумма';
	@override String get copy => 'Копировать';
	@override String get copied => 'Скопировано';
	@override String get awaitingBank => 'Перевод проверяется. После подтверждения работа будет готова.';
	@override String get awaitingBankOther => 'Перевод фермера проверяется.';
	@override String get farmerCash => 'Оплатите владельцу наличными после работы.';
	@override String ownerCash({required Object rate}) => 'Фермер платит вам наличными после работы. Комиссию ${rate}% вы платите Fermachi.';
}

// Path: crew
class _Translations$crew$ru extends Translations$crew$az {
	_Translations$crew$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Операторы';
	@override String get add => 'Добавить оператора';
	@override String get empty => 'Добавьте водителей ваших тракторов.';
	@override String tractors({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n,
		one: '${n} трактор',
		few: '${n} трактора',
		many: '${n} тракторов',
		other: '${n} трактора',
	);
	@override String get allTractors => 'Все тракторы';
	@override String get hasAccount => 'Аккаунт есть';
	@override String get name => 'Имя';
	@override String get surname => 'Фамилия';
	@override String get newAccount => 'Будет создан новый аккаунт, придёт SMS.';
	@override String get tractorsLabel => 'Тракторы';
	@override String get assignAll => 'Назначить на все';
	@override String get remove => 'Удалить оператора';
	@override String get removeTitle => 'Удалить оператора?';
	@override String removeBody({required Object name}) => '${name} больше не сможет водить ваши тракторы.';
	@override String operators({required Object names}) => 'Оператор: ${names}';
	@override String get noOperator => 'Нет оператора';
	@override String get assign => 'Назначить';
	@override String company({required Object name}) => 'Компания: ${name}';
	@override String get leave => 'Покинуть';
	@override String get leaveTitle => 'Покинуть трактор?';
	@override String get leaveBody => 'Вы больше не сможете брать работы на этом тракторе.';
	@override String get saved => 'Сохранено';
}

// Path: admin.tabs
class _Translations$admin$tabs$ru extends Translations$admin$tabs$az {
	_Translations$admin$tabs$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get inbox => 'Задачи';
	@override String get listings => 'Объявления';
	@override String get support => 'Поддержка';
	@override String get lookup => 'Поиск';
	@override String get more => 'Ещё';
}

// Path: admin.inbox
class _Translations$admin$inbox$ru extends Translations$admin$inbox$az {
	_Translations$admin$inbox$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ожидают действий';
	@override String get listings => 'Объявления на проверке';
	@override String get support => 'Обращения без ответа';
	@override String get bookings => 'Проблемные заказы';
	@override String get auctions => 'Аукционы: нужно внимание';
	@override String get allClear => 'Всё в порядке';
	@override String get nothing => 'Ничего не ждёт';
	@override String get recent => 'Последние действия';
	@override String get seeAll => 'Все';
	@override String get sale => 'Аукцион';
	@override String get noActivity => 'Пока пусто';
	@override String get approvals => 'Проверка аккаунтов';
}

// Path: admin.history
class _Translations$admin$history$ru extends Translations$admin$history$az {
	_Translations$admin$history$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'История';
	@override String get empty => 'Записей пока нет';
	@override String get reason => 'Причина';
	@override String get note => 'Комментарий';
	@override String get fields => 'Изменено';
	@override String photosRemoved({required Object n}) => 'Удалено фото: ${n}';
	@override String get houseLimit => 'по умолчанию';
}

// Path: admin.activity
class _Translations$admin$activity$ru extends Translations$admin$activity$az {
	_Translations$admin$activity$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Журнал';
	@override String get groupAll => 'Все';
	@override String get groupListings => 'Объявления';
	@override String get groupUsers => 'Пользователи';
	@override String get groupSupport => 'Поддержка';
	@override String get groupAuctions => 'Аукционы';
	@override String get groupContent => 'Контент';
	@override String get groupBookings => 'Заказы';
}

// Path: admin.lookup
class _Translations$admin$lookup$ru extends Translations$admin$lookup$az {
	_Translations$admin$lookup$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Поиск';
	@override String get users => 'Пользователи';
	@override String get bookings => 'Заказы';
	@override String get payments => 'Платежи';
	@override String get searchUsers => 'Имя, телефон или почта';
	@override String get searchBookings => 'Код, имя или объявление';
	@override String get searchPayments => 'Код, заказ или имя';
	@override String get noResults => 'Ничего не найдено';
	@override String get pendingTransfers => 'Ожидающие переводы';
}

// Path: admin.user
class _Translations$admin$user$ru extends Translations$admin$user$az {
	_Translations$admin$user$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get phone => 'Телефон';
	@override String get email => 'Почта';
	@override String get region => 'Регион';
	@override String get joined => 'С нами с';
	@override String get status => 'Статус';
	@override String get active => 'Активен';
	@override String get suspended => 'Заблокирован';
	@override String get deleted => 'Удалён';
	@override String get suspend => 'Заблокировать';
	@override String get reactivate => 'Разблокировать';
	@override String get suspendTitle => 'Заблокировать пользователя?';
	@override String get suspendBody => 'Его выведет из аккаунта, и войти он не сможет.';
	@override String get reactivateTitle => 'Разблокировать пользователя?';
	@override String get ordersPlaced => 'Сделал заказов';
	@override String get jobsTaken => 'Взял работ';
	@override String get spent => 'Потратил';
	@override String get earned => 'Заработал';
	@override String get recentBookings => 'Последние заказы';
	@override String get noBookings => 'Заказов нет';
	@override String get edit => 'Изменить';
	@override String get editTitle => 'Изменить пользователя';
	@override String get name => 'Имя';
	@override String get types => 'Типы аккаунта';
	@override String get farmer => 'Фермер';
	@override String get experienceYears => 'Опыт (лет)';
	@override String get radiusKm => 'Радиус (км)';
	@override String get minRate => 'Минимальная ставка (₼/га)';
	@override String get saved => 'Сохранено';
}

// Path: admin.booking
class _Translations$admin$booking$ru extends Translations$admin$booking$az {
	_Translations$admin$booking$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Заказ';
	@override String get parties => 'Стороны';
	@override String get customer => 'Покупатель';
	@override String get provider => 'Продавец / исполнитель';
	@override String get listing => 'Объявление';
	@override String get details => 'Подробности';
	@override String get requested => 'Оформлен';
	@override String get scheduled => 'Дата';
	@override String get quantity => 'Количество';
	@override String get quoted => 'Предложенная цена';
	@override String get agreed => 'Согласованная цена';
	@override String get kFinal => 'Итоговая цена';
	@override String get payments => 'Платежи';
	@override String get noPayments => 'Платежей нет';
	@override String get openChat => 'Открыть переписку';
	@override String get changeStatus => 'Сменить статус';
	@override String get stage => 'Этап';
	@override String get note => 'Заметка';
	@override String get notePlaceholder => 'Укажите причину. Увидят обе стороны.';
	@override String get noteRequired => 'Напишите заметку.';
	@override String get statusChanged => 'Статус изменён';
	@override Map<String, String> get target => {
		'open': 'Открыт',
		'ready': 'Готов',
		'in_progress': 'В работе',
		'completed': 'Завершён',
		'cancelled': 'Отменён',
	};
	@override String get received => 'Оплата получена';
	@override String get receivedTitle => 'Перевод поступил?';
	@override String get receivedBody => 'Работа станет готовой.';
	@override String get bankPending => 'Перевод ожидается';
	@override String get commissionOwed => 'Долг по комиссии';
}

// Path: admin.supportFilter
class _Translations$admin$supportFilter$ru extends Translations$admin$supportFilter$az {
	_Translations$admin$supportFilter$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get awaiting => 'Ждут ответа';
	@override String get open => 'Открытые';
	@override String get resolved => 'Решённые';
	@override String get all => 'Все';
}

// Path: admin.more
class _Translations$admin$more$ru extends Translations$admin$more$az {
	_Translations$admin$more$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ещё';
	@override String get goMarket => 'Перейти в маркет';
	@override String get profile => 'Профиль';
	@override String get contact => 'Контакты и банк';
}

// Path: admin.contact
class _Translations$admin$contact$ru extends Translations$admin$contact$az {
	_Translations$admin$contact$ru._(TranslationsRu root) : this._root = root, super.internal(root);

	final TranslationsRu _root; // ignore: unused_field

	// Translations
	@override String get title => 'Контакты и банк';
	@override String get phone => 'Телефон';
	@override String get email => 'Эл. почта';
	@override String get whatsapp => 'WhatsApp';
	@override String get address => 'Адрес';
	@override String get bank => 'Банковский счёт';
	@override String get bankHint => 'Фермеры видят этот счёт для переводов.';
	@override String get bankName => 'Название банка';
	@override String get iban => 'IBAN';
	@override String get recipient => 'Получатель';
	@override String get voen => 'ИНН (VÖEN)';
	@override String get saved => 'Сохранено';
}

/// The flat map containing all translations for locale <ru>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsRu {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'onboarding.skip' => 'Пропустить',
			'onboarding.next' => 'Далее',
			'onboarding.getStarted' => 'Начать',
			'onboarding.s1Title' => 'Нужен трактор? Вызови.',
			'onboarding.s1Body' => 'Закажите по фиксированной цене. Приедет первый владелец, принявший заказ.',
			'onboarding.s2Title' => 'Есть трактор? Зарабатывай.',
			'onboarding.s2Body' => 'Смотрите все работы и принимайте те, что рядом. Работаете на своём тракторе.',
			'onboarding.s3Title' => 'Деньги в сохранности',
			'onboarding.s3Body' => 'Ты платишь картой, деньги хранятся до конца работы.',
			'onboarding.s4Title' => 'Помощник FermachiAI',
			'onboarding.s4Body' => 'Спросите о вашей ферме и получите совет – на вашем языке.',
			'tour.welcomeTitle' => 'Давайте начнём',
			'tour.welcomeBody' => 'Короткая экскурсия. Нажми «Пропустить» в любой момент.',
			'tour.aiTitle' => 'Помощник FermachiAI',
			'tour.aiBody' => 'Спросите о вашей ферме и получите мгновенный ответ.',
			'tour.weatherTitle' => 'Погода и советы',
			'tour.weatherBody' => 'Прогноз для вашего места и советы для полевых работ.',
			'tour.auctionsTitle' => 'Аукционы',
			'tour.auctionsBody' => 'Смотрите живые лоты и делайте ставки.',
			'tour.searchTitle' => 'Поиск',
			'tour.searchBody' => 'Ищите технику, услуги или товары по названию.',
			'tour.nearMeTitle' => 'Рядом',
			'tour.nearMeBody' => 'Включите, чтобы сначала видеть ближайшие объявления.',
			'tour.shelvesTitle' => 'Разделы',
			'tour.shelvesBody' => 'Переключайтесь между техникой, услугами и товарами.',
			'tour.cardTitle' => 'Объявления',
			'tour.cardBody' => 'Нажмите на объявление: детали, цена и заказ.',
			'tour.messagesTitle' => 'Сообщения',
			'tour.messagesBody' => 'Фермеры, владельцы и трактористы переписываются здесь.',
			'tour.notificationsTitle' => 'Уведомления',
			'tour.notificationsBody' => 'Новости о предложениях и работах появляются здесь.',
			'tour.whatsappTitle' => 'Напишите нам',
			'tour.whatsappBody' => 'Есть вопросы? Пишите нам прямо в WhatsApp.',
			'tour.createTitle' => 'Кнопка «+»',
			'tour.createBody' => 'Открывает меню всех действий.',
			'tour.servicesCreateTitle' => 'Заказ, заявка, объявление',
			'tour.servicesCreateBody' => 'Закажите технику, разместите заявку на работу или своё объявление.',
			'tour.servicesMoreTitle' => 'Другие сервисы',
			'tour.servicesMoreBody' => 'Аукционы, погода, FermachiAI, ваши поля, техника и поддержка.',
			'tour.listingsTitle' => 'Мои объявления',
			'tour.listingsBody' => 'Здесь ваши объявления. Новое добавляется этой кнопкой.',
			'tour.requestsTitle' => 'Заявки рядом',
			'tour.requestsBody' => 'Смотрите открытые работы рядом и берите их.',
			'tour.ordersTitle' => 'Мои работы',
			'tour.ordersBody' => 'Все твои работы здесь. Те, что ждут тебя, сверху.',
			'tour.languageTitle' => 'Язык',
			'tour.languageBody' => 'Меняйте язык приложения в любое время: азербайджанский, английский, русский.',
			'tour.profileLinksTitle' => 'Ваш аккаунт',
			'tour.profileLinksBody' => 'Поля, техника, платежи и настройки уведомлений.',
			'tour.supportTitle' => 'Поддержка',
			'tour.supportBody' => 'Пишите нам с любым вопросом. Здесь же можно повторить этот тур.',
			'tour.doneTitle' => 'Готово',
			'tour.doneBody' => 'Это всё. Повторить тур можно в любое время из Профиля.',
			'tour.welcomeStart' => 'Начнём',
			'tour.next' => 'Далее',
			'tour.skip' => 'Пропустить',
			'tour.done' => 'Завершить',
			'tour.replay' => 'Повторить тур по приложению',
			'tour.demoReplay' => 'Посмотреть первый запуск',
			'tour.demoSeeSignup' => 'Посмотреть регистрацию',
			'tour.demoSignupTitle' => 'Регистрация',
			'tour.demoSignupNote' => 'Так регистрируется новый пользователь. Только просмотр.',
			'tour.demoClose' => 'Закрыть',
			'tour.newsTitle' => 'Аграрные новости',
			'tour.newsBody' => 'Новости министерства и отрасли, обновляются каждый день.',
			'tour.homeTitle' => 'Главная',
			'tour.homeBody' => 'Твой следующий шаг всегда здесь.',
			'listingModeration.pending' => 'На проверке',
			'listingModeration.approved' => 'Одобрено',
			'listingModeration.rejected' => 'Отклонено',
			'admin.title' => 'Админ',
			'admin.panel' => 'Панель админа',
			'admin.moderation' => 'Подтверждения',
			'admin.pendingListings' => 'Объявления на проверке',
			'admin.pendingCount' => ({required Object count}) => '${count} ожидает проверки',
			'admin.overview' => 'Обзор',
			'admin.users' => 'Пользователи',
			'admin.listingsTotal' => 'Объявления',
			'admin.bookings' => 'Заказы',
			'admin.suspended' => 'Заблокированные',
			'admin.revenue' => 'Доход',
			'admin.inEscrow' => 'В ожидании',
			'admin.approve' => 'Одобрить',
			'admin.reject' => 'Отклонить',
			'admin.queueEmptyTitle' => 'Всё чисто',
			'admin.queueEmptyBody' => 'Нет объявлений на проверке.',
			'admin.rejectTitle' => 'Отклонить объявление',
			'admin.rejectReason' => 'Причина (необязательно)',
			'admin.rejectReasonPlaceholder' => 'Объясните причину продавцу',
			'admin.byProvider' => ({required Object name}) => 'Продавец: ${name}',
			'admin.support' => 'Поддержка',
			'admin.supportOpenCount' => ({required Object count}) => '${count} открытых',
			'admin.conversations' => 'Переписки пользователей',
			'admin.conversationsSub' => 'Просмотр чатов для безопасности (только чтение)',
			'admin.conversationsEmpty' => 'Переписок пока нет',
			'admin.supportEmptyTitle' => 'Нет обращений',
			'admin.supportEmptyBody' => 'Нет открытых обращений.',
			'admin.supportThreadTitle' => 'Поддержка',
			'admin.resolve' => 'Закрыть',
			'admin.supportResolvedNote' => 'Обращение закрыто.',
			'admin.ratingLabel' => 'Оценка пользователя',
			'admin.filterPending' => 'На проверке',
			'admin.filterApproved' => 'Одобренные',
			'admin.filterRejected' => 'Отклонённые',
			'admin.details' => 'Детали',
			'admin.seller' => 'Продавец',
			'admin.photos' => 'Фото',
			'admin.photosHint' => 'Нажмите на фото, чтобы удалить',
			'admin.removed' => 'Будет удалено',
			'admin.message' => 'Сообщение (необязательно)',
			'admin.messagePlaceholder' => 'Добавьте заметку продавцу',
			'admin.photosReason' => 'Причина удаления фото',
			'admin.photosReasonPlaceholder' => 'Почему вы удаляете эти фото? Продавец это увидит.',
			'admin.needPhotosReason' => 'Укажите причину удаления фото.',
			'admin.needRejectMessage' => 'Напишите причину отклонения. Продавец увидит её как уведомление.',
			'admin.tabs.inbox' => 'Задачи',
			'admin.tabs.listings' => 'Объявления',
			'admin.tabs.support' => 'Поддержка',
			'admin.tabs.lookup' => 'Поиск',
			'admin.tabs.more' => 'Ещё',
			'admin.inbox.title' => 'Ожидают действий',
			'admin.inbox.listings' => 'Объявления на проверке',
			'admin.inbox.support' => 'Обращения без ответа',
			'admin.inbox.bookings' => 'Проблемные заказы',
			'admin.inbox.auctions' => 'Аукционы: нужно внимание',
			'admin.inbox.allClear' => 'Всё в порядке',
			'admin.inbox.nothing' => 'Ничего не ждёт',
			'admin.inbox.recent' => 'Последние действия',
			'admin.inbox.seeAll' => 'Все',
			'admin.inbox.sale' => 'Аукцион',
			'admin.inbox.noActivity' => 'Пока пусто',
			'admin.inbox.approvals' => 'Проверка аккаунтов',
			'admin.attentionBooking.payment_failed' => 'Оплата не прошла',
			'admin.attentionBooking.overdue_start' => 'Оплачен, не начат',
			'admin.attentionBooking.unfunded_past_start' => 'Срок прошёл, не оплачен',
			'admin.attentionBooking.awaiting_confirmation' => 'Покупатель не подтверждает',
			'admin.attentionBooking.stale' => 'Завис',
			'admin.attentionBooking.tractor_no_operator' => 'Нет оператора',
			'admin.attentionBooking.tractor_unfunded' => 'Не оплачено',
			'admin.attentionBooking.tractor_no_offers' => 'Нет предложений',
			'admin.attentionBooking.bank_transfer_pending' => 'Проверить перевод',
			'admin.attentionAuction.payment_overdue_soon' => 'Срок оплаты истекает',
			'admin.attentionAuction.stuck_draft' => 'Не запустился',
			'admin.attentionAuction.relist_candidate' => 'Можно перевыставить',
			'admin.attentionAuction.sale_unpublished' => 'Аукцион не опубликован',
			'admin.action.listing_approved' => 'Объявление одобрено',
			'admin.action.listing_rejected' => 'Объявление отклонено',
			'admin.action.listing_auction_runs_set' => 'Изменено число попыток',
			'admin.action.listing_created' => 'Объявление размещено',
			'admin.action.listing_edited' => 'Объявление исправлено',
			'admin.action.auction_cancelled' => 'Аукцион отменён',
			'admin.action.auction_event_created' => 'Аукцион создан',
			'admin.action.auction_event_updated' => 'Аукцион изменён',
			'admin.action.auction_event_published' => 'Аукцион опубликован',
			'admin.action.user_suspended' => 'Пользователь заблокирован',
			'admin.action.user_reactivated' => 'Пользователь разблокирован',
			'admin.action.user_restored' => 'Аккаунт восстановлен',
			'admin.action.support_replied' => 'Ответ в поддержке',
			'admin.action.support_resolved' => 'Обращение закрыто',
			'admin.action.conversation_replied' => 'Ответ от Fermachi',
			'admin.action.banner_created' => 'Баннер добавлен',
			'admin.action.banner_updated' => 'Баннер изменён',
			'admin.action.banner_deleted' => 'Баннер удалён',
			'admin.action.legal_updated' => 'Документ обновлён',
			'admin.action.settings_contact_updated' => 'Контакты обновлены',
			'admin.action.user_owner_approved' => 'Владелец трактора подтверждён',
			'admin.action.user_owner_rejected' => 'Владелец трактора отклонён',
			'admin.action.user_operator_approved' => 'Оператор подтверждён',
			'admin.action.user_operator_rejected' => 'Оператор отклонён',
			'admin.action.tractor_service_updated' => 'Изменена цена работы',
			'admin.action.settings_tractor_updated' => 'Изменена цена топлива',
			'admin.action.user_document_viewed' => 'Просмотрен документ',
			'admin.action.user_updated' => 'Пользователь изменён',
			'admin.action.equipment_approved' => 'Трактор одобрен',
			'admin.action.equipment_rejected' => 'Трактор отклонён',
			'admin.action.equipment_updated' => 'Трактор изменён',
			'admin.action.booking_status_changed' => 'Статус заказа изменён',
			'admin.action.payment_received' => 'Оплата получена',
			'admin.field.title' => 'название',
			'admin.field.description' => 'описание',
			'admin.field.location' => 'место',
			'admin.field.starts_at' => 'открытие',
			'admin.field.ends_at' => 'закрытие',
			'admin.field.lot_interval_seconds' => 'интервал',
			'admin.field.inspection_note' => 'осмотр',
			'admin.field.photo_url' => 'фото',
			'admin.field.photos' => 'фото',
			'admin.field.price' => 'цена',
			'admin.field.lot_grade' => 'состояние',
			'admin.field.is_active' => 'видимость',
			'admin.field.image_url' => 'изображение',
			'admin.field.link_url' => 'ссылка',
			'admin.field.sort_order' => 'порядок',
			'admin.field.show_title' => 'подпись',
			'admin.field.phone' => 'телефон',
			'admin.field.email' => 'почта',
			'admin.field.whatsapp' => 'WhatsApp',
			'admin.field.address' => 'адрес',
			'admin.field.socials' => 'соцсети',
			'admin.field.bank_name' => 'банк',
			'admin.field.bank_iban' => 'IBAN',
			'admin.field.bank_recipient' => 'получатель',
			'admin.field.bank_voen' => 'VÖEN',
			'admin.history.title' => 'История',
			'admin.history.empty' => 'Записей пока нет',
			'admin.history.reason' => 'Причина',
			'admin.history.note' => 'Комментарий',
			'admin.history.fields' => 'Изменено',
			'admin.history.photosRemoved' => ({required Object n}) => 'Удалено фото: ${n}',
			'admin.history.houseLimit' => 'по умолчанию',
			'admin.activity.title' => 'Журнал',
			'admin.activity.groupAll' => 'Все',
			'admin.activity.groupListings' => 'Объявления',
			'admin.activity.groupUsers' => 'Пользователи',
			'admin.activity.groupSupport' => 'Поддержка',
			'admin.activity.groupAuctions' => 'Аукционы',
			'admin.activity.groupContent' => 'Контент',
			'admin.activity.groupBookings' => 'Заказы',
			'admin.lookup.title' => 'Поиск',
			'admin.lookup.users' => 'Пользователи',
			'admin.lookup.bookings' => 'Заказы',
			'admin.lookup.payments' => 'Платежи',
			'admin.lookup.searchUsers' => 'Имя, телефон или почта',
			'admin.lookup.searchBookings' => 'Код, имя или объявление',
			'admin.lookup.searchPayments' => 'Код, заказ или имя',
			'admin.lookup.noResults' => 'Ничего не найдено',
			'admin.lookup.pendingTransfers' => 'Ожидающие переводы',
			'admin.user.phone' => 'Телефон',
			'admin.user.email' => 'Почта',
			'admin.user.region' => 'Регион',
			'admin.user.joined' => 'С нами с',
			'admin.user.status' => 'Статус',
			'admin.user.active' => 'Активен',
			'admin.user.suspended' => 'Заблокирован',
			'admin.user.deleted' => 'Удалён',
			'admin.user.suspend' => 'Заблокировать',
			'admin.user.reactivate' => 'Разблокировать',
			'admin.user.suspendTitle' => 'Заблокировать пользователя?',
			'admin.user.suspendBody' => 'Его выведет из аккаунта, и войти он не сможет.',
			'admin.user.reactivateTitle' => 'Разблокировать пользователя?',
			'admin.user.ordersPlaced' => 'Сделал заказов',
			'admin.user.jobsTaken' => 'Взял работ',
			'admin.user.spent' => 'Потратил',
			'admin.user.earned' => 'Заработал',
			'admin.user.recentBookings' => 'Последние заказы',
			'admin.user.noBookings' => 'Заказов нет',
			'admin.user.edit' => 'Изменить',
			'admin.user.editTitle' => 'Изменить пользователя',
			'admin.user.name' => 'Имя',
			'admin.user.types' => 'Типы аккаунта',
			'admin.user.farmer' => 'Фермер',
			'admin.user.experienceYears' => 'Опыт (лет)',
			'admin.user.radiusKm' => 'Радиус (км)',
			'admin.user.minRate' => 'Минимальная ставка (₼/га)',
			'admin.user.saved' => 'Сохранено',
			'admin.booking.title' => 'Заказ',
			'admin.booking.parties' => 'Стороны',
			'admin.booking.customer' => 'Покупатель',
			'admin.booking.provider' => 'Продавец / исполнитель',
			'admin.booking.listing' => 'Объявление',
			'admin.booking.details' => 'Подробности',
			'admin.booking.requested' => 'Оформлен',
			'admin.booking.scheduled' => 'Дата',
			'admin.booking.quantity' => 'Количество',
			'admin.booking.quoted' => 'Предложенная цена',
			'admin.booking.agreed' => 'Согласованная цена',
			'admin.booking.kFinal' => 'Итоговая цена',
			'admin.booking.payments' => 'Платежи',
			'admin.booking.noPayments' => 'Платежей нет',
			'admin.booking.openChat' => 'Открыть переписку',
			'admin.booking.changeStatus' => 'Сменить статус',
			'admin.booking.stage' => 'Этап',
			'admin.booking.note' => 'Заметка',
			'admin.booking.notePlaceholder' => 'Укажите причину. Увидят обе стороны.',
			'admin.booking.noteRequired' => 'Напишите заметку.',
			'admin.booking.statusChanged' => 'Статус изменён',
			'admin.booking.target.open' => 'Открыт',
			'admin.booking.target.ready' => 'Готов',
			'admin.booking.target.in_progress' => 'В работе',
			'admin.booking.target.completed' => 'Завершён',
			'admin.booking.target.cancelled' => 'Отменён',
			'admin.booking.received' => 'Оплата получена',
			'admin.booking.receivedTitle' => 'Перевод поступил?',
			'admin.booking.receivedBody' => 'Работа станет готовой.',
			'admin.booking.bankPending' => 'Перевод ожидается',
			'admin.booking.commissionOwed' => 'Долг по комиссии',
			'admin.approveNext' => 'Одобрить и далее',
			'admin.rejectNext' => 'Отклонить и далее',
			'admin.position' => ({required Object n, required Object total}) => '${n} / ${total}',
			'admin.submitted' => ({required Object ago}) => 'отправлено ${ago}',
			'admin.searchListings' => 'Название или продавец',
			'admin.supportFilter.awaiting' => 'Ждут ответа',
			'admin.supportFilter.open' => 'Открытые',
			'admin.supportFilter.resolved' => 'Решённые',
			'admin.supportFilter.all' => 'Все',
			'admin.searchSupport' => 'Имя, телефон или почта',
			'admin.quickReplies.0' => 'Здравствуйте! Чем могу помочь?',
			'admin.quickReplies.1' => 'Спасибо, мы проверяем.',
			'admin.quickReplies.2' => 'Пришлите, пожалуйста, код заказа.',
			'admin.quickReplies.3' => 'Подождите немного, скоро ответим.',
			'admin.quickReplies.4' => 'Вопрос решён. Есть ещё вопросы?',
			'admin.more.title' => 'Ещё',
			'admin.more.goMarket' => 'Перейти в маркет',
			'admin.more.profile' => 'Профиль',
			'admin.more.contact' => 'Контакты и банк',
			'admin.contact.title' => 'Контакты и банк',
			'admin.contact.phone' => 'Телефон',
			'admin.contact.email' => 'Эл. почта',
			'admin.contact.whatsapp' => 'WhatsApp',
			'admin.contact.address' => 'Адрес',
			'admin.contact.bank' => 'Банковский счёт',
			'admin.contact.bankHint' => 'Фермеры видят этот счёт для переводов.',
			'admin.contact.bankName' => 'Название банка',
			'admin.contact.iban' => 'IBAN',
			'admin.contact.recipient' => 'Получатель',
			'admin.contact.voen' => 'ИНН (VÖEN)',
			'admin.contact.saved' => 'Сохранено',
			'support.title' => 'Поддержка',
			'support.inputPlaceholder' => 'Напишите сообщение…',
			'support.emptyHint' => 'Задайте вопрос, и наша команда ответит.',
			'support.faqTab' => 'Вопросы',
			'support.chatTab' => 'Живой чат',
			'support.contactTitle' => 'Связаться с нами',
			'support.askUs' => 'Не нашли ответ? Напишите нам',
			'support.askUsHint' => 'Наша команда отвечает в живом чате',
			'support.rateTitle' => 'Эта сессия поддержки закрыта',
			'support.rateSubtitle' => 'Оцените сессию и при желании оставьте отзыв.',
			'support.rateFeedbackPlaceholder' => 'Ваш отзыв (необязательно)',
			'support.rateSubmit' => 'Отправить',
			'support.rateLater' => 'Позже',
			'support.rateThanks' => 'Спасибо! Ваша оценка учтена.',
			'support.resolvedBanner' => 'Эта сессия поддержки закрыта.',
			'support.faq1q' => 'Как оформить заказ?',
			'support.faq1a' => 'Нажмите \'+\' на главной и выберите \'Оформить заказ\'. Выберите объявление, укажите хозяйство и время, подтвердите. Три шага.',
			'support.faq2q' => 'Как работает оплата?',
			'support.faq2a' => 'После согласования цены оплата списывается, но хранится в защите. Продавец получает её только когда обе стороны подтвердят работу. Если работа сорвалась, деньги возвращаются.',
			'support.faq3q' => 'Какая комиссия?',
			'support.faq3a' => 'Покупатель не платит комиссию. С продавца удерживается 20% с завершённой продажи. Регистрация, объявления, заявки и переписка бесплатны.',
			'support.faq4q' => 'Как разместить объявление?',
			'support.faq4a' => 'Через кнопку \'+\' выберите \'Разместить объявление\'. Укажите тип, добавьте фото и название, задайте цену, подтвердите. Публикуется после проверки.',
			'support.faq5q' => 'Что такое открытая заявка?',
			'support.faq5a' => 'Если не хотите выбирать объявление, опишите работу: что, где, когда. Поставщики с подходящей техникой получат уведомление и пришлют предложения.',
			'support.faq6q' => 'Кто определяет цену?',
			'support.faq6a' => 'Вы сами, вместе. Продавец предлагает, вы принимаете или называете свою. Работа не начнётся, пока не договоритесь.',
			'common.all' => 'Все',
			'common.tryAgain' => 'Повторить',
			'common.somethingWentWrong' => 'Что-то пошло не так',
			'common.cancel' => 'Отмена',
			'common.delete' => 'Удалить',
			'common.save' => 'Сохранить',
			'common.seeAll' => 'Смотреть все',
			'common.back' => 'Назад',
			'common.kContinue' => 'Продолжить',
			'common.optional' => '(необязательно)',
			'common.required' => 'Обязательно',
			'common.error' => 'Ошибка',
			'common.failed' => 'Не удалось',
			'common.notFound' => 'Не найдено',
			'common.km' => 'км',
			'common.ha' => 'га',
			'common.location' => 'Местоположение',
			'common.ok' => 'ОК',
			'common.share' => 'Поделиться',
			'common.showPassword' => 'Показать пароль',
			'common.hidePassword' => 'Скрыть пароль',
			'common.close' => 'Закрыть',
			'common.remove' => 'Убрать',
			'common.stars' => ({required Object n}) => 'Оценка: ${n}',
			'common.networkError' => 'Нет соединения. Проверьте интернет и повторите.',
			'common.serverError' => 'Что-то пошло не так. Попробуйте чуть позже.',
			'brand.tagline' => 'Аграрный маркетплейс',
			'legal.privacy' => 'Политика конфиденциальности',
			'legal.terms' => 'Условия использования',
			'legal.agreePrefix' => 'Продолжая, вы соглашаетесь с',
			'legal.agreeAnd' => 'и',
			'legal.agreeSuffix' => '.',
			'legal.acceptPrefix' => 'Я принимаю',
			'legal.acceptSuffix' => '.',
			'legal.mustAccept' => 'Примите условия, чтобы продолжить.',
			'map.finish' => 'Готово',
			'map.clear' => 'Очистить',
			'map.undo' => 'Отменить',
			'map.tapToDraw' => 'Нажимайте, чтобы добавить углы поля',
			'map.tapToDrop' => 'Нажмите на карту, чтобы выбрать место',
			'map.search' => 'Поиск места…',
			'map.drawYourFarm' => 'Обведите ваше поле',
			'map.drawHint' => 'Нажимайте на углы поля, чтобы обвести границу. Площадь считается автоматически.',
			'map.pickLocation' => 'Выберите место',
			'map.pickLocationHint' => 'Нажмите на карту, чтобы указать место заявки.',
			'map.boundary' => 'Граница',
			'map.locationSelected' => 'Место выбрано',
			'map.noBoundary' => 'Граница не обведена',
			'map.zoomIn' => 'Приблизить',
			'map.zoomOut' => 'Отдалить',
			'auth.intro' => 'Фермеры вызывают трактор, владельцы тракторов находят работу.',
			'auth.signIn' => 'Войти',
			'auth.password' => 'Пароль',
			'auth.enterCredentials' => 'Введите номер и пароль.',
			'auth.couldNotSignIn' => 'Не удалось войти. Проверьте подключение.',
			'auth.newHere' => 'Впервые здесь?',
			'auth.createAccount' => 'Создать аккаунт',
			'auth.forgotPassword' => 'Забыли пароль?',
			'auth.demoAccounts' => 'Демо-аккаунты – пароль «password»',
			'auth.apiHint' => 'API: задайте EXPO_PUBLIC_API_BASE_URL для вашего устройства.',
			'auth.roleMember' => 'Участник',
			'auth.roleSeller' => 'Участник · продавец',
			'auth.roleBuyer' => 'Участник · покупатель',
			'auth.countryLabel' => 'Страна',
			'auth.sectorsTitle' => 'Что вы выращиваете?',
			'auth.sectorsHint' => 'Выберите всё подходящее',
			'auth.roleTitle' => 'Кто вы?',
			'auth.roleHint' => 'Выберите один или несколько',
			'auth.roleFarmer' => 'Фермер',
			'auth.roleFarmerDesc' => 'Работаю на земле, выращиваю урожай',
			'auth.roleSupplier' => 'Поставщик',
			'auth.roleSupplierDesc' => 'Продаю продукцию, удобрения или товары',
			'auth.rolePickOne' => 'Выберите хотя бы одно',
			'auth.sellerTitle' => 'Данные продавца',
			'auth.sellerHint' => 'Чтобы покупатели знали вас',
			'auth.businessName' => 'Имя / название компании',
			'auth.voen' => 'VÖEN',
			'auth.voenHint' => '10 цифр. Нужен до начала продаж, сейчас можно оставить пустым.',
			'auth.voenNeededToSell' => 'Для продажи товаров нужен VÖEN.',
			'auth.productTypes' => 'Что вы продаёте?',
			'auth.locationTitle' => 'Где ваша ферма?',
			'auth.locationHint' => 'Мы вас нашли. Двигайте метку при необходимости.',
			'auth.locating' => 'Определяем местоположение…',
			'auth.farmNameAuto' => ({required Object name}) => 'Ферма ${name}',
			'auth.roleOperator' => 'Вожу трактор',
			'auth.roleAdmin' => 'Админ',
			'auth.createYourAccount' => 'Создайте аккаунт',
			'auth.registerIntro' => 'Один аккаунт, чтобы заказать трактор или найти работу для своего.',
			'auth.fullName' => 'Имя и фамилия',
			'auth.firstName' => 'Имя',
			'auth.lastName' => 'Фамилия',
			'auth.firstNamePlaceholder' => 'Айсель',
			'auth.lastNamePlaceholder' => 'Мамедова',
			'auth.nameHint' => 'Как в удостоверении личности.',
			'auth.phone' => 'Телефон',
			'auth.phoneHint' => 'Мы отправим код подтверждения на ваш номер.',
			'auth.phoneCountry' => 'Выберите страну',
			'auth.phoneSearch' => 'Поиск страны…',
			'auth.photoTitle' => 'Фото профиля',
			'auth.photoHint' => 'Необязательно. Так вас узнают.',
			'auth.confirmPassword' => 'Подтвердите пароль',
			'auth.minPassword' => 'Не менее 8 символов',
			'auth.passwordsDontMatch' => 'Пароли не совпадают',
			'auth.couldNotRegister' => 'Не удалось зарегистрироваться.',
			'auth.alreadyHaveAccount' => 'Уже есть аккаунт?',
			'auth.otpTitle' => 'Подтвердите номер',
			'auth.otpSentTo' => ({required Object phone}) => 'Мы отправили код на ${phone}.',
			'auth.otpConfirm' => 'Подтвердить',
			'auth.otpResend' => 'Отправить код снова',
			'auth.otpResendIn' => ({required Object seconds}) => 'Новый код через ${seconds} с',
			'auth.otpInvalid' => 'Неверный код.',
			'auth.otpWrongNumber' => 'Изменить номер',
			'auth.resetTitle' => 'Сброс пароля',
			'auth.resetIntro' => 'Введите номер, мы отправим код.',
			'auth.resetNewPassword' => 'Новый пароль',
			'auth.resetSubmit' => 'Обновить пароль',
			'auth.resetDone' => 'Пароль обновлён. Теперь можно войти.',
			'auth.emailOptional' => 'Эл. почта (необязательно)',
			'auth.emailOptionalHint' => 'Для уведомлений. Не обязательно.',
			'auth.roleOwner' => 'У меня есть трактор',
			'auth.roleOwnerDesc' => 'Работаю на своём тракторе или с водителем',
			'auth.roleOperatorDesc' => 'Своего трактора нет, вожу чужие',
			'tabs.home' => 'Главная',
			'tabs.discover' => 'Рынок',
			'tabs.jobs' => 'Мои дела',
			'tabs.orders' => 'Мои заказы',
			'tabs.listings' => 'Мои объявления',
			'tabs.messages' => 'Сообщения',
			'tabs.profile' => 'Профиль',
			'tabs.farms' => 'Мои хозяйства',
			'tabs.create' => 'Создать',
			'home.subtitle' => 'Ваш аграрный маркетплейс.',
			'home.goodMorning' => 'Доброе утро',
			'home.goodAfternoon' => 'Добрый день',
			'home.goodEvening' => 'Добрый вечер',
			'home.there' => 'друг',
			'home.services' => 'Услуги',
			'home.rentMachinery' => 'Аренда техники',
			'home.fieldServices' => 'Полевые услуги',
			'home.buySupplies' => 'Товары и продукция',
			'home.sellAndEarn' => 'Продавай и зарабатывай',
			'home.activeOrders' => 'Активные заказы',
			'home.ordersHint' => 'Посмотрите работу в процессе',
			'home.noActiveOrders' => 'Пока нет активных заказов',
			'home.placeAnOrder' => 'Оформить заказ',
			'home.postRequest' => 'Отправить заявку',
			'home.postListing' => 'Разместить объявление',
			'home.nearbyRequests' => 'Заявки рядом',
			'home.nearbyRequestsHint' => 'Смотрите открытые заявки рядом и берите работу',
			'home.heroTitle' => 'Поле готово. Зовите трактор.',
			'home.newListings' => 'Новые объявления',
			'home.tileRequest' => 'Запрос',
			'home.seasonTitle' => 'Сезонные работы',
			'home.yourOrder' => 'Ваш заказ',
			'home.avgPerHa' => ({required Object price}) => 'в среднем ${price} ₼/га',
			'home.allN' => ({required Object n}) => 'Все (${n})',
			'home.offersIn' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Пришло ${n} предложение. Выберите.', few: 'Пришло ${n} предложения. Выберите.', many: 'Пришло ${n} предложений. Выберите.', other: 'Пришло ${n} предложения. Выберите.', ), 
			'discover.locationUnavailable' => 'Не удалось определить место. Проверьте доступ к геолокации.',
			'discover.searchPlaceholder' => 'Поиск техники, услуг и товаров',
			'discover.equipment' => 'Техника',
			'discover.services' => 'Услуги',
			'discover.supplies' => 'Товары',
			'discover.allCategories' => 'Все категории',
			'discover.wholeCategory' => ({required Object name}) => 'Все: ${name}',
			'discover.nothingFound' => 'Ничего не найдено',
			'discover.tryDifferentSearch' => 'Попробуйте другую категорию или запрос.',
			'discover.nearMe' => 'Рядом',
			'discover.locating' => 'Определяем…',
			_ => null,
		} ?? switch (path) {
			'discover.nearMeFailed' => 'Не удалось определить место. Разрешите геолокацию в настройках.',
			'bookings.active' => 'Активные',
			'bookings.completed' => 'Завершённые',
			'bookings.cancelled' => 'Отменённые',
			'bookings.buying' => 'Покупаю',
			'bookings.selling' => 'Продаю',
			'bookings.nothingHereYet' => 'Пока ничего нет',
			'bookings.ordersWillAppear' => 'Ваши заказы и бронирования появятся здесь.',
			'bookings.noneForFilter' => 'Нет заказов по этому фильтру',
			'listing.orderThis' => 'Заказать',
			'listing.requestThis' => 'Запросить',
			'listing.adminBrowseOnly' => 'Как администратор вы можете просматривать, но не заказывать.',
			'listing.price' => 'Цена',
			'listing.details' => 'Детали',
			'listing.type' => 'Тип',
			'listing.category' => 'Категория',
			'listing.available' => 'Доступно',
			'listing.serviceRadius' => 'Радиус обслуживания',
			'listing.city' => 'Место',
			'listing.distance' => 'Расстояние',
			'listing.specs' => 'Характеристики',
			'listing.about' => 'Описание',
			'listing.pendingReviewNote' => 'Объявление на проверке и не видно публично до одобрения.',
			'listing.rejectedTitle' => 'Объявление отклонено',
			'listing.rejectedNoReason' => 'Причина не указана.',
			'listing.provider' => 'Поставщик',
			'listing.priceOnRequest' => 'Цена по запросу',
			'listing.kmAway' => 'км',
			'listing.typeRental' => 'Аренда',
			'listing.typeService' => 'Услуга',
			'listing.typeGoods' => 'Товары',
			'listing.similar' => 'Похожие объявления',
			'myListings.noListingsYet' => 'Объявлений пока нет',
			'myListings.listSomething' => 'Разместите технику, услугу или товары, чтобы другие могли найти и заказать их.',
			'myListings.status' => 'Статус',
			'myListings.pricing' => 'Цены',
			'myListings.deleteListing' => 'Удалить объявление',
			'myListings.editListing' => 'Редактировать объявление',
			'myListings.deleteListingConfirm' => 'Объявление будет удалено с маркетплейса. Продолжить?',
			'myListings.couldNotDelete' => 'Не удалось удалить',
			'premium.badge' => 'Премиум',
			'premium.make' => 'Сделать премиум',
			'premium.extend' => 'Продлить премиум',
			'premium.subtitle' => 'Показывайте объявление вверху',
			'premium.priceMonthly' => '5 ₼ / мес',
			'premium.activeUntil' => ({required Object date}) => 'Премиум активен до ${date}',
			'premium.confirmTitle' => 'Сделать объявление премиум',
			'premium.confirmBody' => '5 ₼ за 30 дней. Объявление будет вверху раздела поиска.',
			'premium.confirm' => 'Оплатить и продвинуть',
			'premium.success' => 'Объявление теперь премиум',
			'premium.failed' => 'Не удалось выполнить',
			'attribute.brand' => 'Бренд',
			'attribute.pack_size' => 'Фасовка',
			'attribute.production_country' => 'Страна происхождения',
			'attribute.production_year' => 'Год выпуска',
			'attribute.horsepower' => 'Мощность',
			'attribute.make' => 'Марка',
			'attribute.model' => 'Модель',
			'attribute.year' => 'Год',
			'attribute.engine_type' => 'Двигатель',
			'attribute.mileage' => 'Пробег',
			'attribute.kNew' => 'Новый',
			'attribute.variety' => 'Сорт',
			'attribute.grade' => 'Класс',
			'attribute.mkt_code' => 'Код MKT',
			'attribute.barcode' => 'Штрихкод',
			'external.showContact' => 'Показать контакты',
			'external.contactHint' => 'Свяжитесь с продавцом напрямую.',
			'external.noContact' => 'Контактов этого продавца нет.',
			'external.somethingWrong' => 'Что-то пошло не так. Попробуйте снова.',
			'listingStatus.available' => 'Доступно',
			'listingStatus.busy' => 'Занято',
			'listingStatus.maintenance' => 'На обслуживании',
			'listingStatus.inactive' => 'Неактивно',
			'listingStatus.out_of_stock' => 'Нет в наличии',
			'newListing.rentalLabel' => 'Техника',
			'newListing.rentalHint' => 'Сдать технику в аренду',
			'newListing.serviceLabel' => 'Услуга',
			'newListing.serviceHint' => 'Предложить полевые работы',
			'newListing.goodsLabel' => 'Товары',
			'newListing.goodsHint' => 'Продать семена, корма…',
			'newListing.whatAreYouListing' => 'Что вы размещаете?',
			'newListing.category' => 'Категория',
			'newListing.pickCategory' => 'Выберите категорию',
			'newListing.categorySearch' => 'Поиск категории…',
			'newListing.categoryAll' => ({required Object name}) => 'Все: ${name}',
			'newListing.categoryNoMatch' => 'Категория не найдена.',
			'newListing.details' => 'Детали',
			'newListing.title' => 'Заголовок',
			'newListing.titlePlaceholderGoods' => 'напр. Семена пшеницы (50 кг)',
			'newListing.titlePlaceholderEquip' => 'напр. John Deere 6155M',
			'newListing.photo' => 'Фото',
			'newListing.photos' => 'Фото',
			'newListing.submittedTitle' => 'Отправлено на проверку',
			'newListing.submittedBody' => 'Объявление опубликуется после одобрения администратором.',
			'newListing.description' => 'Описание',
			'newListing.descriptionPlaceholder' => 'Дополнительно…',
			'newListing.priceAzn' => 'Цена (AZN)',
			'newListing.price' => 'Цена',
			'newListing.pricePlaceholder' => 'напр. 40',
			'newListing.unit' => 'Единица',
			'newListing.stock' => 'Запас',
			'newListing.quantityAvailable' => 'Доступное количество',
			'newListing.unitPlaceholder' => 'кг, мешок, шт…',
			'newListing.unitOther' => 'Другое',
			'newListing.specs' => 'Характеристики',
			'newListing.make' => 'Марка',
			'newListing.model' => 'Модель',
			'newListing.horsepower' => 'Мощность (л.с.)',
			'newListing.baseLocation' => 'Базовое местоположение',
			'newListing.cityLabel' => 'Город / район',
			'newListing.goodsCityLabel' => 'Где находится',
			'newListing.cityPick' => 'Выберите город',
			'newListing.citySearch' => 'Поиск города или района',
			'newListing.cityUseMine' => 'Моё местоположение',
			'newListing.cityLocating' => 'Определяем...',
			'newListing.cityNoFix' => 'Не удалось определить место. Выберите из списка.',
			'newListing.cityNone' => 'Ничего не найдено',
			'newListing.cityExact' => 'Точное место',
			'newListing.coordinates' => 'Координаты',
			'newListing.createListing' => 'Создать объявление',
			'newListing.saveChanges' => 'Сохранить изменения',
			'newListing.editNavTitle' => 'Редактировать объявление',
			'newListing.updatedTitle' => 'Объявление обновлено',
			'newListing.updatedBody' => 'Изменения отправлены на повторную проверку.',
			'imagePicker.addPhoto' => 'Добавить фото',
			'imagePicker.optionalHint' => 'Необязательно, но объявления с фото привлекают больше внимания',
			'imagePicker.maxReached' => ({required Object count}) => 'До ${count} фото',
			'imagePicker.photosHint' => ({required Object count}) => 'Добавьте до ${count} фото; первое становится обложкой.',
			'imagePicker.cover' => 'Обложка',
			'imagePicker.chooseFromLibrary' => 'Выбрать из галереи',
			'imagePicker.takePhoto' => 'Сделать фото',
			'imagePicker.cropTitle' => 'Настройте фото',
			'imagePicker.cropHint' => 'Перетащите и увеличьте, чтобы вписать в круг.',
			'imagePicker.replace' => 'Заменить',
			'imagePicker.remove' => 'Удалить',
			'imagePicker.removePhoto' => 'Удалить фото?',
			'imagePicker.uploadFailed' => 'Не удалось загрузить',
			'imagePicker.permissionNeeded' => 'Требуется разрешение',
			'imagePicker.libraryPermission' => 'Разрешите доступ к галерее, чтобы выбрать изображение.',
			'imagePicker.cameraPermission' => 'Разрешите доступ к камере, чтобы сделать фото.',
			'video.sectionTitle' => 'Видео',
			'video.add' => 'Добавить видео',
			'video.uploading' => 'Загрузка...',
			'video.attached' => 'Видео добавлено',
			'video.remove' => 'Удалить',
			'video.uploadFailed' => 'Не удалось загрузить видео',
			'video.hint' => 'Короткое видео товара, до 50 МБ.',
			'book.whatDoYouNeed' => 'Что вам нужно?',
			'book.noListingsAvailable' => 'Сейчас нет доступных объявлений.',
			'book.quantity' => 'Количество',
			'book.quantityPlaceholder' => 'напр. 10',
			'book.available' => 'доступно',
			'book.whichFarm' => 'Какое хозяйство?',
			'book.locationSet' => 'Местоположение задано',
			'book.noFarmsYet' => 'У вас пока нет хозяйств. Добавьте, чтобы запросить это.',
			'book.addAFarm' => 'Добавить хозяйство',
			'book.when' => 'Когда?',
			'book.date' => 'Дата',
			'book.time' => 'Время',
			'book.today' => 'Сегодня',
			'book.done' => 'Готово',
			'book.estimatedSize' => 'Примерная площадь (гектары)',
			'book.estimatedSizePlaceholder' => 'напр. 12',
			'book.estimatedSizeHint' => 'Используется для оценки. Цена согласовывается до начала работы.',
			'book.farmSizePrefilled' => 'Заполнено по площади вашего хозяйства – измените при необходимости.',
			'book.notesForProvider' => 'Заметки для поставщика',
			'book.notesPlaceholder' => 'Что им нужно знать…',
			'book.estimatedTotal' => 'Примерный итог',
			'book.placeOrder' => 'Оформить заказ',
			'book.sendRequest' => 'Отправить заявку',
			'book.ordering' => 'Заказ',
			'book.requesting' => 'Запрос',
			'book.couldNotPlaceOrder' => 'Не удалось оформить заказ.',
			'book.pickListingFirst' => 'Сначала выберите объявление.',
			'book.enterQuantity' => 'Укажите количество.',
			'book.addFarmFirst' => 'Сначала добавьте хозяйство, затем вернитесь к бронированию.',
			'book.tomorrow' => 'Завтра',
			'book.inDays' => ({required Object n}) => 'Через ${n} дн.',
			'book.nextWeek' => 'На следующей неделе',
			'book.modeBookListing' => 'Заказать объявление',
			'book.adminBrowseOnly' => 'Как администратор вы можете просматривать, но не заказывать.',
			'book.modePostRequest' => 'Оставить заявку',
			'book.stepDetails' => 'Детали',
			'book.stepConfirm' => 'Проверьте и подтвердите',
			'book.whereAndWhen' => 'Где и когда?',
			'book.farm' => 'Хозяйство',
			'book.postRequest' => 'Оставить заявку',
			'book.postRequestHint' => 'Выберите категорию и разместите заявку, чтобы поставщики могли откликнуться.',
			'book.chooseCategory' => 'Выберите категорию',
			'book.pickCategoryFirst' => 'Сначала выберите категорию.',
			'book.locationLabel' => 'Местоположение',
			'book.useMyFarm' => 'Мои хозяйства',
			'book.dropPin' => 'На карте',
			'book.pickLocationFirst' => 'Сначала выберите место.',
			'book.requestPosted' => 'Заявка размещена',
			'book.couldNotPostRequest' => 'Не удалось разместить заявку.',
			'book.estHours' => 'Примерно часов',
			'book.enterHours' => 'Укажите часы (1–240).',
			'requests.title' => 'Заявки рядом',
			'requests.subtitle' => 'Открытые заявки рядом с вами. Возьмите одну и согласуйте цену с заказчиком.',
			'requests.nearbyRequests' => 'Заявки рядом',
			'requests.allRequests' => 'Все заявки',
			'requests.allRequestsHint' => 'Все открытые заявки, сначала новые.',
			'requests.nearMe' => 'Рядом',
			'requests.radius' => 'Радиус',
			'requests.noRequests' => 'Нет открытых заявок',
			'requests.noRequestsHint' => 'Поблизости нет открытых заявок. Загляните позже.',
			'requests.claim' => 'Принять',
			'requests.claimed' => 'Принято',
			'requests.couldNotClaim' => 'Не удалось принять заявку.',
			'requests.needHomeLocation' => 'Укажите домашнее местоположение, чтобы видеть заявки рядом.',
			'requests.open' => 'Заявки рядом',
			'booking.couldNotLoad' => 'Не удалось загрузить бронирование.',
			'booking.cancelOrder' => 'Отменить заказ',
			'booking.cancelRequest' => 'Отменить заявку',
			'booking.payNow' => 'Оплатить',
			'booking.payIntoEscrow' => 'Оплатить безопасно',
			'booking.inEscrow' => 'На удержании',
			'booking.released' => 'Выплачено',
			'booking.markDone' => 'Работа выполнена',
			'booking.confirmDone' => 'Подтвердить работу',
			'booking.confirmDoneCta' => 'Подтвердить работу',
			'booking.confirmDoneBody' => 'Подтверди, если работа сделана. Деньги будут выплачены.',
			'booking.confirmDonePrompt' => 'Работа выполнена? Подтвердите, чтобы выплатить.',
			'booking.awaitingCustomerConfirm' => 'Ожидается подтверждение клиента. После него оплата поступит вам.',
			'booking.nextWaitingAccept' => 'Ждём, пока продавец примет заказ.',
			'booking.nextAgreePrice' => 'Согласуйте цену, чтобы продолжить.',
			'booking.nextFund' => 'Ваш ход: оплатите',
			'booking.nextConfirm' => 'Ваш ход: подтвердите работу',
			'booking.nextWaitingWork' => 'Деньги в сохранности. Работа выполняется.',
			'booking.nextReviewRequest' => 'Просмотрите заказ, затем примите его или предложите цену.',
			'booking.nextWaitingPayment' => 'Ждём оплату фермера.',
			'booking.nextWaitingCustomerConfirm' => 'Ждём подтверждения фермера.',
			'booking.nextDoWork' => 'Сделай работу и нажми «Работа выполнена».',
			'booking.couldNotConfirm' => 'Не удалось подтвердить',
			'booking.escrowNote' => 'Ваш платёж надёжно удерживается и переводится исполнителю только после того, как обе стороны подтвердят выполнение.',
			'booking.escrowHeldTitle' => 'Платёж удержан',
			'booking.escrowHeldBody' => 'Деньги удерживаются в эскроу. Подтвердите выполнение, чтобы перевести их исполнителю.',
			'booking.leaveReview' => 'Оставить отзыв',
			'booking.accept' => 'Принять',
			'booking.decline' => 'Отклонить',
			'booking.startJob' => 'Начать работу',
			'booking.markFulfilled' => 'Отметить выполненным',
			'booking.completeAndInvoice' => 'Завершить и выставить счёт',
			'booking.couldNotStart' => 'Не удалось начать',
			'booking.orderDetails' => 'Детали заказа',
			'booking.jobDetails' => 'Детали работы',
			'booking.category' => 'Категория',
			'booking.quantity' => 'Количество',
			'booking.unitPrice' => 'Цена за единицу',
			'booking.farm' => 'Хозяйство',
			'booking.address' => 'Адрес',
			'booking.scheduled' => 'Запланировано',
			'booking.estSize' => 'Примерн. площадь',
			'booking.actualSize' => 'Фактическая площадь',
			'booking.notes' => 'Заметки',
			'booking.completionNotes' => 'Заметки о завершении',
			'booking.reason' => 'Причина',
			'booking.finalPrice' => 'Итоговая цена',
			'booking.quotedPrice' => 'Предложенная цена',
			'booking.listing' => 'Объявление',
			'booking.provider' => 'Поставщик',
			'booking.customer' => 'Покупатель',
			'booking.message' => 'Сообщение',
			'booking.timeline' => 'Хронология',
			'booking.requested' => 'Запрошено',
			'booking.started' => 'Начато',
			'booking.completed' => 'Завершено',
			'booking.cancelledAt' => 'Отменено',
			'booking.order' => 'Заказ',
			'booking.booking' => 'Бронирование',
			'booking.acceptOrder' => 'Принять заказ',
			'booking.acceptRequest' => 'Принять заявку',
			'booking.setQuoteHint' => 'Примите по текущей цене или укажите свою. Другая цена требует согласия покупателя.',
			'booking.quotedPriceAzn' => 'Предложенная цена (AZN)',
			'booking.couldNotAccept' => 'Не удалось принять',
			'booking.fulfillOrder' => 'Выполнить заказ',
			'booking.finalPriceAzn' => 'Итоговая цена (AZN)',
			'booking.finalPricePlaceholder' => 'напр. 480',
			'booking.quantitySupplied' => 'Поставленное количество',
			'booking.priceAgreement' => 'Согласование цены',
			'booking.agreedPrice' => 'Согласованная цена',
			'booking.priceAgreedOn' => 'Цена согласована',
			'booking.yourProposal' => 'Ваше предложение',
			'booking.theirProposal' => 'Предложение другой стороны',
			'booking.waitingForTheirAgreement' => 'Ожидается согласие другой стороны.',
			'booking.agreeToPrice' => 'Согласиться с ценой',
			'booking.counterOffer' => 'Встречное предложение',
			'booking.proposePrice' => 'Предложить цену',
			'booking.proposePriceTitle' => 'Предложение цены',
			'booking.proposePriceHint' => 'Укажите вашу цену за эту работу. После согласия другой стороны цена фиксируется.',
			'booking.priceAzn' => 'Цена (AZN)',
			'booking.noPriceYet' => 'Цена ещё не согласована',
			'booking.negotiationExplainer' => 'Обе стороны должны согласовать цену до начала работы. Если договориться не удалось, заказчик может отменить заказ не позднее чем за 6 часов до начала.',
			'booking.couldNotPropose' => 'Не удалось отправить предложение',
			'booking.couldNotAgree' => 'Не удалось согласиться',
			'booking.priceLockedHint' => 'Цена согласована заранее – счёт будет на эту сумму.',
			'booking.farmSize' => 'Площадь хозяйства',
			'booking.cancelDeadline' => 'Отмена возможна до',
			'booking.cancelTooLate' => 'До начала работы меньше 6 часов – отменить уже нельзя.',
			'booking.discussInChat' => 'Обсудить в чате',
			'booking.paid' => 'Оплачено',
			'booking.reviewed' => 'Отзыв оставлен',
			'booking.withdraw' => 'Отказаться от заказа',
			'booking.withdrawHint' => 'Можно отказаться до начала работы. Открытая заявка снова станет доступна другим поставщикам.',
			'booking.couldNotWithdraw' => 'Не удалось отказаться',
			'booking.proposedNewTime' => 'Предложенное новое время',
			'booking.changeTimeToo' => 'Изменить и время',
			'booking.startWindowHint' => 'Начать работу можно ближе к назначенному времени (максимум за 2 часа).',
			'booking.expired' => 'Срок истёк',
			'booking.expiredHint' => 'Заявка не была принята до назначенного времени. Вы можете разместить новую.',
			'booking.delivery' => 'Доставка',
			'booking.deliveryPickup' => 'Заберу сам',
			'booking.deliverySeller' => 'Доставит продавец',
			'booking.deliveryPlatform' => 'Доставит Fermachi',
			'booking.comingSoon' => 'Скоро',
			'booking.deliveryFee' => 'Стоимость доставки',
			'booking.deliveryFeeAzn' => 'Стоимость доставки (AZN)',
			'booking.deliveryFreePickup' => 'Самовывоз бесплатно',
			'booking.totalDue' => 'Итого к оплате',
			'booking.lateCancelWarning' => 'Период бесплатной отмены прошёл – будет удержан сбор за отмену в размере 15% от согласованной цены.',
			'booking.freeCancelUntil' => 'Бесплатная отмена до',
			'booking.cancellationFee' => 'Сбор за отмену',
			'booking.payCancellationFee' => 'Оплатить сбор за отмену',
			'booking.commission' => 'Комиссия платформы',
			'booking.youReceive' => 'Вы получите',
			'booking.commissionNote' => ({required Object rate}) => 'После комиссии Fermachi ${rate}%',
			'booking.serviceFee' => ({required Object rate}) => 'Сервисный сбор (${rate}%)',
			'booking.actualHectares' => 'Фактические гектары',
			'booking.markCompleted' => 'Отметить завершённым',
			'booking.couldNotComplete' => 'Не удалось завершить',
			'booking.leaveReviewTitle' => 'Оставить отзыв',
			'booking.comment' => 'Комментарий',
			'booking.commentPlaceholder' => 'Как всё прошло?',
			'booking.submitReview' => 'Отправить отзыв',
			'booking.couldNotSubmitReview' => 'Не удалось отправить отзыв',
			'booking.pay' => 'Оплатить',
			'booking.choosePaymentMethod' => 'Выберите способ оплаты.',
			'booking.paymentComplete' => 'Оплата завершена',
			'booking.paymentRecorded' => 'Спасибо! Ваш платёж записан.',
			'booking.paymentFailed' => 'Платёж не прошёл',
			'booking.completingPayment' => 'Завершение оплаты',
			'booking.completePaymentInBrowser' => 'Завершите оплату в браузере и вернитесь сюда.',
			'booking.iPaidCheckStatus' => 'Я оплатил, проверить статус',
			'booking.paymentDeclined' => 'Платёж отклонён. Попробуйте ещё раз.',
			'booking.paymentStillProcessing' => 'Платёж ещё обрабатывается. Проверьте позже.',
			'booking.methodCash' => 'Наличные',
			'booking.methodCard' => 'Карта',
			'booking.methodMobile' => 'Моб. платёж',
			'booking.methodBank' => 'Банк',
			'booking.declineRequest' => 'Отклонить заявку',
			'booking.cancel' => 'Отмена',
			'booking.declineReasonHint' => 'Сообщите покупателю причину отказа.',
			'booking.cancelHint' => 'Бронирование будет освобождено. Вы сможете заказать позже.',
			'booking.reasonOptional' => 'Причина (необязательно)',
			'booking.reasonPlaceholder' => 'Причина…',
			'booking.actionFailed' => 'Действие не выполнено',
			'booking.waitingForProvider' => 'Ожидание поставщика',
			'booking.accepted' => 'Принято',
			'booking.scheduledStatus' => 'Запланировано',
			'booking.inProgress' => 'В работе',
			'booking.fulfilled' => 'Выполнено',
			'booking.completedStatus' => 'Завершено',
			'booking.cancelledStatus' => 'Отменено',
			'booking.declined' => 'Отклонено',
			'farms.noFarmsYet' => 'Хозяйств пока нет',
			'farms.addPlots' => 'Добавьте свои участки, чтобы запрашивать для них услуги.',
			'farms.addAFarm' => 'Добавить хозяйство',
			'farms.farmName' => 'Название хозяйства',
			'farms.farmNamePlaceholder' => 'напр. участок Şirvan',
			'farms.stepLocationTitle' => 'Название и место',
			'farms.stepDetailsTitle' => 'Детали',
			'farms.region' => 'Регион',
			'farms.coordinates' => 'Координаты',
			'farms.sizeHectares' => 'Площадь (гектары)',
			'farms.sizePlaceholder' => 'напр. 24',
			'farms.enterSize' => 'Укажите площадь в гектарах',
			'farms.primaryCrop' => 'Основная культура',
			'farms.cropPlaceholder' => 'пшеница, хлопок, виноград…',
			'farms.soilType' => 'Тип почвы',
			'farms.soilTypePlaceholder' => 'глинистая, песчаная…',
			'farms.notes' => 'Заметки',
			'farms.notesPlaceholder' => 'Заметки об этом хозяйстве…',
			'farms.saveFarm' => 'Сохранить хозяйство',
			'farms.saveChanges' => 'Сохранить изменения',
			'farms.editFarm' => 'Редактировать хозяйство',
			'farms.deleteFarm' => 'Удалить хозяйство',
			'farms.deleteFarmConfirm' => 'Удалить это хозяйство? Это действие необратимо.',
			'farms.couldNotDelete' => 'Не удалось удалить',
			'farms.boundary' => 'Граница участка',
			'farms.boundaryHint' => 'Обведите участок на карте. Центр и площадь определяются автоматически.',
			'farms.pointHint' => 'Нажмите на карту, чтобы указать расположение хозяйства.',
			'farms.drawFieldBoundary' => 'Обвести границу поля',
			'farms.pickLocationFirst' => 'Сначала выберите место на карте.',
			'farms.locationUnavailable' => 'Местоположение недоступно. Нажмите на карту, чтобы указать его.',
			'farms.drawnArea' => 'Обведённая площадь',
			'farms.drawBoundaryFirst' => 'Сначала обведите границу участка или укажите площадь.',
			'messages.noConversations' => 'Нет переписок',
			'messages.chatsOpenUp' => 'Чаты открываются после принятия бронирования.',
			'messages.conversation' => 'Переписка',
			'messages.messagePlaceholder' => 'Сообщение…',
			'messages.today' => 'Сегодня',
			'messages.yesterday' => 'Вчера',
			'messages.viewBooking' => 'Открыть заказ',
			'messages.mine' => ({required Object text}) => 'Вы: ${text}',
			'messages.photo' => 'Фото',
			'profile.notifications' => 'Уведомления',
			'profile.myListings' => 'Мои предложения',
			'profile.myFarms' => 'Мои хозяйства',
			'profile.openWebDashboard' => 'Открыть веб-панель',
			'profile.contact' => 'Контакты',
			'profile.contactSaved' => 'Сохранено.',
			'profile.connection' => 'Подключение',
			'profile.apiEndpoint' => 'Адрес API',
			'profile.language' => 'Язык',
			'profile.signOut' => 'Выйти',
			'profile.signOutConfirm' => 'Вы уверены, что хотите выйти?',
			'profile.version' => 'Fermachi · v1.0.0',
			'profile.billing' => 'Платежи',
			'profile.billingEmpty' => 'Пока нет платежей.',
			'profile.dangerZone' => 'Опасная зона',
			'profile.deleteAccount' => 'Удалить аккаунт',
			'profile.deleteAccountConfirm' => 'Ваш аккаунт будет закрыт, а личные данные обезличены. Это необратимо. Продолжить?',
			'profile.deleteAccountFailed' => 'Не удалось удалить аккаунт.',
			'profile.chargeBooking' => 'Оплата заказа',
			'profile.chargePremium' => 'Премиум объявления',
			'profile.chargeAi' => 'Подписка FermachiAI',
			'profile.chargeCancel' => 'Плата за отмену',
			'profile.chargeOther' => 'Платёж',
			'profile.account' => 'Учётная запись',
			'profile.name' => 'Полное имя',
			'profile.namePlaceholder' => 'Ваше имя',
			'profile.nameRequired' => 'Укажите имя.',
			'profile.region' => 'Регион',
			'profile.regionPlaceholder' => 'Город / район',
			'profile.country' => 'Страна',
			'profile.memberSince' => 'С нами с',
			'profile.roleMember' => 'Участник',
			'profile.roleOperator' => 'Оператор',
			'profile.roleAdmin' => 'Админ',
			'profile.appearance' => 'Оформление',
			'profile.themeSystem' => 'Системная',
			'profile.themeLight' => 'Светлая',
			'profile.themeDark' => 'Тёмная',
			'profile.settings' => 'Настройки',
			'notifications.title' => 'Уведомления',
			'notifications.markAllRead' => 'Отметить все',
			'notifications.noNotifications' => 'Нет уведомлений',
			'notifications.allCaughtUp' => 'Всё прочитано.',
			'notifications.bookingRef' => ({required Object ref}) => 'Бронирование ${ref}',
			'notifications.typeOpenRequestTitle' => 'Новая заявка рядом',
			'notifications.typeOpenRequestBody' => ({required Object category}) => 'Новая заявка рядом: ${category}. Посмотрите и возьмите работу.',
			'notifications.typeRequestClaimedTitle' => 'Вашу заявку приняли',
			'notifications.typeRequestClaimedBody' => ({required Object ref}) => 'Поставщик взял вашу заявку ${ref}. Согласуйте цену.',
			'notifications.typeBookingRequestedTitle' => 'Новый запрос на заказ',
			'notifications.typeBookingRequestedBody' => ({required Object ref}) => '${ref} – у вас новый запрос на заказ.',
			'notifications.typeBookingAcceptedTitle' => 'Ваш заказ принят',
			'notifications.typeBookingAcceptedBody' => ({required Object ref}) => '${ref} принят.',
			'notifications.typePriceProposedTitle' => 'Новое предложение цены',
			'notifications.typePriceProposedBody' => ({required Object ref, required Object price, required Object currency}) => 'Предложение по ${ref}: ${price} ${currency}. Согласитесь или предложите свою.',
			'notifications.typePriceAgreedTitle' => 'Цена согласована',
			'notifications.typePriceAgreedBody' => ({required Object ref, required Object price, required Object currency}) => 'Цена по ${ref}: ${price} ${currency}.',
			'notifications.typeBookingCancelledTitle' => 'Заказ отменён',
			'notifications.typeBookingCancelledBody' => ({required Object ref}) => '${ref} отменён заказчиком.',
			'notifications.typeBookingCompletedTitle' => 'Работа завершена',
			'notifications.typeBookingCompletedBody' => ({required Object ref, required Object price, required Object currency}) => '${ref} завершён. К оплате: ${price} ${currency}.',
			'notifications.typeBookingWithdrawnTitle' => 'Поставщик отказался',
			'notifications.typeBookingWithdrawnBody' => ({required Object ref}) => 'Поставщик отказался от ${ref}.',
			'notifications.typeBookingExpiredTitle' => 'Срок заявки истёк',
			'notifications.typeBookingExpiredBody' => ({required Object ref}) => '${ref} не был принят вовремя и истёк.',
			'notifications.typeListingSubmittedTitle' => 'Объявление на проверке',
			'notifications.typeListingSubmittedBody' => ({required Object title}) => '"${title}" ожидает проверки.',
			'notifications.typeListingApprovedTitle' => 'Объявление одобрено',
			'notifications.typeListingApprovedBody' => ({required Object title}) => '"${title}" теперь опубликовано.',
			'notifications.typeListingRejectedTitle' => 'Объявление отклонено',
			'notifications.typeListingRejectedBody' => ({required Object title}) => '"${title}" отклонено. Измените и отправьте снова.',
			'nav.listing' => 'Объявление',
			'nav.booking' => 'Бронирование',
			'nav.placeAnOrder' => 'Оформить заказ',
			'nav.addFarm' => 'Добавить хозяйство',
			'nav.editFarm' => 'Редактировать хозяйство',
			'nav.newListing' => 'Новое объявление',
			'nav.conversation' => 'Переписка',
			'nav.notifications' => 'Уведомления',
			'nav.requests' => 'Заявки рядом',
			'nav.ai' => 'FermachiAI',
			'nav.aiChat' => 'FermachiAI',
			'ai.title' => 'FermachiAI',
			'ai.subtitle' => 'AI-помощник для вашего хозяйства',
			'ai.open' => 'Открыть FermachiAI',
			'ai.newChat' => 'Новый чат',
			'ai.noChats' => 'Пока нет чатов',
			'ai.noChatsHint' => 'Начните новый чат, чтобы задать вопросы о хозяйстве.',
			'ai.untitled' => 'Новый чат',
			'ai.usage' => 'Использование',
			'ai.messageCount' => ({required num count}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(count, one: '${count} сообщение', few: '${count} сообщения', many: '${count} сообщений', other: '${count} сообщения', ), 
			'ai.placeholder' => 'Спросите FermachiAI…',
			'ai.send' => 'Отправить',
			'ai.attachImage' => 'Прикрепить фото',
			'ai.thinking' => 'Думает…',
			'ai.delete' => 'Удалить чат',
			'ai.deleteConfirm' => 'Удалить этот чат?',
			'ai.sendFailed' => 'Не удалось получить ответ. Попробуйте ещё раз.',
			'ai.retry' => 'Повторить',
			'ai.disclaimer' => 'FermachiAI может ошибаться. Проверяйте важные детали.',
			'ai.greeting' => ({required Object name}) => 'Здравствуйте, ${name}',
			'ai.greetingAnon' => 'Здравствуйте!',
			'ai.welcomeHint' => 'Что вы хотите узнать о своём хозяйстве?',
			'ai.topicFertilizer' => 'Удобрения',
			'ai.topicDisease' => 'Болезни',
			'ai.topicIrrigation' => 'Полив',
			_ => null,
		} ?? switch (path) {
			'ai.topicPlanting' => 'Сроки посева',
			'ai.topicToday' => 'Сегодня',
			'ai.exampleFertilizer' => 'Совет по удобрению пшеницы',
			'ai.exampleDisease' => 'Как распознать болезни листьев у томатов?',
			'ai.exampleIrrigation' => 'Составь график полива для моего хозяйства',
			'ai.examplePlanting' => 'Что выгодно сажать в этом сезоне?',
			'ai.weatherPrompt' => ({required Object advice}) => 'Прогноз погоды: «${advice}» Что мне делать в хозяйстве при такой погоде?',
			'ai.historyToday' => 'Сегодня',
			'ai.historyYesterday' => 'Вчера',
			'ai.historyWeek' => 'На этой неделе',
			'ai.historyEarlier' => 'Ранее',
			'equipment.navTitle' => 'Техника',
			'equipment.navNew' => 'Добавить технику',
			'equipment.navEdit' => 'Редактировать технику',
			'equipment.myEquipment' => 'Моя техника',
			'equipment.title' => 'Моя техника',
			'equipment.subtitle' => 'Зарегистрируйте технику, чтобы брать заказы',
			'equipment.add' => 'Добавить технику',
			'equipment.addFirst' => 'Добавить первую технику',
			'equipment.empty' => 'Техники пока нет',
			'equipment.emptyHint' => 'Добавьте трактор, дрон или другую технику – только владельцы подходящей техники могут взять такой заказ.',
			'equipment.typeLabel' => 'Тип техники',
			'equipment.pickType' => 'Выберите тип',
			'equipment.typeStepTitle' => 'Что за техника?',
			'equipment.detailsStepTitle' => 'Данные техники',
			'equipment.typeOther' => 'Другое',
			'equipment.otherTypeLabel' => 'Название типа',
			'equipment.otherTypePlaceholder' => 'напр. Плуг, Грузовик',
			'equipment.nameLabel' => 'Название / Модель',
			'equipment.namePlaceholder' => 'напр. MTZ Belarus 1221.3',
			'equipment.nameRequired' => 'Укажите название',
			'equipment.serialLabel' => 'Серийный номер',
			'equipment.serialPlaceholder' => 'напр. MTZ-1221-0007',
			'equipment.functionsLabel' => 'Функции',
			'equipment.functionsHint' => 'Работы, которые может выполнять эта техника',
			'equipment.functionsCount' => ({required Object count}) => '${count} функц.',
			'equipment.trackingLabel' => 'GPS-отслеживание',
			'equipment.trackingComingSoon' => 'Скоро',
			'equipment.trackingNote' => 'Живое GPS-отслеживание в разработке. Пока местоположение задаётся вручную.',
			'equipment.notesLabel' => 'Заметки',
			'equipment.notesPlaceholder' => 'Необязательные заметки',
			'equipment.save' => 'Сохранить',
			'equipment.remove' => 'Удалить технику',
			'equipment.deleteConfirm' => 'Удалить эту технику?',
			'equipment.saveFailed' => 'Не удалось сохранить технику',
			'equipment.requiresType' => ({required Object type}) => 'Только владельцы «${type}» могут взять этот заказ',
			'equipment.addToClaim' => ({required Object type}) => 'Добавить «${type}»',
			'equipment.edit' => 'Редактировать',
			'equipment.texpasport' => 'Техпаспорт',
			'equipment.texpasportRequired' => 'Добавьте техпаспорт трактора.',
			'equipment.addTexpasport' => 'Добавить техпаспорт',
			'equipment.statusPending' => 'Проверяется',
			'equipment.statusRejected' => 'Отклонён',
			'equipment.statusApproved' => 'Одобрен',
			'equipment.checking' => 'Проверяем трактор. Сообщим, когда одобрим.',
			'equipment.texpasportFront' => 'Техпаспорт, лицевая сторона',
			'equipment.texpasportBack' => 'Техпаспорт, оборотная сторона',
			'equipment.bothSides' => 'Добавьте фото обеих сторон.',
			'equipment.texpasportBackRequired' => 'Добавьте фото оборотной стороны техпаспорта.',
			'equipment.front' => 'Лицевая',
			'equipment.back' => 'Оборотная',
			'weather.title' => 'Погода',
			'weather.forFarm' => ({required Object name}) => 'Для «${name}»',
			'weather.nearYou' => 'Ваш район',
			'weather.feelsLike' => ({required Object t}) => 'Ощущается как ${t}°',
			'weather.wind' => ({required Object kmh}) => 'Ветер ${kmh} км/ч',
			'weather.humidity' => ({required Object pct}) => 'Влажность ${pct}%',
			'weather.rainChance' => ({required Object pct}) => 'Вероятность дождя ${pct}%',
			'weather.nightLow' => ({required Object t}) => 'Ночью ${t}°',
			'weather.outlook' => 'Ближайшие дни',
			'weather.today' => 'Сегодня',
			'weather.tomorrow' => 'Завтра',
			'weather.noLocation' => 'Добавьте хозяйство, и мы покажем прогноз.',
			'weather.askTitle' => 'Погода',
			'weather.askBlurb' => 'Хозяйства пока нет. Использовать местоположение устройства?',
			'weather.askAction' => 'Определить местоположение',
			'weather.askDenied' => 'Доступ к местоположению не разрешён. Можно добавить хозяйство.',
			'weather.unavailable' => 'Прогноз сейчас недоступен.',
			'weather.attribution' => 'Источник: OpenWeather',
			'weather.conditionClear' => 'Ясно',
			'weather.conditionPartlyCloudy' => 'Малооблачно',
			'weather.conditionCloudy' => 'Облачно',
			'weather.conditionRain' => 'Дождь',
			'weather.conditionStorm' => 'Гроза',
			'weather.conditionSnow' => 'Снег',
			'weather.conditionFog' => 'Туман',
			'auction.title' => 'Аукцион',
			'auction.subtitle' => 'Лоты техники, урожая и скота',
			'auction.sales' => 'Аукционы',
			'auction.saleTitle' => 'Аукцион',
			'auction.upcomingSale' => 'Ближайший аукцион',
			'auction.salesEmpty' => 'Запланированных аукционов нет.',
			'auction.saleStartsIn' => 'До аукциона',
			'auction.saleEndsIn' => 'До закрытия',
			'auction.saleLots' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} лот', few: '${n} лота', many: '${n} лотов', other: '${n} лота', ), 
			'auction.saleLocation' => 'Место',
			'auction.saleInspection' => 'Осмотр',
			'auction.saleCatalogue' => 'Каталог',
			'auction.saleClosed' => 'Аукцион завершён',
			'auction.saleOpen' => 'Аукцион идёт',
			'auction.viewSale' => 'Смотреть аукцион',
			'auction.viewLots' => 'Смотреть лоты',
			'auction.lotNumber' => ({required Object n}) => 'Лот ${n}',
			'auction.inSale' => 'В аукционе',
			'auction.closesInOrder' => 'Лоты закрываются по очереди, с интервалом в несколько минут.',
			'auction.buyNow' => 'Купить сразу',
			'auction.buyNowPrice' => 'Цена «купить сразу»',
			'auction.buyNowHint' => 'Заберите сегодня, не дожидаясь аукциона. Предложение снимается после первой ставки.',
			'auction.buyNowConfirm' => ({required Object price}) => 'Купить лот за ${price}? Заказ будет создан сразу.',
			'auction.bought' => 'Куплен сразу',
			'auction.grade' => 'Состояние лота',
			'auction.gradeReparable' => 'На ходу / восстановимый',
			'auction.gradeParts' => 'На запчасти',
			'auction.gradeScrap' => 'Металлолом',
			'auction.gradeReparableHint' => 'Работает или заработает после небольшого ремонта.',
			'auction.gradePartsHint' => 'Не работает, донор для разбора.',
			'auction.gradeScrapHint' => 'Восстановлению не подлежит, продаётся по весу.',
			'auction.machine' => 'Данные техники',
			'auction.make' => 'Марка',
			'auction.model' => 'Модель',
			'auction.year' => 'Год выпуска',
			'auction.hours' => 'Моточасы',
			'auction.serialNumber' => 'Серийный номер',
			'auction.maintenance' => 'История обслуживания',
			'auction.condition' => 'Состояние основных узлов',
			'auction.conditionHint' => 'Лот прошёл независимый осмотр.',
			'auction.componentEngine' => 'Двигатель',
			'auction.componentTransmission' => 'Трансмиссия',
			'auction.componentHydraulics' => 'Гидравлика',
			'auction.componentUndercarriage' => 'Ходовая часть',
			'auction.componentCabElectrics' => 'Кабина и электрика',
			'auction.componentTyres' => 'Шины',
			'auction.ratingWorks' => 'Работает',
			'auction.ratingRepair' => 'Требует ремонта',
			'auction.ratingBroken' => 'Не работает',
			'auction.ratingUnknown' => 'Не проверялось',
			'auction.simaTitle' => 'Подтверждение через SIMA',
			'auction.simaWhy' => 'Подтвердите личность через SIMA, чтобы делать ставки. Для регистрации и просмотра это не нужно.',
			'auction.simaStart' => 'Подтвердить через SIMA',
			'auction.simaWaiting' => 'Подтвердите в приложении SIMA',
			'auction.simaCode' => ({required Object code}) => 'Код подтверждения: ${code}',
			'auction.simaConfirm' => 'Я подтвердил',
			'auction.simaDone' => 'Личность подтверждена',
			'auction.simaFailed' => 'Подтверждение не прошло. Попробуйте ещё раз.',
			'auction.simaVerified' => 'Подтверждён через SIMA',
			'auction.couldNotBuy' => 'Покупка не прошла',
			'auction.mine' => 'Мои аукционы',
			'auction.lot' => 'Лот',
			'auction.tabLive' => 'Идут',
			'auction.tabScheduled' => 'Начнутся',
			'auction.tabEnded' => 'Завершённые',
			'auction.sortEnding' => 'Скоро завершатся',
			'auction.sortNewest' => 'Новые',
			'auction.sortPriceAsc' => 'Сначала дешёвые',
			'auction.sortPriceDesc' => 'Сначала дорогие',
			'auction.searchPlaceholder' => 'Поиск лотов',
			'auction.nothingFound' => 'Лоты не найдены',
			'auction.tryDifferent' => 'Попробуйте другую категорию или запрос.',
			'auction.currentBid' => 'Текущая ставка',
			'auction.startingPrice' => 'Начальная цена',
			'auction.noBidsYet' => 'Ставок пока нет',
			'auction.bids' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} ставка', few: '${n} ставки', many: '${n} ставок', other: '${n} ставки', ), 
			'auction.bidders' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} участник', few: '${n} участника', many: '${n} участников', other: '${n} участника', ), 
			'auction.endsIn' => 'Завершится через',
			'auction.startsIn' => 'Начнётся через',
			'auction.ended' => 'Завершён',
			'auction.extended' => 'Время продлено',
			'auction.dayShort' => 'д',
			'auction.hourShort' => 'ч',
			'auction.minuteShort' => 'м',
			'auction.reserveMet' => 'Резервная цена достигнута',
			'auction.reserveNotMet' => 'Резервная цена не достигнута',
			'auction.reservePrice' => 'Резервная цена',
			'auction.placeBid' => 'Сделать ставку',
			'auction.yourMax' => 'Ваш максимум (₼)',
			'auction.yourMaxHint' => 'Система ставит только минимум, нужный для лидерства.',
			'auction.minNext' => ({required Object price}) => 'Минимум: ${price}',
			'auction.youLead' => 'Вы лидируете',
			'auction.outbid' => 'Вашу ставку перебили',
			'auction.tieLost' => 'Такая же сумма поставлена раньше',
			'auction.raised' => 'Ваш максимум повышен',
			'auction.yourMaxIs' => ({required Object price}) => 'Ваш максимум: ${price}',
			'auction.bidsFinal' => 'Ставки окончательны и не отзываются.',
			'auction.bidderAlias' => ({required Object n}) => 'Участник ${n}',
			'auction.you' => 'Вы',
			'auction.auto' => 'авто',
			'auction.history' => 'История ставок',
			'auction.noHistory' => 'Ставок пока нет.',
			'auction.showAll' => 'Показать все',
			'auction.watch' => 'Следить',
			'auction.watching' => 'Отслеживается',
			'auction.adminBrowseOnly' => 'Администратор может смотреть, но не делать ставки.',
			'auction.sellerCannotBid' => 'Нельзя делать ставки на собственный лот.',
			'auction.seller' => 'Продавец',
			'auction.hammer' => 'Итоговая цена',
			'auction.liveCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} активный лот', few: '${n} активных лота', many: '${n} активных лотов', other: '${n} активного лота', ), 
			'auction.browse' => 'Смотреть аукционы',
			'auction.won' => 'Вы выиграли аукцион',
			'auction.lost' => 'Лот продан другому участнику',
			'auction.soldTitle' => 'Лот продан',
			'auction.payBy' => ({required Object date}) => 'Оплатить до: ${date}',
			'auction.goToOrder' => 'Перейти к оплате',
			'auction.orderFromAuction' => 'Аукционный заказ',
			'auction.paymentDue' => 'Срок оплаты',
			'auction.sellerDecision' => 'Принять высшую ставку?',
			'auction.decisionUntil' => ({required Object date}) => 'Решение до: ${date}',
			'auction.acceptTopBid' => 'Принять ставку',
			'auction.acceptConfirm' => 'Принять высшую ставку? Будет создан заказ.',
			'auction.declineTopBid' => 'Отклонить',
			'auction.declineConfirm' => 'Отклонить ставку? Лот останется непроданным.',
			'auction.cancel' => 'Отменить аукцион',
			'auction.cancelConfirm' => 'Отменить этот аукцион?',
			'auction.relist' => 'Выставить снова',
			'auction.attempts' => ({required Object used, required Object allowed}) => 'Попытка ${used} из ${allowed}',
			'auction.attemptsLeft' => ({required Object n}) => 'Осталось попыток: ${n}',
			'auction.attemptsNone' => 'Попытки закончились',
			'auction.relistConfirm' => 'Выставить лот на аукцион снова?',
			'auction.couldNotBid' => 'Ставка не принята',
			'auction.statusDraft' => 'Ждёт проверки',
			'auction.statusScheduled' => 'Запланирован',
			'auction.statusLive' => 'Идёт',
			'auction.statusSold' => 'Продан',
			'auction.statusReserveNotMet' => 'Резерв не достигнут',
			'auction.statusUnsold' => 'Не продан',
			'auction.statusCancelled' => 'Отменён',
			'auction.statusUnpaid' => 'Не оплачен',
			'auction.mineSelling' => 'Продаю',
			'auction.mineBidding' => 'Участвую',
			'auction.mineWatching' => 'Слежу',
			'auction.mineEmpty' => 'Здесь пока нет лотов.',
			'auction.saleMode' => 'Способ продажи',
			'auction.saleFixed' => 'Фиксированная цена',
			'auction.saleAuction' => 'Аукцион',
			'auction.saleAuctionHint' => 'Покупатели делают ставки, побеждает наибольшая.',
			'auction.formStartingPrice' => 'Начальная цена (₼)',
			'auction.formReservePrice' => 'Резервная цена (₼)',
			'auction.formReserveHint' => 'Скрытый минимум. Оставьте пустым, если резерва нет.',
			'auction.formDuration' => 'Длительность',
			'auction.formDays' => ({required Object n}) => '${n} дн.',
			'auction.formCommission' => 'Комиссия: 5% от цены продажи, с продавца.',
			'auction.formStartsAfterApproval' => 'Аукцион начнётся после одобрения администратором.',
			'auction.formLocked' => 'Объявление нельзя изменить, пока идёт аукцион.',
			'auction.lotQuantity' => 'Размер лота',
			'auction.sellByAuction' => 'Продать на аукционе',
			'auction.formScheduledStart' => 'Время начала',
			'auction.formAfterApproval' => 'После одобрения',
			'auction.formPickTime' => 'Выбрать время',
			'auction.formOwnTiming' => 'Отдельно',
			'priceUnitOption.per_hour' => 'За час',
			'priceUnitOption.per_day' => 'За день',
			'priceUnitOption.per_hectare' => 'За гектар',
			'priceUnitOption.per_trip' => 'За рейс',
			'priceUnitOption.per_item' => 'За штуку',
			'priceUnitOption.per_kg' => 'За кг',
			'card.order' => 'Заказ',
			'news.title' => 'Аграрные новости',
			'news.subtitle' => 'Новости сельского хозяйства',
			'news.empty' => 'Новостей пока нет.',
			'news.notFound' => 'Новость не найдена.',
			'news.source' => 'Источник',
			'news.more' => 'Другие новости',
			'accountTypes.title' => 'Типы аккаунта',
			'accountTypes.hint' => 'Можно выбрать несколько.',
			'accountTypes.statusNone' => 'Нужны документы',
			'accountTypes.statusPending' => 'На проверке',
			'accountTypes.statusApproved' => 'Подтверждён',
			'accountTypes.statusRejected' => 'Отклонён',
			'accountTypes.complete' => 'Заполнить',
			'accountTypes.edit' => 'Изменить',
			'accountTypes.reason' => ({required Object reason}) => 'Причина: ${reason}',
			'accountTypes.atLeastOne' => 'Выберите хотя бы один тип аккаунта.',
			'accountTypes.drivesSelf' => 'Сам вожу',
			'ownerSetup.title' => 'Завершите профиль',
			'ownerSetup.intro' => 'Проверим, и вы увидите работы рядом.',
			'ownerSetup.businessName' => 'Название компании',
			'ownerSetup.businessNamePlaceholder' => 'Например, Агро Парк ООО',
			'ownerSetup.voen' => 'VÖEN (ИНН)',
			'ownerSetup.submit' => 'Отправить на проверку',
			'ownerSetup.sent' => 'Отправлено. На проверке.',
			'ownerSetup.addTractor' => 'Добавить трактор',
			'ownerSetup.myTractors' => 'Мои тракторы',
			'ownerSetup.kindLabel' => 'Кем вы работаете?',
			'ownerSetup.kindCompany' => 'Компания',
			'ownerSetup.kindPerson' => 'Частное лицо',
			'ownerSetup.fin' => 'ФИН',
			'ownerSetup.finHint' => '7 символов в удостоверении личности',
			'ownerSetup.idPhoto' => 'Фото удостоверения личности',
			'ownerSetup.drivesSelf' => 'Сам вожу трактор',
			'ownerSetup.drivesSelfHint' => 'Выключите, если работу делает ваш водитель.',
			'ownerSetup.licencePhoto' => 'Фото тракторного удостоверения',
			'ownerSetup.addPhoto' => 'Добавить фото',
			'ownerSetup.changePhoto' => 'Сменить фото',
			'ownerSetup.privacy' => 'Документы видит только команда Fermachi.',
			'ownerSetup.needId' => 'Добавьте фото удостоверения личности.',
			'ownerSetup.needLicence' => 'Добавьте фото водительского удостоверения.',
			'ownerSetup.sentTitle' => 'Отправлено',
			'ownerSetup.sentBody' => 'Проверяем и сообщим. Пока добавьте свой трактор.',
			'ownerSetup.later' => 'Позже',
			'operatorSetup.title' => 'Профиль оператора',
			'operatorSetup.intro' => 'После проверки владельцы смогут приглашать вас на работы.',
			'operatorSetup.machines' => 'Какую технику водите?',
			'operatorSetup.experience' => 'Опыт (лет)',
			'operatorSetup.licenceNumber' => 'Серия и номер тракторного удостоверения',
			'operatorSetup.licenceNumberHint' => 'Выдаёт Министерство сельского хозяйства, напр. SV 123456',
			'operatorSetup.licencePhoto' => 'Фото тракторного удостоверения',
			'operatorSetup.addPhoto' => 'Добавить фото',
			'operatorSetup.changePhoto' => 'Сменить фото',
			'operatorSetup.radius' => 'Как далеко готовы ездить (км)',
			'operatorSetup.available' => 'Принимаю работу',
			'operatorSetup.minRate' => 'Минимальная оплата (₼/га)',
			'operatorSetup.bio' => 'О себе',
			'operatorSetup.save' => 'Сохранить и отправить',
			'operatorSetup.saved' => 'Сохранено',
			'operatorSetup.needPhoto' => 'Добавьте фото удостоверения.',
			'operatorSetup.needLicenceNumber' => 'Укажите серию и номер удостоверения.',
			'operatorSetup.needMachine' => 'Выберите хотя бы один вид техники.',
			'operatorSetup.later' => 'Позже',
			'tractorForm.details' => 'Данные трактора',
			'tractorForm.make' => 'Марка',
			'tractorForm.model' => 'Модель',
			'tractorForm.year' => 'Год выпуска',
			'tractorForm.horsepower' => 'Лошадиные силы',
			'tractorForm.plate' => 'Госномер',
			'tractorForm.base' => 'База',
			'tractorForm.baseHint' => 'Откуда трактор выезжает на работу.',
			'tractorForm.radius' => 'Радиус работы (км)',
			'tractorForm.works' => 'Работы и цены',
			'tractorForm.worksHint' => 'Выберите работы и укажите цену.',
			'tractorForm.pricePerHa' => '₼/га',
			'tractorForm.haPerDay' => 'га/день',
			'tractorForm.reference' => ({required Object price}) => 'Обычно ${price} ₼/га',
			'tractorForm.worksCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} работа', few: '${n} работы', many: '${n} работ', other: '${n} работы', ), 
			'tractorJob.orderTitle' => 'Заказать трактор',
			'tractorJob.orderShort' => 'Заказ трактора',
			'tractorJob.stepWork' => 'Какая работа?',
			'tractorJob.referencePrice' => ({required Object price}) => 'Обычно ${price} ₼/га',
			'tractorJob.farm' => 'Хозяйство',
			'tractorJob.pickOnMap' => 'Выберите место на карте',
			'tractorJob.orPickOnMap' => 'или выберите место на карте',
			'tractorJob.hectares' => 'Площадь (га)',
			'tractorJob.hectaresHint' => 'Взята из хозяйства, можно изменить.',
			'tractorJob.window' => 'Период',
			'tractorJob.windowHint' => 'Работа должна быть выполнена в этот период. До 60 дней.',
			'tractorJob.pickDates' => 'Выбрать даты',
			'tractorJob.priceRange' => 'Цена за гектар (₼)',
			'tractorJob.priceMin' => 'От',
			'tractorJob.priceMax' => 'До',
			'tractorJob.priceHint' => 'Заполнено по обычной цене.',
			'tractorJob.notes' => 'Комментарий',
			'tractorJob.notesPlaceholder' => 'Почва, подъезд или что-то ещё важное',
			'tractorJob.submit' => 'Отправить заказ',
			'tractorJob.posted' => 'Заказ отправлен. Предложения придут.',
			'tractorJob.needFarmOrPin' => 'Выберите хозяйство или место на карте.',
			'tractorJob.needHectares' => 'Укажите площадь.',
			'tractorJob.needWindow' => 'Выберите период.',
			'tractorJob.notOpen' => 'Заказ трактора скоро откроется.',
			'tractorJob.stage.open' => 'Ищем трактор',
			'tractorJob.stage.needs_operator' => 'Выбор тракториста',
			'tractorJob.stage.awaiting_funding' => 'Ожидает оплаты',
			'tractorJob.stage.ready' => 'Готово',
			'tractorJob.stage.in_progress' => 'Идёт работа',
			'tractorJob.stage.awaiting_confirmation' => 'Ожидает подтверждения',
			'tractorJob.stage.completed' => 'Завершено',
			'tractorJob.stage.cancelled' => 'Отменено',
			'tractorJob.stage.awaiting_bank' => 'Перевод проверяется',
			'tractorJob.offers' => 'Предложения',
			'tractorJob.noOffers' => 'Предложений пока нет. Мы сообщили владельцам рядом.',
			'tractorJob.sortPrice' => 'Цена',
			'tractorJob.sortDate' => 'Раньше',
			'tractorJob.sortRating' => 'Рейтинг',
			'tractorJob.outsideRange' => 'Вне диапазона',
			'tractorJob.total' => 'Итого',
			'tractorJob.perHa' => ({required Object price}) => '${price} ₼/га',
			'tractorJob.accept' => 'Принять',
			'tractorJob.acceptTitle' => 'Принять это предложение?',
			'tractorJob.acceptBody' => 'Остальные предложения будут отклонены.',
			'tractorJob.area' => 'Площадь',
			'tractorJob.agreed' => 'Согласованная цена',
			'tractorJob.workDays' => 'Дни работы',
			'tractorJob.tractor' => 'Трактор',
			'tractorJob.owner' => 'Владелец трактора',
			'tractorJob.farmer' => 'Фермер',
			'tractorJob.proposeDates' => 'Изменить даты',
			'tractorJob.proposedDates' => ({required Object dates}) => 'Предложены новые даты: ${dates}',
			'tractorJob.agreeDates' => 'Согласен',
			'tractorJob.waitingDates' => 'Ждём ответа',
			'tractorJob.fundingDue' => ({required Object date}) => 'Оплатить до: ${date}',
			'tractorJob.nearbyTitle' => 'Работы',
			'tractorJob.nearbyEmpty' => 'Открытых работ пока нет.',
			'tractorJob.notApprovedOwner' => 'Работы появятся после подтверждения аккаунта.',
			'tractorJob.allServices' => 'Все',
			'tractorJob.distance' => ({required Object km}) => '${km} км',
			'tractorJob.farmerRange' => ({required Object min, required Object max}) => 'Фермер: ${min}–${max} ₼/га',
			'tractorJob.myRate' => ({required Object price}) => 'Ваша цена: ${price} ₼/га',
			'tractorJob.offersSoFar' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} предложение', few: '${n} предложения', many: '${n} предложений', other: '${n} предложения', ), 
			'tractorJob.sendOffer' => 'Отправить предложение',
			'tractorJob.editOffer' => 'Изменить предложение',
			'tractorJob.withdrawOffer' => 'Отозвать',
			'tractorJob.myOffer' => ({required Object price}) => 'Твоё предложение: ${price} ₼/га',
			'tractorJob.offerTractor' => 'Трактор',
			'tractorJob.tractorBusy' => 'Занят',
			'tractorJob.offerPrice' => 'Цена (₼/га)',
			'tractorJob.offerDates' => 'Дни работы',
			'tractorJob.selfOperated' => 'Сам поведу',
			'tractorJob.offerNote' => 'Комментарий',
			'tractorJob.offerSent' => 'Предложение отправлено',
			'tractorJob.noFreeTractor' => 'На эти даты нет свободного трактора.',
			'tractorJob.operator' => 'Тракторист',
			'tractorJob.findOperator' => 'Выбрать тракториста',
			'tractorJob.driveMyself' => 'Поведу сам',
			'tractorJob.operatorsEmpty' => 'В эти дни рядом нет свободных операторов.',
			'tractorJob.inviteTitle' => 'Пригласить оператора',
			'tractorJob.operatorPayPerHa' => 'Оплата оператора (₼/га)',
			'tractorJob.suggestedPay' => ({required Object price}) => 'Рекомендуем: ${price} ₼/га',
			'tractorJob.payTotal' => ({required Object total}) => 'Итого ${total} ₼',
			'tractorJob.sendInvite' => 'Отправить приглашение',
			'tractorJob.inviteSent' => 'Приглашение отправлено',
			'tractorJob.invitedOperator' => ({required Object name, required Object price}) => 'Приглашён: ${name}, ${price} ₼/га',
			'tractorJob.inviteExpires' => ({required Object time}) => 'Ждём ответа до ${time}',
			'tractorJob.cancelInvite' => 'Отменить приглашение',
			'tractorJob.experienceYears' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Опыт ${n} год', few: 'Опыт ${n} года', many: 'Опыт ${n} лет', other: 'Опыт ${n} года', ), 
			'tractorJob.minRate' => ({required Object price}) => 'От ${price} ₼/га',
			'tractorJob.operatorPay' => 'Оплата оператора',
			'tractorJob.yourPay' => 'Твоя оплата',
			'tractorJob.withdrawOperator' => 'Отказаться от работы',
			'tractorJob.withdrawOperatorTitle' => 'Отказаться от работы?',
			'tractorJob.withdrawOperatorBody' => 'Владелец трактора будет искать нового оператора.',
			'tractorJob.invitesTitle' => 'Приглашения',
			'tractorJob.invitesEmpty' => 'Приглашений пока нет.',
			'tractorJob.notApprovedOperator' => 'Приглашения придут после подтверждения аккаунта.',
			'tractorJob.decline' => 'Отказаться',
			'tractorJob.inviteAccepted' => 'Работа твоя',
			'tractorJob.phoneAfterFunding' => 'Телефон появится после оплаты.',
			'tractorJob.call' => 'Позвонить',
			'tractorJob.inviteStatus.pending' => 'Ждёт ответа',
			'tractorJob.inviteStatus.accepted' => 'Принято',
			'tractorJob.inviteStatus.declined' => 'Отклонено',
			'tractorJob.inviteStatus.expired' => 'Истекло',
			'tractorJob.inviteStatus.cancelled' => 'Отменено',
			'tractorJob.hintPickOffer' => 'Твой ход: выбери предложение.',
			'tractorJob.hintFindOperator' => 'Твой ход: выбери тракториста.',
			'tractorJob.hintWaitOperator' => 'Владелец выбирает тракториста.',
			'tractorJob.roleAll' => 'Все',
			'tractorJob.roleMine' => 'Мои заказы',
			'tractorJob.roleOwner' => 'Работы техники',
			'tractorJob.roleOperator' => 'Работы оператора',
			'tractorJob.canStartOn' => ({required Object date}) => 'Можно начать с ${date}',
			'tractorJob.capHint' => 'Больше оплаченной площади не начисляется.',
			'tractorJob.worked' => 'Выполнено',
			'tractorJob.bill' => 'Счёт',
			'tractorJob.refundBack' => 'Возвращается вам',
			'tractorJob.refunded' => 'Возвращено',
			'tractorJob.settlement' => 'Расчёт',
			'tractorJob.ownerNet' => 'Владельцу',
			'tractorJob.commission' => 'Комиссия Fermachi',
			'tractorJob.confirmWork' => 'Подтвердить работу',
			'tractorJob.reviewPerson' => ({required Object name}) => 'Отзыв: ${name}',
			'tractorJob.withdrawJob' => 'Отказаться от работы',
			'tractorJob.withdrawJobHint' => 'Работа снова откроется для предложений. Если до начала меньше 7 дней, это засчитается как нарушение.',
			'tractorJob.callFarmer' => 'Позвонить фермеру',
			'tractorJob.busyDays' => ({required Object dates}) => 'Занят: ${dates}',
			'tractorJob.payLow' => ({required Object price}) => 'Обычно платят ${price} ₼/га. За меньшее могут отказаться.',
			'tractorJob.payBelowMin' => ({required Object name, required Object price}) => '${name} просит не меньше ${price} ₼/га.',
			'tractorJob.wizStep1' => 'Какая работа нужна?',
			'tractorJob.wizStep1Sub' => 'Цены средние по рынку, за гектар.',
			'tractorJob.wizStep2' => 'Где и когда?',
			'tractorJob.wizStep3' => 'Сколько за гектар?',
			'tractorJob.wideWindow' => ({required Object range}) => '${range}. Широкое окно, больше предложений.',
			'tractorJob.change' => 'Изменить',
			'tractorJob.avgTag' => ({required Object price}) => 'Средн. ${price}',
			'tractorJob.estimate' => 'Примерно',
			'tractorJob.escrowNote' => 'Вы платите до работы. Деньги хранятся, пока она не закончена.',
			'tractorJob.pickOne' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} предложение. Выберите.', few: '${n} предложения. Выберите.', many: '${n} предложений. Выберите.', other: '${n} предложения. Выберите.', ), 
			'tractorJob.tagEarliest' => 'раньше всех',
			'tractorJob.tagCheapest' => 'дешевле всех',
			'tractorJob.tagAbove' => ({required Object price}) => 'на ${price} ₼ дороже',
			'tractorJob.agreeWith' => ({required Object name}) => 'Договориться: ${name}',
			'tractorJob.haTimes' => ({required Object ha, required Object price}) => '${ha} га × ${price} ₼',
			'tractorJob.startsOn' => ({required Object date}) => 'Начало ${date}',
			'tractorJob.moneyHeld' => ({required Object total}) => '${total} под защитой',
			'tractorJob.moneyHeldHint' => 'Выплачивается после вашего подтверждения.',
			'tractorJob.tlOffer' => 'Владелец принял',
			'tractorJob.tlOperator' => 'Тракторист назначен',
			'tractorJob.tlPaid' => 'Оплачено',
			'tractorJob.tlStart' => 'Начало работ',
			'tractorJob.tlWorking' => 'Работа идёт',
			'tractorJob.tlConfirm' => 'Фермер подтвердил',
			'tractorJob.tlDone' => 'Готово',
			'tractorJob.ownerEyebrow' => 'Владелец техники',
			'tractorJob.nearbySub' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} открытая работа', few: '${n} открытые работы', many: '${n} открытых работ', other: '${n} открытой работы', ), 
			'tractorJob.newTag' => 'Новое',
			'tractorJob.inRange' => ({required Object price}) => 'Ваши ${price} ₼ в диапазоне',
			'tractorJob.overRange' => ({required Object price, required Object diff}) => 'Ваши ${price} ₼, на ${diff} ₼ дороже',
			'tractorJob.details' => 'Подробнее',
			'tractorJob.invitedBy' => ({required Object name}) => '${name} зовёт вас',
			'tractorJob.hoursLeft' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: 'Остался ${n} час', few: 'Осталось ${n} часа', many: 'Осталось ${n} часов', other: 'Осталось ${n} часа', ), 
			'tractorJob.earnings' => 'Ваш заработок',
			'tractorJob.moneySafe' => 'Деньги защищены',
			'tractorJob.phonePrivate' => 'Фермер увидит ваш номер после оплаты.',
			'tractorJob.workLabel' => 'Работа',
			'tractorJob.whenLabel' => 'Когда',
			'adminTractor.approvalsTitle' => 'Проверка аккаунтов',
			'adminTractor.approvalsEmpty' => 'Заявок нет',
			'adminTractor.owner' => 'Владелец трактора',
			'adminTractor.operator' => 'Оператор',
			'adminTractor.company' => 'Компания',
			'adminTractor.voen' => 'VÖEN',
			'adminTractor.tractors' => 'Тракторы',
			'adminTractor.licence' => 'Удостоверение',
			'adminTractor.licenceNumber' => 'Номер удостоверения',
			'adminTractor.experience' => 'Опыт',
			'adminTractor.years' => ({required Object n}) => '${n} г.',
			_ => null,
		} ?? switch (path) {
			'adminTractor.machines' => 'Водит',
			'adminTractor.radius' => 'Радиус',
			'adminTractor.minRate' => 'Мин. оплата',
			'adminTractor.approve' => 'Подтвердить',
			'adminTractor.reject' => 'Отклонить',
			'adminTractor.rejectReason' => 'Причина',
			'adminTractor.rejectPlaceholder' => 'Например, VÖEN не совпадает',
			'adminTractor.strikes' => 'Поздние отказы',
			'adminTractor.tractorSide' => 'Тракторная часть',
			'adminTractor.waiting' => 'Ожидает',
			'adminTractor.kind' => 'Тип',
			'adminTractor.fin' => 'ФИН',
			'adminTractor.drivesSelf' => 'Водит сам',
			'adminTractor.yes' => 'Да',
			'adminTractor.no' => 'Нет',
			'adminTractor.idDocument' => 'Удостоверение личности',
			'adminTractor.licenceDocument' => 'Тракторное удостоверение',
			'adminTractor.approveBoth' => 'Подтвердить оба',
			'adminTractor.texpasport' => 'Техпаспорт',
			'adminTractor.noTexpasport' => 'Нет техпаспорта',
			'adminTractor.inactive' => 'Неактивен',
			'adminTractor.filterTractor' => 'Трактор',
			'adminTractor.editTractor' => 'Изменить трактор',
			'adminTractor.active' => 'Активен',
			'adminTractor.saved' => 'Сохранено',
			'adminTractor.noTractors' => 'Нет тракторов',
			'adminTractor.texpasportFront' => 'Лицевая сторона',
			'adminTractor.texpasportBack' => 'Оборотная сторона',
			'adminTractor.noTexpasportBack' => 'Нет оборотной стороны',
			'planning.title' => 'Планирование',
			'planning.perHa' => 'На гектар',
			'planning.price' => 'Цена',
			'planning.fuel' => 'Топливо',
			'planning.operator' => 'Оператор',
			'planning.commission' => 'Комиссия',
			'planning.net' => 'Вам остаётся',
			'planning.fuelPrice' => 'Цена топлива (₼/л)',
			'planning.usingReference' => 'Своей цены нет, взята обычная.',
			'planning.demand' => 'Спрос рядом, га',
			'planning.mine' => 'Ваши работы',
			'planning.others' => 'Взяли другие',
			'planning.open' => 'Открытые заказы',
			'planning.lastYear' => 'Прошлый год',
			'planning.forecast' => 'Прогноз',
			'planning.share' => ({required Object pct}) => 'Если взять ${pct}% открытого спроса',
			'planning.forecastHa' => 'Площадь за год',
			'planning.forecastNet' => 'Доход за год',
			'planning.capacity' => 'Загрузка тракторов',
			'planning.perMonth' => ({required Object ha}) => '${ha} га/мес',
			'planning.estimated' => 'оценка',
			'planning.noTractors' => 'Добавьте трактор для планирования.',
			'planning.noDemand' => 'В этом году рядом нет спроса.',
			'planning.notApproved' => 'Планирование откроется после подтверждения аккаунта.',
			'kiss.orderCta' => 'Вызвать трактор',
			'kiss.heroSub' => 'Владелец трактора рядом примет заказ и приедет.',
			'kiss.yourJobs' => 'Твои работы',
			'kiss.jobsEmptyFarmer' => 'Вызови трактор, и работа появится здесь.',
			'kiss.jobsEmpty' => 'Твои работы появятся здесь.',
			'kiss.nearbyNone' => 'Рядом пока нет работ',
			'kiss.ownerHeroSub' => 'Кто первым примет, тот и берёт работу.',
			'kiss.addTractorTitle' => 'Добавь свой трактор',
			'kiss.addTractorBody' => 'Добавь трактор, чтобы видеть работы рядом.',
			'kiss.addTractor' => 'Добавить трактор',
			'kiss.checkingTitle' => 'Проверяем твои документы',
			'kiss.checkingBody' => 'Обычно это занимает день. Мы сообщим.',
			'kiss.rejectedTitle' => 'Документы не приняты',
			'kiss.resend' => 'Отправить снова',
			'kiss.finishTitle' => 'Заверши профиль',
			'kiss.finishBody' => 'Отправь документы, чтобы начать.',
			'kiss.finish' => 'Завершить',
			'kiss.driverHero' => 'Води трактор и зарабатывай.',
			'kiss.invites' => 'Приглашения',
			'kiss.noInvites' => 'Пока нет приглашений',
			'kiss.whatNeeded' => 'Что нужно?',
			'kiss.where' => 'Где и сколько гектаров?',
			'kiss.when' => 'Когда?',
			'kiss.thisWeek' => 'На этой неделе',
			'kiss.nextWeek' => 'На следующей неделе',
			'kiss.pickDates' => 'Выбрать даты',
			'kiss.rangeStart' => 'Выберите первый день',
			'kiss.rangeEnd' => 'Выберите последний день',
			'kiss.rangeMax' => ({required Object n}) => 'Не больше ${n} дней',
			'kiss.choose' => 'Выбрать',
			'kiss.prevMonth' => 'Предыдущий месяц',
			'kiss.nextMonth' => 'Следующий месяц',
			'kiss.usualPrice' => ({required Object p, required Object total}) => 'Обычная цена: ${p} ₼/га · около ${total} ₼',
			'kiss.priceInfo' => 'Первый принявший владелец трактора работает по этой цене. Деньги хранятся, пока работа не закончена.',
			'kiss.send' => 'Отправить',
			'kiss.change' => 'Изменить',
			'kiss.onMap' => 'Выбрать на карте',
			'kiss.newPlace' => 'Новое место',
			'kiss.drawField' => 'Обвести поле (по желанию)',
			'kiss.pinnedPlace' => 'Место на карте',
			'kiss.openInMaps' => 'Открыть на карте',
			'kiss.place' => 'Место',
			'kiss.yourTurn' => 'Твой ход',
			'kiss.active' => 'Активные',
			'kiss.past' => 'Прошлые',
			'kiss.payCard' => ({required Object amount}) => 'Оплатить ${amount}',
			'kiss.payCardNote' => 'Деньги хранятся, пока работа не завершена.',
			'kiss.reviewTitle' => 'Как всё прошло?',
			'kiss.reviewSent' => 'Спасибо за отзыв',
			'kiss.myRole' => 'Моя роль',
			'kiss.roleQuestion' => 'Кто ты?',
			'kiss.roleHint' => 'Выбери одно. Потом можно сменить в Профиле.',
			'kiss.roleFarmer' => 'Фермер',
			'kiss.roleFarmerDesc' => 'Мне нужен трактор',
			'kiss.roleOwner' => 'Владелец трактора',
			'kiss.roleOwnerDesc' => 'У меня есть трактор',
			'kiss.roleDriver' => 'Тракторист',
			'kiss.roleDriverDesc' => 'Я вожу трактор',
			'kiss.rolePick' => 'Выбери одно',
			'kiss.drivesQuestion' => 'Водишь трактор сам?',
			'kiss.yes' => 'Да',
			'kiss.no' => 'Нет',
			'kiss.switchRoleTitle' => 'Сменить роль?',
			'kiss.switchRoleBody' => 'Главный экран изменится под новую роль.',
			'kiss.myTractors' => 'Мои тракторы',
			'kiss.missedWorks' => ({required Object works}) => 'Рядом есть работа «${works}», но ваш трактор её не выполняет.',
			'kiss.addWork' => 'Добавить трактору',
			'kiss.notOwner' => 'Ваши тракторы не видны в работах',
			'kiss.notOwnerSub' => ({required Object role}) => 'Работы видят только владельцы тракторов. Ваша роль: ${role}.',
			'kiss.becomeOwner' => 'Стать владельцем трактора',
			'kiss.news' => 'Новости',
			'kiss.weather' => 'Погода',
			'kiss.nextStep' => 'Следующий шаг',
			'kiss.waitingOffers' => 'Ждём владельца трактора. Сообщим, когда заказ примут.',
			'kiss.driverComes' => ({required Object date}) => 'Деньги в сохранности. Тракторист приедет ${date}.',
			'kiss.workGoing' => 'Работа идёт.',
			'kiss.startOn' => ({required Object date}) => 'Начни работу ${date}.',
			'kiss.finishWork' => 'Нажми, когда закончишь.',
			'kiss.doneThanks' => 'Работа завершена. Оставь отзыв.',
			'kiss.allDone' => 'Работа завершена. Спасибо!',
			'kiss.cancelled' => 'Эта работа отменена.',
			'kiss.people' => 'Участники',
			'kiss.farmer' => 'Фермер',
			'kiss.driver' => 'Тракторист',
			'kiss.call' => 'Позвонить',
			'kiss.chat' => 'Написать',
			'kiss.nearbyHero' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} работа рядом', few: '${n} работы рядом', many: '${n} работ рядом', other: '${n} работы рядом', ), 
			'kiss.now' => 'Сейчас',
			'kiss.sendTotal' => ({required Object total}) => 'Отправить · ${total}',
			'kiss.take' => 'Принять',
			'kiss.takenByOther' => 'Эту работу уже взял другой.',
			'kiss.takenYours' => 'Работа ваша. Начнёте, когда фермер оплатит.',
			'kiss.reasonTooFar' => ({required Object distance, required Object reach}) => 'Далеко: ${distance} км. Ваш трактор ездит до ${reach} км.',
			'kiss.reasonWork' => 'Ваш трактор не выполняет эту работу.',
			'kiss.reasonNoTractor' => 'Сначала добавьте трактор.',
			'kiss.reasonNotApproved' => 'Ваш аккаунт ждёт подтверждения.',
			'kiss.whatsappAsk' => 'Хотите взять эту работу? Напишите нам в WhatsApp',
			'kiss.whatsappShort' => 'Написать в WhatsApp',
			'kiss.waitingOwner' => 'Ждём владельца трактора',
			'kiss.waitingOwnerBody' => 'Приедет первый принявший заказ владелец. Мы сообщим.',
			'kiss.price' => 'Цена',
			'kiss.region' => 'Район',
			'kiss.regionPick' => 'Выберите район',
			'kiss.reasonTractorPending' => 'Ваш трактор проверяется.',
			'payMethod.title' => 'Как будете платить?',
			'payMethod.method' => 'Способ оплаты',
			'payMethod.name.cash' => 'Наличные',
			'payMethod.name.bank_transfer' => 'Банковский перевод',
			'payMethod.name.card' => 'Картой',
			'payMethod.name.farm_card' => 'Фермерской картой',
			'payMethod.cashSub' => 'Владельцу после работы',
			'payMethod.bankSub' => 'На счёт Fermachi',
			'payMethod.soon' => 'Скоро',
			'payMethod.cashNote' => 'Вы платите владельцу трактора наличными после работы.',
			'payMethod.cashCta' => 'Оплачу наличными',
			'payMethod.cashDone' => 'Выбраны наличные. Работа готова.',
			'payMethod.bankNote' => 'Переведите на этот счёт и нажмите «Я перевёл».',
			'payMethod.bankCta' => 'Я перевёл',
			'payMethod.bankDone' => 'Проверяем перевод. Сообщим, когда подтвердим.',
			'payMethod.bankMissing' => 'Реквизиты ещё не добавлены. Напишите нам.',
			'payMethod.bankName' => 'Банк',
			'payMethod.iban' => 'IBAN',
			'payMethod.recipient' => 'Получатель',
			'payMethod.voen' => 'ИНН (VÖEN)',
			'payMethod.amount' => 'Сумма',
			'payMethod.copy' => 'Копировать',
			'payMethod.copied' => 'Скопировано',
			'payMethod.awaitingBank' => 'Перевод проверяется. После подтверждения работа будет готова.',
			'payMethod.awaitingBankOther' => 'Перевод фермера проверяется.',
			'payMethod.farmerCash' => 'Оплатите владельцу наличными после работы.',
			'payMethod.ownerCash' => ({required Object rate}) => 'Фермер платит вам наличными после работы. Комиссию ${rate}% вы платите Fermachi.',
			'crew.title' => 'Операторы',
			'crew.add' => 'Добавить оператора',
			'crew.empty' => 'Добавьте водителей ваших тракторов.',
			'crew.tractors' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ru'))(n, one: '${n} трактор', few: '${n} трактора', many: '${n} тракторов', other: '${n} трактора', ), 
			'crew.allTractors' => 'Все тракторы',
			'crew.hasAccount' => 'Аккаунт есть',
			'crew.name' => 'Имя',
			'crew.surname' => 'Фамилия',
			'crew.newAccount' => 'Будет создан новый аккаунт, придёт SMS.',
			'crew.tractorsLabel' => 'Тракторы',
			'crew.assignAll' => 'Назначить на все',
			'crew.remove' => 'Удалить оператора',
			'crew.removeTitle' => 'Удалить оператора?',
			'crew.removeBody' => ({required Object name}) => '${name} больше не сможет водить ваши тракторы.',
			'crew.operators' => ({required Object names}) => 'Оператор: ${names}',
			'crew.noOperator' => 'Нет оператора',
			'crew.assign' => 'Назначить',
			'crew.company' => ({required Object name}) => 'Компания: ${name}',
			'crew.leave' => 'Покинуть',
			'crew.leaveTitle' => 'Покинуть трактор?',
			'crew.leaveBody' => 'Вы больше не сможете брать работы на этом тракторе.',
			'crew.saved' => 'Сохранено',
			_ => null,
		};
	}
}
