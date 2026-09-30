// Listing media inputs — ports of ImagesField.tsx, ImagePickerField.tsx and
// VideoField.tsx. Each uploads as soon as something is picked and reports the
// hosted URL(s).

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';

import '../core/api/api_error.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/api.dart';
import 'dialogs.dart';
import 'ui.dart';

/// A rounded box with a dashed outline (RN borderStyle: "dashed").
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    this.radius = AppRadius.md,
    this.color = AppColors.border,
    this.fill,
    this.width,
    this.height,
    this.padding,
  });
  final Widget child;
  final double radius;
  final Color color;
  final Color? fill;
  final double? width, height;
  final EdgeInsetsGeometry? padding;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashPainter(color, radius),
    child: Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: child,
    ),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color || old.radius != radius;
}

Future<ImageSource?> _askSource(BuildContext context) {
  final t = context.t;
  return showChoiceSheet<ImageSource>(
    context,
    title: t.imagePicker.addPhoto,
    options: [(label: t.imagePicker.chooseFromLibrary, value: ImageSource.gallery), (label: t.imagePicker.takePhoto, value: ImageSource.camera)],
  );
}

String _errText(BuildContext context, Object e) => e is ApiError ? e.message : context.t.common.failed;

const int kMaxListingPhotos = 8;

/// Multi-image picker for a listing: hosted URLs in [value]; first = cover.
class ImagesField extends StatefulWidget {
  const ImagesField({super.key, required this.value, required this.onChange});
  final List<String> value;
  final ValueChanged<List<String>> onChange;
  @override
  State<ImagesField> createState() => _ImagesFieldState();
}

class _ImagesFieldState extends State<ImagesField> {
  bool _uploading = false;

  Future<void> _add(List<String> paths) async {
    final room = kMaxListingPhotos - widget.value.length;
    final slice = paths.take(room < 0 ? 0 : room).toList();
    if (slice.isEmpty) return;
    setState(() => _uploading = true);
    try {
      final urls = await UploadApi.images(slice);
      widget.onChange([...widget.value, ...urls]);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, context.t.imagePicker.uploadFailed, _errText(context, e)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _choose() async {
    final t = context.t;
    if (widget.value.length >= kMaxListingPhotos) {
      return showAlert(context, t.imagePicker.maxReached(count: kMaxListingPhotos));
    }
    final src = await _askSource(context);
    if (src == null) return;
    final picker = ImagePicker();
    try {
      if (src == ImageSource.gallery) {
        final files = await picker.pickMultiImage(imageQuality: 60, limit: (kMaxListingPhotos - widget.value.length).clamp(2, kMaxListingPhotos));
        await _add(files.map((f) => f.path).toList());
      } else {
        final f = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
        if (f != null) await _add([f.path]);
      }
    } catch (_) {
      if (mounted) {
        unawaited(
          showAlert(context, t.imagePicker.permissionNeeded, src == ImageSource.camera ? t.imagePicker.cameraPermission : t.imagePicker.libraryPermission),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final v = widget.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < v.length; i++)
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CachedNetworkImage(imageUrl: v[i], fit: BoxFit.cover, memCacheWidth: cacheW(context, 120)),
                      ),
                      if (i == 0)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.5),
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              t.imagePicker.cover,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Pressable(
                          onPressed: () => widget.onChange([...v]..removeAt(i)),
                          semanticLabel: context.t.common.remove,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), shape: BoxShape.circle),
                            child: const Icon(Ionicons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (v.length < kMaxListingPhotos)
              Pressable(
                onPressed: _uploading ? null : _choose,
                child: DashedBox(
                  width: 96,
                  height: 96,
                  fill: AppColors.borderSoft,
                  child: _uploading
                      ? const SizedBox(width: 22, height: 22, child: AppSpinner(strokeWidth: 2.4))
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Ionicons.cameraOutline, size: 24, color: AppColors.muted),
                            const SizedBox(height: 2),
                            Text(
                              t.imagePicker.addPhoto,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted),
                            ),
                          ],
                        ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          t.imagePicker.photosHint(count: kMaxListingPhotos),
          style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft),
        ),
      ],
    );
  }
}

