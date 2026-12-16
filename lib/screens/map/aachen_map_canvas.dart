import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../theme/pawmate_theme.dart';

/// What a map pin primarily represents; drives its colour and icon.
enum MapPinKind {
  walk(PawMateColors.oceanPrimary, Colors.white, Icons.directions_walk),
  event(PawMateColors.sunshineBg, PawMateColors.sunshineInk, Icons.celebration),
  babysit(PawMateColors.lavenderBg, PawMateColors.lavenderInk, Icons.home_rounded),
  dogSpot(PawMateColors.emeraldBg, PawMateColors.emeraldInk, Icons.pets),
  place(Colors.white, PawMateColors.oceanPrimary, Icons.park);

  const MapPinKind(this.fill, this.ink, this.icon);
  final Color fill, ink;
  final IconData icon;
}

/// Spot kinds shown under the "Dog Spots" filter.
const kDogSpotKinds = {SpotKind.offLeashMeadow, SpotKind.dogCafe, SpotKind.waterStation, SpotKind.campusLawn};

/// Stylised Aachen cartography in normalised (0..1) space: terrain, Alleenring,
/// radial avenues, parks, water, campus zones and an optional dashed trail.
class AachenCartographyPainter extends CustomPainter {
  const AachenCartographyPainter({this.trail = const [], this.showLabels = true});
  final List<Offset> trail;
  final bool showLabels;

  static const _parks = <String, List<Offset>>{
    'Westpark': [
      Offset(.13, .52),
      Offset(.22, .48),
      Offset(.30, .55),
      Offset(.28, .67),
      Offset(.17, .69),
      Offset(.12, .62),
    ],
    'Lousberg': [
      Offset(.38, .14),
      Offset(.46, .06),
      Offset(.58, .08),
      Offset(.61, .19),
      Offset(.52, .26),
      Offset(.41, .24),
    ],
    'Kurpark': [Offset(.60, .28), Offset(.70, .26), Offset(.75, .33), Offset(.70, .40), Offset(.61, .38)],
    'Frankenberger Park': [Offset(.71, .58), Offset(.81, .56), Offset(.86, .66), Offset(.79, .74), Offset(.72, .70)],
    'Elisengarten': [Offset(.49, .49), Offset(.55, .49), Offset(.55, .55), Offset(.49, .55)],
    'Hangeweiher': [Offset(.26, .72), Offset(.36, .70), Offset(.42, .80), Offset(.37, .89), Offset(.27, .86)],
    'Melaten Lawn': [Offset(.07, .24), Offset(.20, .23), Offset(.21, .36), Offset(.08, .37)],
  };
  static const _water = <List<Offset>>[
    [Offset(.18, .58), Offset(.23, .57), Offset(.24, .62), Offset(.19, .63)],
    [Offset(.31, .78), Offset(.36, .77), Offset(.37, .82), Offset(.32, .83)],
  ];
  static const _wurm = [Offset(.55, .0), Offset(.60, .18), Offset(.68, .45), Offset(.80, .78), Offset(.92, 1)];
  static const _radials = <String, List<Offset>>{
    'Pontstraße': [Offset(.50, .50), Offset(.42, .36), Offset(.36, .22)],
    'Jülicher Str.': [Offset(.50, .50), Offset(.66, .30), Offset(.88, .10)],
    'Vaalser Str.': [Offset(.50, .50), Offset(.30, .48), Offset(.0, .44)],
    'Burtscheider Allee': [Offset(.50, .50), Offset(.60, .70), Offset(.66, 1)],
  };
  static const _campus = <String, Offset>{'RWTH Campus': Offset(.14, .30), 'FH Aachen': Offset(.66, .16)};

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Offset n) => Offset(n.dx * size.width, n.dy * size.height);
    Path poly(List<Offset> pts, {bool close = true}) {
      final p = Path()..moveTo(at(pts.first).dx, at(pts.first).dy);
      for (final o in pts.skip(1)) {
        p.lineTo(at(o).dx, at(o).dy);
      }
      if (close) p.close();
      return p;
    }

    final s = size.shortestSide;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF4F8F1));
    final grid = Paint()
      ..color = PawMateColors.skySoft
      ..strokeWidth = 1;
    for (var i = 1; i < 10; i++) {
      canvas.drawLine(Offset(size.width * i / 10, 0), Offset(size.width * i / 10, size.height), grid);
      canvas.drawLine(Offset(0, size.height * i / 10), Offset(size.width, size.height * i / 10), grid);
    }

    for (final pts in _parks.values) {
      final path = poly(pts);
      canvas.drawPath(path, Paint()..color = PawMateColors.emeraldBg);
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFA7E3C4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    final water = Paint()..color = const Color(0xFFBFE3FA);
    for (final pts in _water) {
      canvas.drawPath(poly(pts), water);
    }
    canvas.drawPath(
      poly(_wurm, close: false),
      Paint()
        ..color = const Color(0xFFBFE3FA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .012
        ..strokeCap = StrokeCap.round,
    );

    void road(Path p, double w) {
      for (final (color, width) in [(PawMateColors.cardBorder, w + 2.5), (Colors.white, w)]) {
        canvas.drawPath(
          p,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    for (final pts in _radials.values) {
      road(poly(pts, close: false), s * .014);
    }
    final c = at(const Offset(.5, .5));
    road(Path()..addOval(Rect.fromCenter(center: c, width: size.width * .64, height: size.height * .58)), s * .018);
    road(Path()..addOval(Rect.fromCenter(center: c, width: size.width * .30, height: size.height * .26)), s * .012);

    for (final e in _campus.values) {
      final r = Rect.fromCenter(center: at(e), width: s * .16, height: s * .09);
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
        Paint()..color = PawMateColors.iceMintBg.withValues(alpha: .8),
      );
    }

    if (trail.length > 1) {
      final paint = Paint()
        ..color = PawMateColors.oceanPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (final m in poly(trail).computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 12) {
          canvas.drawPath(m.extractPath(d, d + 7), paint);
        }
      }
    }

    if (!showLabels || s < 200) return;
    void label(String text, Offset n, Color color) {
      final pb = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 10, fontWeight: FontWeight.w600))
        ..pushStyle(ui.TextStyle(color: color))
        ..addText(text);
      final p = pb.build()..layout(const ui.ParagraphConstraints(width: 120));
      canvas.drawParagraph(p, at(n));
    }

    for (final e in _parks.entries) {
      label(e.key, e.value.first, PawMateColors.emeraldInk);
    }
    for (final e in _campus.entries) {
      label(e.key, e.value + const Offset(-.06, .05), PawMateColors.iceMintInk);
    }
  }

  @override
  bool shouldRepaint(AachenCartographyPainter old) => old.trail != trail || old.showLabels != showLabels;
}

