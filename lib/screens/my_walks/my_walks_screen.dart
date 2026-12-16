import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../memories/memory_editor_sheet.dart';
import '../shell/pawmate_router.dart';

/// Tab 3 · My Walks (Screens 06, 07, 08). Body content only.
class MyWalksScreen extends StatefulWidget {
  const MyWalksScreen({super.key});

  @override
  State<MyWalksScreen> createState() => _MyWalksScreenState();
}

class _MyWalksScreenState extends State<MyWalksScreen> {
  int _selectedSegment = 0;

  void _runStoreAction(VoidCallback action, {String? snackMessage}) {
    try {
      action();
      if (snackMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(snackMessage)));
      }
    } on PawMateException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _confirmUpcomingAction(PawMateRepository store, UpcomingItem item) async {
    final spec = _destructiveSpec(store, item);
    final confirmed = await ConfirmationDialog.show(
      context,
      title: spec.dialogTitle,
      message: spec.dialogMessage,
      confirmLabel: spec.confirmLabel,
      cancelLabel: 'Keep',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _runStoreAction(spec.onConfirm, snackMessage: spec.snackMessage);
  }

  _DestructiveSpec _destructiveSpec(PawMateRepository store, UpcomingItem item) {
    final me = store.activeUserId;
    return switch (item.kind) {
      MemoryTargetKind.walk when item.isHost => _DestructiveSpec(
        buttonLabel: 'Cancel walk',
        dialogTitle: 'Cancel this walk?',
        dialogMessage: 'Anyone who joined or requested this walk will be notified in My Walks.',
        confirmLabel: 'Cancel walk',
        snackMessage: 'Walk cancelled.',
        onConfirm: () => store.cancelWalk(item.id),
      ),
      MemoryTargetKind.walk when item.status == RequestStatus.confirmed => _DestructiveSpec(
        buttonLabel: 'Leave walk',
        dialogTitle: 'Leave this walk?',
        dialogMessage: 'The host will be notified and the walk will reopen for others.',
        confirmLabel: 'Leave walk',
        snackMessage: 'You left the walk.',
        onConfirm: () => store.leaveWalk(item.id),
      ),
      MemoryTargetKind.walk => _DestructiveSpec(
        buttonLabel: 'Withdraw',
        dialogTitle: 'Withdraw request?',
        dialogMessage: 'Your pending request for this walk will be withdrawn.',
        confirmLabel: 'Withdraw',
        snackMessage: 'Request withdrawn.',
        onConfirm: () {
          final req = item.walk?.requestOf(me);
          if (req != null) store.withdrawWalkRequest(req.id);
        },
      ),
      MemoryTargetKind.event when item.isHost => _DestructiveSpec(
        buttonLabel: 'Cancel event',
        dialogTitle: 'Cancel this event?',
        dialogMessage: 'Everyone who RSVPed will receive a notice in My Walks.',
        confirmLabel: 'Cancel event',
        snackMessage: 'Event cancelled.',
        onConfirm: () => store.cancelEvent(item.id),
      ),
      MemoryTargetKind.event => _DestructiveSpec(
        buttonLabel: 'Leave gathering',
        dialogTitle: 'Leave this gathering?',
        dialogMessage: 'Your spot will open up for another community member.',
        confirmLabel: 'Leave gathering',
        snackMessage: 'You left the gathering.',
        onConfirm: () => store.leaveEvent(item.id),
      ),
      MemoryTargetKind.babysit when item.isHost => _DestructiveSpec(
        buttonLabel: 'Cancel PawSit',
        dialogTitle: 'Cancel this PawSit?',
        dialogMessage: 'Any confirmed or interested sitters will be notified in My Walks.',
        confirmLabel: 'Cancel PawSit',
        snackMessage: 'PawSit cancelled.',
        onConfirm: () => store.cancelBabysit(item.id),
      ),
      MemoryTargetKind.babysit when item.status == RequestStatus.confirmed => _DestructiveSpec(
        buttonLabel: 'Leave sit',
        dialogTitle: 'Leave this PawSit?',
        dialogMessage: 'The dog owner will be notified so they can find another sitter.',
        confirmLabel: 'Leave sit',
        snackMessage: 'You left the PawSit.',
        onConfirm: () => store.leaveBabysit(item.id),
      ),
      MemoryTargetKind.babysit => _DestructiveSpec(
        buttonLabel: 'Withdraw',
        dialogTitle: 'Withdraw sitter offer?',
        dialogMessage: 'Your pending PawSit offer will be withdrawn.',
        confirmLabel: 'Withdraw',
        snackMessage: 'Offer withdrawn.',
        onConfirm: () {
          final req = item.babysit?.requestOf(me);
          if (req != null) store.withdrawBabysitOffer(req.id);
        },
      ),
    };
  }

  void _openDetails(PawMateRouter router, UpcomingItem item) {
    switch (item.kind) {
      case MemoryTargetKind.walk:
        router.openWalkDetails(context, item.id);
      case MemoryTargetKind.event:
        router.openEventDetails(context, item.id);
      case MemoryTargetKind.babysit:
        router.openBabysitDetails(context, item.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final router = context.router;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pendingCount = store.pendingIncomingCount;
        final notices = store.noticesForActiveUser;
        final upcoming = store.upcomingForActiveUser;
        final incoming = store.incomingRequests;
        final outgoing = store.outgoingRequests;
        final history = store.historyForActiveUser;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            Text('My Walks', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Good things to look forward to.',
              style: theme.textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted),
            ),
            const SizedBox(height: 16),
            _MyWalksSegmentedBar(
              selectedIndex: _selectedSegment,
              pendingCount: pendingCount,
              onChanged: (index) => setState(() => _selectedSegment = index),
            ),
            const SizedBox(height: 18),
            if (_selectedSegment == 0)
              ..._buildUpcomingTab(context, store, router, notices, upcoming)
            else if (_selectedSegment == 1)
              ..._buildRequestsTab(context, store, router, incoming, outgoing)
            else
              ..._buildHistoryTab(context, store, history),
          ],
        );
      },
    );
  }

  List<Widget> _buildUpcomingTab(
    BuildContext context,
    PawMateRepository store,
    PawMateRouter router,
    List<CancellationNotice> notices,
    List<UpcomingItem> upcoming,
  ) => [
    for (final notice in notices) ...[
      _CancellationNoticeBanner(notice: notice, onDismiss: () => store.dismissNotice(notice.id)),
      const SizedBox(height: 12),
    ],
    if (upcoming.isEmpty)
      Card(
        child: EmptyState(
          icon: Icons.calendar_today_outlined,
          title: 'Nothing upcoming yet',
          message: 'Join a shared walk, community gathering, or PawSit and it will show up right here.',
          action: PrimaryButton(label: 'Discover walks', onPressed: () => router.switchTab(PawMateTabs.discover)),
        ),
      )
    else
      for (final (i, item) in upcoming.indexed) ...[
        if (i > 0) const SizedBox(height: 14),
        _UpcomingActivityCard(
          item: item,
          store: store,
          destructiveLabel: _destructiveSpec(store, item).buttonLabel,
          onViewDetails: () => _openDetails(router, item),
          onDestructiveTap: () => _confirmUpcomingAction(store, item),
        ),
      ],
  ];

  List<Widget> _buildRequestsTab(
    BuildContext context,
    PawMateRepository store,
    PawMateRouter router,
    List<PendingRequestItem> incoming,
    List<PendingRequestItem> outgoing,
  ) {
    final theme = Theme.of(context);
    return [
      Text('Incoming requests', style: theme.textTheme.titleLarge),
      const SizedBox(height: 10),
      if (incoming.isEmpty)
        const _SectionEmptyCard('No incoming requests right now.')
      else
        for (final (i, item) in incoming.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _IncomingRequestCard(
            item: item,
            store: store,
            onReview: () => router.openRequestReview(context, item.requestId),
          ),
        ],
      const SizedBox(height: 20),
      Text('Outgoing requests', style: theme.textTheme.titleLarge),
      const SizedBox(height: 10),
      if (outgoing.isEmpty)
        const _SectionEmptyCard('No outgoing requests right now.')
      else
        for (final (i, item) in outgoing.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _OutgoingRequestCard(
            item: item,
            store: store,
            onViewDetails: () => item.kind == ActivityRequestKind.walk
                ? router.openWalkDetails(context, item.activityId)
                : router.openBabysitDetails(context, item.activityId),
            onWithdraw: item.status.isActive
                ? () => _runStoreAction(
                    () => item.kind == ActivityRequestKind.walk
                        ? store.withdrawWalkRequest(item.requestId)
                        : store.withdrawBabysitOffer(item.requestId),
                    snackMessage: 'Request withdrawn.',
                  )
                : null,
          ),
        ],
    ];
  }

  List<Widget> _buildHistoryTab(BuildContext context, PawMateRepository store, List<HistoryItem> history) {
    final theme = Theme.of(context);
    return [
      Text('Past activity', style: theme.textTheme.titleLarge),
      const SizedBox(height: 10),
      if (history.isEmpty)
        const Card(
          child: EmptyState(
            icon: Icons.history,
            title: 'No past activity yet',
            message: 'Completed walks, gatherings, and PawSits will appear here.',
          ),
        )
      else
        for (final (i, item) in history.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _HistoryActivityCard(
            item: item,
            store: store,
            onOpenMemory: () => showMemoryEditorSheet(context, kind: item.kind, targetId: item.id),
          ),
        ],
    ];
  }
}

