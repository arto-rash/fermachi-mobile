import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/cards.dart';
import 'farm_weather.dart';

/// Today's weather for the member's land: leads with the advice line. Offers
/// the phone's location when the account knows of none; renders nothing when
/// there's nothing to show.
class WeatherBanner extends ConsumerWidget {
  const WeatherBanner({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final at = ref.watch(weatherAtProvider);
    return QueryBuilder<Weather?>(
      queryKey: Qk.weather(at.params),
      fetch: () => WeatherApi.get(lat: at.lat, lng: at.lng),
      // The API caches for half an hour.
      staleTime: const Duration(minutes: 30),
      builder: (context, q) {
        final data = q.data;
        if (data == null) {
          final needsLocation = !q.loading && !at.has;
          if (!needsLocation || at.denied) return const SizedBox.shrink();
          return _shell(context,
            onPressed: () => ref.read(weatherAtProvider.notifier).ask(),
            icon: at.asking ? Ionicons.navigate : Ionicons.navigateOutline,
            title: t.weather.askTitle,
            subtitle: t.weather.askBlurb,
          );
        }
        final where = data.place ?? t.weather.nearYou;
        return _shell(context,
          onPressed: onPressed,
          icon: adviceIcon(data.advice.key, data.condition),
          title: '${data.temperatureC.round()}° ${conditionLabel(t, data.condition)}',
          subtitle: '$where · ${data.advice.message}',
        );
      },
    );
  }

  Widget _shell(BuildContext context, {required VoidCallback onPressed, required IconData icon, required String title, required String subtitle}) => Bouncy(
        onPressed: onPressed,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.c.card,
            border: Border.all(color: context.c.border),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadow.card,
          ),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: context.c.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
              child: Icon(icon, size: 22, color: context.c.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontSize: AppFont.md, fontWeight: FontWeight.w800, color: context.c.foreground)),
                const SizedBox(height: 2),
                Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: AppFont.sm, color: context.c.muted)),
              ]),
            ),
            Icon(Ionicons.chevronForward, size: 20, color: context.c.mutedSoft),
          ]),
        ),
      );
}
