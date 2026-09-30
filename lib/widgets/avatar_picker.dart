// Circular avatar picker + crop. Port of AvatarPicker.tsx / AvatarCropModal.tsx:
// the crop rectangle (source pixels) goes to the server with the upload, which
// does the pixel work.

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/api.dart';
import 'dialogs.dart';
import 'ui.dart';

/// A crop in source-image pixels, plus the source size for local previews.
class AvatarCrop {
  const AvatarCrop({required this.x, required this.y, required this.w, required this.h, required this.srcW, required this.srcH});
  final int x, y, w, h;
  final double srcW, srcH;
  CropRect get rect => CropRect(x, y, w, h);
}

/// Library or camera → circular crop. Returns (path, crop) or null.
Future<({String path, AvatarCrop? crop})?> pickAvatar(BuildContext context) async {
  final t = context.t;
  final source = await showChoiceSheet<ImageSource>(context, title: t.imagePicker.addPhoto, options: [
    (label: t.imagePicker.chooseFromLibrary, value: ImageSource.gallery),
    (label: t.imagePicker.takePhoto, value: ImageSource.camera),
  ]);
  if (source == null || !context.mounted) return null;
  XFile? file;
  try {
    file = await ImagePicker().pickImage(source: source, imageQuality: 80);
  } catch (_) {
    if (context.mounted) {
      await showAlert(context, t.imagePicker.permissionNeeded,
          source == ImageSource.camera ? t.imagePicker.cameraPermission : t.imagePicker.libraryPermission);
    }
    return null;
  }
  if (file == null || !context.mounted) return null;
  // Zero/unknown dimensions would break the crop math: hand it over uncropped.
  final size = await _imageSize(file.path);
  if (size == null || !context.mounted) return (path: file.path, crop: null);
  final crop = await Navigator.of(context).push<AvatarCrop>(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => AvatarCropScreen(path: file!.path, srcW: size.width, srcH: size.height),
  ));
  if (crop == null) return null;
  return (path: file.path, crop: crop);
}

Future<Size?> _imageSize(String path) async {
  try {
    final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
    final frame = await codec.getNextFrame();
    final s = Size(frame.image.width.toDouble(), frame.image.height.toDouble());
    frame.image.dispose();
    return s.width > 0 && s.height > 0 ? s : null;
  } catch (_) {
    return null;
  }
}

/// Tappable circular avatar with a camera badge.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({super.key, this.uri, this.localPath, this.crop, this.name, this.size = 96, this.uploading = false, required this.onPick});

  /// Hosted photo URL (already uploaded).
  final String? uri;

  /// A picked, not-yet-uploaded file, previewed with its pending [crop].
  final String? localPath;
  final AvatarCrop? crop;
  final String? name;
  final double size;
  final bool uploading;
  final void Function(String path, AvatarCrop? crop) onPick;

  @override
  Widget build(BuildContext context) {
    final badge = math.max(24.0, (size * 0.28).roundToDouble());
    final inner = size - 12;
    Widget face;
    if (localPath != null && crop != null) {
      face = CroppedCirclePreview(path: localPath!, crop: crop!, size: inner);
    } else if (localPath != null) {
      face = ClipOval(child: Image.file(File(localPath!), width: inner, height: inner, fit: BoxFit.cover));
    } else {
      face = Avatar(uri: uri, name: name, size: inner);
    }
    return Pressable(
      onPressed: uploading
          ? null
          : () async {
              final r = await pickAvatar(context);
              if (r != null) onPick(r.path, r.crop);
            },
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: context.c.card,
              shape: BoxShape.circle,
              border: Border.all(color: context.c.primary, width: 3),
            ),
            child: face,
          ),
          if (uploading)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                child: const Center(child: AppSpinner(color: Colors.white)),
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: badge,
              height: badge,
              decoration: BoxDecoration(
                color: context.c.primary,
                shape: BoxShape.circle,
                border: Border.all(color: context.c.card, width: 2),
              ),
              child: Icon(Ionicons.camera, size: badge * 0.5, color: context.c.primaryForeground),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Exactly the region a crop selected, before any upload.