class _DestructiveSpec {
  const _DestructiveSpec({
    required this.buttonLabel,
    required this.dialogTitle,
    required this.dialogMessage,
    required this.confirmLabel,
    required this.snackMessage,
    required this.onConfirm,
  });

  final String buttonLabel, dialogTitle, dialogMessage, confirmLabel, snackMessage;
  final VoidCallback onConfirm;
}

class _MyWalksSegmentedBar extends StatelessWidget {
  const _MyWalksSegmentedBar({
    required this.selectedIndex,
    required this.pendingCount,
    required this.onChanged,
  });

  final int selectedIndex;
  final int pendingCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(int index, String label, {int badge = 0}) {
      final selected = index == selectedIndex;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: badge > 0 ? '$label, $badge pending' : label,
          child: Material(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            elevation: selected ? 1 : 0,
            shadowColor: PawMateColors.navyInk.withValues(alpha: 0.08),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: selected ? PawMateColors.oceanPrimary : PawMateColors.slateMuted,
                          fontSize: 14,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                        ),
                      ),
                      if (badge > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: PawMateColors.oceanPrimary, shape: BoxShape.circle),
                          child: Text(
                            '$badge',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: PawMateColors.skySoft, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          tab(0, 'Upcoming'),
          tab(1, 'Requests', badge: pendingCount),
          tab(2, 'History'),
        ],
      ),
    );
  }
}

