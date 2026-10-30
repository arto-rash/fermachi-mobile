// Picking an ID card or licence photo for a tractor approval. The file goes to
// private storage (only the Fermachi team can open it), so the preview is the
// local file, and a document already on file just shows as added.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/api/api_error.dart';
import '../../core/i18n/locale.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';

class DocumentPicker extends StatefulWidget {
  const DocumentPicker({super.key, required this.label, required this.onFile, this.hasFile = false});
  final String label;

  /// The private path to send with the form.
  final ValueChanged<String> onFile;

  /// A document is already on file (an edit).
  final bool hasFile;

  @override
  State<DocumentPicker> createState() => _DocumentPickerState();
}

class _DocumentPickerState extends State<DocumentPicker> {
  String? _local;
  bool _busy = false;

  Future<void> _pick() async {
    final t = context.t;
    final source = await showChoiceSheet<ImageSource>(context, title: t.imagePicker.addPhoto, options: [
      (label: t.imagePicker.takePhoto, value: ImageSource.camera),
      (label: t.imagePicker.chooseFromLibrary, value: ImageSource.gallery),
    ]);
    if (source == null || !mounted) return;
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
      setState(() => _local = f!.path);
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
    final o = context.t.ownerSetup;
    final added = _local != null || widget.hasFile;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label, style: context.tt.labelLarge),
      const SizedBox(height: AppSpacing.sm),
      Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: _local != null
              ? Image.file(File(_local!), width: 96, height: 64, fit: BoxFit.cover)
              : Container(
                  width: 96,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: added ? c.primary : c.border),
                  ),
                  child: Icon(added ? Ionicons.checkmarkCircle : Ionicons.cameraOutline, color: added ? c.primary : c.muted),
                ),
        ),
        const SizedBox(width: AppSpacing.md),
        AppButton(added ? o.changePhoto : o.addPhoto,
            icon: Ionicons.cameraOutline, variant: ButtonVariant.outline, small: true, loading: _busy, onPressed: _busy ? null : _pick),
      ]),
    ]);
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
