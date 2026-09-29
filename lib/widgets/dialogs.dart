// RN `Alert.alert` equivalents: platform-adaptive dialogs (Cupertino on iOS,
// Material on Android), like the native alerts the RN app showed.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';

Future<void> showAlert(BuildContext context, String title, [String? message]) => showAdaptiveDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          adaptiveAction(ctx, label: 'OK', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );

/// Returns true when the member confirms. [destructive] paints the confirm
/// button red (RN `style: "destructive"`).
Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final r = await showAdaptiveDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        adaptiveAction(ctx, label: cancelLabel ?? context.t.common.cancel, onPressed: () => Navigator.pop(ctx, false)),
        adaptiveAction(ctx, label: confirmLabel, destructive: destructive, onPressed: () => Navigator.pop(ctx, true)),
      ],
    ),
  );
  return r ?? false;
}

/// A list of choices plus Cancel (RN Alert with several buttons).
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  String? message,
  required List<({String label, T value})> options,
}) =>
    showAdaptiveDialog<T>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          for (final o in options) adaptiveAction(ctx, label: o.label, onPressed: () => Navigator.pop(ctx, o.value)),
          adaptiveAction(ctx, label: context.t.common.cancel, onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );

/// A text prompt (e.g. a decline reason). Returns null on cancel.
Future<String?> showPrompt(BuildContext context, {required String title, String? message, String? placeholder, required String confirmLabel}) {
  final ctl = TextEditingController();
  return showAdaptiveDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        if (message != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(message)),
        Material(
          color: Colors.transparent,
          child: TextField(controller: ctl, autofocus: true, decoration: InputDecoration(hintText: placeholder)),
        ),
      ]),
      actions: [
        adaptiveAction(ctx, label: context.t.common.cancel, onPressed: () => Navigator.pop(ctx)),
        adaptiveAction(ctx, label: confirmLabel, onPressed: () => Navigator.pop(ctx, ctl.text)),
      ],
    ),
  );
}

Widget adaptiveAction(BuildContext context, {required String label, required VoidCallback onPressed, bool destructive = false}) {
  if (Theme.of(context).platform == TargetPlatform.iOS) {
    return CupertinoDialogAction(onPressed: onPressed, isDestructiveAction: destructive, child: Text(label));
  }
  return TextButton(
    onPressed: onPressed,
    child: Text(label, style: TextStyle(color: destructive ? AppColors.danger : AppColors.primary, fontWeight: FontWeight.w600)),
  );
}

/// A small transient message (RN used Alert for most of these).
void showToast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));
}
