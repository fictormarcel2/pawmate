import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../screens/shell/pawmate_router.dart';
import '../../widgets/primitives.dart';

/// Bottom sheet presenting the 30-Min Study Break Quick Match recommendations.
class QuickMatchSheet extends StatefulWidget {
  const QuickMatchSheet({super.key, this.initialVibe, this.initialMaxMinutes = 30});

  final FeelingVibe? initialVibe;
  final int initialMaxMinutes;

  /// Shows the Quick Match sheet and returns the selected recommendation, if any.
  static Future<QuickMatchRecommendation?> show(
    BuildContext context, {
    FeelingVibe? initialVibe,
    int initialMaxMinutes = 30,
  }) =>
      showModalBottomSheet<QuickMatchRecommendation>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: PawMateColors.canvasBg,
        builder: (_) => QuickMatchSheet(initialVibe: initialVibe, initialMaxMinutes: initialMaxMinutes),
      );

  @override
  State<QuickMatchSheet> createState() => _QuickMatchSheetState();
}

class _QuickMatchSheetState extends State<QuickMatchSheet> {
  static const _durations = [15, 30, 45];

  late int _maxMinutes = widget.initialMaxMinutes;
  late FeelingVibe? _vibe = widget.initialVibe;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final recommendations = store.recommendForStudyBreak(maxMinutes: _maxMinutes, vibe: _vibe);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: PawMateColors.sunshineBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.bolt_rounded, color: PawMateColors.sunshineInk),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Study Break Quick Match', style: theme.textTheme.titleLarge),
                            Text(
                              'Best open activities near RWTH & FH Aachen',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final minutes in _durations)
                        ChoiceChip(
                          label: Text('Up to $minutes min'),
                          selected: _maxMinutes == minutes,
                          onSelected: (_) => setState(() => _maxMinutes = minutes),
                        ),
                      if (_vibe != null)
                        InputChip(
                          label: Text('${_vibe!.emoji} ${_vibe!.label}'),
                          selected: true,
                          onDeleted: () => setState(() => _vibe = null),
                          onPressed: () => setState(() => _vibe = null),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (recommendations.isEmpty)
                    Flexible(
                      child: SingleChildScrollView(
                        child: EmptyState(
                          icon: Icons.timer_outlined,
                          title: 'No quick breaks under $_maxMinutes min',
                          message: 'Try widening your break window to see more Aachen walks and gatherings.',
                          action: _maxMinutes < 45
                              ? PrimaryButton(
                                  label: 'Show up to 45 min',
                                  onPressed: () => setState(() {
                                    _maxMinutes = 45;
                                    _vibe = null;
                                  }),
                                )
                              : null,
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: recommendations.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final rec = recommendations[index];
                          return _QuickMatchCard(
                            recommendation: rec,
                            isTopPick: index == 0,
                            onTap: () => Navigator.of(context).pop(rec),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickMatchCard extends StatelessWidget {
  const _QuickMatchCard({required this.recommendation, required this.isTopPick, required this.onTap});

  final QuickMatchRecommendation recommendation;
  final bool isTopPick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(recommendation.spotId);
    final (kindLabel, tone) = switch (recommendation.kind) {
      MemoryTargetKind.walk => ('Walk', PillTone.sky),
      MemoryTargetKind.event => ('Gathering', PillTone.lavender),
      MemoryTargetKind.babysit => ('PawSit', PillTone.peach),
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusPill(kindLabel, tone: tone),
                        StatusPill(
                          '~${recommendation.totalMinutes} min total',
                          tone: PillTone.sunshine,
                          icon: Icons.schedule,
                        ),
                        if (isTopPick) const StatusPill('Top match', tone: PillTone.success, icon: Icons.auto_awesome),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(recommendation.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(recommendation.reason, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      '${spot.shortName} · ${_formatQuickDateTime(recommendation.startTime)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: PawMateColors.oceanPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: PawMateColors.oceanPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatQuickDateTime(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final hhmm = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  final diff = target.difference(today).inDays;
  if (diff == 0) return 'Today $hhmm';
  if (diff == 1) return 'Tomorrow $hhmm';
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} $hhmm';
}
