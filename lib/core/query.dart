// Server data on Riverpod.
//
// Every query key is one provider (a family keyed by the key string), so the
// state, the poll and the retries are shared by every widget that shows it:
// two badges on two tabs mean one request, not two. A provider:
//  - refetches when the app language changes (the API localises text);
//  - polls only while something visible is listening and the app is in the
//    foreground (Riverpod pauses listeners of offstage tabs and covered pages);
//  - keeps its data for 5 minutes after the last listener leaves, so going
//    back shows it at once, then disposes.
//
// Screens use [QueryBuilder] / [InfiniteQueryBuilder] with a key and a fetch
// function; mutations call `queryClient.invalidate(prefix)` like TanStack's
// `invalidateQueries`.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;

import '../data/api.dart';
import 'api/api_error.dart';
import 'i18n/locale.dart';

/// Default freshness (a mounting screen refetches data older than this).
const Duration kStaleTime = Duration(seconds: 30);

/// How long data outlives its last listener.
const Duration kCacheTime = Duration(minutes: 5);

String keyOf(List<Object?> key) => key.map((e) => '$e').join('/');

/// Retry policy for the app's container: network trouble and 5xx retry with
/// backoff (3 tries); a 4xx is an answer, not a glitch.
Duration? queryRetry(int retryCount, Object error) {
  if (retryCount >= 3) return null;
  final status = error is ApiError ? error.status : null;
  if (status != null && status > 0 && status < 500) return null; // 0 = no response
  return Duration(milliseconds: 400 * (1 << retryCount));
}

// ---------------------------------------------------------------- lifecycle
/// Shared by both notifiers: cache time, polling, foreground-only.
mixin _Lifecycle<S> on AsyncNotifier<S> {
  String get key;
  Duration? get interval;

  DateTime? fetchedAt;
  Timer? _poll, _gc;
  KeepAliveLink? _alive;
  AppLifecycleListener? _app;
  bool _listening = true;

  void _setUp() {
    _registry[key] = this;
    ref.watch(localeProvider);
    // Riverpod resets keep-alive links and ref listeners on every rebuild,
    // so all of this is set up again each time.
    _alive = ref.keepAlive();
    ref.onCancel(() {
      _listening = false;
      _stopPoll();
      _gc?.cancel();
      _gc = Timer(kCacheTime, () => _alive?.close());
    });
    ref.onResume(() {
      _listening = true;
      _gc?.cancel();
      _startPoll();
    });
    _app ??= AppLifecycleListener(
      onHide: _stopPoll,
      onShow: () {
        if (!_listening) return;
        // Back in the foreground: catch up, then keep polling.
        if (interval != null) ref.invalidateSelf();
        _startPoll();
      },
    );
    ref.onDispose(() {
      _stopPoll();
      _gc?.cancel();
      _app?.dispose();
      _app = null;
      if (_registry[key] == this) _registry.remove(key);
    });
    _startPoll();
  }

  void _startPoll() {
    _stopPoll();
    final every = interval;
    if (every != null && _listening) _poll = Timer.periodic(every, (_) => ref.invalidateSelf());
  }

  void _stopPoll() {
    _poll?.cancel();
    _poll = null;
  }

  bool isStale(Duration staleTime) => fetchedAt == null || DateTime.now().difference(fetchedAt!) > staleTime;

  /// A new screen shows this: refetch when older than [staleTime].
  void refreshIfStale(Duration staleTime) {
    if (isStale(staleTime) && !state.isLoading) ref.invalidateSelf();
  }

  /// Current data, for the imperative [QueryClient] API.
  Object? get current => state.value;
  bool get hasCurrent => state.hasValue;

  /// Replace the data (optimistic updates, realtime patches).
  void put(Object? data) => state = AsyncData(data as S);

  /// Refetch now if listened, else when next shown.
  void refetch() => ref.invalidateSelf();

  /// Drop the data now (account change): no grace period.
  void evict() {
    _gc?.cancel();
    _alive?.close();
    _alive = null;
    ref.invalidateSelf();
  }
}

/// Live notifiers by key, for prefix invalidation and cache writes.
final Map<String, _Lifecycle<Object?>> _registry = {};

// ---------------------------------------------------------------- one-shot queries
class QueryArgs {
  const QueryArgs(this.key, this.fetch, {this.interval});
  final String key;
  final Future<Object?> Function() fetch;
  final Duration? interval;

  // One provider per key, whichever widget asked first supplies the fetch.
  @override
  bool operator ==(Object other) => other is QueryArgs && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

class QueryNotifier extends AsyncNotifier<Object?> with _Lifecycle<Object?> {
  QueryNotifier(this.args);
  final QueryArgs args;

