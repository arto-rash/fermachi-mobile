import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ionicons/ionicons.dart';
import '../../widgets/mdi_icons.g.dart';

import '../../core/i18n/locale.dart' show DynamicKeys;
import '../../core/i18n/strings.g.dart';

/// The point the member offered when the account knows of no land, plus the
/// asking/denied flags. Shared by the home banner and the weather screen.
class WeatherAtState {
  const WeatherAtState({this.lat, this.lng, this.asking = false, this.denied = false});
  final double? lat, lng;
  final bool asking, denied;
  bool get has => lat != null && lng != null;
  Map<String, Object?>? get params => has ? {'lat': lat, 'lng': lng} : null;
}

class WeatherAtController extends Notifier<WeatherAtState> {
  @override
  WeatherAtState build() => const WeatherAtState();

  /// Only ever on a tap: asking on screen open trains people to deny it.
  Future<void> ask() async {
    state = WeatherAtState(lat: state.lat, lng: state.lng, asking: true);
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        state = const WeatherAtState(denied: true);
        return;
      }
      // Medium accuracy: a forecast grid is kilometres wide.
      final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium));
      state = WeatherAtState(lat: pos.latitude, lng: pos.longitude);
    } catch (_) {
      state = const WeatherAtState(denied: true);
    }
  }
}

final weatherAtProvider = NotifierProvider<WeatherAtController, WeatherAtState>(WeatherAtController.new);

/// "partly_cloudy" → t.weather.conditionPartlyCloudy.
String conditionLabel(Translations t, String condition) {
  final parts = condition.split('_');
  final key = parts.map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1)).join();
  return t.tr('weather.condition$key');
}

IconData conditionIcon(String c) => switch (c) {
      'clear' => Ionicons.sunnyOutline,
      'partly_cloudy' => Ionicons.partlySunnyOutline,
      'rain' => Ionicons.rainyOutline,
      'storm' => Ionicons.thunderstormOutline,
      'snow' => Ionicons.snowOutline,
      _ => Ionicons.cloudyOutline,
    };

/// The advice line's icon; wind has no Ionicons glyph so it borrows MDI.
IconData adviceIcon(String adviceKey, String condition) => switch (adviceKey) {
      'frost' => Ionicons.snowOutline,
      'rain' => Ionicons.rainyOutline,
      'heat' => Ionicons.sunnyOutline,
      'wind' => MdiIcons.weatherWindy,
      _ => conditionIcon(condition),
    };
