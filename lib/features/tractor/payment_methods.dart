// How a farmer pays a tractor job (FLOWS.md "Traktor işi" → Money): cash to
// the owner after the work, or a bank transfer to our account that an admin
// confirms. Card and the farm card come later ("Tezliklə").

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/format.dart';
import '../../core/i18n/locale.dart';
import '../../core/query.dart';
import '../../core/query_keys.dart';
import '../../core/theme/tokens.dart';
import '../../data/api.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/ui.dart';

/// The four ways to pay, the last two not yet open.
const tractorPayMethods = <(String, IconData, bool)>[
  ('cash', Ionicons.cashOutline, true),
  ('bank_transfer', Ionicons.businessOutline, true),
  ('card', Ionicons.cardOutline, false),
  ('farm_card', Ionicons.leafOutline, false),
];

/// One payment option: icon, name, a short line, or "Tezliklə" when closed.
class PayMethodCard extends StatelessWidget {
  const PayMethodCard({super.key, required this.method, required this.icon, required this.enabled, required this.selected, this.onPressed});
  final String method;
  final IconData icon;
  final bool enabled, selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.t.payMethod;
    final k = context.c;
    final sub = switch (method) { 'cash' => p.cashSub, 'bank_transfer' => p.bankSub, _ => null };
    final fg = !enabled ? k.muted : (selected ? k.primary : k.foreground);
    return Pressable(
      onPressed: enabled ? onPressed : null,
      selected: selected,
      semanticLabel: p.name[method] ?? method,
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? k.primarySoft : (enabled ? k.card : k.surface2),
          border: Border.all(color: selected ? k.primary : k.border, width: selected ? 2 : 1),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 22, color: fg),
            const Spacer(),
            if (!enabled) AppBadge(p.soon, tone: StatusTone.amber) else if (selected) Icon(Ionicons.checkmarkCircle, size: 20, color: k.primary),
          ]),
          const SizedBox(height: 8),
          Text(p.name[method] ?? method, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: fg)),
          if (sub != null) Text(sub, style: TextStyle(fontSize: 12, color: k.muted)),
        ]),
      ),
    );
  }
}

/// Our bank account (admin contact settings), each value copyable, and the
/// amount to send.
class BankDetailsCard extends StatelessWidget {
  const BankDetailsCard({super.key, this.amount, this.currency});
  final double? amount;
  final String? currency;

  @override
  Widget build(BuildContext context) => QueryBuilder<ContactSettings>(
        queryKey: Qk.contact,
        fetch: SettingsApi.contact,
        staleTime: const Duration(minutes: 5),
        builder: (context, q) {
          final p = context.t.payMethod;
          final s = q.data;
          if (s == null) return q.loading ? const Padding(padding: EdgeInsets.all(AppSpacing.md), child: LoadingView()) : const SizedBox.shrink();
          final rows = <(String, String?)>[
            (p.bankName, s.bankName),
            (p.iban, s.bankIban),
            (p.recipient, s.bankRecipient),
            (p.voen, s.bankVoen),
          ].where((r) => (r.$2 ?? '').isNotEmpty).toList();
          final k = context.c;
          return Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
            decoration: BoxDecoration(color: k.surface2, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (rows.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: MutedText(p.bankMissing)),
              for (final (label, value) in rows) _CopyRow(label: label, value: value!),
              if (amount != null) _CopyRow(label: p.amount, value: fmtMoney(amount, currency), copy: amount!.toStringAsFixed(2)),
            ]),
          );
        },
      );
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value, this.copy});
  final String label, value;

  /// What goes to the clipboard, when not the shown value.
  final String? copy;

  @override
  Widget build(BuildContext context) {
    final k = context.c;
    final p = context.t.payMethod;
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 12, color: k.muted)),
          SelectableText(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: k.foreground)),
        ]),
      ),
      AppIconButton(
        Ionicons.copyOutline,
        label: '${p.copy}: $label',
        tone: IconTone.plain,
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: copy ?? value));
          if (context.mounted) showToast(context, p.copied);
        },
      ),
    ]);
  }
}
