import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../theme/pawmate_theme.dart';
import '../shell/pawmate_router.dart';
import 'aachen_map_canvas.dart';

enum MapFilter {
  all('All'),
  walks('Walks'),
  events('Events'),
  babysitting('Babysitting'),
  dogSpots('Dog Spots');

  const MapFilter(this.label);
  final String label;
}

/// Tab 1 · PawMap. Body content only (hosted inside MainShell's IndexedStack).
class AachenMapScreen extends StatefulWidget {
  const AachenMapScreen({super.key});

  @override
  State<AachenMapScreen> createState() => _AachenMapScreenState();
}

class _AachenMapScreenState extends State<AachenMapScreen> {
  final _controller = TransformationController();
  MapFilter _filter = MapFilter.all;
  bool _noDogNeeded = false, _showLoop = true;
  String? _selectedId;
  Size _mapSize = Size.zero;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _focus(AachenSpot spot) {
    const scale = 1.8;
    _controller.value = Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(
        _mapSize.width / 2 - scale * spot.normX * _mapSize.width,
        _mapSize.height / 2 - scale * spot.normY * _mapSize.height,
        0,
      );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: context.store,
    builder: (context, _) {
      final store = context.store;
      final walks = store.discoverWalks.where((w) => !_noDogNeeded || w.type != InvitationType.dogPlaydate).toList();
      final events = store.upcomingEvents.where((e) => !_noDogNeeded || e.welcomesNoDogGuests).toList();
      final babysits = store.openBabysits;

      int count<T>(List<T> xs, String Function(T) spotOf, String id) => xs.where((x) => spotOf(x) == id).length;
      final pinKinds = <String, MapPinKind>{};
      final counts = <String, int>{};
      final visible = <AachenSpot>[];
      for (final s in kAachenSpots) {
        final w = count(walks, (x) => x.spotId, s.id);
        final e = count(events, (x) => x.spotId, s.id);
        final b = count(babysits, (x) => x.spotId, s.id);
        final dog = kDogSpotKinds.contains(s.spotKind);
        final show = switch (_filter) {
          MapFilter.all => true,
          MapFilter.walks => w > 0,
          MapFilter.events => e > 0,
          MapFilter.babysitting => b > 0,
          MapFilter.dogSpots => dog,
        };
        if (!show) continue;
        visible.add(s);
        counts[s.id] = switch (_filter) {
          MapFilter.walks => w,
          MapFilter.events => e,
          MapFilter.babysitting => b,
          _ => w + e + b,
        };
        pinKinds[s.id] = switch (_filter) {
          MapFilter.walks => MapPinKind.walk,
          MapFilter.events => MapPinKind.event,
          MapFilter.babysitting => MapPinKind.babysit,
          MapFilter.dogSpots => MapPinKind.dogSpot,
          MapFilter.all =>
            w > 0
                ? MapPinKind.walk
                : e > 0
                ? MapPinKind.event
                : b > 0
                ? MapPinKind.babysit
                : dog
                ? MapPinKind.dogSpot
                : MapPinKind.place,
        };
      }
      final selected = visible.where((s) => s.id == _selectedId).firstOrNull;
      final openCount = walks.length + events.length + babysits.length;
      final dogSpotCount = kAachenSpots.where((s) => kDogSpotKinds.contains(s.spotKind)).length;

      return Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (final f in MapFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
                FilterChip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: const Text('No dog needed'),
                  selected: _noDogNeeded,
                  onSelected: (v) => setState(() => _noDogNeeded = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                _mapSize = box.biggest;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: AachenMapCanvas(
                        controller: _controller,
                        spots: visible,
                        pinKinds: pinKinds,
                        counts: counts,
                        selectedSpotId: selected?.id,
                        showWalkingLoop: _showLoop,
                        onSpotTap: (s) => setState(() => _selectedId = s.id),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      right: 150,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _Pill(text: '$openCount open activities · $dogSpotCount dog spots'),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _MapButton(
                            icon: Icons.school,
                            label: 'Near Campus',
                            onTap: () {
                              final near =
                                  visible.where((s) => s.id == 'rwth_melaten').firstOrNull ??
                                  (visible.toList()..sort((a, b) => a.campusWalkMinutes - b.campusWalkMinutes))
                                      .firstOrNull;
                              if (near == null) return;
                              setState(() => _selectedId = near.id);
                              _focus(near);
                            },
                          ),
                          const SizedBox(height: 8),
                          _MapButton(
                            icon: Icons.center_focus_strong,
                            label: 'Reset View',
                            onTap: () => _controller.value = Matrix4.identity(),
                          ),
                        ],
                      ),
                    ),
                    if (selected != null)
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: box.maxHeight * .62),
                          child: _SpotPanel(
                            spot: selected,
                            walks: walks.where((w) => w.spotId == selected.id).toList(),
                            events: events.where((e) => e.spotId == selected.id).toList(),
                            babysits: babysits.where((b) => b.spotId == selected.id).toList(),
                            showLoop: _showLoop,
                            onLoopChanged: (v) => setState(() => _showLoop = v),
                            onClose: () => setState(() => _selectedId = null),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      );
    },
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: PawMateColors.cardBorder),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: PawMateColors.navyInk),
    ),
  );
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    borderRadius: BorderRadius.circular(999),
    child: InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: PawMateColors.oceanPrimary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, color: PawMateColors.oceanPrimary),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SpotPanel extends StatelessWidget {
  const _SpotPanel({
    required this.spot,
    required this.walks,
    required this.events,
    required this.babysits,
    required this.showLoop,
    required this.onLoopChanged,
    required this.onClose,
  });
  final AachenSpot spot;
  final List<WalkActivity> walks;
  final List<DogEvent> events;
  final List<BabysitListing> babysits;
  final bool showLoop;
  final ValueChanged<bool> onLoopChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final router = context.router;
    final badges = [
      if (spot.isOffLeash || spot.spotKind == SpotKind.offLeashMeadow) 'Off-leash zone',
      if (spot.hasWater || spot.spotKind == SpotKind.waterStation) 'Water station',
      if (spot.spotKind == SpotKind.dogCafe) 'Dog café',
      if (spot.isPublicMeetingPoint) 'Public meeting point',
    ];
    final cards = <(MapPinKind, String, VoidCallback)>[
      for (final w in walks)
        (
          MapPinKind.walk,
          '${w.vibe.emoji} ${w.type.label} with ${w.hostDogSnapshot.name}',
          () => router.openWalkDetails(context, w.id),
        ),
      for (final e in events)
        (MapPinKind.event, '${e.category.emoji} ${e.title}', () => router.openEventDetails(context, e.id)),
      for (final b in babysits)
        (MapPinKind.babysit, '${b.careType.emoji} ${b.title}', () => router.openBabysitDetails(context, b.id)),
    ];
    return Material(
      key: const ValueKey('spot_panel'),
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    spot.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(tooltip: 'Close', icon: const Icon(Icons.close), onPressed: onClose),
              ],
            ),
            Text(
              '${spot.neighborhood} · ${spot.campusWalkMinutes} min walk from campus',
              style: const TextStyle(color: PawMateColors.slateMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final b in badges)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: PawMateColors.emeraldBg, borderRadius: BorderRadius.circular(999)),
                    child: Text(b, style: const TextStyle(fontSize: 12, color: PawMateColors.emeraldInk)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.only(right: 8), child: Text(spot.description)),
            if (spot.trailPoints.isNotEmpty)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text('Show walking loop'),
                value: showLoop,
                onChanged: onLoopChanged,
              ),
            const SizedBox(height: 4),
            if (cards.isEmpty)
              const Text('No open activities here yet.', style: TextStyle(color: PawMateColors.slateMuted))
            else
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (kind, label, onTap) in cards)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: Icon(kind.icon, size: 16, color: kind.ink),
                          backgroundColor: kind.fill,
                          label: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: Text(
                              label,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: kind.ink, fontWeight: FontWeight.w600),
                            ),
                          ),
                          onPressed: onTap,
                        ),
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
