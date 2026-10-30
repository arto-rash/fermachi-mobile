// Shared cards.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/i18n/strings.g.dart';
import '../core/theme/tokens.dart';
import '../data/models.g.dart';
import 'icons.dart';
import 'map_picker.dart';
import 'placeholder_art.dart';
import 'ui.dart';

/// Springs down a touch when pressed: the tap wrapper for whole cards. A
/// button to screen readers (the card's own text is its label) and reachable
/// from a keyboard.
class Bouncy extends StatefulWidget {
  const Bouncy({super.key, required this.child, this.onPressed, this.scaleTo = 0.98});
  final Widget child;
  final VoidCallback? onPressed;
  final double scaleTo;
  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Semantics(
        button: widget.onPressed != null,
        child: FocusableActionDetector(
          enabled: widget.onPressed != null,
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            }),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: widget.onPressed == null ? null : (_) => setState(() => _down = true),
            onTapUp: widget.onPressed == null ? null : (_) => setState(() => _down = false),
            onTapCancel: () => setState(() => _down = false),
            onTap: widget.onPressed,
            child: AnimatedScale(
              scale: _down ? widget.scaleTo : 1,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              child: widget.child,
            ),
          ),
        ),
      );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, this.status});
  final String? status;
  @override
  Widget build(BuildContext context) => AppBadge(statusLabel(status), tone: statusTone(status));
}

const _moderationTone = {'pending': StatusTone.amber, 'approved': StatusTone.green, 'rejected': StatusTone.red};

/// Moderation state of a seller's own listing (hidden when approved).
class ModerationBadge extends StatelessWidget {
  const ModerationBadge({super.key, this.status, this.showApproved = false});
  final String? status;
  final bool showApproved;
  @override
  Widget build(BuildContext context) {
    final s = status;
    if (s == null || (s == 'approved' && !showApproved) || !_moderationTone.containsKey(s)) return const SizedBox.shrink();
    return AppBadge(context.t.tr('listingModeration.$s'), tone: _moderationTone[s]!);
  }
}

String typeLabel(Translations t, String type) => switch (type) {
      'rental' => t.listing.typeRental,
      'service' => t.listing.typeService,
      _ => t.listing.typeGoods,
    };

/// "40 ₼/ha", or "Price on request".
String priceLabel(Listing l, Translations t) {
  final price = l.price;
  if (price == null) return t.listing.priceOnRequest;
  // Imported listings carry what the price buys in `unit` ("0.25 litr").
  final suffix = (l.isExternal ?? false) ? (l.unit != null && l.unit!.isNotEmpty ? '/${l.unit}' : '') : priceUnitLabel(l.priceUnit);
  return '${fmtMoney(price, l.currency)}$suffix';
}

({Color bg, Color fg}) _tint(BuildContext context, String type) => switch (type) {
      'rental' => (bg: context.c.greenSoft, fg: context.c.green),
      'service' => (bg: context.c.blueSoft, fg: context.c.blue),
      _ => (bg: context.c.amberSoft, fg: context.c.amber),
    };

/// Listing photo, or the tinted field placeholder. Contained (never cropped)
/// by default; the E · Tarla grid cards fill their box ([cover]).
class ListingPhoto extends StatelessWidget {
  const ListingPhoto({super.key, required this.type, this.photoUrl, this.categoryPath, this.width, this.height, this.aspectRatio, this.cover = false});
  final bool cover;
  final String type;
  /// Picks the placeholder drawing (sceneFor) when there's no photo.
  final List<CategoryPathNode>? categoryPath;
  final String? photoUrl;
  final double? width, height, aspectRatio;

  @override
  Widget build(BuildContext context) {
    Widget child = photoUrl != null && photoUrl!.isNotEmpty
        ? Container(
            color: context.c.borderSoft,
            child: CachedNetworkImage(
              imageUrl: photoUrl!,
              fit: cover ? BoxFit.cover : BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              // Decode at display size: a fixed width, half the screen for grid
              // cells (aspect-ratio mode), else the full width.
              memCacheWidth: cacheW(
                context,
                width != null && width!.isFinite
                    ? width!
                    : MediaQuery.sizeOf(context).width / (aspectRatio != null ? 2 : 1),
              ),
              fadeInDuration: const Duration(milliseconds: 150),
              errorWidget: (_, _, _) => _FieldPlaceholder(tint: _tint(context, type), scene: sceneFor(type, categoryPath)),
            ),
          )
        : _FieldPlaceholder(tint: _tint(context, type), scene: sceneFor(type, categoryPath));
    child = SizedBox(width: width, height: height, child: child);
    return aspectRatio != null ? AspectRatio(aspectRatio: aspectRatio!, child: child) : child;
  }
}

