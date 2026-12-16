import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/pawmate_theme.dart';

enum PillTone {
  sky(PawMateColors.iceMintBg, PawMateColors.iceMintInk),
  sunshine(PawMateColors.sunshineBg, PawMateColors.sunshineInk),
  lavender(PawMateColors.lavenderBg, PawMateColors.lavenderInk),
  peach(PawMateColors.peachBg, PawMateColors.peachInk),
  success(PawMateColors.emeraldBg, PawMateColors.emeraldInk),
  danger(PawMateColors.dangerSurface, PawMateColors.dangerCrimson);

  const PillTone(this.background, this.foreground);
  final Color background, foreground;

  static PillTone forStatus(RequestStatus s) => switch (s) {
    RequestStatus.pending => sunshine,
    RequestStatus.confirmed => success,
    RequestStatus.declined || RequestStatus.withdrawn => danger,
  };
}

/// Rounded status label (Pending, Confirmed, Open, …).
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = PillTone.sky, this.icon});
  StatusPill.status(RequestStatus status, {super.key})
    : label = status.label,
      tone = PillTone.forStatus(status),
      icon = null;
  final String label;
  final PillTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: tone.background, borderRadius: BorderRadius.circular(999)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 14, color: tone.foreground), const SizedBox(width: 4)],
      Text(label, style: TextStyle(color: tone.foreground, fontSize: 12, fontWeight: FontWeight.w800)),
    ]),
  );
}

/// Full-width 52px filled pill button. Null [onPressed] → disabled.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.danger = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final style = danger ? FilledButton.styleFrom(backgroundColor: PawMateColors.dangerCrimson) : null;
    return SizedBox(
      width: double.infinity,
      child: icon == null
          ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
          : FilledButton.icon(style: style, onPressed: onPressed, icon: Icon(icon), label: Text(label)),
    );
  }
}

/// Full-width 52px outlined pill button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: icon == null
        ? OutlinedButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton.icon(onPressed: onPressed, icon: Icon(icon), label: Text(label)),
  );
}

/// White bottom bar holding the screen's main action(s).
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({super.key, required this.children, this.caption});
  final List<Widget> children;
  final String? caption;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: PawMateColors.cardBorder)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (caption != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(caption!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ),
          for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(height: 8), c],
        ]),
      ),
    ),
  );
}

/// Green confirmation banner with optional close.
class SuccessBanner extends StatelessWidget {
  const SuccessBanner({super.key, required this.message, this.onClose});
  final String message;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
    decoration: BoxDecoration(color: PawMateColors.emeraldBg, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      const Icon(Icons.check_circle, color: PawMateColors.emeraldInk),
      const SizedBox(width: 10),
      Expanded(
        child: Text(message, style: const TextStyle(color: PawMateColors.emeraldInk, fontWeight: FontWeight.w700)),
      ),
      if (onClose != null)
        IconButton(
          tooltip: 'Dismiss',
          onPressed: onClose,
          icon: const Icon(Icons.close, color: PawMateColors.emeraldInk),
        ),
    ]),
  );
}

/// Multi-select filter chips.
class FilterChipGroup<T> extends StatelessWidget {
  const FilterChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });
  final List<T> options;
  final Set<T> selected;
  final String Function(T) labelOf;
  final ValueChanged<Set<T>> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
    for (final o in options)
      FilterChip(
        label: Text(labelOf(o)),
        selected: selected.contains(o),
        onSelected: (on) => onChanged(on ? {...selected, o} : ({...selected}..remove(o))),
      ),
  ]);
}

/// Single-select chips. Null [selected] → nothing chosen.
class ChoiceChipGroup<T> extends StatelessWidget {
  const ChoiceChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });
  final List<T> options;
  final T? selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
    for (final o in options)
      ChoiceChip(label: Text(labelOf(o)), selected: o == selected, onSelected: (_) => onSelected(o)),
  ]);
}
