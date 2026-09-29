// Cities/districts a listing can be placed in: localized names, forgiving
// search and "which one am I in". Port of the RN lib/cities.ts.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api.dart';
import '../data/models.g.dart';
import 'format.dart';
import 'i18n/i18n_runtime.dart';

/// How far from a town centre a point may be and still count as in it.
const double kNearestMaxKm = 60;

/// The list changes only with a backend deploy: fetched once, kept alive.
final citiesProvider = FutureProvider<List<City>>((ref) {
  ref.keepAlive();
  return CitiesApi.list();
});

String cityName(City c, AppLocale l) => switch (l) {
      AppLocale.az => c.name.az,
      AppLocale.en => c.name.en.isNotEmpty ? c.name.en : c.name.az,
      AppLocale.ru => c.name.ru.isNotEmpty ? c.name.ru : c.name.az,
    };

const _fold = {
  'ə': 'e', 'ı': 'i', 'ö': 'o', 'ü': 'u', 'ş': 's', 'ç': 'c', 'ğ': 'g', //
  'á': 'a', 'à': 'a', 'â': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ё': 'е',
};

/// Lowercase and fold Azerbaijani letters to plain Latin: "gence" = "GƏNCƏ".
String foldCity(String s) {
  final lower = s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  final b = StringBuffer();
  for (final ch in lower.split('')) {
    b.write(_fold[ch] ?? ch);
  }
  return b.toString().trim();
}

List<String> _names(City c) => [c.name.az, c.name.en, c.name.ru].map(foldCity).toList();

/// Cities whose az/en/ru name contains the query; prefix matches first.
List<City> searchCities(List<City> cities, String query) {
  final q = foldCity(query);
  if (q.isEmpty) return cities;
  final starts = <City>[], contains = <City>[];
  for (final c in cities) {
    final names = _names(c);
    if (names.any((n) => n.startsWith(q))) {
      starts.add(c);
    } else if (names.any((n) => n.contains(q))) {
      contains.add(c);
    }
  }
  return [...starts, ...contains];
}

/// Best guess from free text such as a profile region ("Gəncə şəhəri").
City? guessCity(List<City> cities, String? text) {
  final q = foldCity(text ?? '');
  if (q.length < 3) return null;
  for (final c in cities) {
    if (_names(c).any((n) => n.isNotEmpty && (n == q || q.startsWith('$n ') || q.contains(n)))) return c;
  }
  return null;
}

/// The closest town centre, or null when none is within [kNearestMaxKm].
City? nearestCity(List<City> cities, double lat, double lng) {
  City? best;
  var bestKm = double.infinity;
  for (final c in cities) {
    final km = haversineKm(lat, lng, c.lat, c.lng);
    if (km < bestKm) {
      best = c;
      bestKm = km;
    }
  }
  return bestKm <= kNearestMaxKm ? best : null;
}
