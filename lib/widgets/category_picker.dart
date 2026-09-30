import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../core/format.dart';
import '../core/i18n/locale.dart';
import '../core/theme/tokens.dart';
import '../data/catalog.dart';
import '../data/models.g.dart';
import 'ui.dart';

/// The taxonomy chooser: search first (full-path rows, one tap from any
/// depth), else drill one level at a time; a branch is pickable via its
/// "Hamısı: X" row.
class CategoryPicker extends StatefulWidget {
  const CategoryPicker({super.key, required this.categories, required this.selectedId, required this.onPick});
  final List<Category> categories;
  final int? selectedId;
  final void Function(Category node, List<Category> path) onPick;

  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker> {
  final _q = TextEditingController();
  List<Category> _trail = [];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _pick(Category n, List<Category> path) {
    _q.clear();
    setState(() {});
    widget.onPick(n, path);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final q = _q.text.trim().toLowerCase();
    final current = _trail.isEmpty ? null : _trail.last;
    final level = current == null ? widget.categories : (current.children ?? const <Category>[]);
    final children = <Widget>[];

    if (q.isNotEmpty) {
      final results = flattenCategories(widget.categories)
          .where((e) => categoryName(e.node.name, e.node.slug).toLowerCase().contains(q) || e.node.name.toLowerCase().contains(q))
          .take(12)
          .toList();
      if (results.isEmpty) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: MutedText(t.newListing.categoryNoMatch, textAlign: TextAlign.center),
        ));
      }
      for (final r in results) {
        children.add(_Row(
          active: widget.selectedId == r.node.id,
          title: categoryName(r.node.name, r.node.slug),
          subtitle: r.path.length > 1 ? r.path.sublist(0, r.path.length - 1).map((p) => categoryName(p.name, p.slug)).join(' › ') : null,
          onPressed: () => _pick(r.node, r.path),
        ));
      }
    } else {
      if (current != null) {
        children
          ..add(Pressable(
            onPressed: () => setState(() => _trail = _trail.sublist(0, _trail.length - 1)),
            semanticLabel: context.t.common.back,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(children: [
                const Icon(Ionicons.chevronBack, size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(_trail.map((c) => categoryName(c.name, c.slug)).join(' › '),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: AppFont.sm)),
                ),
              ]),
            ),
          ))
          ..add(_Row(
            active: widget.selectedId == current.id,
            emphasized: true,
            title: t.newListing.categoryAll(name: categoryName(current.name, current.slug)),
            onPressed: () => _pick(current, _trail),
          ));
      }
      for (final c in level) {
        final kids = c.children?.isNotEmpty ?? false;
        children.add(_Row(
          active: widget.selectedId == c.id,
          chevron: kids,
          title: categoryName(c.name, c.slug),
          onPressed: () => kids ? setState(() => _trail = [..._trail, c]) : _pick(c, [..._trail, c]),
        ));
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: _q,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: AppFont.base),
        decoration: fieldDecoration(hint: t.newListing.categorySearch),
      ),
      const SizedBox(height: AppSpacing.sm),
      for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.xs), children[i]],
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, this.subtitle, required this.active, this.emphasized = false, this.chevron = false, required this.onPressed});
  final String title;
  final String? subtitle;
  final bool active, emphasized, chevron;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Pressable(
        onPressed: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: active ? AppColors.primarySoft : AppColors.card,
            border: Border.all(color: active ? AppColors.primary : AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFont.base,
                      fontWeight: emphasized || active ? FontWeight.w700 : FontWeight.w600,
                      color: active || emphasized ? AppColors.primary : AppColors.foreground,
                    )),
                if (subtitle != null)
                  Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: AppFont.xs, color: AppColors.muted)),
              ]),
            ),
            if (chevron)
              const Icon(Ionicons.chevronForward, size: 18, color: AppColors.muted)
            else if (active)
              const Icon(Ionicons.checkmarkCircle, size: 20, color: AppColors.primary),
          ]),
        ),
      );
}
