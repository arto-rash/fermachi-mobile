import 'package:flutter/material.dart';

import '../core/theme/tokens.dart';
import '../widgets/delights/ambient.dart';

/// Shown while the stored token and onboarding flag load: a farm delight plays
/// (another follows if loading takes longer) and the wordmark sits low.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(children: [
          LoadingDelight(),
          Positioned(
            left: 0,
            right: 0,
            bottom: 72,
            child: Text('Fermachi',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: AppFont.base, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.5)),
          ),
        ]),
      );
}
