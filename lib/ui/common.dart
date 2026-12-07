import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/providers.dart';
import '../util/format.dart';
import 'help.dart';

const deficitColor = Color(0xFFEF4444);

/// Rupiah amount field with automatic thousands separators.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label = 'Nominal',
    this.autofocus = false,
    this.helper,
    this.onChanged,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final String? helper;
  final ValueChanged<int?>? onChanged;

  /// Custom validation; defaults to "must be > 0".
  final String? Function(int?)? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: TextInputType.number,
    inputFormatters: [RupiahInputFormatter()],
    decoration: InputDecoration(labelText: label, prefixText: 'Rp ', helperText: helper),
    onChanged: (s) => onChanged?.call(parseAmount(s)),
    validator: (s) {
      final n = parseAmount(s ?? '');
      if (validator != null) return validator!(n);
      if (n == null || n <= 0) return 'Isi nominal';
      return null;
    },
  );
}

TextEditingController amountController([int? n]) => TextEditingController(text: n == null || n == 0 ? '' : number(n));

/// Envelope dropdown, grouped by envelope group.
class EnvelopePicker extends StatelessWidget {
  const EnvelopePicker({
    super.key,
    required this.master,
    required this.value,
    required this.onChanged,
    this.label = 'Pos anggaran',
    this.where,
    this.trailing,
  });

  final MasterData master;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String label;
  final bool Function(Envelope)? where;

  /// Extra text next to each envelope name, e.g. its remaining amount.
  final String? Function(Envelope)? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <DropdownMenuItem<int>>[];
    for (final (group, list) in master.envelopesByGroup(where: where)) {
      // Header rows use negative values so they never collide with envelope ids.
      items.add(
        DropdownMenuItem<int>(
          enabled: false,
          value: -group.id,
          child: Text(
            group.name.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
          ),
        ),
      );
      for (final e in list) {
        final t = trailing?.call(e);
        items.add(
          DropdownMenuItem<int>(
            value: e.id,
            child: Row(
              children: [
                Expanded(child: Text(e.name, overflow: TextOverflow.ellipsis)),
                if (t != null) Text(t, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        );
      }
    }
    final present = items.any((i) => i.enabled && i.value == value);
    return DropdownButtonFormField<int>(
      key: ValueKey('${label}_${present ? value : null}'),
      initialValue: present ? value : null,
      isExpanded: true,
      items: items,
      onChanged: onChanged,
      selectedItemBuilder: (context) => [
        for (final i in items)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(i.enabled ? (master.envelope(i.value)?.name ?? '') : '', overflow: TextOverflow.ellipsis),
          ),
      ],
      decoration: InputDecoration(labelText: label),
      validator: (v) => v == null ? 'Pilih pos' : null,
    );
  }
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  bool destructive = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: deficitColor) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return r ?? false;
}

void showMessage(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action));
}

/// Runs [action] and shows its (Indonesian) error message on failure.
Future<bool> attempt(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) {
      final text = switch (e) {
        StateError(:final message) => message,
        ArgumentError(:final message) => '$message',
        FormatException(:final message) => message,
        _ => '$e',
      };
      showMessage(context, text);
    }
    return false;
  }
}

/// Modal bottom sheet holding a form, padded above the keyboard.
Future<T?> showFormSheet<T>(BuildContext context, Widget Function(BuildContext) builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (c) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
    child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), child: builder(c)),
  ),
);

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key, this.subtitle, this.help});
  final String text;
  final String? subtitle;

  /// Shows a "?" button that opens this help topic.
  final HelpTopic? help;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
            if (help != null) HelpButton(help!),
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          ),
      ],
    ),
  );
}

/// Rupiah text, red when negative.
class Money extends StatelessWidget {
  const Money(this.amount, {super.key, this.style, this.bold = false});
  final int amount;
  final TextStyle? style;
  final bool bold;

  @override
  Widget build(BuildContext context) => Text(
    rupiah(amount),
    style: (style ?? DefaultTextStyle.of(context).style).copyWith(
      color: amount < 0 ? deficitColor : null,
      fontWeight: bold ? FontWeight.w600 : null,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.text, {super.key, this.icon = Icons.inbox_outlined, this.action});
  final String text;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Shows [builder] for loaded data, a spinner while loading, and the error otherwise.
Widget asyncView<T>(AsyncValue<T> value, Widget Function(T data) builder) => switch (value) {
  AsyncData(:final value) => builder(value),
  AsyncError(:final error) => EmptyState('Terjadi kesalahan:\n$error', icon: Icons.error_outline),
  _ => const Center(child: CircularProgressIndicator()),
};

/// Bottom sheet listing [options]; returns the picked value wrapped in a record
/// (so a `null` option can be told apart from dismissing the sheet).
Future<(T,)?> pickFromSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T selected,
}) => showModalBottomSheet<(T,)>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (c) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.7),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(title, style: Theme.of(c).textTheme.titleLarge),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
            children: [
              for (final (value, label) in options)
                ListTile(
                  title: Text(label),
                  selected: value == selected,
                  trailing: value == selected ? const Icon(Icons.check_rounded) : null,
                  onTap: () => Navigator.pop(c, (value,)),
                ),
            ],
          ),
        ),
      ],
    ),
  ),
);

/// Pill-shaped filter button showing the current choice, e.g. "Semua pos ▾".
class FilterPill extends StatelessWidget {
  const FilterPill({super.key, required this.label, required this.onTap, this.active = false, this.icon});
  final String label;
  final VoidCallback onTap;
  final bool active;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = active ? scheme.onSecondaryContainer : scheme.onSurfaceVariant;
    return Material(
      color: active ? scheme.secondaryContainer : scheme.surfaceContainerHigh,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18, color: fg), const SizedBox(width: 6)],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg),
                ),
              ),
              Icon(Icons.expand_more_rounded, size: 18, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round icon badge used as a list leading.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color});
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
      child: Icon(icon, size: 20, color: c),
    );
  }
}