  @override
  String get key => args.key;
  @override
  Duration? get interval => args.interval;

  @override
  Future<Object?> build() async {
    _setUp();
    final v = await args.fetch();
    fetchedAt = DateTime.now();
    return v;
  }
}

final queryProvider = AsyncNotifierProvider.autoDispose.family<QueryNotifier, Object?, QueryArgs>(QueryNotifier.new);

// ---------------------------------------------------------------- paged queries
class InfiniteArgs {
  const InfiniteArgs(this.key, this.fetchPage, {this.interval});
  final String key;
  final Future<ApiPage<Object?>> Function(int page) fetchPage;
  final Duration? interval;

  @override
  bool operator ==(Object other) => other is InfiniteArgs && other.key == key;
  @override
  int get hashCode => key.hashCode;
}

class InfiniteNotifier extends AsyncNotifier<List<ApiPage<Object?>>> with _Lifecycle<List<ApiPage<Object?>>> {
  InfiniteNotifier(this.args);
  final InfiniteArgs args;
  bool loadingMore = false;

  @override
  String get key => args.key;
  @override
  Duration? get interval => args.interval;

  /// (Re)loads from page 1: first load, pull-to-refresh, invalidation.
  @override
  Future<List<ApiPage<Object?>>> build() async {
    _setUp();
    loadingMore = false;
    final first = await args.fetchPage(1);
    fetchedAt = DateTime.now();
    return [first];
  }

  Future<void> loadMore() async {
    final pages = state.value;
    if (loadingMore || state.isLoading || pages == null || pages.isEmpty || !pages.last.hasMore) return;
    loadingMore = true;
    state = AsyncData(pages); // tell listeners the footer spins
    try {
      final next = await args.fetchPage(pages.last.currentPage + 1);
      // A refresh that landed meanwhile wins.
      if (identical(state.value, pages)) state = AsyncData([...pages, next]);
    } catch (_) {
      // Keep what we have; the next scroll retries.
    } finally {
      loadingMore = false;
      if (state.hasValue) state = AsyncData(state.value!);
    }
  }
}

final infiniteProvider =
    AsyncNotifierProvider.autoDispose.family<InfiniteNotifier, List<ApiPage<Object?>>, InfiniteArgs>(InfiniteNotifier.new);

// ---------------------------------------------------------------- imperative API
/// The TanStack-style handle used by mutations and realtime handlers.
class QueryClient {
  const QueryClient._();

  /// Current data for [key], if a provider holds it.
  T? peek<T>(List<Object?> key) => _registry[keyOf(key)]?.current as T?;

  /// Fresh cached data when there is some, else a direct fetch (not cached).
  Future<T> fetch<T>(List<Object?> key, Future<T> Function() fn) async {
    final n = _registry[keyOf(key)];
    if (n != null && n.hasCurrent && !n.isStale(kStaleTime)) return n.current as T;
    return fn();
  }

  /// Replace cached data (optimistic updates, realtime patches).
  void setData(List<Object?> key, Object? data) {
    final n = _registry[keyOf(key)];
    if (n is QueryNotifier) n.put(data);
  }

  /// Refetch every live query whose key starts with [prefix] (listened ones
  /// now, the rest when next shown).
  void invalidate(List<Object?> prefix) {
    final p = keyOf(prefix);
    for (final e in [..._registry.entries]) {
      if (e.key == p || e.key.startsWith('$p/')) e.value.refetch();
    }
  }

  /// Refetch everything live (e.g. after the realtime link was down).
  void invalidateAll() {
    for (final n in [..._registry.values]) {
      n.refetch();
    }
  }

  /// Forget everything (another account signed in).
  void clear() {
    for (final n in [..._registry.values]) {
      n.evict();
    }
  }
}

const queryClient = QueryClient._();

// ---------------------------------------------------------------- widgets
/// Result handed to builders.
class QueryState<T> {
  const QueryState({this.data, this.error, this.loading = false, this.refreshing = false, required this.refetch});
  final T? data;
  final Object? error;

  /// First load with nothing to show yet.
  final bool loading;

  /// A background refetch while [data] is shown.
  final bool refreshing;
  final Future<void> Function() refetch;

  bool get hasData => data != null;
  String get errorMessage => error is ApiError ? (error as ApiError).message : '$error';
}

/// `useQuery`: shows [queryKey]'s data, fetching it with [fetch] when needed;
/// refetches when older than [staleTime] on mount, on invalidation, and every
/// [refetchInterval] while visible.
class QueryBuilder<T> extends ConsumerStatefulWidget {
  const QueryBuilder({
    super.key,
    required this.queryKey,
    required this.fetch,
    required this.builder,
    this.enabled = true,
    this.staleTime = kStaleTime,
    this.refetchInterval,
  });

