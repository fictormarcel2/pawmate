import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../widgets/primitives.dart';

/// Opens the memory editor for a completed activity; returns the saved memory.
Future<PawMemory?> showMemoryEditorSheet(
  BuildContext context, {
  required MemoryTargetKind kind,
  required String targetId,
}) => showModalBottomSheet<PawMemory>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => MemoryEditorSheet(kind: kind, targetId: targetId),
);

/// Memory editor (Wave 3 replaces this placeholder).
class MemoryEditorSheet extends StatelessWidget {
  const MemoryEditorSheet({super.key, required this.kind, required this.targetId});
  final MemoryTargetKind kind;
  final String targetId;

  @override
  Widget build(BuildContext context) =>
      const SafeArea(child: EmptyState(icon: Icons.edit_note, title: 'Add memory', message: 'Coming soon.'));
}
