import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';

/// Screen 09 · Review an incoming walk request or PawSit offer.
class RequestReviewScreen extends StatefulWidget {
  const RequestReviewScreen({super.key, required this.requestId});
  final String requestId;

  @override
  State<RequestReviewScreen> createState() => _RequestReviewScreenState();
}

class _RequestReviewScreenState extends State<RequestReviewScreen> {
  bool _submitting = false;

  void _decide(PendingRequestItem item, {required bool accept}) {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      context.store.reviewRequest(item.requestId, accept: accept);
      if (mounted) Navigator.pop(context);
    } on PawMateException catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final router = context.router;
    return PawMateScaffold(
      title: 'Request Review',
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final item = store.requestById(widget.requestId);
          if (item == null) {
            return Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.mark_email_read_outlined,
                  title: 'Request not found',
                  message: 'This request is no longer available.',
                  action: PrimaryButton(label: 'Back to My Walks', onPressed: () => Navigator.pop(context)),
                ),
              ),
            );
          }

          final requester = store.userById(item.requesterId);
          final spot = spotById(item.spotId);
          final duration = item.walk?.durationMinutes ?? item.babysit!.durationMinutes;
          final isCancelled = item.walk?.cancelled ?? item.babysit!.cancelled;
          final isUpcoming = item.walk?.isUpcoming ?? item.babysit!.isUpcoming;
          final canDecide = item.isIncoming && item.status == RequestStatus.pending && isUpcoming && !isCancelled;
          final theme = Theme.of(context);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Text('Request Review', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Get to know your guest before you confirm.', style: theme.textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted)),
              const SizedBox(height: 16),
              if (requester != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProfileAvatar(
                              user: requester,
                              radius: 28,
                              onTap: () => router.openPublicProfile(context, requester.id),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => router.openPublicProfile(context, requester.id),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 2),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${requester.displayName}, ${requester.age}',
                                        style: theme.textTheme.titleLarge?.copyWith(color: PawMateColors.oceanPrimary),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        requester.dogExperience.isNotEmpty
                                            ? '${requester.dogExperience} · ${requester.city}'
                                            : requester.city,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusPill.status(item.status),
                          ],
                        ),
                        if (requester.bio.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(requester.bio, style: theme.textTheme.bodyMedium),
                        ],
                        if (requester.trustBadges.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          PawTrustBadgeRow(badges: requester.trustBadges),
                        ],
                        if (item.message.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: PawMateColors.skySoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.format_quote, size: 18, color: PawMateColors.oceanPrimary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.message,
                                    style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Activity summary', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: PawMateDogImage(photoKey: item.ownerDog.photoKey, width: 64, height: 64),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.ownerDog.name} · ${spot.shortName}',
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (item.babysit != null) ...[
                                  const SizedBox(height: 2),
                                  Text(item.babysit!.title, style: theme.textTheme.bodySmall),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatReviewDate(item.startTime)} · $duration min',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        item.walkRequest != null
                            ? 'Brings a dog: ${item.walkRequest!.bringsDog ? 'Yes (${item.walkRequest!.guestDogSnapshot!.name})' : 'No'}'
                            : 'Care type: ${item.babysit!.careType.label}',
                        style: const TextStyle(
                          color: PawMateColors.oceanPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (canDecide)
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Accept request',
                        onPressed: _submitting ? null : () => _decide(item, accept: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SecondaryButton(
                        label: 'Decline',
                        onPressed: _submitting ? null : () => _decide(item, accept: false),
                      ),
                    ),
                  ],
                )
              else
                _UnavailableStatusCard(item: item, isCancelled: isCancelled, isUpcoming: isUpcoming),
            ],
          );
        },
      ),
    );
  }
}

class _UnavailableStatusCard extends StatelessWidget {
  const _UnavailableStatusCard({required this.item, required this.isCancelled, required this.isUpcoming});
  final PendingRequestItem item;
  final bool isCancelled;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color bg, Color fg, String title, String message) = switch ((
      isCancelled || !isUpcoming,
      item.status,
    )) {
      (true, _) => (
        Icons.event_busy,
        PawMateColors.dangerSurface,
        PawMateColors.dangerCrimson,
        'Activity unavailable',
        'This activity has been cancelled or already passed, so the request can no longer be confirmed.',
      ),
      (false, RequestStatus.confirmed) => (
        Icons.check_circle_outline,
        PawMateColors.emeraldBg,
        PawMateColors.emeraldInk,
        'Request accepted',
        'This request has already been confirmed and appears in Upcoming.',
      ),
      (false, RequestStatus.declined) => (
        Icons.cancel_outlined,
        PawMateColors.dangerSurface,
        PawMateColors.dangerCrimson,
        'Request declined',
        'This request has already been declined.',
      ),
      (false, RequestStatus.withdrawn) => (
        Icons.undo,
        PawMateColors.skySoft,
        PawMateColors.slateMuted,
        'Request withdrawn',
        'The requester withdrew this request before a decision was made.',
      ),
      (false, RequestStatus.pending) => (
        Icons.info_outline,
        PawMateColors.skySoft,
        PawMateColors.oceanPrimary,
        'Waiting for host',
        'Only the activity host can accept or decline this request.',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatReviewDate(DateTime dt) {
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
  return '${days[dt.weekday - 1]}, ${months[dt.month - 1]} ${dt.day} · $time';
}