  final List<Object?> queryKey;
  final Future<T> Function() fetch;
  final Widget Function(BuildContext context, QueryState<T> q) builder;
  final bool enabled;
  final Duration staleTime;
  final Duration? refetchInterval;

  @override
  ConsumerState<QueryBuilder<T>> createState() => _QueryBuilderState<T>();
}

class _QueryBuilderState<T> extends ConsumerState<QueryBuilder<T>> {
  String? _checked;

  QueryArgs get _args => QueryArgs(keyOf(widget.queryKey), widget.fetch, interval: widget.refetchInterval);

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.builder(context, QueryState<T>(data: queryClient.peek<T>(widget.queryKey), refetch: () async {}));
    }
    final args = _args;
    final v = ref.watch(queryProvider(args));
    // Data kept from an earlier screen may be stale for this one.
    if (_checked != args.key) {
      _checked = args.key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(queryProvider(args).notifier).refreshIfStale(widget.staleTime);
      });
    }
    return widget.builder(
      context,
      QueryState<T>(
        data: v.value as T?,
        error: v.hasValue ? null : v.error,
        loading: !v.hasValue && !v.hasError,
        refreshing: v.hasValue && v.isLoading,
        refetch: () async {
          try {
            final _ = await ref.refresh(queryProvider(args).future);
          } catch (_) {
            // The error shows through the provider's state.
          }
        },
      ),
    );
  }
}

/// State for paged lists.
class InfiniteState<T> {
  const InfiniteState({
    required this.items,
    this.error,
    this.loading = false,
    this.loadingMore = false,
    this.refreshing = false,
    this.hasMore = false,
    this.extra = const {},
    required this.refetch,
    required this.loadMore,
  });
  final List<T> items;
  final Object? error;
  final bool loading, loadingMore, refreshing, hasMore;

  /// First page's top-level keys (e.g. unread_count).
  final Map<String, dynamic> extra;
  final Future<void> Function() refetch;
  final Future<void> Function() loadMore;

  String get errorMessage => error is ApiError ? (error as ApiError).message : '$error';
}

/// `useInfiniteQuery` over Laravel pages (meta.current_page / last_page).
class InfiniteQueryBuilder<T> extends ConsumerStatefulWidget {
  const InfiniteQueryBuilder({
    super.key,
    required this.queryKey,
    required this.fetchPage,
    required this.builder,
    this.refetchInterval,
    this.enabled = true,
  });
  final List<Object?> queryKey;
  final Future<ApiPage<T>> Function(int page) fetchPage;
  final Widget Function(BuildContext context, InfiniteState<T> q) builder;
  final Duration? refetchInterval;
  final bool enabled;

  @override
  ConsumerState<InfiniteQueryBuilder<T>> createState() => _InfiniteQueryBuilderState<T>();
}

class _InfiniteQueryBuilderState<T> extends ConsumerState<InfiniteQueryBuilder<T>> {
  String? _checked;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.builder(context, InfiniteState<T>(items: const [], refetch: () async {}, loadMore: () async {}));
    }
    final args = InfiniteArgs(keyOf(widget.queryKey), (p) => widget.fetchPage(p), interval: widget.refetchInterval);
    final v = ref.watch(infiniteProvider(args));
    final notifier = ref.read(infiniteProvider(args).notifier);
    if (_checked != args.key) {
      _checked = args.key;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(infiniteProvider(args).notifier).refreshIfStale(kStaleTime);
      });
    }
    final pages = v.value ?? const [];
    // Pages can overlap when rows shift between requests: drop repeats by id.
    final items = <T>[];
    final seen = <Object?>{};
    for (final p in pages) {
      for (final it in p.data) {
        final id = _idOf(it);
        if (id == null || seen.add(id)) items.add(it as T);
      }
    }
    return widget.builder(
      context,
      InfiniteState<T>(
        items: items,
        error: v.hasValue ? null : v.error,
        loading: !v.hasValue && !v.hasError,
        loadingMore: notifier.loadingMore,
        refreshing: v.hasValue && v.isLoading,
        hasMore: pages.isNotEmpty && pages.last.hasMore,
        extra: pages.isNotEmpty ? pages.first.extra : const {},
        refetch: () async {
          try {
            final _ = await ref.refresh(infiniteProvider(args).future);
          } catch (_) {
            // The error shows through the provider's state.
          }
        },
        loadMore: notifier.loadMore,
      ),
    );
  }

  static Object? _idOf(Object? it) {
    try {
      return (it as dynamic).id;
    } catch (_) {
      return null;
    }
  }
}
