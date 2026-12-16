import 'dog_profile.dart';
import 'paw_memory.dart';

enum InvitationType {
  sharedWalk('Shared walk', 'Come without a dog'),
  dogPlaydate('Dog playdate', 'For two dog owners');

  const InvitationType(this.label, this.eligibility);
  final String label, eligibility;
}

enum FeelingVibe {
  freshAir('Fresh air', '🌿'),
  quietCompany('Quiet company', '🤫'),
  meetSomeone('Meet someone', '👋'),
  getMoving('Get moving', '⚡');

  const FeelingVibe(this.label, this.emoji);
  final String label, emoji;
}

enum RequestStatus {
  pending('Pending'),
  confirmed('Confirmed'),
  declined('Declined'),
  withdrawn('Withdrawn');

  const RequestStatus(this.label);
  final String label;
  bool get isActive => this == pending || this == confirmed;
}

class WalkRequest {
  WalkRequest({
    required this.id,
    required this.walkId,
    required this.guestId,
    this.guestDogSnapshot,
    required this.createdAt,
    this.message = '',
    this.status = RequestStatus.pending,
  });
  final String id, walkId, guestId, message;
  final DogSnapshot? guestDogSnapshot;
  final DateTime createdAt;
  RequestStatus status;
  bool get bringsDog => guestDogSnapshot != null;
}

/// Meetup mini-chat line (also used by events and babysits).
class ActivityMessage {
  const ActivityMessage({
    required this.id,
    required this.activityId,
    required this.authorId,
    required this.text,
    required this.sentAt,
    this.isQuickStatus = false,
  });
  final String id, activityId, authorId, text;
  final DateTime sentAt;
  final bool isQuickStatus;
}

/// Shown in My Walks to a user whose activity was cancelled by someone else.
class CancellationNotice {
  CancellationNotice({
    required this.id,
    required this.recipientId,
    required this.kind,
    required this.activityId,
    required this.title,
    required this.reason,
    required this.createdAt,
    this.dismissed = false,
  });
  final String id, recipientId, activityId, title, reason;
  final MemoryTargetKind kind;
  final DateTime createdAt;
  bool dismissed;
}

/// A one-to-one walk: one host (with dog) and at most one active guest.
class WalkActivity {
  WalkActivity({
    required this.id,
    required this.hostId,
    required this.hostDogId,
    required this.hostDogSnapshot,
    required this.spotId,
    required this.startTime,
    required this.durationMinutes,
    required this.type,
    required this.vibe,
    this.note = '',
    List<WalkRequest>? requests,
    List<ActivityMessage>? messages,
    this.cancelled = false,
    this.completed = false,
  }) : requests = requests ?? [],
       messages = messages ?? [];

  static const maxNote = 120;

  final String id, hostId, hostDogId, spotId, note;
  DogSnapshot hostDogSnapshot;
  final DateTime startTime;
  final int durationMinutes;
  final InvitationType type;
  final FeelingVibe vibe;
  final List<WalkRequest> requests;
  final List<ActivityMessage> messages;
  bool cancelled, completed;

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));
  WalkRequest? get activeRequest => requests.where((r) => r.status.isActive).firstOrNull;
  WalkRequest? get confirmedRequest => requests.where((r) => r.status == RequestStatus.confirmed).firstOrNull;
  String? get confirmedGuestId => confirmedRequest?.guestId;
  bool get isUpcoming => !cancelled && !completed && startTime.isAfter(DateTime.now());
  bool get isPast => completed || (!cancelled && endTime.isBefore(DateTime.now()));

  /// Open for new requests: upcoming and nobody pending/confirmed.
  bool get isOpen => isUpcoming && activeRequest == null;
  WalkRequest? requestOf(String userId) => requests.where((r) => r.guestId == userId).lastOrNull;
}
