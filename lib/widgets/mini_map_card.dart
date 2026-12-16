import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../screens/map/aachen_map_canvas.dart';
import '../theme/pawmate_theme.dart';

/// Spot pins over the shared cartography; [highlightId] is drawn emphasised.
class _PinPainter extends CustomPainter {
  _PinPainter(this.highlightId);
  final String? highlightId;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in kAachenSpots) {
      final at = Offset(s.normX * size.width, s.normY * size.height);
      final hit = s.id == highlightId;
      canvas.drawCircle(
        at,
        hit ? 9 : 5,
        Paint()..color = hit ? PawMateColors.oceanPrimary : PawMateColors.brandSky.withValues(alpha: .7),
      );
      if (hit) canvas.drawCircle(at, 3.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.highlightId != highlightId;
}

/// Rounded mini map highlighting [spotId] with its name and campus distance.
class MiniMapPreview extends StatelessWidget {
  const MiniMapPreview({super.key, required this.spotId, this.height = 140, this.showTrail = true, this.onTap});
  final String spotId;
  final double height;
  final bool showTrail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final spot = spotById(spotId);
    return Semantics(
      label: 'Map of ${spot.name}, ${spot.campusWalkMinutes} minutes from campus',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: AachenCartographyPainter(trail: showTrail ? spot.trailPoints : const [], showLabels: false),
                  foregroundPainter: _PinPainter(spotId),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  right: 10,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                      child: Text(
                        '📍 ${spot.shortName} · ${spot.campusWalkMinutes} min from campus',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: PawMateColors.navyInk),
                      ),
                    ),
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

/// Bottom sheet to choose a meeting point. [show] returns the chosen spot id.
class MapLocationPickerSheet extends StatefulWidget {
  const MapLocationPickerSheet({super.key, this.selectedSpotId, this.publicOnly = true});
  final String? selectedSpotId;

  /// Only offer public meeting points (safety rule for first meetups).
  final bool publicOnly;

  static Future<String?> show(BuildContext context, {String? selectedSpotId, bool publicOnly = true}) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => MapLocationPickerSheet(selectedSpotId: selectedSpotId, publicOnly: publicOnly),
      );

  @override
  State<MapLocationPickerSheet> createState() => _MapLocationPickerSheetState();
}

class _MapLocationPickerSheetState extends State<MapLocationPickerSheet> {
  late String? _selected = widget.selectedSpotId;
  final _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spots = kAachenSpots.where((s) => !widget.publicOnly || s.isPublicMeetingPoint).toList();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Choose a public meeting point', style: Theme.of(context).textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
                child: SizedBox(
                  height: (MediaQuery.sizeOf(context).height * .25).clamp(100, 180),
                  child: AachenMapCanvas(
                    controller: _controller,
                    spots: spots,
                    selectedSpotId: _selected,
                    showLabels: false,
                    onSpotTap: (s) => setState(() => _selected = s.id),
                  ),
                ),
              ),
            ),
            Flexible(
              child: RadioGroup<String>(
                groupValue: _selected,
                onChanged: (v) => setState(() => _selected = v),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final s in spots)
                      RadioListTile<String>(
                        value: s.id,
                        title: Text(s.name),
                        subtitle: Text('${s.neighborhood} · ${s.campusWalkMinutes} min from campus'),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selected == null ? null : () => Navigator.pop(context, _selected),
                  child: const Text('Use this spot'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
