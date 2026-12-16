import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'memory_editor_sheet.dart';

/// Tab 4 · Paw Memories scrapbook + PawDex + Sunshine Moment Shuffle (Screen 10 & Issue #29).
/// Body content only.
class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  int _durationOf(PawMateRepository store, MemoryTargetKind kind, String id) => switch (kind) {
    MemoryTargetKind.walk => store.walkById(id)?.durationMinutes ?? 0,
    MemoryTargetKind.event => store.eventById(id)?.durationMinutes ?? 0,
    MemoryTargetKind.babysit => store.babysitById(id)?.durationMinutes ?? 0,
  };

  Future<void> _confirmDelete(BuildContext context, PawMateRepository store, PawMemory memory) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete memory?',
      message: 'This private postcard will be permanently removed from your scrapbook.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      store.deleteMemory(memory.id);
    } on PawMateException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  void _openSunshineDialog(BuildContext context, PawMateRepository store) {
    final initial = store.randomSunshineMemory();
    if (initial == null) return;
    showDialog<void>(
      context: context,
      builder: (_) => _SunshineMomentDialog(store: store, initial: initial),
    );
  }

  void _openPawDexModal(BuildContext context, PawDexEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _PawDexDetailSheet(entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final router = context.router;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final completed = store.historyForActiveUser.where((h) => h.completed).toList();
        final pawDex = store.pawDexForActiveUser();
        final memories = store.memoriesForActiveUser;
        final minutesOutdoors = completed.fold<int>(0, (sum, h) => sum + _durationOf(store, h.kind, h.id));
        final featured = memories.where((m) => m.mood.index >= MemoryMood.happy.index).firstOrNull ?? memories.firstOrNull;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            const _ScrapbookHeroBanner(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.route,
                    iconBg: PawMateColors.iceMintBg,
                    iconFg: PawMateColors.oceanPrimary,
                    value: '${completed.length}',
                    label: 'Walks completed',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.pets,
                    iconBg: PawMateColors.lavenderBg,
                    iconFg: PawMateColors.lavenderInk,
                    value: '${pawDex.length}',
                    label: 'Dogs met',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.schedule,
                    iconBg: PawMateColors.sunshineBg,
                    iconFg: PawMateColors.sunshineInk,
                    value: '$minutesOutdoors',
                    label: 'Minutes outdoors',
                  ),
                ),
              ],
            ),
            if (featured != null) ...[
              const SizedBox(height: 16),
              _MemoryOfTheDayCard(
                memory: featured,
                onShuffle: () => _openSunshineDialog(context, store),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text("PawDex — Dogs You've Met", style: theme.textTheme.titleLarge)),
                StatusPill('${pawDex.length}', tone: PillTone.sky),
              ],
            ),
            const SizedBox(height: 10),
            if (pawDex.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Complete a walk or gathering to start collecting dogs in your PawDex.',
                    style: theme.textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted),
                  ),
                ),
              )
            else
              SizedBox(
                height: 176,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: pawDex.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) => _PawDexCard(
                    entry: pawDex[index],
                    onTap: () => _openPawDexModal(context, pawDex[index]),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text('Your postcards', style: theme.textTheme.titleLarge)),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 16, color: PawMateColors.oceanPrimary),
                    SizedBox(width: 4),
                    Text(
                      'Private',
                      style: TextStyle(color: PawMateColors.slateMuted, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (memories.isEmpty)
              Card(
                child: EmptyState(
                  icon: Icons.photo_album_outlined,
                  title: 'No postcards yet',
                  message: 'Open My Walks → History and tap Add Memory on a completed outing to save your first private postcard.',
                  action: PrimaryButton(
                    label: 'Go to My Walks',
                    onPressed: () => router.switchTab(PawMateTabs.myWalks),
                  ),
                ),
              )
            else
              for (final (i, memory) in memories.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                _MemoryPostcard(
                  memory: memory,
                  durationMinutes: _durationOf(store, memory.targetKind, memory.targetId),
                  onEdit: () => showMemoryEditorSheet(context, kind: memory.targetKind, targetId: memory.targetId),
                  onDelete: () => _confirmDelete(context, store, memory),
                ),
              ],
          ],
        );
      },
    );
  }
}

