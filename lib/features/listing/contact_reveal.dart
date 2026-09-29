import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/ui.dart';

/// "Show contact" for an imported listing. Fetched on the press, never with
/// the listing, so the catalogue can't be harvested for a phone book.
class ContactReveal extends StatefulWidget {
  const ContactReveal({super.key, required this.listingId});
  final int listingId;
  @override
  State<ContactReveal> createState() => _ContactRevealState();
}

class _ContactRevealState extends State<ContactReveal> {
  ListingContact? _contact;
  bool _pending = false, _error = false;

  Future<void> _reveal() async {
    setState(() {
      _pending = true;
      _error = false;
    });
    try {
      final c = await DiscoveryApi.contact(widget.listingId);
      setState(() => _contact = c);
    } catch (_) {
      setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  void _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = _contact;
    const gap = SizedBox(height: AppSpacing.sm);
    if (c == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        AppButton(t.external.showContact, icon: Ionicons.callOutline, full: true, loading: _pending, onPressed: _reveal),
        gap,
        Text(_error ? t.external.somethingWrong : t.external.contactHint,
            textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted)),
      ]);
    }
    final nothing = c.phones.isEmpty && c.email == null && c.website == null;
    final items = <Widget>[
      if (nothing)
        Text(t.external.noContact, textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.sm, color: AppColors.muted)),
      for (final p in c.phones)
        p.tel != null
            ? AppButton(p.display, full: true, onPressed: () => _open('tel:${p.tel}'))
            // Short codes and typos exist upstream: show text, not a dead button.
            : Text(p.display,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.foreground)),
      if (c.email != null)
        AppButton(c.email!, icon: Ionicons.mailOutline, variant: ButtonVariant.outline, full: true, onPressed: () => _open('mailto:${c.email}')),
      if (c.website != null)
        AppButton(c.website!.replaceFirst(RegExp(r'^https?://'), ''),
            icon: Ionicons.globeOutline, variant: ButtonVariant.outline, full: true, onPressed: () => _open(c.website!)),
      if ((c.address ?? '').isNotEmpty)
        Text(c.address!, textAlign: TextAlign.center, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted)),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < items.length; i++) ...[if (i > 0) gap, items[i]],
    ]);
  }
}
