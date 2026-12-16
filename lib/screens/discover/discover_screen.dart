import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../screens/shell/pawmate_router.dart';
import '../../widgets/primitives.dart';
import 'quick_match_sheet.dart';

enum _DogEligibilityFilter { withoutDog, bringDog }

enum _ActivityCategory {
  all('All'),
  walks('Walks'),
  events('Events'),
  babysitting('Babysitting');

  const _ActivityCategory(this.label);
  final String label;
}

/// Tab 0 · Discover (Screen 01 + Issue #27).
/// Rendered inside [MainShell]'s [IndexedStack], so returns body content only.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  PawMateRouter? _router;
  FeelingVibe? _selectedVibe;
  _DogEligibilityFilter? _dogFilter;
  bool _thirtyMinOrLess = false;
  _ActivityCategory _category = _ActivityCategory.all;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextRouter = context.router;
    if (_router != nextRouter) {
      _router?.discoverFilterOverride.removeListener(_onFilterOverride);
      _router = nextRouter;
      _router!.discoverFilterOverride.addListener(_onFilterOverride);
      _consumeFilterOverride(notify: false);
    }
  }

  @override
  void dispose() {
    _router?.discoverFilterOverride.removeListener(_onFilterOverride);
    super.dispose();
  }

  void _onFilterOverride() => _consumeFilterOverride(notify: true);

  void _consumeFilterOverride({required bool notify}) {
    final router = _router;
    if (router == null) return;
    final override = router.discoverFilterOverride.value;
    if (override == null) return;
    router.discoverFilterOverride.value = null;

    void apply() {
      switch (override) {
        case DiscoverFilter.withoutDog:
          _dogFilter = _DogEligibilityFilter.withoutDog;
          if (_category == _ActivityCategory.babysitting) {
            _category = _ActivityCategory.all;
          }
        case DiscoverFilter.playdates:
          _dogFilter = _DogEligibilityFilter.bringDog;
          if (_category == _ActivityCategory.babysitting) {
            _category = _ActivityCategory.all;
          }
        case DiscoverFilter.thirtyMinOrLess:
          _thirtyMinOrLess = true;
      }
    }

    if (notify && mounted) {
      setState(apply);
    } else {
      apply();
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedVibe = null;
      _dogFilter = null;
      _thirtyMinOrLess = false;
      _category = _ActivityCategory.all;
    });
  }

  void _toggleDogFilter(_DogEligibilityFilter target) {
    setState(() {
      _dogFilter = _dogFilter == target ? null : target;
    });
  }

  Future<void> _openQuickMatch(PawMateRouter router) async {
    final picked = await QuickMatchSheet.show(context, initialVibe: _selectedVibe);
    if (!mounted || picked == null) return;
    switch (picked.kind) {
      case MemoryTargetKind.walk:
        await router.openWalkDetails(context, picked.id);
      case MemoryTargetKind.event:
        await router.openEventDetails(context, picked.id);
      case MemoryTargetKind.babysit:
        await router.openBabysitDetails(context, picked.id);
    }
  }

  bool _eventMatchesVibe(DogEvent event, FeelingVibe vibe) => switch (event.category) {
    EventCategory.campusDeStress => vibe == FeelingVibe.quietCompany || vibe == FeelingVibe.freshAir,
    EventCategory.packWalk => vibe == FeelingVibe.getMoving || vibe == FeelingVibe.freshAir,
    EventCategory.puppySocial => vibe == FeelingVibe.meetSomeone,
    EventCategory.parkPicnic => vibe == FeelingVibe.freshAir || vibe == FeelingVibe.meetSomeone,
    EventCategory.tricksAndPlay => vibe == FeelingVibe.getMoving,
  };

  bool _babysitMatchesVibe(BabysitListing sit, FeelingVibe vibe) => switch (sit.careType) {
    CareType.studyFriendlySit => vibe == FeelingVibe.quietCompany,
    CareType.parkAndPatio => vibe == FeelingVibe.freshAir || vibe == FeelingVibe.meetSomeone,
    CareType.homeSit => vibe == FeelingVibe.quietCompany,
    CareType.eveningCare => vibe == FeelingVibe.quietCompany,
  };

  @override
  Widget build(BuildContext context) {
    final router = context.router;
    final store = context.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final forecast = store.todayAachenForecast();

        final showWalks = _category == _ActivityCategory.all || _category == _ActivityCategory.walks;
        final showEvents = _category == _ActivityCategory.all || _category == _ActivityCategory.events;
        final showBabysits = _category == _ActivityCategory.all || _category == _ActivityCategory.babysitting;

        final walks = showWalks
            ? store.discoverWalks.where((w) {
                if (_selectedVibe != null && w.vibe != _selectedVibe) return false;
                if (_dogFilter == _DogEligibilityFilter.withoutDog && w.type != InvitationType.sharedWalk) {
                  return false;
                }
                if (_dogFilter == _DogEligibilityFilter.bringDog && w.type != InvitationType.dogPlaydate) {
                  return false;
                }
                if (_thirtyMinOrLess && w.durationMinutes > 30) return false;
                return true;
              }).toList()
            : const <WalkActivity>[];

        final events = showEvents
            ? store.upcomingEvents.where((e) {
                if (_selectedVibe != null && !_eventMatchesVibe(e, _selectedVibe!)) return false;
                if (_dogFilter == _DogEligibilityFilter.withoutDog && !e.welcomesNoDogGuests) return false;
                if (_dogFilter == _DogEligibilityFilter.bringDog && e.welcomesNoDogGuests) return false;
                if (_thirtyMinOrLess && e.durationMinutes > 30) return false;
                return true;
              }).toList()
            : const <DogEvent>[];

        final babysits = showBabysits
            ? store.openBabysits.where((b) {
                if (_selectedVibe != null && !_babysitMatchesVibe(b, _selectedVibe!)) return false;
                if (_dogFilter == _DogEligibilityFilter.bringDog) return false;
                if (_thirtyMinOrLess && b.durationMinutes > 30) return false;
                return true;
              }).toList()
            : const <BabysitListing>[];

        final totalCount = walks.length + events.length + babysits.length;

        final (sectionTitle, countLabel) = switch (_category) {
          _ActivityCategory.walks => ('Walks near you', '${walks.length} ${walks.length == 1 ? 'walk' : 'walks'}'),
          _ActivityCategory.events => (
            'Gatherings near you',
            '${events.length} ${events.length == 1 ? 'event' : 'events'}',
          ),
          _ActivityCategory.babysitting => ('PawSit requests near you', '${babysits.length} open'),
          _ActivityCategory.all => ('Activities near you', '$totalCount open'),
        };

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _DiscoverHeroHeader(),
              const SizedBox(height: 12),
              _AachenForecastCard(
                forecast: forecast,
                onOpenQuickMatch: () => _openQuickMatch(router),
              ),
              const SizedBox(height: 16),
              Text(
                'What would feel good today?',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (index, vibe) in FeelingVibe.values.indexed) ...[
                      if (index > 0) const SizedBox(width: 10),
                      _MoodTile(
                        vibe: vibe,
                        selected: _selectedVibe == vibe,
                        onTap: () => setState(() => _selectedVibe = _selectedVibe == vibe ? null : vibe),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    avatar: const Icon(Icons.person_outline, size: 17, color: PawMateColors.oceanPrimary),
                    label: const Text('Come without a dog'),
                    selected: _dogFilter == _DogEligibilityFilter.withoutDog,
                    onSelected: (_) => _toggleDogFilter(_DogEligibilityFilter.withoutDog),
                  ),
                  FilterChip(
                    avatar: const Icon(Icons.pets, size: 17, color: PawMateColors.oceanPrimary),
                    label: const Text('Bring your dog'),
                    selected: _dogFilter == _DogEligibilityFilter.bringDog,
                    onSelected: (_) => _toggleDogFilter(_DogEligibilityFilter.bringDog),
                  ),
                  FilterChip(
                    avatar: const Icon(Icons.schedule, size: 17, color: PawMateColors.oceanPrimary),
                    label: const Text('30 min or less'),
                    selected: _thirtyMinOrLess,
                    onSelected: (on) => setState(() => _thirtyMinOrLess = on),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cat in _ActivityCategory.values)
                    ChoiceChip(
                      label: Text(cat.label),
                      selected: _category == cat,
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sectionTitle,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(countLabel, tone: PillTone.sky),
                ],
              ),
              const SizedBox(height: 12),
              if (totalCount == 0)
                Card(
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching activities right now',
                    message: 'Try clearing a filter or switching your mood to explore more Aachen meetups.',
                    action: SizedBox(
                      width: 220,
                      child: PrimaryButton(label: 'Clear filters', onPressed: _clearFilters),
                    ),
                  ),
                )
              else ...[
                for (final walk in walks) ...[
                  _WalkFeedCard(
                    walk: walk,
                    hostName: store.userById(walk.hostId)?.displayName ?? 'Host',
                    onOpenWalk: () => router.openWalkDetails(context, walk.id),
                    onOpenHost: () => router.openPublicProfile(context, walk.hostId),
                  ),
                  const SizedBox(height: 14),
                ],
                for (final event in events) ...[
                  _EventFeedCard(
                    event: event,
                    hostName: store.userById(event.hostId)?.displayName ?? 'Organizer',
                    onOpenEvent: () => router.openEventDetails(context, event.id),
                    onOpenHost: () => router.openPublicProfile(context, event.hostId),
                  ),
                  const SizedBox(height: 14),
                ],
                for (final sit in babysits) ...[
                  _BabysitFeedCard(
                    listing: sit,
                    ownerName: store.userById(sit.ownerId)?.displayName ?? 'Owner',
                    alreadyOffered: sit.requestOf(store.activeUserId)?.status.isActive ?? false,
                    onOpenBabysit: () => router.openBabysitDetails(context, sit.id),
                    onOpenOwner: () => router.openPublicProfile(context, sit.ownerId),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DiscoverHeroHeader extends StatelessWidget {
  const _DiscoverHeroHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on_outlined, size: 16, color: PawMateColors.oceanPrimary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Aachen, Germany',
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: PawMateColors.slateMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                "Who's up for a walk?",
                style: textTheme.headlineMedium?.copyWith(fontSize: 28, height: 1.15),
              ),
              const SizedBox(height: 4),
              Text(
                "No dog? You're welcome too.",
                style: textTheme.bodyLarge?.copyWith(color: PawMateColors.slateMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: PawMateColors.skySoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.pets_rounded, color: PawMateColors.brandSky, size: 26),
        ),
      ],
    );
  }
}