class _ScrapbookHeroBanner extends StatelessWidget {
  const _ScrapbookHeroBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [PawMateColors.skySoft, PawMateColors.iceMintBg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
        border: Border.all(color: PawMateColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR PRIVATE SCRAPBOOK',
                  style: TextStyle(
                    color: PawMateColors.oceanPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Paw Memories', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Small moments. Big smiles.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(width: 84, height: 76, child: CustomPaint(painter: _SunCloudPainter())),
        ],
      ),
    );
  }
}

class _SunCloudPainter extends CustomPainter {
  const _SunCloudPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sunCenter = Offset(size.width * 0.56, size.height * 0.36);
    final sunPaint = Paint()..color = PawMateColors.sunshineBg;
    final rayPaint = Paint()
      ..color = const Color(0xFFE6B64B)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final start = sunCenter + Offset(math.cos(angle) * 20, math.sin(angle) * 20);
      final end = sunCenter + Offset(math.cos(angle) * 27, math.sin(angle) * 27);
      canvas.drawLine(start, end, rayPaint);
    }
    canvas.drawCircle(sunCenter, 15, sunPaint);

    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.94);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.08, size.height * 0.50, 38, 18), const Radius.circular(10)),
      cloudPaint,
    );
    canvas.drawCircle(Offset(size.width * 0.25, size.height * 0.50), 11, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.39, size.height * 0.53), 9, cloudPaint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.54, size.height * 0.62, 26, 12), const Radius.circular(8)),
      cloudPaint,
    );
    canvas.drawCircle(Offset(size.width * 0.68, size.height * 0.61), 8, cloudPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBg, iconFg;
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, size: 20, color: iconFg),
            ),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryOfTheDayCard extends StatelessWidget {
  const _MemoryOfTheDayCard({required this.memory, required this.onShuffle});

  final PawMemory memory;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) {
    final spot = spotById(memory.spotId);
    final title = _memoryTitle(memory);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PawMateColors.sunshineBg,
        borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
        border: Border.all(color: PawMateColors.sunshineInk.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (memory.dogSnapshot != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: PawMateDogImage(photoKey: memory.dogSnapshot!.photoKey, width: 62, height: 62),
                )
              else
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.wb_sunny_outlined, color: PawMateColors.sunshineInk, size: 28),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MEMORY OF THE DAY',
                      style: TextStyle(
                        color: PawMateColors.sunshineInk,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'A little sunshine from ${spot.shortName}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: PawMateColors.sunshineInk, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.auto_awesome, color: PawMateColors.sunshineInk, size: 22),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.92),
                foregroundColor: PawMateColors.sunshineInk,
                minimumSize: const Size(0, 44),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              onPressed: onShuffle,
              icon: const Icon(Icons.wb_sunny_outlined, size: 18),
              label: const Text('Remind me of a good moment'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PawDexCard extends StatelessWidget {
  const _PawDexCard({required this.entry, required this.onTap});

  final PawDexEntry entry;
  final VoidCallback onTap;

  PillTone get _tierTone => switch (entry.tier) {
    PawDexTier.newFriend => PillTone.sky,
    PawDexTier.walkingBuddy => PillTone.lavender,
    PawDexTier.trustedFavorite => PillTone.sunshine,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 148,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PawMateDogImage(photoKey: entry.dog.photoKey, height: 76, width: double.infinity),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.dog.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: StatusPill(entry.tier.label, tone: _tierTone),
                    ),
                    const SizedBox(height: 5),
                    Text('Met ${entry.timesMet}x', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PawDexDetailSheet extends StatelessWidget {
  const _PawDexDetailSheet({required this.entry});
  final PawDexEntry entry;

  PillTone get _tierTone => switch (entry.tier) {
    PawDexTier.newFriend => PillTone.sky,
    PawDexTier.walkingBuddy => PillTone.lavender,
    PawDexTier.trustedFavorite => PillTone.sunshine,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dog = entry.dog;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(entry.tier.label, tone: _tierTone),
                Text('Met ${entry.timesMet}x', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                Text('Last met ${_formatMemoryDate(entry.lastMet)}', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 14),
            DogSummary(dog: dog, photoSize: 76),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TraitChip('Size: ${dog.size.label}'),
                TraitChip('Energy: ${dog.energy.label}', background: PawMateColors.sunshineBg, foreground: PawMateColors.sunshineInk),
              ],
            ),
            if (dog.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(dog.description, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 16),
            PrimaryButton(label: 'Close', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }
}

class _SunshineMomentDialog extends StatefulWidget {
  const _SunshineMomentDialog({required this.store, required this.initial});
  final PawMateRepository store;
  final PawMemory initial;

  @override
  State<_SunshineMomentDialog> createState() => _SunshineMomentDialogState();
}

class _SunshineMomentDialogState extends State<_SunshineMomentDialog> {
  late PawMemory _current = widget.initial;

  void _shuffleAgain() {
    final next = widget.store.randomSunshineMemory();
    if (next != null) setState(() => _current = next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(_current.spotId);
    final canShuffleMore = widget.store.memoriesForActiveUser.length > 1;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PawMateTheme.cardRadius)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.wb_sunny_outlined, color: PawMateColors.sunshineInk),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Sunshine Moment',
                      style: TextStyle(color: PawMateColors.sunshineInk, fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  StatusPill('${_current.mood.emoji} ${_current.mood.label}', tone: PillTone.sunshine),
                ],
              ),
              const SizedBox(height: 14),
              if (_current.dogSnapshot != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: PawMateDogImage(
                    photoKey: _current.dogSnapshot!.photoKey,
                    height: 160,
                    width: double.infinity,
                  ),
                ),
              const SizedBox(height: 12),
              Text(_memoryTitle(_current), style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('${_formatMemoryDate(_current.activityDate)} · ${spot.shortName}', style: theme.textTheme.bodySmall),
              const SizedBox(height: 10),
              Text(
                _current.note.isNotEmpty ? _current.note : 'A bright, low-pressure moment outdoors in Aachen.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (canShuffleMore) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        onPressed: _shuffleAgain,
                        child: const Text('Shuffle', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close', maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryPostcard extends StatelessWidget {
  const _MemoryPostcard({
    required this.memory,
    required this.durationMinutes,
    required this.onEdit,
    required this.onDelete,
  });

  final PawMemory memory;
  final int durationMinutes;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(memory.spotId);
    final meta = [
      _formatMemoryDate(memory.activityDate),
      spot.shortName,
      if (durationMinutes > 0) '$durationMinutes min',
    ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      height: 172,
                      width: double.infinity,
                      child: memory.dogSnapshot != null
                          ? PawMateDogImage(photoKey: memory.dogSnapshot!.photoKey, fit: BoxFit.cover)
                          : const ColoredBox(
                              color: PawMateColors.skySoft,
                              child: Center(child: Icon(Icons.pets, size: 48, color: PawMateColors.oceanPrimary)),
                            ),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: -0.04,
                  child: Container(
                    width: 72,
                    height: 18,
                    decoration: BoxDecoration(
                      color: PawMateColors.peachBg.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(_memoryTitle(memory), style: theme.textTheme.titleLarge)),
                const SizedBox(width: 8),
                StatusPill(memory.mood.label, tone: PillTone.lavender),
              ],
            ),
            const SizedBox(height: 4),
            Text(meta, style: theme.textTheme.bodySmall),
            if (memory.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(memory.note, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    onPressed: onEdit,
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: PawMateColors.peachBg,
                      foregroundColor: PawMateColors.peachInk,
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    onPressed: onDelete,
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _memoryTitle(PawMemory memory) {
  final dogName = memory.dogSnapshot?.name;
  return switch (memory.targetKind) {
    MemoryTargetKind.walk => dogName != null ? 'A walk with $dogName' : 'A walk in Aachen',
    MemoryTargetKind.event => dogName != null ? 'A gathering with $dogName' : 'A community gathering',
    MemoryTargetKind.babysit => dogName != null ? 'A PawSit with $dogName' : 'A PawSit memory',
  };
}

String _formatMemoryDate(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diff = target.difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == -1) return 'Yesterday';
  if (diff == 1) return 'Tomorrow';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[dt.month - 1]} ${dt.day}';
}
