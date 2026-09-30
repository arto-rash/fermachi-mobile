import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../widgets/ui.dart';
import 'routes.dart';

/// A link the app doesn't know, or one with a malformed id.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Ionicons.compassOutline,
        title: t.common.notFound,
        action: AppButton(t.tabs.home, icon: Ionicons.homeOutline, onPressed: () => context.go(Routes.home)),
      ),
    );
  }
}
