import 'dart:convert';
import 'dart:io';

import 'package:fermachi/app/routes.dart';
import 'package:fermachi/core/ai_links.dart';
import 'package:fermachi/core/cities.dart';
import 'package:fermachi/core/deep_links.dart';
import 'package:fermachi/core/format.dart';
import 'package:fermachi/core/i18n/i18n_runtime.dart';
import 'package:fermachi/core/i18n/locale.dart';
import 'package:fermachi/core/role.dart';
import 'package:fermachi/data/api.dart';
import 'package:fermachi/data/models.g.dart';
import 'package:fermachi/data/news.dart';
import 'package:fermachi/widgets/placeholder_art.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every key path. A plural (`key(plural)`) is one key: its forms differ by
/// language (Russian has few/many, English doesn't).
Set<String> _keys(Map<String, dynamic> m, [String p = '']) => {
      for (final e in m.entries)
        if (e.value is Map && !e.key.contains('(plural'))
          ..._keys(e.value as Map<String, dynamic>, '$p${e.key}.')
        else
          '$p${e.key}',
    };

void main() {
  test('owner and driver are one tractor side, approved on either form', () {
    User u(Map<String, Object?> extra) => User.fromJson({'id': 1, 'name': 'X', 'roles': ['member'], 'rating_avg': 0, 'created_at': '', ...extra});
    expect(roleOf(u({'is_farmer': true})), AppRole.farmer);
    expect(roleOf(u({'is_operator': true})), AppRole.owner);
    expect(roleOf(u({'is_tractor_owner': true})), AppRole.owner);
    expect(roleStatus(u({'is_operator': true, 'operator_status': 'approved'})), 'approved');
    expect(roleStatus(u({'is_tractor_owner': true, 'owner_status': 'none', 'is_operator': true, 'operator_status': 'approved'})), 'approved');
    expect(roleStatus(u({'is_tractor_owner': true, 'owner_status': 'pending'})), 'pending');
    expect(roleStatus(u({'is_tractor_owner': true})), 'none');
    expect(roleStatus(u({'is_farmer': true})), 'approved');
  });

  group('relatedNews', () {
    NewsItem n(String slug, String title, String iso) =>
        NewsItem(slug: slug, title: title, excerpt: '', iso: iso, source: 'KT', sourceUrl: '');
    final all = [
      n('a', 'Naringi bağlarının sığortalanması', '2026-09-30'),
      n('b', 'Nazir Şabranda vətəndaşlarla görüşüb', '2026-09-29'),
      n('c', 'Mal-qaranın sığortalanması fermerləri qoruyur', '2026-09-28'),
      n('d', 'Pambıqçılıqda yeni texnologiyalar', '2026-09-27'),
      n('e', 'Nazir Lerikdə vətəndaşlarla görüşüb', '2026-09-20'),
    ];

    test('same topic first (stems match across suffixes)', () {
      expect(relatedNews(all[0], all, n: 1).single.slug, 'c');
      expect(relatedNews(all[1], all, n: 1).single.slug, 'e');
    });

    test('fills with the nearest stories by date, never repeats or includes itself', () {
      final r = relatedNews(all[3], all);
      expect(r.map((x) => x.slug), isNot(contains('d')));
      expect(r.length, 3);
      expect(r.map((x) => x.slug).toSet().length, 3);
    });
  });

  group('i18n', () {
    test('az, en and ru have identical keys', () {
      Map<String, dynamic> load(String l) => jsonDecode(File('i18n/$l.i18n.json').readAsStringSync()) as Map<String, dynamic>;
      final az = _keys(load('az'));
      expect(_keys(load('en')), az);
      expect(_keys(load('ru')), az);
    });

    test('Russian counts use the right plural form', () {
      final ru = translationsFor(AppLocale.ru);
      expect(ru.auction.bids(n: 1), '1 ставка');
      expect(ru.auction.bids(n: 3), '3 ставки');
      expect(ru.auction.bids(n: 5), '5 ставок');
      expect(ru.auction.bids(n: 21), '21 ставка');
      expect(ru.ai.messageCount(count: 12), '12 сообщений');
      expect(translationsFor(AppLocale.az).auction.bids(n: 5), '5 təklif');
      expect(translationsFor(AppLocale.en).auction.bids(n: 1), '1 bid');
    });

    test('dynamic keys resolve, with placeholders', () {
      final az = translationsFor(AppLocale.az);
      expect(az.tr('tour.aiTitle'), az.tour.aiTitle);
      expect(az.tr('auction.lotNumber', {'n': 4}), az.auction.lotNumber(n: 4));
      expect(az.tr('no.such.key'), 'no.such.key');
    });

    test('no em-dashes in copy', () {
      for (final l in ['az', 'en', 'ru']) {
        expect(File('i18n/$l.i18n.json').readAsStringSync().contains('—'), isFalse, reason: l);
      }
    });
  });

  group('resolveAiLink', () {
    test('maps fermachi: tokens to routes', () {
      expect(resolveAiLink('fermachi:tractor/new'), '/tractor/new');
      expect(resolveAiLink('fermachi:orders'), '/bookings');
      expect(resolveAiLink('fermachi:farms'), '/farms');
      expect(resolveAiLink('fermachi:equipment'), '/equipment');
      expect(resolveAiLink('fermachi:weather'), '/weather');
      // MARKET (disabled): older answers' market links open Əsas.
      expect(resolveAiLink('fermachi:listing/42'), '/');
      expect(resolveAiLink('fermachi://discover?type=rental'), '/');
      expect(resolveAiLink('fermachi:sell'), '/');
      expect(resolveAiLink('fermachi:requests'), '/');
    });
    test('leaves other links alone', () {
      expect(resolveAiLink('https://example.com'), isNull);
      expect(resolveAiLink('fermachi:unknown'), isNull);
      expect(resolveAiLink(null), isNull);
    });
  });

  group('format', () {
    test('money', () {
      expect(fmtMoney(null), '–');
      expect(fmtMoney(80, 'AZN'), contains('₼'));
      expect(fmtMoney(80, 'GBP'), startsWith('GBP '));
      // Cents survive (ha × ₼/ha), whole amounts stay whole.
      // The same as the web in every locale: comma cents, space thousands.
      expect(fmtMoney(837.5, 'AZN'), '837,5 ₼');
      expect(fmtMoney(1200, 'AZN'), '1 200 ₼');
      expect(fmtMoney(1239.55, 'AZN'), '1 239,55 ₼');
      expect(fmtMoney(800, 'AZN'), '800 ₼');
    });
    test('azUpper handles dotted and dotless i', () {
      expect(azUpper('istifadəçi'), 'İSTİFADƏÇİ');
      expect(azUpper('qızıl'), 'QIZIL');
    });
    test('haversine', () {
      // Baku to Ganja is roughly 300 km as the crow flies.
      final d = haversineKm(40.4093, 49.8671, 40.6828, 46.3606);
      expect(d, inInclusiveRange(280, 310));
    });
    test('foldCity folds Azerbaijani letters', () {
      expect(foldCity('Şəki'), foldCity('seki'));
      expect(foldCity('Gəncə'), foldCity('gence'));
    });
  });

  group('models', () {
    test('ApiPage parses Laravel pagination', () {
      final p = ApiPage.parse({
        'data': [
          {'id': 1, 'name': 'Tractor', 'slug': 'tractor', 'type': 'rental'},
        ],
        'meta': {'current_page': 1, 'last_page': 3, 'total': 25},
      }, Category.fromJson);
      expect(p.data.single.name, 'Tractor');
      expect(p.hasMore, isTrue);
      expect(p.total, 25);
    });
    test('equipment function ids are ints', () {
      final e = Equipment.fromJson({
        'id': 3,
        'name': 'MTZ',
        'type_slug': 'tractor',
        'type_name': 'Traktor',
        'functions': <Object?>[],
        'function_ids': [4, '7'],
        'tracking_status': 'none',
        'is_active': true,
        'created_at': '2026-01-01T00:00:00Z',
      });
      expect(e.functionIds, [4, 7]);
    });
  });

  group('web links → app paths', () {
    String? p(String url) => appPathForWebUri(Uri.parse(url));
    test('listing, lot, sale, news', () {
      // MARKET (disabled): listing links open home. Restore: '/listing/42'.
      expect(p('https://fermachi.com/marketplace/42'), '/');
      expect(p('https://fermachi.com/bazar?type=rental'), '/');
      expect(p('https://fermachi.com/tractor/new'), '/tractor/new');
      expect(p('https://fermachi.com/bookings/12'), '/booking/12');
      // HƏRRAC (disabled): auction links open home. Restore:
      // '/auction/7', '/auctions/sale/ganja-sept', '/auctions'.
      expect(p('https://fermachi.com/auctions/7'), '/');
      expect(p('https://www.fermachi.az/auctions/sales/ganja-sept'), '/');
      expect(p('https://fermachi.com/auctions'), '/');
      expect(p('https://fermachi.com/blog/some-news-1'), '/news/some-news-1');
      expect(p('https://fermachi.com/blog'), '/news');
    });
    test('anything else of ours opens Home; other hosts are ignored', () {
      expect(p('https://fermachi.com/farmer/bookings/3'), '/');
      expect(p('https://fermachi.com/marketplace/abc'), '/');
      expect(p('https://example.com/marketplace/1'), null);
      expect(p('fermachi://marketplace/1'), null);
    });
  });

  group('Routes', () {
    test('build the paths the router declares', () {
      expect(Routes.listing(5), '/listing/5');
      expect(Routes.book(), '/book');
      expect(Routes.book(listingId: 5), '/book?listing_id=5');
      expect(Routes.postRequest, '/book?mode=request');
      expect(Routes.newListing(editId: 9), '/listings/new?id=9');
      expect(Routes.newListing(mode: 'auction'), '/listings/new?mode=auction');
      expect(Routes.bazarShelf('rental'), '/bazar?type=rental');
      expect(Routes.bazarShelf(null), '/bazar');
      expect(Routes.bazarSearch(' toxum '), '/bazar?q=toxum');
      expect(Routes.bazarSearch(''), '/bazar');
      expect(Routes.sale('ganja sept'), '/auctions/sale/ganja%20sept');
    });
  });

  group('placeholder scene', () {
    List<CategoryPathNode> path(String root) => [
          CategoryPathNode(id: 1, name: root, slug: root),
          const CategoryPathNode(id: 2, name: 'leaf', slug: 'leaf'),
        ];
    test('picks by the root category', () {
      expect(sceneFor('goods', path('plant-protection')), Scene.protection);
      expect(sceneFor('goods', path('fertilizer')), Scene.fertilizer);
      expect(sceneFor('goods', path('seed')), Scene.seed);
      expect(sceneFor('goods', path('machinery-sale')), Scene.machinery);
      expect(sceneFor('service', path('plowing')), Scene.fieldwork);
      expect(sceneFor('goods', path('livestock')), Scene.livestock);
    });
    test('falls back by listing type', () {
      expect(sceneFor('rental', null), Scene.machinery);
      expect(sceneFor('service', const []), Scene.fieldwork);
      expect(sceneFor('goods', path('something-new')), Scene.produce);
    });
    test('the name hash matches the web (32-bit wrap)', () {
      expect(hashName(''), 0);
      expect(hashName('a'), 97);
      expect(hashName('Fermachi farmer long name'), isNot(0));
    });
  });
}
