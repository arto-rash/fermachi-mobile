import 'package:flutter/material.dart';

import '../core/theme/tokens.dart';

/// Shown while the stored token and onboarding flag load. The RN app plays a
/// farm "delight" animation here (ported in phase 3); the wordmark sits low.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(children: [
          Center(child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.6))),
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