/// A drawing of what the listing is, over a field, in the listing's tint
/// (placeholder_art.dart), so a photoless card isn't a grey hole.
class _FieldPlaceholder extends StatelessWidget {
  const _FieldPlaceholder({required this.tint, required this.scene});
  final ({Color bg, Color fg}) tint;
  final Scene scene;
  @override
  Widget build(BuildContext context) => FieldArt(bg: tint.bg, fg: tint.fg, scene: scene);
}

/// Full-width swipeable gallery with dots; falls back to one image or the
/// placeholder.
class ListingGallery extends StatefulWidget {
  const ListingGallery({super.key, required this.listing, this.height = 220, this.cover = false});
  final Listing listing;
  final double height;

  /// Fill the box (a full-bleed photo header) instead of showing it whole.
  final bool cover;
  @override
  State<ListingGallery> createState() => _ListingGalleryState();
}

class _ListingGalleryState extends State<ListingGallery> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    final photos = l.photos.isNotEmpty ? l.photos : (l.photoUrl != null ? [l.photoUrl!] : <String>[]);
    if (photos.length <= 1) {
      return ListingPhoto(type: l.type, categoryPath: l.categoryPath, photoUrl: photos.firstOrNull, height: widget.height, width: double.infinity, cover: widget.cover);
    }
    return SizedBox(
      height: widget.height,
      child: Stack(children: [
        Container(color: context.c.borderSoft),
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => CachedNetworkImage(imageUrl: photos[i], fit: widget.cover ? BoxFit.cover : BoxFit.contain),
        ),
        Positioned(
          bottom: widget.cover ? 36 : 8,
          left: 0,
          right: 0,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < photos.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _index ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _index ? Colors.white : Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

/// Small gold pill marking a paid-promoted listing.
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
        decoration: BoxDecoration(
          color: context.c.accent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Ionicons.star, size: 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(context.t.premium.badge, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: AppFont.xs)),
        ]),
      );
}

Widget _metaChip(BuildContext context, IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 10, color: context.c.muted),
      const SizedBox(width: 1),
      Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppFont.xs, color: context.c.muted))),
    ]);

/// E-commerce grid card: 4:3 photo, category, title, seller, price. Every
/// text row has a fixed height so a grid row lines up.
/// Grid cell height for a [ListingGridCard] of [width]: the 4:3 photo plus
/// the fixed text block below it.
/// Grid cell height for a card [width] wide: the 4:3 photo plus the text
/// block, which grows with the system text size.
double listingCardExtent(double width, [TextScaler scaler = TextScaler.noScaling]) => width * 3 / 4 + scaler.scale(140);

class ListingGridCard extends StatelessWidget {
  const ListingGridCard({super.key, required this.listing, required this.onPressed, this.ownerBadges = false, this.onOrder});
  final Listing listing;
  final VoidCallback onPressed;
  final bool ownerBadges;

