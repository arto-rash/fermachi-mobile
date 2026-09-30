// Background push via Firebase Cloud Messaging (FCM on Android, APNs through
// FCM on iOS). The RN app used Expo's push service; the backend now sends to
// both token kinds. Everything here is best-effort: without Firebase config
// files (GoogleService-Info.plist / google-services.json) it is a no-op and
// the app still gets live updates over the WebSocket + polling.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../data/api.dart';

typedef PushTap = void Function(Map<String, dynamic> data);

class Push {
  Push._();
  static final Push instance = Push._();

  bool _ready = false;
  final _local = FlutterLocalNotificationsPlugin();
  PushTap? _onTap;
  // Lives as long as the app: one token-refresh listener for the process.
  // ignore: cancel_subscriptions
  StreamSubscription<String>? _refreshSub;
  int? _deviceId;

  static String get _platform => Platform.isIOS ? 'ios' : 'android';
  static String get _deviceName => '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';

  /// Initialise Firebase + the foreground banner channel. Safe to call once
  /// at start; failures (no config) leave push disabled.
  Future<void> init({required PushTap onTap}) async {
    _onTap = onTap;
    if (kIsWeb) return; // push is native-only
    try {
      await Firebase.initializeApp();
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (r) {
          final p = r.payload;
          if (p != null && p.isNotEmpty) _onTap?.call(Uri.splitQueryString(p));
        },
      );
      await _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(const AndroidNotificationChannel('default', 'Default', importance: Importance.high));

      // Foreground: still show a banner while the app is open.
      FirebaseMessaging.onMessage.listen((m) {
        final n = m.notification;
        if (n == null) return;
        _local.show(
          id: m.hashCode,
          title: n.title,
          body: n.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails('default', 'Default', importance: Importance.high, priority: Priority.high),
            iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true, presentBadge: true),
          ),
          payload: Uri(queryParameters: m.data.map((k, v) => MapEntry(k, '$v'))).query,
        );
      });
      // Tapped while backgrounded, or launched from a notification.
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _onTap?.call(m.data));
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _onTap?.call(initial.data);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Ask permission, get the FCM token and register it with the backend.
  Future<void> register() async {
    if (!_ready) return;
    try {
      final perm = await FirebaseMessaging.instance.requestPermission();
      if (perm.authorizationStatus == AuthorizationStatus.denied) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      _deviceId = await NotificationApi.registerDevice(token, _platform, _deviceName);
      // One listener for the app's life, not one per sign-in.
      _refreshSub ??= FirebaseMessaging.instance.onTokenRefresh.listen((t) async {
        try {
          _deviceId = await NotificationApi.registerDevice(t, _platform, _deviceName);
        } catch (_) {}
      });
    } catch (_) {}
  }

  /// Signing out: stop this device getting the account's pushes. Call while
  /// the session is still valid. The server also moves a token to whoever
  /// registers it next, which covers expired sessions.
  Future<void> unregister() async {
    if (!_ready) return;
    final id = _deviceId;
    _deviceId = null;
    try {
      if (id != null) await NotificationApi.removeDevice(id);
    } catch (_) {}
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }
}
