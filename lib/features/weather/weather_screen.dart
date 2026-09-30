import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/format_tables.g.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/ui.dart';
import 'farm_weather.dart';
import '../../app/routes.dart';

String _deg(double v) => '${v.round()}°';

/// The forecast in full for the member's land.
class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final at = ref.watch(weatherAtProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.weather.title)),
      body: QueryBuilder<Weather?>(
        queryKey: Qk.weather(at.params),
        fetch: () => WeatherApi.get(lat: at.lat, lng: at.lng),
        staleTime: const Duration(minutes: 30),
        builder: (context, q) {
          if (q.loading) return const LoadingView();
          final w = q.data;
          if (w == null) {
            final needsLocation = !at.has;
            return EmptyState(
              icon: Ionicons.cloudyOutline,
              title: t.weather.unavailable,
              message: at.denied ? t.weather.askDenied : t.weather.askBlurb,
              action: needsLocation && !at.denied
                  ? AppButton(t.weather.askAction, icon: Ionicons.navigateOutline, loading: at.asking, onPressed: () => ref.read(weatherAtProvider.notifier).ask())
                  : AppButton(t.profile.myFarms, icon: Ionicons.mapOutline, onPressed: () => context.push(Routes.farms)),
            );
          }
          String dayName(String iso, int i) {
            if (i == 0) return t.weather.today;
            if (i == 1) return t.weather.tomorrow;
            final d = DateTime.tryParse(iso);
            return d == null ? iso : kWeekdaysShort[Fmt.locale]![d.weekday % 7];
          }

          const muted = TextStyle(fontSize: AppFont.sm, color: AppColors.muted);
          const gap = SizedBox(height: AppSpacing.md);
          return ListView(padding: const EdgeInsets.all(AppSpacing.lg), children: [
            Text(w.place != null ? t.weather.forFarm(name: w.place!) : t.weather.nearYou, style: muted),
            gap,
            AppCard(
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.lg)),
                  child: Icon(conditionIcon(w.condition), size: 28, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_deg(w.temperatureC), style: const TextStyle(fontSize: AppFont.xxl, fontWeight: FontWeight.w800)),
                    Text('${conditionLabel(t, w.condition)} · ${t.weather.feelsLike(t: w.feelsLikeC.round())}', style: muted),
                  ]),
                ),
              ]),
            ),
            gap,
            // The advice is why this screen is worth opening.
            AppCard(
              child: Row(children: [
                const Icon(Ionicons.informationCircleOutline, size: 18, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(w.advice.message, style: const TextStyle(fontSize: AppFont.base, fontWeight: FontWeight.w700))),
              ]),
            ),
            gap,
            AppCard(
              child: Wrap(spacing: AppSpacing.lg, runSpacing: AppSpacing.sm, children: [
                Text(t.weather.wind(kmh: w.windKmh.round()), style: muted),
                Text(t.weather.humidity(pct: w.humidity), style: muted),
                if (w.days.isNotEmpty) Text(t.weather.nightLow(t: w.days.first.minC.round()), style: muted),
              ]),
            ),
            if (w.days.isNotEmpty) ...[
              gap,
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                    child: Text(t.weather.outlook, style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700)),
                  ),
                  for (final (i, d) in w.days.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.borderSoft))),
                      child: Row(children: [
                        SizedBox(width: 72, child: Text(dayName(d.date, i), style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700))),
                        Icon(conditionIcon(d.condition), size: 18, color: AppColors.primary),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(d.rainChance > 0 ? t.weather.rainChance(pct: d.rainChance) : conditionLabel(t, d.condition),
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                        ),
                        Text(_deg(d.maxC), style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w700)),
                        const SizedBox(width: AppSpacing.md),
                        Text(_deg(d.minC), style: muted),
                      ]),
                    ),
                ]),
              ),
            ],
            gap,
            // The provider's free tier requires saying where it came from.
            Text(t.weather.attribution, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft)),
          ]);
        },
      ),
    );
  }
}