class CroppedCirclePreview extends StatelessWidget {
  const CroppedCirclePreview({super.key, required this.path, required this.crop, required this.size});
  final String path;
  final AvatarCrop crop;
  final double size;
  @override
  Widget build(BuildContext context) {
    final scale = size / crop.w;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: Transform.translate(
            offset: Offset(-crop.x * scale, -crop.y * scale),
            child: Image.file(File(path), width: crop.srcW * scale, height: crop.srcH * scale, fit: BoxFit.fill),
          ),
        ),
      ),
    );
  }
}

const double _maxZoom = 5;

/// Pan and pinch the picture under a fixed round window.
class AvatarCropScreen extends StatefulWidget {
  const AvatarCropScreen({super.key, required this.path, required this.srcW, required this.srcH});
  final String path;
  final double srcW, srcH;
  @override
  State<AvatarCropScreen> createState() => _AvatarCropScreenState();
}

class _AvatarCropScreenState extends State<AvatarCropScreen> {
  double _zoom = 1, _tx = 0, _ty = 0;
  double _startZoom = 1, _startX = 0, _startY = 0;
  Offset _focal = Offset.zero;

  double _clamp(double v, double overflow) {
    final max = math.max(0.0, overflow / 2);
    return v.clamp(-max, max);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final mq = MediaQuery.of(context);
    final winW = mq.size.width, winH = mq.size.height;
    // The round window: fits phones, stays reasonable on tablets.
    final d = math.min(320.0, math.min(winW, winH * 0.6) - AppSpacing.xl * 2);
    // At zoom 1 the short side exactly fills the circle.
    final base = d / math.min(widget.srcW, widget.srcH);
    final scale = base * _zoom;
    final b = math.max(winW, winH);

    Widget roundBtn(IconData icon, VoidCallback onTap) => Pressable(
          onPressed: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle),
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        );

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            onScaleStart: (e) {
              _startZoom = _zoom;
              _startX = _tx;
              _startY = _ty;
              _focal = e.focalPoint;
            },
            onScaleUpdate: (e) => setState(() {
              final next = (_startZoom * e.scale).clamp(1.0, _maxZoom);
              final factor = next / _startZoom;
              _zoom = next;
              final s = base * next;
              // Scale the offset with the zoom so the point under the centre
              // stays put, then add the finger's travel.
              final dx = e.focalPoint.dx - _focal.dx, dy = e.focalPoint.dy - _focal.dy;
              _tx = _clamp(_startX * factor + dx, widget.srcW * s - d);
              _ty = _clamp(_startY * factor + dy, widget.srcH * s - d);
            }),
            child: Container(
              color: Colors.transparent,
              alignment: Alignment.center,
              child: OverflowBox(
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: Transform.translate(
                  offset: Offset(_tx, _ty),
                  child: Image.file(File(widget.path), width: widget.srcW * scale, height: widget.srcH * scale, fit: BoxFit.fill),
                ),
              ),
            ),
          ),
        ),
        // Dark surround with a round hole: one big bordered circle.
        IgnorePointer(
          child: Center(
            child: OverflowBox(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              child: Container(
                width: d + b * 2,
                height: d + b * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black.withValues(alpha: 0.62), width: b),
                ),
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: Center(
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2),
              ),
            ),
          ),
        ),
        Positioned(
          top: mq.padding.top + AppSpacing.md,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            roundBtn(Ionicons.close, () => Navigator.pop(context)),
            Text(t.imagePicker.cropTitle,
                style: const TextStyle(color: Colors.white, fontSize: AppFont.base, fontWeight: FontWeight.w700)),
            roundBtn(Ionicons.refresh, () => setState(() {
                  _zoom = 1;
                  _tx = 0;
                  _ty = 0;
                })),
          ]),
        ),
        Positioned(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          bottom: mq.padding.bottom + AppSpacing.xl,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t.imagePicker.cropHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: AppFont.sm)),
            const SizedBox(height: AppSpacing.sm),
            AppButton(t.common.save, icon: Ionicons.checkmark, full: true, onPressed: () {
              // The circle's centre, in source-image pixels.
              final cx = widget.srcW / 2 - _tx / scale;
              final cy = widget.srcH / 2 - _ty / scale;
              final w = d / scale;
              Navigator.pop(
                context,
                AvatarCrop(
                  x: math.max(0, (cx - w / 2).round()),
                  y: math.max(0, (cy - w / 2).round()),
                  w: w.round(),
                  h: w.round(),
                  srcW: widget.srcW,
                  srcH: widget.srcH,
                ),
              );
            }),
          ]),
        ),
      ]),
    );
  }
}