  /// Shows an "Order" pill beside the price that skips the detail page.
  final VoidCallback? onOrder;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    final t = context.t;
    // Rating stays beside the price; where it is sits on the photo.
    final Widget? meta = l.ratingCount > 0
        ? Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Ionicons.star, size: 11, color: context.c.star),
            const SizedBox(width: 2),
            Text(l.ratingAvg.toStringAsFixed(1), style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: context.c.foreground)),
          ])
        : null;
    final city = l.location.cityName ?? '';
    final place = [
      if (city.isNotEmpty) city,
      if (l.distanceKm != null) '${l.distanceKm! < 10 ? l.distanceKm!.toStringAsFixed(1) : l.distanceKm!.toStringAsFixed(0)} km',
    ].join(' · ');
    return Bouncy(
      onPressed: onPressed,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.c.card,
          border: Border.all(color: context.c.border),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadow.listing,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            ListingPhoto(type: l.type, categoryPath: l.categoryPath, photoUrl: l.photoUrl, aspectRatio: 4 / 3, cover: true),
            if (l.isPremium ?? false) const Positioned(top: 8, left: 8, child: PremiumBadge())
            else if (!ownerBadges && const ['rental', 'service'].contains(l.type))
              Positioned(top: 8, left: 8, child: Tag(typeLabel(t, l.type), tone: TagTone.glass)),
            // Where it is: city and distance together, on the photo.
            if (place.isNotEmpty)
              Positioned(
                left: 8,
                bottom: 8,
                right: 8,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0x8C14180E), borderRadius: BorderRadius.circular(AppRadius.pill)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Ionicons.location, size: 11, color: context.c.onPhoto),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(place,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // A dark glass tag on the photo in both appearances: white text.
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: context.c.onPhoto)),
                      ),
                    ]),
                  ),
                ),
              ),
            if (ownerBadges)
              Positioned(
                top: 8,
                right: 8,
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  StatusBadge(status: l.status),
                  const SizedBox(height: 4),
                  ModerationBadge(status: l.approvalStatus),
                ]),
              ),
          ]),
          Expanded(
            child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(14),
                child: Text(
                  azUpper(categoryName(l.category?.name, l.category?.slug).isNotEmpty
                      ? categoryName(l.category?.name, l.category?.slug)
                      : typeLabel(t, l.type)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: context.c.primary),
                ),
              ),
              const SizedBox(height: 3),
              // One line when it fits; the price sits at the bottom either way.
              Text(l.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.foreground, height: 1.3)),
              const SizedBox(height: 3),
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(15),
                child: Text(l.provider?.name ?? l.externalStoreName ?? '',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppFont.xs, color: context.c.mutedSoft)),
              ),
              const Spacer(),
              Row(children: [
                // The price never truncates; the meta beside it gives way. With
                // an order pill there's no room for the rating (it's on the page).
                Expanded(
                  child: Text(priceLabel(l, t),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(size: 17, color: context.c.foreground)),
                ),
                const SizedBox(width: 6),
                if (onOrder != null)
                  _OrderPill(label: t.card.order, onPressed: onOrder!)
                else
                  ?meta,
              ]),
            ]),
          ),
          ),
        ]),
      ),
    );
  }
}

/// The compact round "Order" button on a marketplace card (a cart, so the
/// price keeps its room). Its own tap target: it doesn't open the listing.
class _OrderPill extends StatelessWidget {
  const _OrderPill({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        semanticLabel: label,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle),
          child: Icon(Ionicons.cartOutline, size: 16, color: context.c.primaryForeground),
        ),
      );
}

/// Row card: photo left, text right. [selected] != null = picker mode.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, required this.onPressed, this.selected});
  final Listing listing;
  final VoidCallback onPressed;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    final t = context.t;
    final place = [
      l.location.cityName,
      if (l.distanceKm != null) '${l.distanceKm!.toStringAsFixed(1)} ${t.listing.kmAway}',
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    return Bouncy(
      onPressed: onPressed,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.c.card,
          border: Border.all(
            color: selected == true ? context.c.primary : context.c.border,
            width: selected != null ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadow.card,
        ),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Stack(children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 96),
                child: ListingPhoto(type: l.type, categoryPath: l.categoryPath, photoUrl: l.photoUrl, width: 96, height: double.infinity),
              ),
              if (l.isPremium ?? false) const Positioned(top: 6, left: 6, child: PremiumBadge()),
              if (selected == true)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle),
                    child: Icon(Ionicons.checkmark, size: 14, color: context.c.primaryForeground),
                  ),
                ),
            ]),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Text(l.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.foreground)),
                    ),
                    StatusBadge(status: l.status),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    categoryName(l.category?.name, l.category?.slug).isNotEmpty ? categoryName(l.category?.name, l.category?.slug) : typeLabel(t, l.type),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppFont.sm, color: context.c.muted),
                  ),
                  const SizedBox(height: 6),
                  Row(children: [
                    Stars(value: l.ratingAvg, count: l.ratingCount, size: 12),
                    const Spacer(),
                    Text(priceLabel(l, t), style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700, color: context.c.primary)),
                  ]),
                  if (place.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _metaChip(context, Ionicons.locationOutline, place),
                  ],
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Bookings
class BookingHint {
  const BookingHint(this.label, this.icon, {required this.act});
  final String label;
  final IconData icon;

