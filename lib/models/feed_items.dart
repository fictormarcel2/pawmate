import 'babysit_listing.dart';
import 'dog_event.dart';
import 'dog_profile.dart';
import 'paw_memory.dart';
import 'walk_activity.dart';

enum ActivityRequestKind { walk, babysit }

/// One row in My Walks → Upcoming. Exactly one of [walk]/[event]/[babysit] is set.
class UpcomingItem {
  const UpcomingItem({
    required this.kind,
    required this.title,
    required this.startTime,
    required this.spotId,
    required this.isHost,
    this.dogSnapshot,
    this.status = RequestStatus.confirmed,
    this.walk,
    this.event,
    this.babysit,
  });
  final MemoryTargetKind kind;
  final String title, spotId;
  final DateTime startTime;
  final bool isHost;
  final DogSnapshot? dogSnapshot;
  final RequestStatus status;
  final WalkActivity? walk;
  final DogEvent? event;
  final BabysitListing? babysit;

  String get id => walk?.id ?? event?.id ?? babysit!.id;
  String get ownerId => walk?.hostId ?? event?.hostId ?? babysit!.ownerId;
}

/// One row in My Walks → Requests and the subject of RequestReviewScreen.
class PendingRequestItem {
  const PendingRequestItem({
    required this.kind,
    required this.isIncoming,
    this.walk,
    this.walkRequest,
    this.babysit,
    this.babysitRequest,
  });
  final ActivityRequestKind kind;

  /// True when the active user owns the activity and must decide.
  final bool isIncoming;
  final WalkActivity? walk;
  final WalkRequest? walkRequest;
  final BabysitListing? babysit;
  final BabysitRequest? babysitRequest;

  String get requestId => walkRequest?.id ?? babysitRequest!.id;
  String get activityId => walk?.id ?? babysit!.id;
  String get requesterId => walkRequest?.guestId ?? babysitRequest!.sitterId;
  String get ownerId => walk?.hostId ?? babysit!.ownerId;
  RequestStatus get status => walkRequest?.status ?? babysitRequest!.status;
  DateTime get startTime => walk?.startTime ?? babysit!.startTime;
  String get spotId => walk?.spotId ?? babysit!.spotId;
  DogSnapshot get ownerDog => walk?.hostDogSnapshot ?? babysit!.dogSnapshot;
  String get message => walkRequest?.message ?? babysitRequest!.pitch;
}

/// One row in My Walks → History. Dog details come from the recorded snapshot.
class HistoryItem {
  const HistoryItem({
    required this.kind,
    required this.id,
    required this.title,
    required this.date,
    required this.spotId,
    required this.ownerId,
    this.dogSnapshot,
    required this.completed,
    this.outcome,
    this.memory,
  });
  final MemoryTargetKind kind;
  final String id, title, spotId, ownerId;
  final DateTime date;
  final DogSnapshot? dogSnapshot;

  /// False → cancelled/declined/withdrawn record; [outcome] explains it.
  final bool completed;
  final String? outcome;
  final PawMemory? memory;
  bool get canAddMemory => completed && memory == null;
}

class QuickMatchRecommendation {
  const QuickMatchRecommendation({
    required this.kind,
    required this.id,
    required this.title,
    required this.reason,
    required this.score,
    required this.totalMinutes,
    required this.spotId,
    required this.startTime,
  });
  final MemoryTargetKind kind;
  final String id, title, reason, spotId;
  final double score;

  /// Activity duration plus walking time from campus.
  final int totalMinutes;
  final DateTime startTime;
}

class AachenForecast {
  const AachenForecast({
    required this.date,
    required this.temperatureC,
    required this.condition,
    required this.emoji,
    required this.headline,
    required this.bestWindow,
  });
  final DateTime date;
  final int temperatureC;
  final String condition, emoji, headline, bestWindow;
}
