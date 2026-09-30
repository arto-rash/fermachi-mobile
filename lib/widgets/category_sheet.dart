import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/models.g.dart';
import 'category_picker.dart';
import 'ui.dart';

/// Bottom sheet to pick a category (drill-down and search), with an "All"
/// row on top. Resolves to `(id: null)` for All, `null` when dismissed.
Future<({int? id})?> showCategorySheet(BuildContext context, {required List<Category> categories, int? selectedId}) {
  final t = context.t;
  return showModalBottomSheet<({int? id})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final mq = MediaQuery.of(ctx);
      return Padding(
        padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(maxHeight: mq.size.height * 0.82),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, mq.padding.bottom + AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.newListing.category,
                      style: const TextStyle(fontSize: AppFont.lg, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Pressable(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Icon(Ionicons.close, size: 22, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Pressable(
                        onPressed: () => Navigator.pop(ctx, (id: null)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: AppSpacing.md),
                          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: selectedId == null ? AppColors.primarySoft : AppColors.card,
                            border: Border.all(color: selectedId == null ? AppColors.primary : AppColors.border, width: 1.5),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.discover.allCategories,
                                  style: TextStyle(
                                    fontSize: AppFont.base,
                                    fontWeight: FontWeight.w700,
                                    color: selectedId == null ? AppColors.primary : AppColors.foreground,
                                  ),
                                ),
                              ),
                              if (selectedId == null) const Icon(Ionicons.checkmarkCircle, size: 20, color: AppColors.primary),
                            ],
                          ),
                        ),
                      ),
                      CategoryPicker(categories: categories, selectedId: selectedId, onPick: (c, _) => Navigator.pop(ctx, (id: c.id))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