  /// true = your move (amber), false = waiting on the other side (blue).
  final bool act;
}

/// "What to do next" from the current user's side — mirrors the next-step
/// logic of the booking screen (the server-enforced state machine).
BookingHint? bookingHint(Booking b, {required bool asCustomer, required Translations t}) {
  if (b.kind == 'tractor_job') return _tractorHint(b, t);
  final isOrder = b.kind == 'order';
  final terminal = b.status == 'completed' || b.status == 'cancelled' || b.status == 'declined';
  final agreed = b.agreedPrice != null;
  final funded = b.isFunded ?? false;
  final providerDone = b.providerDoneAt != null;
  final customerDone = b.customerDoneAt != null;
  final inEscrow = funded && !(b.isPaid ?? false) && !terminal;
  final canFund = asCustomer && agreed && !funded && !terminal && const ['accepted', 'scheduled', 'in_progress'].contains(b.status);
  final canConfirmDone = asCustomer &&
      funded &&
      providerDone &&
      !customerDone &&
      !terminal &&
      (isOrder ? (b.status == 'accepted' || b.status == 'scheduled') : b.status == 'in_progress');

  if (b.status == 'completed') {
    return (b.hasMyReview ?? false) ? null : BookingHint(t.booking.leaveReview, Ionicons.starOutline, act: true);
  }
  if (terminal) return null;
  if (asCustomer) {
    if (b.status == 'pending') return BookingHint(t.booking.nextWaitingAccept, Ionicons.hourglassOutline, act: false);
    if (!agreed) return BookingHint(t.booking.nextAgreePrice, Ionicons.pricetagOutline, act: true);
    if (canFund) return BookingHint(t.booking.nextFund, Ionicons.cardOutline, act: true);
    if (canConfirmDone) return BookingHint(t.booking.nextConfirm, Ionicons.checkmarkDoneOutline, act: true);
    if (inEscrow) return BookingHint(t.booking.nextWaitingWork, Ionicons.syncOutline, act: false);
    return null;
  }
  if (b.status == 'pending') return BookingHint(t.booking.nextReviewRequest, Ionicons.readerOutline, act: true);
  if (!agreed) return BookingHint(t.booking.nextAgreePrice, Ionicons.pricetagOutline, act: true);
  if (!funded) return BookingHint(t.booking.nextWaitingPayment, Ionicons.hourglassOutline, act: false);
  if (providerDone && !customerDone) return BookingHint(t.booking.nextWaitingCustomerConfirm, Ionicons.hourglassOutline, act: false);
  return BookingHint(t.booking.nextDoWork, Ionicons.constructOutline, act: true);
}

/// A tractor job's next step, by its stage and my side of it.
BookingHint? _tractorHint(Booking b, Translations t) {
  final j = t.tractorJob;
  final role = b.myRole;
  switch (b.stage) {
    case 'open':
      // First come, first served: the farmer waits for a taker.
      return role == 'customer' ? BookingHint(j.stage['open'] ?? '', Ionicons.hourglassOutline, act: false) : null;
    case 'needs_operator':
      return role == 'provider'
          ? BookingHint(j.hintFindOperator, Ionicons.personAddOutline, act: true)
          : BookingHint(j.hintWaitOperator, Ionicons.hourglassOutline, act: false);
    case 'awaiting_funding':
      return role == 'customer'
          ? BookingHint(t.booking.nextFund, Ionicons.cardOutline, act: true)
          : BookingHint(t.booking.nextWaitingPayment, Ionicons.hourglassOutline, act: false);
    case 'awaiting_bank':
      return role == 'customer'
          ? BookingHint(t.payMethod.awaitingBank, Ionicons.hourglassOutline, act: false)
          : BookingHint(t.payMethod.awaitingBankOther, Ionicons.hourglassOutline, act: false);
    case 'ready':
      // Cash is paid after the work: nothing is held.
      if (role == 'customer' && b.paymentMethod == 'cash') return BookingHint(j.stage['ready'] ?? '', Ionicons.calendarOutline, act: false);
      return role == 'customer'
          ? BookingHint(t.booking.nextWaitingWork, Ionicons.syncOutline, act: false)
          : BookingHint(t.booking.nextDoWork, Ionicons.constructOutline, act: true);
    case 'in_progress':
      if (role == 'customer' && b.paymentMethod == 'cash') return BookingHint(t.kiss.workGoing, Ionicons.syncOutline, act: false);
      return role == 'customer'
          ? BookingHint(t.booking.nextWaitingWork, Ionicons.syncOutline, act: false)
          : BookingHint(t.booking.nextDoWork, Ionicons.constructOutline, act: true);
    case 'awaiting_confirmation':
      return role == 'customer'
          ? BookingHint(t.booking.nextConfirm, Ionicons.checkmarkDoneOutline, act: true)
          : BookingHint(t.booking.nextWaitingCustomerConfirm, Ionicons.hourglassOutline, act: false);
    case 'completed':
      return (b.hasMyReview ?? false) ? null : BookingHint(t.booking.leaveReview, Ionicons.starOutline, act: true);
  }
  return null;
}

