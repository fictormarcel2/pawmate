import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/pawmate_theme.dart';

/// Stylised Aachen map painter: ring road, parks, optional trail loop and pins.
class _MapPainter extends CustomPainter {
  _MapPainter({this.highlightId, this.showTrail = true});
  final String? highlightId;
  final bool showTrail;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Offset n) => Offset(n.dx * size.width, n.dy * size.height);
    canvas.drawRect(Offset.zero & size, Paint()..color = PawMateColors.skySoft);
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(at(const Offset(.5, .48)), size.shortestSide * .28, road);
    canvas.drawLine(at(const Offset(0, .45)), at(const Offset(1, .5)), road);
    canvas.drawLine(at(const Offset(.45, 0)), at(const Offset(.55, 1)), road);
    final park = Paint()..color = PawMateColors.emeraldBg;
    for (final s in kAachenSpots.where((s) => s.spotKind != SpotKind.waterStation)) {
      canvas.drawCircle(at(s.norm), size.shortestSide * .07, park);
    }
    final spot = highlightId == null ? null : kAachenSpots.where((s) => s.id == highlightId).firstOrNull;
    if (showTrail && spot != null && spot.trailPoints.length > 1) {
      canvas.drawPath(
        Path()..addPolygon([for (final p in spot.trailPoints) at(p)], true),
        Paint()
          ..color = PawMateColors.oceanPrimary
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
      );
    }
    for (final s in kAachenSpots) {
      final hit = s.id == highlightId;
      canvas.drawCircle(at(s.norm), hit ? 9 : 5,
          Paint()..color = hit ? PawMateColors.oceanPrimary : PawMateColors.brandSky.withValues(alpha: .7));
      if (hit) canvas.drawCircle(at(s.norm), 3.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.highlightId != highlightId || old.showTrail != showTrail;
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
            child: Stack(fit: StackFit.expand, children: [
              CustomPaint(painter: _MapPainter(highlightId: spotId, showTrail: showTrail)),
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
            ]),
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

  @override
  Widget build(BuildContext context) {
    final spots = kAachenSpots.where((s) => !widget.publicOnly || s.isPublicMeetingPoint).toList();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Choose a public meeting point', style: Theme.of(context).textTheme.titleLarge),
          ),
          if (_selected != null)
            Padding(padding: const EdgeInsets.all(16), child: MiniMapPreview(spotId: _selected!, height: 120)),
          Flexible(
            child: RadioGroup<String>(
              groupValue: _selected,
              onChanged: (v) => setState(() => _selected = v),
              child: ListView(shrinkWrap: true, children: [
                for (final s in spots)
                  RadioListTile<String>(
                    value: s.id,
                    title: Text(s.name),
                    subtitle: Text('${s.neighborhood} · ${s.campusWalkMinutes} min from campus'),
                  ),
              ]),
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
        ]),
      ),
    );
  }
}