class _AachenForecastCard extends StatelessWidget {
  const _AachenForecastCard({required this.forecast, required this.onOpenQuickMatch});

  final AachenForecast forecast;
  final VoidCallback onOpenQuickMatch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
        border: Border.all(color: PawMateColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(forecast.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Today in Aachen · ${forecast.temperatureC}°C ${forecast.condition}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: PawMateColors.navyInk,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        StatusPill(
                          'Best ${forecast.bestWindow}',
                          tone: PillTone.sunshine,
                          icon: Icons.wb_sunny_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(forecast.headline, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: PawMateColors.iceMintBg,
                foregroundColor: PawMateColors.iceMintInk,
                minimumSize: const Size(64, 44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              onPressed: onOpenQuickMatch,
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text('30-min Study Break Match'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({required this.vibe, required this.selected, required this.onTap});

  final FeelingVibe vibe;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, icon, ink) = switch (vibe) {
      FeelingVibe.freshAir => (PawMateColors.sunshineBg, Icons.air, PawMateColors.navyInk),
      FeelingVibe.quietCompany => (PawMateColors.iceMintBg, Icons.eco_outlined, PawMateColors.iceMintInk),
      FeelingVibe.meetSomeone => (PawMateColors.lavenderBg, Icons.favorite_border, PawMateColors.navyInk),
      FeelingVibe.getMoving => (PawMateColors.peachBg, Icons.bolt_rounded, PawMateColors.navyInk),
    };

    return Semantics(
      button: true,
      selected: selected,
      label: '${vibe.label} mood filter',
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 112),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? PawMateColors.oceanPrimary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: ink, size: 22),
                const SizedBox(height: 10),
                Text(
                  vibe.label,
                  style: const TextStyle(
                    color: PawMateColors.navyInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WalkFeedCard extends StatelessWidget {
  const _WalkFeedCard({
    required this.walk,
    required this.hostName,
    required this.onOpenWalk,
    required this.onOpenHost,
  });

  final WalkActivity walk;
  final String hostName;
  final VoidCallback onOpenWalk;
  final VoidCallback onOpenHost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dog = walk.hostDogSnapshot;
    final spot = spotById(walk.spotId);
    final dogTitle = '${dog.name}${dog.ageYears != null ? ', ${dog.ageYears}' : ''}';
    final vibeTone = switch (walk.vibe) {
      FeelingVibe.freshAir => PillTone.sunshine,
      FeelingVibe.quietCompany => PillTone.sky,
      FeelingVibe.meetSomeone => PillTone.lavender,
      FeelingVibe.getMoving => PillTone.peach,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenWalk,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 196,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PawMateDogImage(photoKey: dog.photoKey, height: 196, width: double.infinity),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  walk.type == InvitationType.sharedWalk ? Icons.person_outline : Icons.pets,
                                  size: 14,
                                  color: PawMateColors.oceanPrimary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    walk.type.eligibility,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: PawMateColors.navyInk,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(walk.vibe.label, tone: vibeTone),
                      ],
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dogTitle,
                              style: theme.textTheme.titleLarge?.copyWith(fontSize: 22),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (dog.breed.isNotEmpty)
                              Text(
                                dog.breed,
                                style: theme.textTheme.bodyMedium?.copyWith(color: PawMateColors.slateMuted),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: "View $hostName's profile",
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: onOpenHost,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.person_outline, size: 16, color: PawMateColors.oceanPrimary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'With $hostName',
                                    style: const TextStyle(
                                      color: PawMateColors.oceanPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (dog.personalityTraits.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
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
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _MetaItem(icon: Icons.location_on_outlined, label: spot.shortName),
                      _MetaItem(icon: Icons.calendar_today_outlined, label: _formatDateTime(walk.startTime)),
                      _MetaItem(icon: Icons.schedule, label: '${walk.durationMinutes} min'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'View walk',
                    icon: Icons.arrow_forward,
                    onPressed: onOpenWalk,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventFeedCard extends StatelessWidget {
  const _EventFeedCard({
    required this.event,
    required this.hostName,
    required this.onOpenEvent,
    required this.onOpenHost,
  });

  final DogEvent event;
  final String hostName;
  final VoidCallback onOpenEvent;
  final VoidCallback onOpenHost;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(event.spotId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenEvent,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusPill('${event.category.emoji} ${event.category.label}', tone: PillTone.lavender),
                  StatusPill(
                    event.welcomesNoDogGuests ? 'No dog needed' : 'Dog owners',
                    tone: event.welcomesNoDogGuests ? PillTone.success : PillTone.peach,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(event.title, style: theme.textTheme.titleLarge?.copyWith(fontSize: 19)),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  event.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  if (event.hostDogSnapshot != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: PawMateDogImage(
                        photoKey: event.hostDogSnapshot!.photoKey,
                        width: 34,
                        height: 34,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: "View organizer $hostName's profile",
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: onOpenHost,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            child: Text(
                              event.hostDogSnapshot != null
                                  ? 'Hosted by $hostName & ${event.hostDogSnapshot!.name}'
                                  : 'Hosted by $hostName',
                              style: const TextStyle(
                                color: PawMateColors.oceanPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _MetaItem(icon: Icons.location_on_outlined, label: spot.shortName),
                  _MetaItem(icon: Icons.calendar_today_outlined, label: _formatDateTime(event.startTime)),
                  _MetaItem(
                    icon: Icons.groups_outlined,
                    label: '${event.spotsLeft} ${event.spotsLeft == 1 ? 'spot' : 'spots'} left',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'View gathering',
                icon: Icons.arrow_forward,
                onPressed: onOpenEvent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BabysitFeedCard extends StatelessWidget {
  const _BabysitFeedCard({
    required this.listing,
    required this.ownerName,
    required this.alreadyOffered,
    required this.onOpenBabysit,
    required this.onOpenOwner,
  });

  final BabysitListing listing;
  final String ownerName;
  final bool alreadyOffered;
  final VoidCallback onOpenBabysit;
  final VoidCallback onOpenOwner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spot = spotById(listing.spotId);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenBabysit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusPill('${listing.careType.emoji} ${listing.careType.label}', tone: PillTone.peach),
                  const StatusPill('PawSit', tone: PillTone.sky),
                ],
              ),
              const SizedBox(height: 12),
              DogSummary(dog: listing.dogSnapshot, compact: true, photoSize: 56),
              const SizedBox(height: 10),
              Text(listing.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Semantics(
                button: true,
                label: "View owner $ownerName's profile",
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onOpenOwner,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Requested by $ownerName',
                      style: const TextStyle(
                        color: PawMateColors.oceanPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _MetaItem(icon: Icons.location_on_outlined, label: spot.shortName),
                  _MetaItem(icon: Icons.calendar_today_outlined, label: _formatDateTime(listing.startTime)),
                  _MetaItem(icon: Icons.schedule, label: '${listing.durationMinutes} min'),
                ],
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: alreadyOffered ? 'View PawSit' : 'Offer to sit',
                icon: Icons.arrow_forward,
                onPressed: onOpenBabysit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: PawMateColors.oceanPrimary),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(
          color: PawMateColors.slateMuted,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

String _formatDateTime(DateTime dt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dt.year, dt.month, dt.day);
  final hhmm = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  final diff = target.difference(today).inDays;
  if (diff == 0) return 'Today $hhmm';
  if (diff == 1) return 'Tomorrow $hhmm';
  if (diff == -1) return 'Yesterday $hhmm';
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} $hhmm';
}
