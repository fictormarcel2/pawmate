import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';

/// Opens the memory editor for a completed activity; returns the saved memory.
Future<PawMemory?> showMemoryEditorSheet(
  BuildContext context, {
  required MemoryTargetKind kind,
  required String targetId,
}) => showModalBottomSheet<PawMemory>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
  builder: (_) => MemoryEditorSheet(kind: kind, targetId: targetId),
);

/// Screen 11 · Add / Edit Memory modal sheet.
class MemoryEditorSheet extends StatefulWidget {
  const MemoryEditorSheet({super.key, required this.kind, required this.targetId});
  final MemoryTargetKind kind;
  final String targetId;

  @override
  State<MemoryEditorSheet> createState() => _MemoryEditorSheetState();
}

class _MemoryEditorSheetState extends State<MemoryEditorSheet> {
  final _noteController = TextEditingController();
  MemoryMood? _selectedMood;
  String? _errorText;
  bool _initialized = false;
  bool _hasExistingMemory = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final existing = context.store.memoryFor(widget.kind, widget.targetId);
    if (existing != null) {
      _hasExistingMemory = true;
      _selectedMood = existing.mood;
      _noteController.text = existing.note;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  ({DogSnapshot? dog, String? spotId, String fallbackTitle}) _resolveTarget(PawMateRepository store) {
    final history = store.historyForActiveUser
        .where((h) => h.kind == widget.kind && h.id == widget.targetId)
        .firstOrNull;
    if (history != null) {
      return (dog: history.dogSnapshot, spotId: history.spotId, fallbackTitle: history.title);
    }
    final existing = store.memoryFor(widget.kind, widget.targetId);
    if (existing != null) {
      return (dog: existing.dogSnapshot, spotId: existing.spotId, fallbackTitle: 'Your outing');
    }
    return switch (widget.kind) {
      MemoryTargetKind.walk => () {
        final w = store.walkById(widget.targetId);
        return (dog: w?.hostDogSnapshot, spotId: w?.spotId, fallbackTitle: 'Your walk');
      }(),
      MemoryTargetKind.event => () {
        final e = store.eventById(widget.targetId);
        return (dog: e?.hostDogSnapshot, spotId: e?.spotId, fallbackTitle: e?.title ?? 'Your gathering');
      }(),
      MemoryTargetKind.babysit => () {
        final b = store.babysitById(widget.targetId);
        return (dog: b?.dogSnapshot, spotId: b?.spotId, fallbackTitle: b?.title ?? 'Your PawSit');
      }(),
    };
  }

  void _clearDraft() {
    setState(() {
      _selectedMood = null;
      _noteController.clear();
      _errorText = null;
    });
  }

  void _save() {
    final mood = _selectedMood;
    if (mood == null) {
      setState(() => _errorText = 'Choose a feeling before saving.');
      return;
    }
    try {
      final saved = context.store.saveMemory(
        kind: widget.kind,
        targetId: widget.targetId,
        mood: mood,
        note: _noteController.text,
      );
      Navigator.pop(context, saved);
    } on PawMateException catch (e) {
      setState(() => _errorText = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final target = _resolveTarget(store);
    final spot = target.spotId == null ? null : spotById(target.spotId!);
    final dogName = target.dog?.name;
    final pillLabel = [
      if (dogName != null) dogName else target.fallbackTitle,
      if (spot != null) spot.shortName,
    ].join(' · ');
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'YOUR REFLECTION',
                    style: TextStyle(
                      color: PawMateColors.oceanPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                Material(
                  color: PawMateColors.skySoft,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: PawMateColors.navyInk),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 156,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (target.dog != null)
                      PawMateDogImage(photoKey: target.dog!.photoKey, fit: BoxFit.cover)
                    else
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [PawMateColors.skySoft, PawMateColors.iceMintBg],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(child: Icon(Icons.pets, size: 52, color: PawMateColors.oceanPrimary)),
                      ),
                    if (pillLabel.isNotEmpty)
                      Positioned(
                        left: 12,
                        bottom: 12,
                        right: 12,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              pillLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: PawMateColors.navyInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('How did your outing make you feel?', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final (i, mood) in MemoryMood.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _MoodTile(
                      mood: mood,
                      selected: _selectedMood == mood,
                      onTap: () => setState(() {
                        _selectedMood = mood;
                        _errorText = null;
                      }),
                    ),
                  ),
                ],
              ],
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: const TextStyle(
                  color: PawMateColors.dangerCrimson,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Text('What made this walk memorable?', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            CharacterCountField(
              controller: _noteController,
              label: 'Write a short note',
              hint: 'Milo tried to carry a stick twice his size!',
              maxLength: PawMemory.maxNote,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
            ),
            if (_hasExistingMemory || _selectedMood != null || _noteController.text.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 36)),
                  onPressed: _clearDraft,
                  child: const Text('Clear reflection'),
                ),
              ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 15, color: PawMateColors.slateMuted),
                    SizedBox(width: 5),
                    Text(
                      'Only visible to you.',
                      style: TextStyle(color: PawMateColors.slateMuted, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Text('Optional reflection', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SecondaryButton(label: 'Cancel', onPressed: () => Navigator.pop(context)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: PrimaryButton(label: 'Save memory', onPressed: _save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({required this.mood, required this.selected, required this.onTap});
  final MemoryMood mood;
  final bool selected;
  final VoidCallback onTap;

  Color get _badgeColor => switch (mood) {
    MemoryMood.sad => PawMateColors.iceMintBg,
    MemoryMood.okay => PawMateColors.lavenderBg,
    MemoryMood.relaxed => PawMateColors.peachBg,
    MemoryMood.happy => PawMateColors.sunshineBg,
    MemoryMood.amazing => PawMateColors.peachBg,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '${mood.label} mood',
    child: Material(
      color: selected ? PawMateColors.skySoft : PawMateColors.canvasBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? PawMateColors.oceanPrimary : PawMateColors.cardBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _badgeColor, shape: BoxShape.circle),
                child: Text(mood.emoji, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 6),
              Text(
                mood.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? PawMateColors.oceanPrimary : PawMateColors.navyInk,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
