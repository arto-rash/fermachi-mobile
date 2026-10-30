// Picking an ID card, licence or texpasport photo for a tractor approval. The
// file goes to private storage (only the Fermachi team can open it), so the
// preview is the local file, and a document already on file just shows as added.

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';

/// An ID card or licence photo, with its label above.
class DocumentPicker extends StatelessWidget {
  const DocumentPicker({super.key, required this.label, required this.onFile, this.hasFile = false});
  final String label;

  /// The private path to send with the form.
  final ValueChanged<String> onFile;

  /// A document is already on file (an edit).
  final bool hasFile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.tt.labelLarge),
      const SizedBox(height: AppSpacing.sm),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: DocumentTile(onFile: onFile, hasFile: hasFile),
      ),
    ],
  );
}

/// One document photo as a card-shaped tile: tapping it opens the camera, the
/// link under it the gallery (no menu in between). The picked photo fills the
/// tile with a check.
class DocumentTile extends StatefulWidget {
  const DocumentTile({super.key, this.title, required this.onFile, this.hasFile = false});

  /// Shown inside the tile (e.g. "Ön tərəf").
  final String? title;
  final ValueChanged<String> onFile;
  final bool hasFile;

  @override
  State<DocumentTile> createState() => _DocumentTileState();
}

class _DocumentTileState extends State<DocumentTile> {
  XFile? _local;
  bool _busy = false;

  Future<void> _pick(ImageSource source) async {
    final t = context.t;
    XFile? f;
    try {
      f = await ImagePicker().pickImage(source: source, imageQuality: 80, maxWidth: 2000);
    } catch (_) {
      if (mounted) showToast(context, source == ImageSource.camera ? t.imagePicker.cameraPermission : t.imagePicker.libraryPermission);
      return;
    }
    if (f == null) return;
    setState(() => _busy = true);
    try {
      final path = await UploadApi.document(f.path);
      setState(() => _local = f);
      widget.onFile(path);
    } catch (e) {
      if (mounted) showToast(context, e is ApiError ? e.message : t.imagePicker.uploadFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    final added = _local != null || widget.hasFile;
    final radius = BorderRadius.circular(AppRadius.md);
    return Column(
      children: [
        Semantics(
          button: true,
          label: [?widget.title, t.imagePicker.takePhoto].join(', '),
          child: Material(
            color: added ? c.primarySoft : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: added ? c.primary : c.border, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _busy ? null : () => _pick(ImageSource.camera),
              child: AspectRatio(
                aspectRatio: 1.58,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_local != null)
                      kIsWeb ? Image.network(_local!.path, fit: BoxFit.cover) : Image.file(File(_local!.path), fit: BoxFit.cover)
                    else
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(added ? Ionicons.checkmarkCircle : Ionicons.cameraOutline, size: 26, color: added ? c.primary : c.muted),
                          if (widget.title != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.title!,
                              style: TextStyle(fontWeight: FontWeight.w600, color: c.foreground, fontSize: AppFont.sm),
                            ),
                          ],
                          const SizedBox(height: 2),
                          Text(
                            added ? t.ownerSetup.changePhoto : t.imagePicker.takePhoto,
                            style: TextStyle(color: c.muted, fontSize: AppFont.xs),
                          ),
                        ],
                      ),
                    if (_local != null)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                          child: Icon(Ionicons.checkmark, size: 14, color: c.primaryForeground),
                        ),
                      ),
                    if (_busy)
                      ColoredBox(
                        color: Colors.black26,
                        child: Center(child: CircularProgressIndicator(color: c.primaryForeground)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _busy ? null : () => _pick(ImageSource.gallery),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            foregroundColor: c.primary,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          icon: const Icon(Ionicons.imageOutline, size: 16),
          label: Text(
            t.imagePicker.chooseFromLibrary,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

/// The driving licence's series and number: required, with a hint on where to
/// find it (nobody filled in a bare "Vəsiqə nömrəsi").
class LicenceNumberField extends StatelessWidget {
  const LicenceNumberField({super.key, required this.controller, this.error});
  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final o = context.t.operatorSetup;
    return AppField(
      label: o.licenceNumber,
      placeholder: 'SV 123456',
      hint: o.licenceNumberHint,
      controller: controller,
      error: error,
      required: true,
      textCapitalization: TextCapitalization.characters,
    );
  }
}
