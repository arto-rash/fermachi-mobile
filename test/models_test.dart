import 'dart:convert';
import 'dart:io';

import 'package:fermachi/data/models.g.dart';
import 'package:flutter_test/flutter_test.dart';

/// Real API responses (demo data) as fixtures.
Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('generated models', () {
    test('toJson round-trips (the realtime patch relies on it)', () {
      for (final (name, parse) in <(String, Object Function(Map<String, dynamic>))>[
        ('auction', Auction.fromJson),
        ('listing', Listing.fromJson),
        ('booking', Booking.fromJson),
        ('farm', Farm.fromJson),
      ]) {
        final a = parse(_fixture(name));
        final b = parse(jsonDecode(jsonEncode((a as dynamic).toJson())) as Map<String, dynamic>);
        expect(b, a, reason: name);
        expect(b.hashCode, a.hashCode, reason: name);
      }
    });

    test('value equality and copyWith', () {
      final a = Auction.fromJson(_fixture('auction'));
      expect(Auction.fromJson(_fixture('auction')), a);
      final higher = a.copyWith(bidCount: a.bidCount + 1);
      expect(higher == a, isFalse);
      expect(higher.bidCount, a.bidCount + 1);
      expect(higher.listing, a.listing);
      // Passing null clears a nullable field; omitting keeps it.
      expect(a.copyWith(endsAt: null).endsAt, isNull);
      expect(a.copyWith().endsAt, a.endsAt);
    });
  });
}
