// Real-time transport: Laravel Reverb over the Pusher protocol (what the RN
// app reached through laravel-echo + pusher-js). A minimal, dependency-light
// client: connect, subscribe (public + private channels via the Sanctum-
// guarded /broadcasting/auth), answer pings, reconnect with backoff.
//
// Everything degrades gracefully: when Reverb is down the app keeps working
// on its polling fallback.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:web_socket_channel/web_socket_channel.dart';

import 'env.dart';

typedef RealtimeHandler = void Function(Map<String, dynamic> data);

class Realtime {
  Realtime._();
  static final Realtime instance = Realtime._();

  WebSocketChannel? _ws;
  StreamSubscription<dynamic>? _sub;
  String? _token;
  String? _socketId;
  int _attempt = 0;
  Timer? _retry;
  Timer? _activity;

  bool _wasConnected = false;
  AppLifecycleListener? _app;

  /// Called after the link comes back from a drop: events may have been
  /// missed meanwhile, so the listener refetches what's on screen.
  void Function()? onReconnect;

  /// channel → event → handlers. Kept across reconnects and re-subscribed.
  final Map<String, Map<String, Set<RealtimeHandler>>> _listeners = {};

  bool get connected => _socketId != null;

  /// Opens (or reuses) the connection for this bearer token.
  void connect(String token) {
    // Back from the background (iOS drops sockets there): reconnect now
    // rather than waiting out the backoff or the activity timeout.
    _app ??= AppLifecycleListener(onResume: () {
      if (_token != null && !connected) {
        _retry?.cancel();
        _attempt = 0;
        disconnect(keepListeners: true);
        _open();
      }
    });
    if (_token == token && _ws != null) return;
    disconnect(keepListeners: true);
    _token = token;
    _open();
  }

  void disconnect({bool keepListeners = false}) {
    if (!keepListeners) _wasConnected = false;
    _retry?.cancel();
    _activity?.cancel();
    _sub?.cancel();
    try {
      _ws?.sink.close();
    } catch (_) {}
    _ws = null;
    _socketId = null;
    _token = keepListeners ? _token : null;
    if (!keepListeners) _listeners.clear();
  }

  /// Listen to [event] on [channel] (`private-…` channels are authorized).
  /// Laravel's `.notification.created` is the bare event name here.
  /// Returns a function that removes the handler (and unsubscribes when the
  /// channel has no handlers left).
  void Function() listen(String channel, String event, RealtimeHandler handler) {
    final byEvent = _listeners.putIfAbsent(channel, () => {});
    final isNewChannel = byEvent.isEmpty;
    byEvent.putIfAbsent(event, () => {}).add(handler);
    if (isNewChannel && connected) _subscribe(channel);
    return () {
      final ev = _listeners[channel];
      ev?[event]?.remove(handler);
      if (ev != null && ev[event]?.isEmpty == true) ev.remove(event);
      if (ev != null && ev.isEmpty) {
        _listeners.remove(channel);
        _send({'event': 'pusher:unsubscribe', 'data': {'channel': channel}});
      }
    };
  }

  void _open() {
    final scheme = Env.reverbScheme == 'https' ? 'wss' : 'ws';
    final uri = Uri.parse('$scheme://${Env.reverbHost}:${Env.reverbPort}/app/${Env.reverbKey}?protocol=7&client=dart&version=1.0&flash=false');
    try {
      final ws = WebSocketChannel.connect(uri);
      _ws = ws;
      _sub = ws.stream.listen(_onFrame, onError: (_) => _scheduleRetry(), onDone: _scheduleRetry, cancelOnError: true);
    } catch (_) {
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    _socketId = null;
    _activity?.cancel();
    if (_token == null) return;
    _retry?.cancel();
    // 1s, 2s, 4s … capped at 30s.
    final delay = Duration(milliseconds: math.min(30000, 1000 * (1 << math.min(_attempt, 5))));
    _attempt++;
    _retry = Timer(delay, () {
      if (_token != null) _open();
    });
  }

  void _send(Map<String, dynamic> msg) {
    try {
      _ws?.sink.add(jsonEncode(msg));
    } catch (_) {}
  }

  void _onFrame(dynamic raw) {
    Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw as String) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final event = msg['event'] as String?;
    Map<String, dynamic> data() {
      final d = msg['data'];
      if (d is String) {
        try {
          final v = jsonDecode(d);
          return v is Map<String, dynamic> ? v : {'value': v};
        } catch (_) {
          return {'value': d};
        }
      }
      return d is Map<String, dynamic> ? d : const {};
    }

    switch (event) {
      case 'pusher:connection_established':
        final d = data();
        _socketId = d['socket_id'] as String?;
        _attempt = 0;
        _armActivity((d['activity_timeout'] as num?)?.toInt() ?? 120);
        for (final ch in _listeners.keys.toList()) {
          _subscribe(ch);
        }
        if (_wasConnected) onReconnect?.call();
        _wasConnected = true;
      case 'pusher:ping':
        _send({'event': 'pusher:pong', 'data': <String, dynamic>{}});
      case 'pusher:error':
        // 4000–4099: the server says don't reconnect (bad app key, etc.);
        // polling carries on.
        final code = (data()['code'] as num?)?.toInt();
        if (code != null && code >= 4000 && code < 4100) {
          _token = null;
          _retry?.cancel();
        }
      case 'pusher:pong':
      case 'pusher_internal:subscription_succeeded':
        break;
      default:
        if (event == null) return;
        final channel = msg['channel'] as String?;
        final handlers = _listeners[channel]?[event];
        if (handlers == null || handlers.isEmpty) return;
        final payload = data();
        for (final h in handlers.toList()) {
          try {
            h(payload);
          } catch (_) {}
        }
    }
    // Any frame proves the link is alive.
    _armActivity(120);
  }

  /// Ping after the server's activity timeout of silence; retry if no reply.
  void _armActivity(int seconds) {
    _activity?.cancel();
    _activity = Timer(Duration(seconds: seconds), () {
      _send({'event': 'pusher:ping', 'data': <String, dynamic>{}});
      _activity = Timer(const Duration(seconds: 30), () {
        try {
          _ws?.sink.close();
        } catch (_) {}
        _scheduleRetry();
      });
    });
  }

  Future<void> _subscribe(String channel) async {
    final socketId = _socketId;
    if (socketId == null) return;
    String? auth;
    if (channel.startsWith('private-') || channel.startsWith('presence-')) {
      try {
        final r = await Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 15))).post<dynamic>(
          Env.broadcastingAuth,
          data: {'socket_id': socketId, 'channel_name': channel},
          options: Options(headers: {
            'Authorization': 'Bearer $_token',
            'Accept': 'application/json',
            'ngrok-skip-browser-warning': 'true',
          }),
        );
        auth = (r.data is Map ? r.data['auth'] : null) as String?;
      } catch (_) {
        return; // unauthorized or offline: polling covers it
      }
      if (auth == null || _socketId != socketId) return;
    }
    _send({
      'event': 'pusher:subscribe',
      'data': {'channel': channel, 'auth': ?auth},
    });
  }
}
