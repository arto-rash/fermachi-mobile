// Background push via Firebase Cloud Messaging (FCM on Android, APNs through
// FCM on iOS). The RN app used Expo's push service; the backend now sends to
// both token kinds. Everything here is best-effort: without Firebase config
// files (GoogleService-Info.plist / google-services.json) it is a no-op and
// the app still gets live updates over the WebSocket + polling.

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
      await NotificationApi.registerDevice(token, Platform.isIOS ? 'ios' : 'android', Platform.localHostname);
      FirebaseMessaging.instance.onTokenRefresh.listen(
        (t) => NotificationApi.registerDevice(t, Platform.isIOS ? 'ios' : 'android', Platform.localHostname).catchError((_) {}),
      );
    } catch (_) {}
  }
}
