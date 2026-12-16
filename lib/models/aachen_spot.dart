import 'dart:ui' show Offset;

enum SpotKind {
  parkEntrance('Park entrance'),
  offLeashMeadow('Off-leash meadow'),
  dogCafe('Dog-friendly café'),
  waterStation('Water station'),
  campusLawn('Campus lawn');

  const SpotKind(this.label);
  final String label;
}

/// A real-world Aachen place. [normX]/[normY] (0..1) position it on the
/// stylised PawMap; [trailPoints] is a closed walking loop in the same space.
class AachenSpot {
  const AachenSpot({
    required this.id,
    required this.name,
    required this.shortName,
    required this.neighborhood,
    required this.lat,
    required this.lng,
    required this.normX,
    required this.normY,
    required this.campusWalkMinutes,
    required this.spotKind,
    required this.isPublicMeetingPoint,
    this.hasWater = false,
    this.isOffLeash = false,
    this.trailPoints = const [],
    required this.description,
  });

  final String id, name, shortName, neighborhood, description;
  final double lat, lng, normX, normY;
  final int campusWalkMinutes;
  final SpotKind spotKind;
  final bool isPublicMeetingPoint, hasWater, isOffLeash;
  final List<Offset> trailPoints;

  Offset get norm => Offset(normX, normY);
}

const kAachenSpots = <AachenSpot>[
  AachenSpot(
    id: 'westpark_main',
    name: 'Westpark · Main entrance',
    shortName: 'Westpark',
    neighborhood: 'Westpark',
    lat: 50.7745,
    lng: 6.0690,
    normX: .24,
    normY: .56,
    campusWalkMinutes: 8,
    spotKind: SpotKind.parkEntrance,
    isPublicMeetingPoint: true,
    hasWater: true,
    trailPoints: [Offset(.24, .56), Offset(.18, .52), Offset(.15, .60), Offset(.20, .66), Offset(.27, .62)],
    description: 'Wide gravel paths around the pond, benches at the gate and plenty of shade.',
  ),
  AachenSpot(
    id: 'westpark_meadow',
    name: 'Westpark · Off-Leash Meadow',
    shortName: 'Westpark Meadow',
    neighborhood: 'Westpark',
    lat: 50.7738,
    lng: 6.0672,
    normX: .20,
    normY: .62,
    campusWalkMinutes: 9,
    spotKind: SpotKind.offLeashMeadow,
    isPublicMeetingPoint: false,
    isOffLeash: true,
    description: 'Fenced meadow corner where recall-trained dogs can run free.',
  ),
  AachenSpot(
    id: 'lousberg_belvedere',
    name: 'Lousberg · Belvedere',
    shortName: 'Lousberg',
    neighborhood: 'Lousberg',
    lat: 50.7862,
    lng: 6.0756,
    normX: .48,
    normY: .22,
    campusWalkMinutes: 14,
    spotKind: SpotKind.parkEntrance,
    isPublicMeetingPoint: true,
    trailPoints: [Offset(.48, .22), Offset(.42, .16), Offset(.48, .10), Offset(.56, .14), Offset(.55, .22)],
    description: 'Forest hill above the city with a viewpoint over Aachen — great for energetic dogs.',
  ),
  AachenSpot(
    id: 'kurpark_main',
    name: 'Kurpark · Main entrance',
    shortName: 'Kurpark',
    neighborhood: 'Burtscheid',
    lat: 50.7802,
    lng: 6.0975,
    normX: .62,
    normY: .34,
    campusWalkMinutes: 16,
    spotKind: SpotKind.parkEntrance,
    isPublicMeetingPoint: true,
    trailPoints: [Offset(.62, .34), Offset(.66, .29), Offset(.72, .32), Offset(.69, .38)],
    description: 'Calm historic park with flat paths and quiet lawns.',
  ),
  AachenSpot(
    id: 'frankenberger',
    name: 'Frankenberger Park',
    shortName: 'Frankenberger',
    neighborhood: 'Frankenberger Viertel',
    lat: 50.7690,
    lng: 6.1000,
    normX: .74,
    normY: .64,
    campusWalkMinutes: 19,
    spotKind: SpotKind.parkEntrance,
    isPublicMeetingPoint: true,
    trailPoints: [Offset(.74, .64), Offset(.79, .60), Offset(.83, .66), Offset(.78, .71)],
    description: 'Neighbourhood park around Burg Frankenberg with a café on the corner.',
  ),
  AachenSpot(
    id: 'elisengarten',
    name: 'Elisengarten',
    shortName: 'Elisengarten',
    neighborhood: 'Innenstadt',
    lat: 50.7745,
    lng: 6.0855,
    normX: .52,
    normY: .52,
    campusWalkMinutes: 7,
    spotKind: SpotKind.parkEntrance,
    isPublicMeetingPoint: true,
    description: 'Small central garden next to the Elisenbrunnen — perfect for a short break.',
  ),
  AachenSpot(
    id: 'hangeweiher',
    name: 'Hangeweiher Loop',
    shortName: 'Hangeweiher',
    neighborhood: 'Hanbruch',
    lat: 50.7660,
    lng: 6.0640,
    normX: .34,
    normY: .78,
    campusWalkMinutes: 15,
    spotKind: SpotKind.parkEntrance,
    isPublicMeetingPoint: true,
    hasWater: true,
    trailPoints: [Offset(.34, .78), Offset(.29, .74), Offset(.30, .84), Offset(.38, .86), Offset(.40, .80)],
    description: 'Shaded loop around the pond near the outdoor pool.',
  ),
  AachenSpot(
    id: 'rwth_melaten',
    name: 'RWTH Melaten Lawn',
    shortName: 'Melaten',
    neighborhood: 'Campus Melaten',
    lat: 50.7790,
    lng: 6.0480,
    normX: .14,
    normY: .30,
    campusWalkMinutes: 4,
    spotKind: SpotKind.campusLawn,
    isPublicMeetingPoint: true,
    description: 'Open lawn between the campus buildings — easy to reach between lectures.',
  ),
  AachenSpot(
    id: 'ponttor_cafe',
    name: 'Ponttor Dog Café',
    shortName: 'Ponttor Café',
    neighborhood: 'Pontviertel',
    lat: 50.7815,
    lng: 6.0790,
    normX: .40,
    normY: .38,
    campusWalkMinutes: 5,
    spotKind: SpotKind.dogCafe,
    isPublicMeetingPoint: false,
    hasWater: true,
    description: 'Student café with water bowls and dog treats at the counter.',
  ),
  AachenSpot(
    id: 'kaiserplatz_water',
    name: 'Stadtgarten Water Station',
    shortName: 'Stadtgarten Water',
    neighborhood: 'Stadtgarten',
    lat: 50.7830,
    lng: 6.0950,
    normX: .66,
    normY: .44,
    campusWalkMinutes: 15,
    spotKind: SpotKind.waterStation,
    isPublicMeetingPoint: false,
    hasWater: true,
    description: 'Public drinking fountain with a low dog bowl.',
  ),
];

/// Looks up a spot; throws [StateError] for unknown ids.
AachenSpot spotById(String id) => kAachenSpots.firstWhere((s) => s.id == id);
