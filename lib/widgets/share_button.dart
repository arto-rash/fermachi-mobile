import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/deep_links.dart';
import '../core/i18n/locale.dart';

/// App-bar share action: shares [title] with the public link to [webPath].
class ShareButton extends StatelessWidget {
  const ShareButton({super.key, required this.title, required this.webPath});
  final String title, webPath;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: context.t.common.share,
        onPressed: () => shareLink(context, title: title, webPath: webPath),
        icon: const Icon(Ionicons.shareOutline, size: 22),
      );
}
