// A small TanStack-Query equivalent, so screens port 1:1 from the RN app:
// cached results by key, stale time, invalidation by key prefix, polling and
// infinite (paged) lists.

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/api.dart';
import 'api/api_error.dart';

/// Default freshness, like the RN client (staleTime 30 s).
const Duration kStaleTime = Duration(seconds: 30);

String keyOf(List<Object?> key) => key.map((e) => '$e').join('/');

class _Entry {
  _Entry(this.data, this.at);
  Object? data;
  DateTime at;
  bool stale = false;
}

/// The process-wide cache. Screens read/write through [QueryBuilder] and
/// [InfiniteQueryBuilder]; mutations call [invalidate] with a key prefix
/// (e.g. `['bookings']`) exactly like `queryClient.invalidateQueries`.
class QueryClient extends ChangeNotifier {
  QueryClient._();
  static final QueryClient instance = QueryClient._();

  final Map<String, _Entry> _cache = {};
  final Map<String, Future<Object?>> _inflight = {};

  /// Keys invalidated since listeners last looked; listeners check membership.
  final Set<String> _dirty = {};

  T? peek<T>(List<Object?> key) => _cache[keyOf(key)]?.data as T?;

  bool isFresh(List<Object?> key, Duration staleTime) {
    final e = _cache[keyOf(key)];
    return e != null && !e.stale && DateTime.now().difference(e.at) < staleTime;
  }

  Future<T> fetch<T>(List<Object?> key, Future<T> Function() fn) async {
    final k = keyOf(key);
    final running = _inflight[k];
    if (running != null) return await running as T;
    final f = fn();
    _inflight[k] = f;
    try {
      final v = await f;
      _cache[k] = _Entry(v, DateTime.now());
      return v;
    } finally {
      _inflight.remove(k);
    }
  }

  /// Replace cached data (optimistic updates / patching from realtime).
  void setData(List<Object?> key, Object? data) {
    final k = keyOf(key);
    _cache[k] = _Entry(data, DateTime.now());
    _dirty.add('=$k');
    notifyListeners();
    _dirty.remove('=$k');
  }

  /// Marks every key starting with [prefix] stale and asks mounted builders
  /// to refetch.
  void invalidate(List<Object?> prefix) {
    final p = keyOf(prefix);
    for (final e in _cache.entries) {
      if (e.key == p || e.key.startsWith('$p/')) e.value.stale = true;
    }
    _dirty.add(p);
    notifyListeners();
    _dirty.remove(p);
  }

  bool _touches(String k) =>
      _dirty.any((d) => d.startsWith('=') ? d.substring(1) == k : (k == d || k.startsWith('$d/')));

  void clear() {
    _cache.clear();
    notifyListeners();
  }
}

QueryClient get queryClient => QueryClient.instance;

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

/// `useQuery`: fetches [fetch] under [queryKey], serves the cache while fresh,
/// refetches on invalidation and every [refetchInterval] when set.
class QueryBuilder<T> extends StatefulWidget {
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
  State<QueryBuilder<T>> createState() => _QueryBuilderState<T>();
}

class _QueryBuilderState<T> extends State<QueryBuilder<T>> {
  T? _data;
  Object? _error;
  bool _loading = false;
  Timer? _timer;

  String get _k => keyOf(widget.queryKey);

  @override
  void initState() {
    super.initState();
    queryClient.addListener(_onCache);
    _start();
  }

  @override
  void didUpdateWidget(covariant QueryBuilder<T> old) {
    super.didUpdateWidget(old);
    if (keyOf(old.queryKey) != _k || old.enabled != widget.enabled || old.refetchInterval != widget.refetchInterval) {
      _start();
    }
  }

  void _start() {
    _timer?.cancel();
    _data = queryClient.peek<T>(widget.queryKey);
    _error = null;
    if (!widget.enabled) return;
    if (!queryClient.isFresh(widget.queryKey, widget.staleTime)) _load();
    final every = widget.refetchInterval;
    if (every != null) _timer = Timer.periodic(every, (_) => _load());
  }

