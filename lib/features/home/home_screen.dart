import 'package:flutter/material.dart';
import 'package:fermachi/core/tour.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../../app/layout.dart';
import '../../app/routes.dart';
import '../../core/auth.dart';
import '../../core/i18n/locale.dart';
import '../../core/photos.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/role.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../data/models.g.dart';
import '../../widgets/header_actions.dart';
import '../../widgets/photo_header.dart';
import '../../widgets/ui.dart';
import '../tractor/job_card.dart';
import '../tractor/operator_hire.dart' show InviteCard;
import '../tractor/tractor_job_screens.dart' show MissedWorksCard, NearbyJobRow;
import 'banners.dart' show BannerCarousel;
import 'home_extras.dart';

/// Əsas (KISS): one photo hero with the role's next step, then only what that
/// role needs. Farmer: "Traktor çağır", my jobs, the season's works. Owner:
/// the jobs nearby to offer on (or adding a tractor / the approval status),
/// my jobs. Driver: invites, my jobs. Guest: the farmer's view, ordering
/// starts with signing up. (Admins land on their console: see the router.)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: QueryBuilder<TractorCatalog>(
        queryKey: const ['tractor-catalog'],
        fetch: TractorApi.catalog,
        builder: (context, cq) {
          final role = roleOf(user);
          final status = roleStatus(user);
          final ready = user != null && status == 'approved';
          return RefreshIndicator(
            color: context.c.primary,
            onRefresh: () async {
              queryClient.invalidate(const ['bookings']);
              queryClient.invalidate(const ['tractor-nearby']);
              queryClient.invalidate(const ['tractor-invites']);
              queryClient.invalidate(Qk.equipment);
              queryClient.invalidate(Qk.banners);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: switch (role) {
                AppRole.owner when ready => _OwnerHome(catalog: cq.data, height: width >= 600 ? 380 : 330),
                AppRole.driver when ready => _DriverHome(catalog: cq.data, height: width >= 600 ? 380 : 330),
                AppRole.owner || AppRole.driver => _SetupHome(user: user!, height: width >= 600 ? 420 : 380),
                AppRole.farmer => _FarmerHome(catalog: cq.data, signedIn: user != null, height: width >= 600 ? 420 : 380),
              },
            ),
          );
        },
      ),
    );
  }
}

/// The photo top every role shares: the wordmark, the weather, the bell.
class _Hero extends ConsumerWidget {
  const _Hero({required this.asset, required this.height, required this.title, this.subtitle, this.actions, required this.sheet});
  final String asset;
  final double height;
  final String title;
  final String? subtitle;
  final Widget? actions;
  final Widget sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authProvider).user != null;
    return PhotoHeader(
      asset: asset,
      alignment: const Alignment(0.1, 0),
      height: height,
      leading: Text('fermachi', style: displayStyle(size: 24, color: context.c.onPhoto)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (signedIn) ...const [WeatherChip(), SizedBox(width: 6), TourTarget(id: 'notifications', child: NotificationBell(glass: true))],
        ],
      ),
      title: title,
      subtitle: subtitle,
      actions: actions == null ? null : TourTarget(id: 'home.main', child: actions!),
      sheet: ContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg + 4, 0, AppSpacing.lg + 4, 110),
          // The admin's promo banners first, for every role.
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const BannerCarousel(), sheet]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Farmer / guest

