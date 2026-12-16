import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../host/create_walk_form.dart' show fmtDateTime, showStoreError;
import '../shell/pawmate_router.dart';

/// Issue #25 · Community gathering details with RSVP.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});
  final String eventId;

  void _run(BuildContext context, void Function() action) {
    try {
      action();
    } on PawMateException catch (e) {
      showStoreError(context, e);
    }
  }

  Widget _bottom(BuildContext context, PawMateRepository store, DogEvent e) {
    final me = store.activeUserId;
    if (e.cancelled) {
      return const StickyActionBar(children: [
        TraitChip('This gathering was cancelled', background: PawMateColors.dangerSurface, foreground: PawMateColors.dangerCrimson),
      ]);
    }
    if (e.hostId == me) {
      return StickyActionBar(caption: 'You are hosting this gathering', children: [
        PrimaryButton(
          label: 'Cancel gathering',
          danger: true,
          onPressed: !e.isUpcoming
              ? null
              : () async {
                  final ok = await ConfirmationDialog.show(
                    context,
                    title: 'Cancel gathering?',
                    message: 'Everyone going will be notified.',
                    confirmLabel: 'Cancel gathering',
                    destructive: true,
                  );
                  if (ok && context.mounted) _run(context, () => store.cancelEvent(eventId));
                },
        ),
      ]);
    }
    if (e.hasRsvp(me)) {
      return StickyActionBar(children: [
        const StatusPill('Going ✓', tone: PillTone.success),
        SecondaryButton(
          label: 'Leave gathering',
          onPressed: () async {
            final ok = await ConfirmationDialog.show(
              context,
              title: 'Leave gathering?',
              message: 'Your spot opens up for someone else.',
              confirmLabel: 'Leave',
            );
            if (ok && context.mounted) _run(context, () => store.leaveEvent(eventId));
          },
        ),
      ]);
    }
    final why = store.eventIneligibilityReason(eventId);
    if (why == null) {
      return StickyActionBar(children: [
        PrimaryButton(
          label: 'Join gathering',
          icon: Icons.celebration,
          onPressed: () => _run(
            context,
            // Owners bring their first dog when the social is owners-only.
            () => store.rsvpEvent(eventId, dogId: e.welcomesNoDogGuests ? null : store.activeUserDogs.first.id),
          ),
        ),
      ]);
    }
    return StickyActionBar(children: [Text(why, textAlign: TextAlign.center)]);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final e = store.eventById(eventId);
        if (e == null) {
          return const PawMateScaffold(
            title: 'Gathering',
            body: Center(child: EmptyState(icon: Icons.celebration, title: 'This gathering no longer exists')),
          );
        }
        final t = Theme.of(context).textTheme;
        final spot = spotById(e.spotId);
        final icebreakers = store.icebreakersForEvent(eventId);
        final progress = e.maxAttendees == 0 ? 0.0 : (e.rsvps.length / e.maxAttendees).clamp(0.0, 1.0);
        return PawMateScaffold(
          title: 'Gathering',
          stickyBottom: _bottom(context, store, e),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
              child: SizedBox(
                height: 180,
                child: e.hostDogSnapshot != null
                    ? PawMateDogImage(photoKey: e.hostDogSnapshot!.photoKey, width: double.infinity, height: 180)
                    : Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(colors: [PawMateColors.skySoft, PawMateColors.emeraldBg]),
                        ),
                        alignment: Alignment.center,
                        child: Text('${e.category.emoji}  ${spot.shortName}', style: t.headlineSmall),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [
              // TraitChip (not StatusPill) so long labels wrap instead of overflowing.
              TraitChip('${e.category.emoji} ${e.category.label}',
                  background: PawMateColors.lavenderBg, foreground: PawMateColors.lavenderInk),
              e.welcomesNoDogGuests
                  ? const TraitChip('Students without dogs welcome',
                      background: PawMateColors.emeraldBg, foreground: PawMateColors.emeraldInk)
                  : const TraitChip('Dog owners only',
                      background: PawMateColors.peachBg, foreground: PawMateColors.peachInk),
            ]),
            const SizedBox(height: 8),
            Text(e.title, style: t.headlineSmall),
            const SizedBox(height: 8),
            _InfoRow(Icons.place_outlined, spot.name),
            _InfoRow(Icons.schedule, '${fmtDateTime(e.startTime)} · ${e.durationMinutes} min'),
            const SizedBox(height: 12),
            Text('${e.rsvps.length} / ${e.maxAttendees} going · ${e.spotsLeft} spots left', style: t.titleSmall),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            if (e.rsvps.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final r in e.rsvps)
                  if (store.userById(r.userId) case final u?)
                    Chip(
                      avatar: ProfileAvatar(user: u, radius: 12),
                      label: Text(r.bringsDog ? '${u.displayName} + ${r.dogSnapshot!.name}' : u.displayName),
                    ),
              ]),
            ],
            if (e.highlights.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final h in e.highlights) TraitChip(h)]),
            ],
            if (e.description.isNotEmpty) ...[const SizedBox(height: 12), Text(e.description)],
            const SizedBox(height: 16),
            MiniMapPreview(
              spotId: e.spotId,
              onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                context.router.switchTab(PawMateTabs.map);
              },
            ),
            const SizedBox(height: 12),
            ProfileLink(userId: e.hostId, subtitle: 'Host'),
            if (icebreakers.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Icebreakers', style: t.titleMedium),
              for (final i in icebreakers) _InfoRow(Icons.chat_bubble_outline, i),
            ],
            const SizedBox(height: 16),
            MeetupChatSection(kind: MemoryTargetKind.event, activityId: eventId),
          ]),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: PawMateColors.oceanPrimary),
      const SizedBox(width: 8),
      Expanded(child: Text(text)),
    ]),
  );
}