/// Zoomable / pannable Aachen map with interactive spot markers.
class AachenMapCanvas extends StatelessWidget {
  const AachenMapCanvas({
    super.key,
    required this.controller,
    required this.spots,
    this.pinKinds = const {},
    this.counts = const {},
    this.selectedSpotId,
    this.showWalkingLoop = true,
    this.onSpotTap,
    this.showLabels = true,
  });

  final TransformationController controller;
  final List<AachenSpot> spots;
  final Map<String, MapPinKind> pinKinds;
  final Map<String, int> counts;
  final String? selectedSpotId;
  final bool showWalkingLoop, showLabels;
  final ValueChanged<AachenSpot>? onSpotTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final selected = spots.where((s) => s.id == selectedSpotId).firstOrNull;
      return InteractiveViewer(
        transformationController: controller,
        minScale: .9,
        maxScale: 2.8,
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: AachenCartographyPainter(
                    trail: showWalkingLoop ? selected?.trailPoints ?? const [] : const [],
                    showLabels: showLabels,
                  ),
                ),
              ),
              for (final s in spots)
                Positioned(
                  left: s.normX * size.width - 20,
                  top: s.normY * size.height - 20,
                  child: _Marker(
                    key: ValueKey('pin_${s.id}'),
                    spot: s,
                    kind: pinKinds[s.id] ?? MapPinKind.place,
                    count: counts[s.id] ?? 0,
                    selected: s.id == selectedSpotId,
                    onTap: onSpotTap == null ? null : () => onSpotTap!(s),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Marker extends StatelessWidget {
  const _Marker({
    super.key,
    required this.spot,
    required this.kind,
    required this.count,
    required this.selected,
    this.onTap,
  });
  final AachenSpot spot;
  final MapPinKind kind;
  final int count;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${spot.name}, $count activities',
    child: GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: selected ? 36 : 28,
              height: selected ? 36 : 28,
              decoration: BoxDecoration(
                color: kind.fill,
                shape: BoxShape.circle,
                border: Border.all(color: selected ? PawMateColors.navyInk : Colors.white, width: selected ? 3 : 2),
                boxShadow: const [BoxShadow(color: Color(0x33102A43), blurRadius: 6, offset: Offset(0, 2))],
              ),
              child: Icon(kind.icon, size: selected ? 18 : 15, color: kind.ink),
            ),
            if (count > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: PawMateColors.dangerCrimson,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
