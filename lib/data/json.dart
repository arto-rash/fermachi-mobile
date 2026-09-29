/// Lenient JSON readers for the Laravel API.
///
/// The API is not strict about scalar types: decimals arrive as strings
/// ("12.50"), counts sometimes as floats, booleans as 0/1. Models parse through
/// these instead of casting, so a harmless shape difference never crashes a
/// screen.
abstract final class J {
  static String str(Object? v) => v == null ? '' : v.toString();

  static int int_(Object? v) {
    if (v is int) return v;
    if (v is num) return v.round();
    if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.round() ?? 0;
    if (v is bool) return v ? 1 : 0;
    return 0;
  }

  static double dbl(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  static bool boolean(Object? v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v == '1' || v.toLowerCase() == 'true';
    return false;
  }

  static Map<String, dynamic> map(Object? v) {
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return v.map((k, val) => MapEntry(k.toString(), val));
    return const {};
  }

  static List<T> list<T>(Object? v, T Function(Object? x) f) {
    if (v is List) return v.map(f).toList(growable: false);
    return const [];
  }
}
