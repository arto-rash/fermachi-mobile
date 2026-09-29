// Anonymous traffic beacon for the admin stats (platform "mobile"): a visit on
// cold start (and after 30+ min in the background), then a heartbeat every 2
// minutes while foregrounded. Random id, no identity; failures stay silent.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../data/api.dart';
import 'api/api_client.dart';
import 'storage.dart';

class Visits with WidgetsBindingObserver {
  Visits._();
  static final Visits instance = Visits._();

  String? _id;
  DateTime _lastSeen = DateTime.fromMillisecondsSinceEpoch(0);
  bool _started = false, _foreground = true;

  static String _makeId() {
    final r = math.Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  void _ping(bool newSession) {
    final id = _id;
    if (id == null) return;
    _lastSeen = DateTime.now();
    MetricsApi.visit({'visitor_id': id, 'platform': 'mobile', 'new_session': newSession}).catchError((_) {});
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _id = await SecureStore.instance.get(StoreKeys.visitorId);
    if (_id == null) {
      _id = _makeId();
      await SecureStore.instance.set(StoreKeys.visitorId, _id!);
    }
    ApiSession.visitorId = _id; // X-Visitor-Id on every request
    _ping(true);
    Timer.periodic(const Duration(minutes: 2), (_) {
      if (_foreground) _ping(false);
    });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground && DateTime.now().difference(_lastSeen) > const Duration(minutes: 30)) _ping(true);
  }
}