Widget _iconLine(BuildContext context, IconData icon, String text, {Color? iconColor, double size = 12, TextStyle? style}) => Text.rich(
      TextSpan(children: [
        WidgetSpan(alignment: PlaceholderAlignment.middle, child: Icon(icon, size: size, color: iconColor ?? context.c.muted)),
        TextSpan(text: ' $text'),
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style ?? TextStyle(fontSize: AppFont.sm, color: context.c.muted),
    );

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, this.asCustomer = true, required this.onPressed});
  final Booking booking;
  final bool asCustomer;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final t = context.t;
    final counterparty = asCustomer ? b.provider : b.customer;
    final price = b.finalPrice ?? (b.kind == 'tractor_job' ? b.agreedPrice ?? b.offeredTotal : b.quotedPrice);
    final hint = bookingHint(b, asCustomer: asCustomer, t: t);
    final cat = categoryName(b.category?.name, b.category?.slug);
    final title = b.listing?.title ?? (cat.isNotEmpty ? cat : (b.kind == 'order' ? t.booking.order : t.booking.booking));
    return Bouncy(
      onPressed: onPressed,
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: AppFont.sm, color: context.c.muted, fontWeight: FontWeight.w600),
                  children: [
                    TextSpan(text: '#${b.reference}  ·  '),
                    TextSpan(
                      text: asCustomer ? t.bookings.buying : t.bookings.selling,
                      style: TextStyle(color: asCustomer ? context.c.blue : context.c.green),
                    ),
                  ],
                ),
              ),
            ),
            StatusBadge(status: b.status),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.foreground)),
                const SizedBox(height: 2),
                if (b.farm != null)
                  _iconLine(context, Ionicons.mapOutline, b.farm!.name)
                else if (b.quantity != null)
                  _iconLine(context, Ionicons.cubeOutline, '${t.booking.quantity} ${_trim(b.quantity!)}'),
              ]),
            ),
            if (price != null)
              Text(fmtMoney(price, b.currency), style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.primary)),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Container(height: 1, color: context.c.border),
          const SizedBox(height: AppSpacing.sm),
          Row(children: [
            if (counterparty != null)
              Expanded(
                child: Row(children: [
                  Avatar(name: counterparty.name, uri: counterparty.avatarUrl, size: 26),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(counterparty.name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppFont.sm, color: context.c.foreground)),
                  ),
                ]),
              )
            else
              Expanded(child: Text(asCustomer ? t.booking.waitingForProvider : '–', style: TextStyle(fontSize: AppFont.sm, color: context.c.muted))),
            _iconLine(context, Ionicons.calendarOutline, fmtDateTime(b.scheduledFor), size: 11, style: TextStyle(fontSize: AppFont.xs, color: context.c.muted)),
          ]),
          if (hint != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
              decoration: BoxDecoration(
                color: hint.act ? context.c.amberSoft : context.c.blueSoft,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(children: [
                Icon(hint.icon, size: 14, color: hint.act ? context.c.amber : context.c.blue),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(hint.label,
                      style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: hint.act ? context.c.amber : context.c.blue)),
                ),
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}

String _trim(num n) => n == n.roundToDouble() ? n.round().toString() : n.toString();

class FarmCard extends StatelessWidget {
  const FarmCard({super.key, required this.farm, this.onPressed, this.onEdit});
  final Farm farm;
  final VoidCallback? onPressed;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final where = [farm.address, farm.regionLabel ?? farm.region].whereType<String>().where((s) => s.isNotEmpty).join(', ');
    return Bouncy(
      onPressed: onPressed,
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text(farm.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w700, color: context.c.foreground)),
            ),
            if (farm.sizeHectares != null)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Text('${_trim(farm.sizeHectares!)} ha', style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w700, color: context.c.primary)),
              ),
            if (onEdit != null)
              Pressable(
                onPressed: onEdit,
                semanticLabel: t.farms.editFarm,
                child: Padding(padding: EdgeInsets.all(4), child: Icon(Ionicons.createOutline, size: 20, color: context.c.muted)),
              ),
          ]),
          const SizedBox(height: 6),
          _iconLine(context, Ionicons.locationOutline, where.isNotEmpty ? where : t.book.locationSet),
          if (farm.primaryCrop != null) ...[
            const SizedBox(height: 6),
            _iconLine(context, Ionicons.leafOutline, titleCase(farm.primaryCrop), iconColor: context.c.primary),
          ],
          if (farm.sectors != null && farm.sectors!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final s in farm.sectors!)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
                  decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(mdi(s.icon), size: 12, color: context.c.primary),
                    const SizedBox(width: 4),
                    Text(sectorName(s.name, s.slug), style: TextStyle(fontSize: AppFont.xs, fontWeight: FontWeight.w600, color: context.c.primary)),
                  ]),
                ),
            ]),
          ],
          if (farm.boundary != null) ...[
            const SizedBox(height: AppSpacing.xs + 6),
            MapPicker(
              mode: MapMode.polygon,
              readOnly: true,
              centerLat: farm.latitude,
              centerLng: farm.longitude,
              initialBoundary: farm.boundary!.toJson(),
              height: 160,
            ),
          ],
        ]),
      ),
    );
  }
}