class _FarmerHome extends StatelessWidget {
  const _FarmerHome({required this.catalog, required this.signedIn, required this.height});
  final TractorCatalog? catalog;
  final bool signedIn;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final open = catalog?.enabled ?? true;
    void order([TractorService? w]) =>
        context.push(!signedIn ? Routes.register : (w == null ? Routes.tractorOrder : Routes.tractorOrderFor(w.categoryId)));
    return _Hero(
      asset: Photos.hero,
      height: height,
      title: t.home.heroTitle,
      subtitle: t.kiss.heroSub,
      actions: open ? AppButton(t.kiss.orderCta, variant: ButtonVariant.accent, icon: Icons.agriculture, large: true, onPressed: order) : null,
      sheet: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (signedIn) ...[_MyJobs(catalog: catalog), const SizedBox(height: AppSpacing.lg)],
        if (catalog != null && open) SeasonRow(catalog: catalog!, onOrder: order),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Owner

class _OwnerHome extends StatelessWidget {
  const _OwnerHome({required this.catalog, required this.height});
  final TractorCatalog? catalog;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final k = t.kiss;
    return QueryBuilder<List<Equipment>>(
      queryKey: Qk.equipment,
      fetch: EquipmentApi.list,
      builder: (context, eq) => QueryBuilder<NearbyJobs>(
        queryKey: const ['tractor-nearby', null],
        fetch: () => TractorApi.nearby(),
        refetchInterval: const Duration(seconds: 60),
        builder: (context, q) {
          final hasTractor = (eq.data ?? const <Equipment>[]).any((e) => e.typeSlug == 'tractor');
          final jobs = q.data?.jobs ?? const <Booking>[];
          final missed = q.data?.missedWorks ?? const <MissedWork>[];
          final noTractor = eq.data != null && !hasTractor;
          return _Hero(
            asset: Photos.hero,
            height: height,
            title: noTractor ? k.addTractorTitle : (jobs.isEmpty ? k.nearbyNone : k.nearbyHero(n: jobs.length)),
            subtitle: noTractor ? k.addTractorBody : k.ownerHeroSub,
            actions: noTractor
                ? AppButton(k.addTractor, variant: ButtonVariant.accent, icon: Ionicons.add, large: true, onPressed: () => context.push(Routes.newEquipment))
                : null,
            sheet: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // The hero already says when there are none.
              if (!noTractor && (jobs.isNotEmpty || q.loading)) ...[
                _SectionTitle(t.tractorJob.nearbyTitle, onAll: jobs.isEmpty ? null : () => context.push(Routes.tractorNearby)),
                if (q.loading && q.data == null)
                  const SizedBox(height: 120, child: LoadingView())
                else
                  for (final j in jobs.take(5))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: NearbyJobRow(job: j, catalog: catalog, withOffer: true),
                    ),
                const SizedBox(height: AppSpacing.md),
              ],
              // No job fits, but some in reach ask for a work my tractors don't do.
              if (!noTractor && jobs.isEmpty && missed.isNotEmpty) ...[
                MissedWorksCard(works: missed),
                const SizedBox(height: AppSpacing.lg),
              ],
              _MyJobs(catalog: catalog),
              const SizedBox(height: AppSpacing.lg),
              Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
                AppButton(k.myTractors, small: true, variant: ButtonVariant.outline, icon: Icons.agriculture,
                    onPressed: () => context.push(Routes.equipment)),
                AppButton(t.planning.title, small: true, variant: ButtonVariant.outline, icon: Ionicons.calendarOutline,
                    onPressed: () => context.push(Routes.tractorPlanning)),
              ]),
            ]),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Driver

class _DriverHome extends StatelessWidget {
  const _DriverHome({required this.catalog, required this.height});
  final TractorCatalog? catalog;
  final double height;

  @override
  Widget build(BuildContext context) {
    final k = context.t.kiss;
    return QueryBuilder<List<OperatorInvite>>(
      queryKey: const ['tractor-invites'],
      fetch: TractorApi.invites,
      refetchInterval: const Duration(seconds: 30),
      builder: (context, q) {
        final live = (q.data ?? const <OperatorInvite>[]).where((i) => i.status == 'pending').toList();
        return _Hero(
          asset: Photos.hero,
          height: height,
          title: k.driverHero,
          subtitle: live.isEmpty ? k.noInvites : '${k.invites}: ${live.length}',
          sheet: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _SectionTitle(k.invites),
            if (q.loading && q.data == null)
              const SizedBox(height: 120, child: LoadingView())
            else if (live.isEmpty)
              _Empty(text: k.noInvites)
            else
              for (final i in live) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: InviteCard(invite: i)),
            const SizedBox(height: AppSpacing.md),
            _MyJobs(catalog: catalog),
          ]),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Owner / driver not approved yet

class _SetupHome extends StatelessWidget {
  const _SetupHome({required this.user, required this.height});
  final User user;
  final double height;

  @override
  Widget build(BuildContext context) {
    final k = context.t.kiss;
    final owner = roleOf(user) == AppRole.owner;
    final status = roleStatus(user);
    final reason = owner ? user.ownerRejectionReason : user.operatorRejectionReason;
    final setup = owner ? Routes.ownerSetup : Routes.operatorSetup;
    final (title, sub, cta) = switch (status) {
      'pending' => (k.checkingTitle, k.checkingBody, null),
      'rejected' => (k.rejectedTitle, (reason ?? '').isEmpty ? k.finishBody : reason!, k.resend),
      _ => (k.finishTitle, k.finishBody, k.finish),
    };
    return _Hero(
      asset: Photos.hero,
      height: height,
      title: title,
      subtitle: sub,
      actions: cta == null ? null : AppButton(cta, variant: ButtonVariant.accent, large: true, onPressed: () => context.push(setup)),
      sheet: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // An owner can add the tractor while the papers are checked.
        if (owner && status == 'pending')
          QueryBuilder<List<Equipment>>(
            queryKey: Qk.equipment,
            fetch: EquipmentApi.list,
            builder: (context, eq) {
              if (eq.data == null || eq.data!.any((e) => e.typeSlug == 'tractor')) return const SizedBox.shrink();
              return AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(k.addTractorTitle, style: context.tt.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  MutedText(k.addTractorBody),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(k.addTractor, icon: Ionicons.add, full: true, onPressed: () => context.push(Routes.newEquipment)),
                ]),
              );
            },
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Shared

/// "Sənin işlərin": my tractor jobs still going, mine-to-act first.
class _MyJobs extends StatelessWidget {
  const _MyJobs({required this.catalog});
  final TractorCatalog? catalog;

  static const _filters = {'kind': 'tractor_job', 'per_page': 20};

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return QueryBuilder<ApiPage<Booking>>(
      queryKey: [...Qk.bookings(_filters), 'home'],
      fetch: () => BookingApi.list(_filters),
      refetchInterval: const Duration(seconds: 60),
      builder: (context, q) {
        final going = (q.data?.data ?? const <Booking>[])
            .where((b) => b.stage != 'cancelled' && !(b.stage == 'completed' && b.hasMyReview == true))
            .toList()
          ..sort((a, b) => (isMyTurn(b, t) ? 1 : 0) - (isMyTurn(a, t) ? 1 : 0));
        if (going.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _SectionTitle(t.kiss.yourJobs, onAll: () => context.go(Routes.bookings)),
          for (final b in going.take(5))
            Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: TractorJobCard(job: b, catalog: catalog)),
        ]);
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.onAll});
  final String text;
  final VoidCallback? onAll;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(children: [
          Expanded(child: Text(text, style: context.tt.titleLarge)),
          if (onAll != null) TextLink(context.t.common.all, onPressed: onAll!),
        ]),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(color: context.c.surface2, borderRadius: BorderRadius.circular(18)),
        child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.c.subtle)),
      );
}