class _CancellationNoticeBanner extends StatelessWidget {
  const _CancellationNoticeBanner({required this.notice, required this.onDismiss});
  final CancellationNotice notice;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: PawMateColors.dangerSurface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: PawMateColors.dangerCrimson.withValues(alpha: 0.25)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.notifications_active_outlined, color: PawMateColors.dangerCrimson, size: 22),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notice.title,
                style: const TextStyle(
                  color: PawMateColors.dangerCrimson,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                notice.reason,
                style: const TextStyle(color: PawMateColors.navyInk, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: PawMateColors.dangerCrimson,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 32),
                  ),
                  onPressed: onDismiss,
                  child: const Text('Dismiss'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _UpcomingActivityCard extends StatelessWidget {
  const _UpcomingActivityCard({
    required this.item,
    required this.store,
    required this.destructiveLabel,
    required this.onViewDetails,
    required this.onDestructiveTap,
  });

  final UpcomingItem item;
  final PawMateRepository store;
  final String destructiveLabel;
  final VoidCallback onViewDetails;
  final VoidCallback onDestructiveTap;

  int get _durationMinutes =>
      item.walk?.durationMinutes ?? item.event?.durationMinutes ?? item.babysit!.durationMinutes;

  Widget _buildStatusPill() {
    if (item.isHost && item.kind == MemoryTargetKind.walk && item.walk!.isOpen) {
      return const StatusPill('Open', tone: PillTone.sky);
    }
    if (item.isHost && item.kind == MemoryTargetKind.babysit && item.babysit!.isOpen) {
      return const StatusPill('Open', tone: PillTone.sky);
    }
    return StatusPill.status(item.status);
  }

  (String userId, String subtitle) _partnerInfo() {
    final hostName = store.userById(item.ownerId)?.displayName ?? 'Host';
    final dogName = item.dogSnapshot?.name;
    if (!item.isHost) {
      final detail = dogName != null ? 'Hosted by $hostName · $dogName’s owner' : 'Hosted by $hostName';
      return (item.ownerId, detail);
    }
    if (item.kind == MemoryTargetKind.walk) {
      final confirmedGuest = item.walk?.confirmedGuestId;
      if (confirmedGuest != null) return (confirmedGuest, 'Confirmed walking buddy');
      final pendingGuest = item.walk?.activeRequest?.guestId;
      if (pendingGuest != null) return (pendingGuest, 'Pending walk request');
      return (item.ownerId, 'You are hosting · Open for requests');
    }
    if (item.kind == MemoryTargetKind.babysit) {
      final sitter = item.babysit?.confirmedSitterId;
      if (sitter != null) return (sitter, 'Confirmed PawSitter');
      return (item.ownerId, 'You are hosting · Waiting for a sitter');
    }
    final e = item.event!;
    return (item.ownerId, 'You are hosting · ${e.rsvps.length}/${e.maxAttendees} going');
  }

  String? _kindTag() => switch (item.kind) {
    MemoryTargetKind.walk => null,
    MemoryTargetKind.event => '${item.event!.category.emoji} ${item.event!.category.label}',
    MemoryTargetKind.babysit => '${item.babysit!.careType.emoji} PawSit · ${item.babysit!.careType.label}',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(item.spotId);
    final partner = _partnerInfo();
    final kindTag = _kindTag();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 176,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (item.dogSnapshot != null)
                  PawMateDogImage(photoKey: item.dogSnapshot!.photoKey, fit: BoxFit.cover)
                else
                  const ColoredBox(
                    color: PawMateColors.skySoft,
                    child: Center(child: HostDogIllustration(height: 132)),
                  ),
                if (kindTag != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        kindTag,
                        style: const TextStyle(
                          color: PawMateColors.navyInk,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _formatUpcomingPill(item.startTime),
                        style: const TextStyle(
                          color: PawMateColors.oceanPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusPill(),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item.title, style: theme.textTheme.titleLarge),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18, color: PawMateColors.oceanPrimary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        spot.name,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 18, color: PawMateColors.oceanPrimary),
                    const SizedBox(width: 6),
                    Expanded(child: Text('$_durationMinutes minutes', style: theme.textTheme.bodyMedium)),
                  ],
                ),
                const SizedBox(height: 6),
                ProfileLink(userId: partner.$1, subtitle: partner.$2),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 48),
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        onPressed: onViewDetails,
                        child: const Text('View details', maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 48),
                          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        onPressed: onDestructiveTap,
                        child: Text(destructiveLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomingRequestCard extends StatelessWidget {
  const _IncomingRequestCard({required this.item, required this.store, required this.onReview});

  final PendingRequestItem item;
  final PawMateRepository store;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(item.spotId);
    final duration = item.walk?.durationMinutes ?? item.babysit!.durationMinutes;
    final requesterName = store.userById(item.requesterId)?.displayName ?? 'Someone';
    final headline = item.kind == ActivityRequestKind.walk
        ? '${item.ownerDog.name} · ${spot.shortName}'
        : item.babysit!.title;
    final actionHint = item.kind == ActivityRequestKind.walk
        ? '$requesterName would like to join ${item.ownerDog.name}’s walk.'
        : '$requesterName offered to sit ${item.ownerDog.name}.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: PawMateDogImage(photoKey: item.ownerDog.photoKey, width: 56, height: 56),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(headline, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(
                        '${_formatShortDateTime(item.startTime)} · $duration min',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const StatusPill('Pending', tone: PillTone.sunshine),
              ],
            ),
            const SizedBox(height: 8),
            ProfileLink(userId: item.requesterId, subtitle: actionHint),
            if (item.message.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: PawMateColors.skySoft, borderRadius: BorderRadius.circular(14)),
                child: Text(
                  '“${item.message}”',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: PawMateColors.navyInk, fontStyle: FontStyle.italic),
                ),
              ),
            ],
            const SizedBox(height: 12),
            PrimaryButton(label: 'Review request', onPressed: onReview),
          ],
        ),
      ),
    );
  }
}