/// A single photo with replace/remove (equipment, farms, legacy listings).
class ImagePickerField extends StatefulWidget {
  const ImagePickerField({super.key, required this.value, required this.onChange});
  final String? value;
  final ValueChanged<String?> onChange;
  @override
  State<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<ImagePickerField> {
  bool _uploading = false;

  Future<void> _choose() async {
    final t = context.t;
    final src = await _askSource(context);
    if (src == null) return;
    XFile? f;
    try {
      f = await ImagePicker().pickImage(source: src, imageQuality: 70);
    } catch (_) {
      if (mounted) {
        unawaited(
          showAlert(context, t.imagePicker.permissionNeeded, src == ImageSource.camera ? t.imagePicker.cameraPermission : t.imagePicker.libraryPermission),
        );
      }
      return;
    }
    if (f == null) return;
    setState(() => _uploading = true);
    try {
      widget.onChange((await UploadApi.image(f.path)).url);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.imagePicker.uploadFailed, _errText(context, e)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _remove() async {
    final t = context.t;
    if (await showConfirm(context, title: t.imagePicker.removePhoto, confirmLabel: t.imagePicker.remove, destructive: true)) {
      widget.onChange(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (widget.value != null) {
      Widget action(IconData icon, String label, Color color, VoidCallback onTap) => Expanded(
        child: Pressable(
          onPressed: _uploading ? null : onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: color),
                ),
              ],
            ),
          ),
        ),
      );
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Stack(
              children: [
                CachedNetworkImage(imageUrl: widget.value!, width: double.infinity, height: 180, fit: BoxFit.cover),
                if (_uploading)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: const Center(child: AppSpinner(color: Colors.white)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              action(Ionicons.swapHorizontal, t.imagePicker.replace, AppColors.foreground, _choose),
              const SizedBox(width: AppSpacing.sm),
              action(Ionicons.trashOutline, t.imagePicker.remove, AppColors.danger, _remove),
            ],
          ),
        ],
      );
    }
    return Pressable(
      onPressed: _uploading ? null : _choose,
      child: DashedBox(
        height: 140,
        width: double.infinity,
        radius: AppRadius.lg,
        fill: AppColors.borderSoft,
        child: _uploading
            ? const AppSpinner()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Ionicons.cameraOutline, size: 28, color: AppColors.muted),
                  const SizedBox(height: 6),
                  Text(
                    t.imagePicker.addPhoto,
                    style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: AppColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.imagePicker.optionalHint,
                    style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft),
                  ),
                ],
              ),
      ),
    );
  }
}

/// One optional product video per listing (≤ 60 s from the library).
class VideoField extends StatefulWidget {
  const VideoField({super.key, required this.value, required this.onChange});
  final String? value;
  final ValueChanged<String?> onChange;
  @override
  State<VideoField> createState() => _VideoFieldState();
}

class _VideoFieldState extends State<VideoField> {
  bool _uploading = false;

  Future<void> _pick() async {
    final t = context.t;
    XFile? f;
    try {
      f = await ImagePicker().pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 60));
    } catch (_) {
      if (mounted) unawaited(showAlert(context, t.imagePicker.permissionNeeded, t.imagePicker.libraryPermission));
      return;
    }
    if (f == null) return;
    setState(() => _uploading = true);
    try {
      widget.onChange((await UploadApi.video(f.path)).url);
    } catch (e) {
      if (mounted) unawaited(showAlert(context, t.video.uploadFailed, _errText(context, e)));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.value != null)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                const Icon(Ionicons.videocam, size: 22, color: AppColors.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    t.video.attached,
                    style: const TextStyle(fontSize: AppFont.sm, color: AppColors.foreground),
                  ),
                ),
                Pressable(
                  onPressed: () => widget.onChange(null),
                  semanticLabel: t.video.remove,
                  child: const Icon(Ionicons.trashOutline, size: 20, color: AppColors.danger),
                ),
              ],
            ),
          )
        else
          Pressable(
            onPressed: _uploading ? null : _pick,
            child: Opacity(
              opacity: _uploading ? 0.6 : 1,
              child: DashedBox(
                width: double.infinity,
                radius: AppRadius.lg,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_uploading)
                      const SizedBox(width: 16, height: 16, child: AppSpinner(strokeWidth: 2))
                    else
                      const Icon(Ionicons.videocamOutline, size: 20, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      _uploading ? t.video.uploading : t.video.add,
                      style: const TextStyle(fontSize: AppFont.sm, fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          t.video.hint,
          style: const TextStyle(fontSize: AppFont.xs, color: AppColors.mutedSoft),
        ),
      ],
    );
  }
}
