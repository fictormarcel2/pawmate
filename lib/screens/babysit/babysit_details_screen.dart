import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../host/create_babysit_form.dart' show kCareChecklistLabels;
import '../host/create_walk_form.dart' show fmtDateTime, fmtTime, showStoreError;
import '../shell/pawmate_router.dart';

/// Issue #26 · PawSit details: safety checklist, check-ins, sitter offers.
class BabysitDetailsScreen extends StatefulWidget {
  const BabysitDetailsScreen({super.key, required this.listingId});
  final String listingId;

  @override
  State<BabysitDetailsScreen> createState() => _BabysitDetailsScreenState();
}

class _BabysitDetailsScreenState extends State<BabysitDetailsScreen> {
  final _checkIn = TextEditingController();

  String get _id => widget.listingId;

  @override
  void dispose() {
    _checkIn.dispose();
    super.dispose();
  }

  void _run(void Function() action) {
    try {
      action();
    } on PawMateException catch (e) {
      showStoreError(context, e);
    }
  }

  Future<void> _offer(PawMateRepository store) async {
    final pitch = TextEditingController(text: store.activeUser.sitterBio);
    final send = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(ctx).bottom),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Offer to babysit', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            CharacterCountField(controller: pitch, label: 'Your pitch to the owner', maxLength: 200),
            const SizedBox(height: 12),
            PrimaryButton(label: 'Send offer', onPressed: () => Navigator.pop(ctx, true)),
          ]),
        ),
      ),
    );
    if (send == true && mounted) _run(() => store.offerBabysit(_id, pitch: pitch.text));
    pitch.dispose();
  }

  Widget _bottom(PawMateRepository store, BabysitListing l) {
    final me = store.activeUserId;
    if (l.cancelled) {
      return const StickyActionBar(children: [
        TraitChip('This PawSit was cancelled', background: PawMateColors.dangerSurface, foreground: PawMateColors.dangerCrimson),
      ]);
    }
    if (l.ownerId == me) {
      return StickyActionBar(children: [
        PrimaryButton(
          label: 'Cancel PawSit',
          danger: true,
          onPressed: !l.isUpcoming
              ? null
              : () async {
                  final ok = await ConfirmationDialog.show(
                    context,
                    title: 'Cancel PawSit?',
                    message: 'Any sitter who offered will be notified.',
                    confirmLabel: 'Cancel PawSit',
                    destructive: true,
                  );
                  if (ok && mounted) _run(() => store.cancelBabysit(l.id));
                },
        ),
      ]);
    }
    final req = l.requestOf(me);
    if (req?.status == RequestStatus.confirmed) {
      return StickyActionBar(children: [
        const StatusPill('Confirmed Sitter', tone: PillTone.success),
        SecondaryButton(
          label: 'Leave sit',
          onPressed: () async {
            final ok = await ConfirmationDialog.show(
              context,
              title: 'Leave this PawSit?',
              message: 'The owner will be notified.',
              confirmLabel: 'Leave',
              destructive: true,
            );
            if (ok && mounted) _run(() => store.leaveBabysit(l.id));
          },
        ),
      ]);
    }
    if (req != null && req.status == RequestStatus.pending) {
      return StickyActionBar(children: [
        const StatusPill('Offer Pending', tone: PillTone.sunshine),
        SecondaryButton(label: 'Withdraw offer', onPressed: () => _run(() => store.withdrawBabysitOffer(req.id))),
      ]);
    }
    if (l.isOpen) {
      return StickyActionBar(children: [
        PrimaryButton(label: 'Offer to Babysit', icon: Icons.volunteer_activism, onPressed: () => _offer(store)),
      ]);
    }
    return const StickyActionBar(children: [Text('This PawSit is no longer open.')]);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l = store.babysitById(_id);
        if (l == null) {
          return const PawMateScaffold(
            title: 'PawSit',
            body: Center(child: EmptyState(icon: Icons.home, title: 'This PawSit no longer exists')),
          );
        }
        final t = Theme.of(context).textTheme;
        final me = store.activeUserId;
        final isCarer = l.ownerId == me || l.confirmedSitterId == me;
        final owner = store.userById(l.ownerId);
        final icebreakers = store.icebreakersForBabysit(_id);
        final checkIns = [...l.checkIns]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return PawMateScaffold(
          title: 'PawSit',
          stickyBottom: _bottom(store, l),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
              child: PawMateDogImage(photoKey: l.dogSnapshot.photoKey, width: double.infinity, height: 180),
            ),
            const SizedBox(height: 12),
            Text(l.title, style: t.headlineSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              TraitChip('${l.careType.emoji} ${l.careType.label}',
                  background: PawMateColors.lavenderBg, foreground: PawMateColors.lavenderInk),
              TraitChip('${fmtDateTime(l.startTime)} · ${l.durationMinutes} min'),
            ]),
            const SizedBox(height: 12),
            DogSummary(dog: l.dogSnapshot),
            if (l.notes.isNotEmpty) ...[const SizedBox(height: 12), Text(l.notes)],
            const SizedBox(height: 12),
            MiniMapPreview(
              spotId: l.spotId,
              onTap: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
                context.router.switchTab(PawMateTabs.map);
              },
            ),
            const SizedBox(height: 8),
            ProfileLink(userId: l.ownerId, subtitle: 'Owner · ${spotById(l.spotId).name}'),
            if (owner != null && owner.trustBadges.isNotEmpty) PawTrustBadgeRow(badges: owner.trustBadges),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Paw Care & Safety Handover Checklist', style: t.titleMedium),
                  if (isCarer) Text('${l.checklist.completedItems.length}/4 checked', style: t.bodySmall),
                  for (final k in CareChecklist.itemKeys)
                    isCarer
                        ? CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: l.checklist.completedItems.contains(k),
                            title: Text(kCareChecklistLabels[k]!.$1),
                            subtitle: Text(l.checklist.items[k]!),
                            onChanged: (_) => _run(() => store.toggleCareChecklistItem(l.id, k)),
                          )
                        : ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.shield_outlined, color: PawMateColors.oceanPrimary),
                            title: Text(kCareChecklistLabels[k]!.$1),
                            subtitle: Text(l.checklist.items[k]!),
                          ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Live Care Companion · Pawsitive Check-Ins', style: t.titleMedium),
                  const SizedBox(height: 6),
                  if (checkIns.isEmpty) Text('No check-ins yet.', style: t.bodySmall),
                  for (final c in checkIns)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.favorite, color: PawMateColors.brandSky),
                      title: Text(c.text),
                      subtitle: Text('${store.userById(c.authorId)?.displayName ?? ''} · ${fmtTime(c.createdAt)}'),
                    ),
                  if (isCarer) ...[
                    TextField(
                      controller: _checkIn,
                      maxLength: 160,
                      decoration: const InputDecoration(hintText: 'e.g. Milo is napping happily 🐾'),
                    ),
                    SecondaryButton(
                      label: 'Post check-in',
                      icon: Icons.send,
                      onPressed: () => _run(() {
                        store.addCareCheckIn(l.id, _checkIn.text);
                        _checkIn.clear();
                      }),
                    ),
                  ],
                ]),
              ),
            ),
            if (icebreakers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Icebreakers', style: t.titleMedium),
              for (final i in icebreakers) Padding(padding: const EdgeInsets.only(top: 4), child: Text('• $i')),
            ],
            const SizedBox(height: 16),
            MeetupChatSection(kind: MemoryTargetKind.babysit, activityId: _id),
          ]),
        );
      },
    );
  }
}
