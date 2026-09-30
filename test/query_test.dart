import 'package:fermachi/core/api/api_error.dart';
import 'package:fermachi/core/query.dart';
import 'package:fermachi/data/api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  setUp(() => container = ProviderContainer(retry: (_, _) => null));
  tearDown(() => container.dispose());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('one request per key, however many listeners', () async {
    var calls = 0;
    Future<Object?> fetch() async => ++calls;
    final a = QueryArgs('badge', fetch);
    final b = QueryArgs('badge', fetch); // another widget, same key
    container.listen(queryProvider(a), (_, _) {});
    container.listen(queryProvider(b), (_, _) {});
    await container.read(queryProvider(a).future);
    expect(calls, 1);
    expect(container.read(queryProvider(b)).value, 1);
  });

  test('invalidate refetches keys under a prefix, not others', () async {
    var bookings = 0, farms = 0;
    container.listen(queryProvider(QueryArgs('bookings/{"status":"active"}', () async => ++bookings)), (_, _) {});
    container.listen(queryProvider(QueryArgs('farms', () async => ++farms)), (_, _) {});
    await settle();
    queryClient.invalidate(const ['bookings']);
    await settle();
    await settle();
    expect(bookings, 2);
    expect(farms, 1);
  });

  test('setData and peek go through the provider', () async {
    final args = QueryArgs('auction/7', () async => 'fetched');
    container.listen(queryProvider(args), (_, _) {});
    await container.read(queryProvider(args).future);
    queryClient.setData(const ['auction', 7], 'patched');
    expect(container.read(queryProvider(args)).value, 'patched');
    expect(queryClient.peek<String>(const ['auction', 7]), 'patched');
  });

  test('paged lists load more, then refresh from page one', () async {
    var fetches = 0;
    Future<ApiPage<Object?>> page(int n) async {
      fetches++;
      return ApiPage<Object?>(['p$n'], currentPage: n, lastPage: 3, total: 3);
    }

    final args = InfiniteArgs('feed', page);
    container.listen(infiniteProvider(args), (_, _) {});
    await container.read(infiniteProvider(args).future);
    await container.read(infiniteProvider(args).notifier).loadMore();
    expect(container.read(infiniteProvider(args)).value!.expand((p) => p.data), ['p1', 'p2']);
    final _ = await container.refresh(infiniteProvider(args).future);
    expect(container.read(infiniteProvider(args)).value!.expand((p) => p.data), ['p1']);
    expect(fetches, 3);
  });

  test('retries network trouble only, three times', () {
    expect(queryRetry(0, Exception('offline')), isNotNull);
    expect(queryRetry(3, Exception('offline')), isNull);
    expect(queryRetry(0, ApiError(404, 'gone')), isNull);
    expect(queryRetry(0, ApiError(503, 'down')), isNotNull);
    expect(queryRetry(0, ApiError(0, 'offline')), isNotNull);
  });
}
