import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage.dart';

/// Light, dark, or whatever the phone uses (the default). Kept on the device.
class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'fermachi_theme';

  @override
  ThemeMode build() => ThemeMode.values.asNameMap()[Prefs.get(_key)] ?? ThemeMode.system;

  void set(ThemeMode mode) {
    state = mode;
    Prefs.set(_key, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