class _OutgoingRequestCard extends StatelessWidget {
  const _OutgoingRequestCard({
    required this.item,
    required this.store,
    required this.onViewDetails,
    required this.onWithdraw,
  });

  final PendingRequestItem item;
  final PawMateRepository store;
  final VoidCallback onViewDetails;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(item.spotId);
    final duration = item.walk?.durationMinutes ?? item.babysit!.durationMinutes;
    final ownerName = store.userById(item.ownerId)?.displayName ?? 'Host';
    final headline = item.kind == ActivityRequestKind.walk
        ? '${item.ownerDog.name} · ${spot.shortName}'
        : item.babysit!.title;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: PawMateDogImage(photoKey: item.ownerDog.photoKey, width: 56, height: 56),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(headline, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(
                        '${_formatShortDateTime(item.startTime)} · $duration min · ${spot.shortName}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill.status(item.status),
              ],
            ),
            const SizedBox(height: 8),
            ProfileLink(
              userId: item.ownerId,
              subtitle: item.status == RequestStatus.confirmed
                  ? 'Confirmed with $ownerName'
                  : 'Waiting for $ownerName to review',
            ),
            if (item.message.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Your note: “${item.message}”',
                style: theme.textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 46),
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    onPressed: onViewDetails,
                    child: const Text('View details', maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                if (onWithdraw != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: PawMateColors.peachBg,
                        foregroundColor: PawMateColors.peachInk,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        minimumSize: const Size(0, 46),
                        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      onPressed: onWithdraw,
                      child: const Text('Withdraw', maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryActivityCard extends StatelessWidget {
  const _HistoryActivityCard({required this.item, required this.store, required this.onOpenMemory});

  final HistoryItem item;
  final PawMateRepository store;
  final VoidCallback onOpenMemory;

  int? _durationMinutes() => switch (item.kind) {
    MemoryTargetKind.walk => store.walkById(item.id)?.durationMinutes,
    MemoryTargetKind.event => store.eventById(item.id)?.durationMinutes,
    MemoryTargetKind.babysit => store.babysitById(item.id)?.durationMinutes,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(item.spotId);
    final dog = item.dogSnapshot;
    final ownerName = store.userById(item.ownerId)?.displayName ?? 'Host';
    final meName = store.activeUser.displayName;
    final duration = _durationMinutes();
    final subtitle = [
      _formatRelativeDay(item.date),
      if (duration != null) '$duration min',
      spot.shortName,
    ].join(' · ');

    final summaryLine = dog != null
        ? (item.ownerId == store.activeUserId
              ? 'Hosted with ${dog.name} at ${spot.shortName}.'
              : '$meName joined $ownerName and ${dog.name} at ${spot.shortName}.')
        : '$ownerName hosted at ${spot.shortName}.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dog != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: PawMateDogImage(photoKey: dog.photoKey, width: 56, height: 56),
                  )
                else
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(color: PawMateColors.skySoft, borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.pets, color: PawMateColors.oceanPrimary),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                item.completed
                    ? const StatusPill('Completed', tone: PillTone.lavender)
                    : StatusPill(item.outcome ?? 'Cancelled', tone: PillTone.danger),
              ],
            ),
            const SizedBox(height: 10),
            Text(summaryLine, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            if (item.completed) ...[
              if (item.memory != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusPill('${item.memory!.mood.emoji} ${item.memory!.mood.label}', tone: PillTone.lavender),
                    if (item.memory!.note.isNotEmpty)
                      Text(
                        item.memory!.note,
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              item.memory == null
                  ? PrimaryButton(label: 'Add Memory', onPressed: onOpenMemory)
                  : SecondaryButton(label: 'Edit Memory', onPressed: onOpenMemory),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionEmptyCard extends StatelessWidget {
  const _SectionEmptyCard(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted)),
    ),
  );
}

String _formatUpcomingPill(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diff = target.difference(today).inDays;
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  final time = '$hh:$mm';
  if (diff == 0) return 'TODAY / $time';
  if (diff == 1) return 'TOMORROW / $time';
  const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
  return '${days[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day} / $time';
}

String _formatShortDateTime(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final diff = target.difference(today).inDays;
  final hh = dt.hour.toString().padLeft(2, '0');
  final mm = dt.minute.toString().padLeft(2, '0');
  final time = '$hh:$mm';
  if (diff == 0) return 'Today, $time';
  if (diff == 1) return 'Tomorrow, $time';
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  if (diff > 1 && diff < 7) return 'This ${days[dt.weekday - 1]}, $time';
  return '${days[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day}, $time';
}

String _formatRelativeDay(DateTime dt) {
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
