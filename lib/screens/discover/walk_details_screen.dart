import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../screens/shell/pawmate_router.dart';
import '../../widgets/primitives.dart';

/// Walk Details screen covering Screen 02 (Shared Walk), Screen 03 (Dog Playdate),
/// and Issue #28 (Conversation Icebreakers & Meetup Chat).
class WalkDetailsScreen extends StatefulWidget {
  const WalkDetailsScreen({super.key, required this.walkId});

  final String walkId;

  @override
  State<WalkDetailsScreen> createState() => _WalkDetailsScreenState();
}

class _WalkDetailsScreenState extends State<WalkDetailsScreen> {
  void _requestWalk(PawMateRepository store, PawMateRouter router, WalkActivity walk) {
    try {
      store.requestWalk(walk.id);
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      router.switchTab(PawMateTabs.myWalks);
    } on PawMateException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final router = context.router;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final walk = store.walkById(widget.walkId);
        if (walk == null) {
          return const PawMateScaffold(
            title: 'Walk details',
            body: Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.pets,
                  title: 'Walk not found',
                  message: 'This walk may have been removed or is no longer available.',
                ),
              ),
            ),
          );
        }

        final theme = Theme.of(context);
        final dog = walk.hostDogSnapshot;
        final host = store.userById(walk.hostId);
        final spot = spotById(walk.spotId);
        final icebreakers = store.icebreakersForWalk(walk.id);
        final canChat = walk.hostId == store.activeUserId || walk.confirmedGuestId == store.activeUserId;
        final dogTitle = '${dog.name}${dog.ageYears != null ? ', ${dog.ageYears}' : ''}';

        return PawMateScaffold(
          title: dog.name,
          stickyBottom: _buildStickyBottom(context, store, router, walk),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WalkHero(walk: walk),
                const SizedBox(height: 18),
                Text(
                  dogTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(fontSize: 28, height: 1.15),
                ),
                if (dog.breed.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(dog.breed, style: theme.textTheme.titleMedium),
                ],
                const SizedBox(height: 4),
                Text(
                  '${dog.size.label} • ${dog.energy.label} energy',
                  style: theme.textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted),
                ),
                if (dog.personalityTraits.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final trait in dog.personalityTraits)
                        TraitChip(
                          trait,
                          background: PawMateColors.lavenderBg,
                          foreground: PawMateColors.navyInk,
                        ),
                    ],
                  ),
                ],
                if (dog.description.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('About ${dog.name}', style: theme.textTheme.titleLarge?.copyWith(fontSize: 20)),
                  const SizedBox(height: 6),
                  Text(
                    dog.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: PawMateColors.slateMuted,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text('Walk details', style: theme.textTheme.titleLarge?.copyWith(fontSize: 20)),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailRow(
                          icon: Icons.location_on_outlined,
                          label: 'Meeting spot',
                          value: spot.name,
                          subtitle: '${spot.neighborhood} · ${spot.campusWalkMinutes} min from campus',
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Date & time',
                          value: _formatWalkDateTime(walk.startTime),
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          icon: Icons.schedule,
                          label: 'Duration',
                          value: '${walk.durationMinutes} min',
                        ),
                        const SizedBox(height: 12),
                        _DetailRow(
                          icon: walk.type == InvitationType.sharedWalk ? Icons.person_outline : Icons.pets,
                          label: 'Who can join',
                          value: walk.type.eligibility,
                          subtitle: '${walk.vibe.emoji} ${walk.vibe.label}',
                        ),
                        if (walk.note.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: PawMateColors.skySoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Host note',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: PawMateColors.oceanPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(walk.note, style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        MiniMapPreview(
                          spotId: walk.spotId,
                          onTap: () {
                            Navigator.of(context).popUntil((r) => r.isFirst);
                            router.switchTab(PawMateTabs.map);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (host != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hosted by',
                            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          ProfileLink(userId: walk.hostId, subtitle: "${dog.name}'s owner"),
                          if (host.trustBadges.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            PawTrustBadgeRow(badges: host.trustBadges),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                if (icebreakers.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _ConversationStartersCard(icebreakers: icebreakers),
                ],
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!canChat) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: PawMateColors.iceMintBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock_outline, size: 14, color: PawMateColors.iceMintInk),
                                SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Chat unlocks once confirmed',
                                    style: TextStyle(
                                      color: PawMateColors.iceMintInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        MeetupChatSection(kind: MemoryTargetKind.walk, activityId: walk.id),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStickyBottom(
    BuildContext context,
    PawMateRepository store,
    PawMateRouter router,
    WalkActivity walk,
  ) {
    if (walk.cancelled) {
      return StickyActionBar(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: PawMateColors.dangerSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cancel_outlined, color: PawMateColors.dangerCrimson, size: 20),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'This walk was cancelled',
                    style: TextStyle(
                      color: PawMateColors.dangerCrimson,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (walk.isPast) {
      return StickyActionBar(
        children: [
          const StatusPill('Completed walk', tone: PillTone.success, icon: Icons.check_circle_outline),
          SecondaryButton(
            label: 'View in My Walks',
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              router.switchTab(PawMateTabs.myWalks);
            },
          ),
        ],
      );
    }

    if (walk.hostId == store.activeUserId) {
      return StickyActionBar(
        caption: "You're hosting this walk",
        children: [
          PrimaryButton(
            label: 'Manage in My Walks',
            icon: Icons.calendar_today_outlined,
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              router.switchTab(PawMateTabs.myWalks);
            },
          ),
        ],
      );
    }

    final activeRequest = walk.requestOf(store.activeUserId);
    if (activeRequest != null && activeRequest.status.isActive) {
      return StickyActionBar(
        children: [
          StatusPill.status(activeRequest.status),
          PrimaryButton(
            label: 'View in My Walks',
            icon: Icons.arrow_forward,
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              router.switchTab(PawMateTabs.myWalks);
            },
          ),
        ],
      );
    }

    if (walk.type == InvitationType.dogPlaydate && !store.activeUserHasDog) {
      return StickyActionBar(
        children: [
          const EligibilityCallout(message: 'This walk is for two dog owners.'),
          PrimaryButton(
            label: 'Find walks without a dog',
            icon: Icons.arrow_forward,
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              router.showDiscoverWith(DiscoverFilter.withoutDog);
            },
          ),
        ],
      );
    }

    final ineligibility = store.walkIneligibilityReason(walk.id);
    if (ineligibility == null) {
      final ctaLabel = walk.type == InvitationType.dogPlaydate
          ? 'Request with ${store.activeUserDogs.first.name}'
          : 'Request to join';
      return StickyActionBar(
        children: [
          PrimaryButton(
            label: ctaLabel,
            icon: Icons.arrow_forward,
            onPressed: () => _requestWalk(store, router, walk),
          ),
        ],
      );
    }

    return StickyActionBar(
      children: [
        EligibilityCallout(message: ineligibility),
      ],
    );
  }
}

/// Informational callout used above a guarded CTA (Screen 03 dog playdate guard).
class EligibilityCallout extends StatelessWidget {
  const EligibilityCallout({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.info_outline, size: 18, color: PawMateColors.oceanPrimary),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: PawMateColors.navyInk,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    ],
  );
}

class _WalkHero extends StatelessWidget {
  const _WalkHero({required this.walk});

  final WalkActivity walk;

  @override
  Widget build(BuildContext context) {
    final dog = walk.hostDogSnapshot;
    final isPlaydate = walk.type == InvitationType.dogPlaydate;

    return ClipRRect(
      borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
      child: SizedBox(
        height: 240,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PawMateDogImage(photoKey: dog.photoKey, height: 240, width: double.infinity),
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: isPlaydate ? PawMateColors.peachBg : Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPlaydate ? Icons.pets : Icons.eco_outlined,
                          size: 15,
                          color: isPlaydate ? PawMateColors.peachInk : PawMateColors.oceanPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          walk.type.label,
                          style: TextStyle(
                            color: isPlaydate ? PawMateColors.peachInk : PawMateColors.navyInk,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusPill('${walk.vibe.emoji} ${walk.vibe.label}', tone: PillTone.sky),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: PawMateColors.skySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: PawMateColors.oceanPrimary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              if (subtitle != null) Text(subtitle!, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConversationStartersCard extends StatelessWidget {
  const _ConversationStartersCard({required this.icebreakers});

  final List<String> icebreakers;

  static const _pastelPalette = [
    (PawMateColors.skySoft, PawMateColors.iceMintInk),
    (PawMateColors.lavenderBg, PawMateColors.lavenderInk),
    (PawMateColors.sunshineBg, PawMateColors.sunshineInk),
    (PawMateColors.peachBg, PawMateColors.peachInk),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 20, color: PawMateColors.oceanPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Conversation starters', style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Easy icebreakers inspired by this walk and dog',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            for (final (index, prompt) in icebreakers.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: _pastelPalette[index % _pastelPalette.length].$1,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 16,
                      color: _pastelPalette[index % _pastelPalette.length].$2,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        prompt,
                        style: TextStyle(
                          color: _pastelPalette[index % _pastelPalette.length].$2,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatWalkDateTime(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final hhmm = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  final diff = target.difference(today).inDays;
  if (diff == 0) return 'Today · $hhmm';
  if (diff == 1) return 'Tomorrow · $hhmm';
  if (diff == -1) return 'Yesterday · $hhmm';
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} · $hhmm';
}
