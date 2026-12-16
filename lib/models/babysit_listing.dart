import 'dog_profile.dart';
import 'walk_activity.dart';

enum CareType {
  homeSit('Home sit', '🏠'),
  parkAndPatio('Park & patio', '🌳'),
  studyFriendlySit('Study-friendly sit', '📖'),
  eveningCare('Evening care', '🌙');

  const CareType(this.label, this.emoji);
  final String label, emoji;
}

/// Paw Care & Safety handover checklist. [completedItems] holds [itemKeys].
class CareChecklist {
  CareChecklist({
    required this.feedingInstructions,
    required this.leashRules,
    required this.allergiesOrTriggers,
    required this.emergencyContact,
    Set<String>? completedItems,
  }) : completedItems = completedItems ?? {};

  static const itemKeys = ['feeding', 'leash', 'allergies', 'emergency'];

  final String feedingInstructions, leashRules, allergiesOrTriggers, emergencyContact;
  final Set<String> completedItems;

  Map<String, String> get items => {
    'feeding': feedingInstructions,
    'leash': leashRules,
    'allergies': allergiesOrTriggers,
    'emergency': emergencyContact,
  };
  bool get isComplete => completedItems.length == itemKeys.length;
  bool get isFilled => items.values.every((v) => v.trim().isNotEmpty);
}

class BabysitRequest {
  BabysitRequest({
    required this.id,
    required this.listingId,
    required this.sitterId,
    this.pitch = '',
    required this.createdAt,
    this.status = RequestStatus.pending,
  });
  final String id, listingId, sitterId, pitch;
  final DateTime createdAt;
  RequestStatus status;
}

class CareCheckIn {
  const CareCheckIn({
    required this.id,
    required this.listingId,
    required this.authorId,
    required this.text,
    required this.createdAt,
  });
  final String id, listingId, authorId, text;
  final DateTime createdAt;
}

/// A PawSit request: an owner needs a short-term sitter for one dog.
class BabysitListing {
  BabysitListing({
    required this.id,
    required this.ownerId,
    required this.dogId,
    required this.dogSnapshot,
    required this.title,
    required this.careType,
    required this.spotId,
    required this.startTime,
    required this.durationMinutes,
    this.notes = '',
    required this.checklist,
    List<BabysitRequest>? requests,
    List<CareCheckIn>? checkIns,
    List<ActivityMessage>? messages,
    this.cancelled = false,
    this.completed = false,
  }) : requests = requests ?? [],
       checkIns = checkIns ?? [],
       messages = messages ?? [];

  final String id, ownerId, dogId, title, spotId, notes;
  DogSnapshot dogSnapshot;
  final CareType careType;
  final DateTime startTime;
  final int durationMinutes;
  final CareChecklist checklist;
  final List<BabysitRequest> requests;
  final List<CareCheckIn> checkIns;
  final List<ActivityMessage> messages;
  bool cancelled, completed;

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));
  bool get isUpcoming => !cancelled && !completed && startTime.isAfter(DateTime.now());
  bool get isPast => completed || (!cancelled && endTime.isBefore(DateTime.now()));
  BabysitRequest? get confirmedRequest => requests.where((r) => r.status == RequestStatus.confirmed).firstOrNull;
  String? get confirmedSitterId => confirmedRequest?.sitterId;

  /// Open for sitter offers: upcoming and no sitter confirmed yet.
  bool get isOpen => isUpcoming && confirmedRequest == null;
  BabysitRequest? requestOf(String userId) => requests.where((r) => r.sitterId == userId).lastOrNull;
}
