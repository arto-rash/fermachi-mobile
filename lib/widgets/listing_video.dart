import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'ui.dart';

/// Inline product-video player (tap to play, native controls). Replaces the
/// RN app's WebView `<video>`.
class ListingVideo extends StatefulWidget {
  const ListingVideo({super.key, required this.url, this.height = 220});
  final String url;
  final double height;
  @override
  State<ListingVideo> createState() => _ListingVideoState();
}

class _ListingVideoState extends State<ListingVideo> {
  late final VideoPlayerController _video = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  ChewieController? _chewie;

  @override
  void initState() {
    super.initState();
    _video.initialize().then((_) {
      if (!mounted) return;
      setState(() {
        _chewie = ChewieController(
          videoPlayerController: _video,
          autoPlay: false,
          aspectRatio: _video.value.aspectRatio == 0 ? 16 / 9 : _video.value.aspectRatio,
          allowMuting: true,
        );
      });
    }).catchError((_) {});
  }

  @override
  void dispose() {
    _chewie?.dispose();
    _video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        height: widget.height,
        color: Colors.black,
        alignment: Alignment.center,
        child: _chewie == null
            ? const SizedBox(width: 24, height: 24, child: AppSpinner(strokeWidth: 2, color: Colors.white))
            : Chewie(controller: _chewie!),
      );
}
