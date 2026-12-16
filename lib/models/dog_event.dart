import 'dog_profile.dart';
import 'walk_activity.dart';

enum EventCategory {
  packWalk('Pack walk', '🐾'),
  puppySocial('Puppy social', '🐶'),
  campusDeStress('Campus de-stress', '📚'),
  parkPicnic('Park picnic', '🧺'),
  tricksAndPlay('Tricks & play', '🎾');

  const EventCategory(this.label, this.emoji);
  final String label, emoji;
}

class EventRsvp {
  const EventRsvp({required this.userId, this.dogSnapshot, required this.rsvpAt});
  final String userId;
  final DogSnapshot? dogSnapshot;
  final DateTime rsvpAt;
  bool get bringsDog => dogSnapshot != null;
}

/// Multi-attendee community gathering. The host is not counted in [rsvps].
class DogEvent {
  DogEvent({
    required this.id,
    required this.hostId,
    this.hostDogId,
    this.hostDogSnapshot,
    required this.title,
    required this.category,
    required this.spotId,
    required this.startTime,
    required this.durationMinutes,
    required this.maxAttendees,
    required this.welcomesNoDogGuests,
    this.description = '',
    this.highlights = const [],
    List<EventRsvp>? rsvps,
    List<ActivityMessage>? messages,
    this.cancelled = false,
    this.completed = false,
  }) : rsvps = rsvps ?? [],
       messages = messages ?? [];

  final String id, hostId, title, spotId, description;
  final String? hostDogId;
  DogSnapshot? hostDogSnapshot;
  final EventCategory category;
  final DateTime startTime;
  final int durationMinutes, maxAttendees;
  final bool welcomesNoDogGuests;
  final List<String> highlights;
  final List<EventRsvp> rsvps;
  final List<ActivityMessage> messages;
  bool cancelled, completed;

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));
  bool get isUpcoming => !cancelled && !completed && startTime.isAfter(DateTime.now());
  bool get isPast => completed || (!cancelled && endTime.isBefore(DateTime.now()));
  bool get isFull => rsvps.length >= maxAttendees;
  int get spotsLeft => maxAttendees - rsvps.length;
  bool hasRsvp(String userId) => rsvps.any((r) => r.userId == userId);
}