  void _onCache() {
    if (!mounted || !widget.enabled || !queryClient._touches(_k)) return;
    final cached = queryClient.peek<T>(widget.queryKey);
    if (queryClient.isFresh(widget.queryKey, widget.staleTime)) {
      setState(() => _data = cached);
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final v = await queryClient.fetch<T>(widget.queryKey, widget.fetch);
      if (mounted) setState(() {
        _data = v;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    queryClient.removeListener(_onCache);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
        context,
        QueryState<T>(
          data: _data,
          error: _data == null ? _error : null,
          loading: _data == null && _error == null && widget.enabled,
          refreshing: _data != null && _loading,
          refetch: _load,
        ),
      );
}

/// State for paged lists (the RN useInfiniteList hook).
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
class InfiniteQueryBuilder<T> extends StatefulWidget {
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
  State<InfiniteQueryBuilder<T>> createState() => _InfiniteQueryBuilderState<T>();
}

class _InfiniteQueryBuilderState<T> extends State<InfiniteQueryBuilder<T>> {
  List<ApiPage<T>> _pages = [];
  Object? _error;
  bool _loading = false, _loadingMore = false;
  int _gen = 0;
  Timer? _timer;

  String get _k => keyOf(widget.queryKey);

  @override
  void initState() {
    super.initState();
    queryClient.addListener(_onCache);
    _restart();
  }

  @override
  void didUpdateWidget(covariant InfiniteQueryBuilder<T> old) {
    super.didUpdateWidget(old);
    if (keyOf(old.queryKey) != _k || old.enabled != widget.enabled) _restart();
  }

  void _restart() {
    _timer?.cancel();
    final cached = queryClient.peek<List<ApiPage<T>>>(widget.queryKey);
    _pages = cached ?? [];
    _error = null;
    if (!widget.enabled) return;
    if (!queryClient.isFresh(widget.queryKey, kStaleTime)) _refetch();
    final every = widget.refetchInterval;
    if (every != null) _timer = Timer.periodic(every, (_) => _refetch());
  }

  void _onCache() {
    if (mounted && widget.enabled && queryClient._touches(_k)) _refetch();
  }

  /// Reloads from page 1 (pull-to-refresh / invalidation).
  Future<void> _refetch() async {
    final gen = ++_gen;
    setState(() => _loading = true);
    try {
      final first = await widget.fetchPage(1);
      if (!mounted || gen != _gen) return;
      setState(() {
        _pages = [first];
        _error = null;
      });
      queryClient.setDataQuiet(widget.queryKey, _pages);
    } catch (e) {
      if (mounted && gen == _gen) setState(() => _error = e);
    } finally {
      if (mounted && gen == _gen) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _pages.isEmpty || !_pages.last.hasMore) return;
    final gen = _gen;
    setState(() => _loadingMore = true);
    try {
      final next = await widget.fetchPage(_pages.last.currentPage + 1);
      if (!mounted || gen != _gen) return;
      setState(() => _pages = [..._pages, next]);
      queryClient.setDataQuiet(widget.queryKey, _pages);
    } catch (_) {
      // Keep what we have; the next scroll retries.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    queryClient.removeListener(_onCache);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Pages can overlap when rows shift between requests; the RN list keyed
    // by id, so drop repeats by identity of the raw id where available.
    final items = <T>[];
    final seen = <Object?>{};
    for (final p in _pages) {
      for (final it in p.data) {
        final id = _idOf(it);
        if (id == null || seen.add(id)) items.add(it);
      }
    }
    return widget.builder(
      context,
      InfiniteState<T>(
        items: items,
        error: _pages.isEmpty ? _error : null,
        loading: _pages.isEmpty && _error == null && widget.enabled,
        loadingMore: _loadingMore,
        refreshing: _pages.isNotEmpty && _loading,
        hasMore: _pages.isNotEmpty && _pages.last.hasMore,
        extra: _pages.isNotEmpty ? _pages.first.extra : const {},
        refetch: _refetch,
        loadMore: _loadMore,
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

extension on QueryClient {
  /// Cache without notifying (the writer already has the data).
  void setDataQuiet(List<Object?> key, Object? data) => _cache[keyOf(key)] = _Entry(data, DateTime.now());
}