class ConversationRow extends StatelessWidget {
  const ConversationRow({super.key, required this.conversation, this.meId, required this.onPressed});
  final Conversation conversation;
  final int? meId;
  final VoidCallback onPressed;

  /// "Sən: Sabah gəlirəm", "📷 Şəkil", or nothing for an empty chat.
  String _preview(Translations t, ConversationLastMessage? m) {
    if (m == null) return '';
    final body = (m.body ?? '').trim();
    final text = body.isNotEmpty ? body : (m.hasAttachment ? '📷 ${t.messages.photo}' : '');
    if (text.isEmpty) return '';
    return m.senderId == meId ? t.messages.mine(text: text) : text;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final others = (conversation.participants ?? const <User>[]).where((p) => p.id != meId).toList();
    final names = others.map((o) => o.name).where((n) => n.isNotEmpty).join(', ');
    final title = names.isNotEmpty ? names : (conversation.subject ?? t.messages.conversation);
    final lead = others.firstOrNull;
    final unread = conversation.unreadCount ?? 0;
    return Bouncy(
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(children: [
          Avatar(name: lead?.name ?? title, uri: lead?.avatarUrl, size: 46),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: AppFont.base, fontWeight: unread > 0 ? FontWeight.w800 : FontWeight.w700, color: context.c.foreground)),
              const SizedBox(height: 2),
              // The newest message, as any chat list shows it.
              Text(_preview(t, conversation.lastMessage),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.sm,
                    color: unread > 0 ? context.c.foreground : context.c.muted,
                    fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                  )),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(relative(conversation.lastMessageAt),
                style: TextStyle(
                  fontSize: AppFont.xs,
                  color: unread > 0 ? context.c.primary : context.c.muted,
                  fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w400,
                )),
            if (unread > 0) ...[
              const SizedBox(height: 4),
              Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: context.c.primary, borderRadius: BorderRadius.circular(10)),
                child: Text(unread > 99 ? '99+' : '$unread', style: TextStyle(color: context.c.primaryForeground, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ],
          ]),
        ]),
      ),
    );
  }
}
