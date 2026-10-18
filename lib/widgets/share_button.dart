import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/deep_links.dart';
import '../core/i18n/locale.dart';
import 'ui.dart';

/// App-bar share action: shares [title] with the public link to [webPath].
/// [glass]: the round frosted button for a photo header.
class ShareButton extends StatelessWidget {
  const ShareButton({super.key, required this.title, required this.webPath, this.glass = false});
  final String title, webPath;
  final bool glass;

  @override
  Widget build(BuildContext context) => glass
      ? AppIconButton(Ionicons.shareOutline, label: context.t.common.share, tone: IconTone.glass,
          onPressed: () => shareLink(context, title: title, webPath: webPath))
      : IconButton(
        tooltip: context.t.common.share,
        onPressed: () => shareLink(context, title: title, webPath: webPath),
        icon: const Icon(Ionicons.shareOutline, size: 22),
      );
}
