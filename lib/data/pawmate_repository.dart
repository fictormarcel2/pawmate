import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Thrown by repository mutations when a rule is violated. [message] is
/// user-facing and safe to show in a SnackBar.
class PawMateException implements Exception {
  const PawMateException(this.message);
  final String message;
  @override
  String toString() => 'PawMateException: $message';
}

/// Quick-tap meetup status chips for the mini-chat.
const kQuickMeetupStatuses = [
  'At main entrance!',
  'Brought water bowl!',
  'Running 5 min late',
  'On my way 🐾',
];

/// The app's single data boundary (FH Aachen Lab 5 Task 5). Every read is
/// derived from current state, every mutation is atomic and notifies
/// listeners once. Mutations act as the active demo identity and throw
/// [PawMateException] on invalid input or a forbidden transition.
abstract interface class PawMateRepository implements Listenable {
  // ── Identity & profile ────────────────────────────────────────────────
  DemoIdentity get activeIdentity;
  String get activeUserId;
  UserProfile get activeUser;

  /// All profiles, including non-switchable community members (Clara, …).
  List<UserProfile> get users;
  UserProfile? userById(String id);

  /// Switches the demo context (Maya, Lea, Jonas only).
  void switchDemoIdentity(DemoIdentity identity);

  /// Replaces the active user's profile with [profile] (must be theirs and valid).
  void updateProfile(UserProfile profile);
  void updateSitterProfile({bool? isSitterAvailable, String? sitterBio, List<String>? sitterSlots});

  // ── Dogs ──────────────────────────────────────────────────────────────
  /// Active (not removed) dogs of [userId].
  List<DogProfile> dogsOf(String userId);
  List<DogProfile> get activeUserDogs;
  bool get activeUserHasDog;

  /// Any dog, including removed ones.
  DogProfile? dogById(String id);
  DogProfile addDog(DogProfileDraft draft);

  /// Updates the live dog and future activities; never historical snapshots.
  void updateDog(String dogId, DogProfileDraft draft);

  /// Removes the dog and atomically cancels only its upcoming walks,
  /// dog-dependent hosted events and babysits, notifying affected people.
  /// Completed records and memories keep their snapshots.
  void removeDog(String dogId);

  // ── Walks ─────────────────────────────────────────────────────────────
  /// Open upcoming walks hosted by others, soonest first.
  List<WalkActivity> get discoverWalks;

  /// Upcoming, non-cancelled walks hosted by [userId].
  List<WalkActivity> walksHostedBy(String userId);
  WalkActivity? walkById(String id);

  /// Null when the active user may request [walkId], otherwise why not.
  String? walkIneligibilityReason(String walkId);
  WalkActivity publishWalk({
    required String spotId,
    required DateTime startTime,
    required int durationMinutes,
    required InvitationType type,
    required FeelingVibe vibe,
    String note = '',
    String? dogId,
  });
  WalkRequest requestWalk(String walkId, {String? dogId, String message = ''});
  void withdrawWalkRequest(String requestId);

  /// Confirmed guest leaves; the host is notified and the walk reopens.
  void leaveWalk(String walkId);

  /// Host cancels; active guests are notified.
  void cancelWalk(String walkId);

  // ── Events ────────────────────────────────────────────────────────────
  /// Upcoming, non-cancelled events, soonest first.
  List<DogEvent> get upcomingEvents;
  List<DogEvent> eventsHostedBy(String userId);
  DogEvent? eventById(String id);
  String? eventIneligibilityReason(String eventId);
  DogEvent publishEvent({
    required String title,
    required EventCategory category,
    required String spotId,
    required DateTime startTime,
    required int durationMinutes,
    required int maxAttendees,
    required bool welcomesNoDogGuests,
    String description = '',
    List<String> highlights = const [],
    String? dogId,
  });
  void rsvpEvent(String eventId, {String? dogId});
  void leaveEvent(String eventId);
  void cancelEvent(String eventId);

  // ── Babysitting (PawSit) ──────────────────────────────────────────────
  /// Open upcoming listings by others, soonest first.
  List<BabysitListing> get openBabysits;
  List<BabysitListing> babysitsOwnedBy(String userId);
  BabysitListing? babysitById(String id);

  /// Users advertising a Trusted Student PawSitter card.
  List<UserProfile> get availableSitters;
  BabysitListing publishBabysit({
    required String dogId,
    required String title,
    required CareType careType,
    required String spotId,
    required DateTime startTime,
    required int durationMinutes,
    required CareChecklist checklist,
    String notes = '',
  });
  BabysitRequest offerBabysit(String listingId, {String pitch = ''});
  void withdrawBabysitOffer(String requestId);
  void leaveBabysit(String listingId);
  void cancelBabysit(String listingId);

  /// Owner or confirmed sitter ticks a [CareChecklist.itemKeys] entry.
  void toggleCareChecklistItem(String listingId, String itemKey);
  CareCheckIn addCareCheckIn(String listingId, String text);

  // ── My Walks ──────────────────────────────────────────────────────────
  PendingRequestItem? requestById(String requestId);

  /// Pending requests on the active user's activities.
  List<PendingRequestItem> get incomingRequests;

  /// The active user's own requests/offers on upcoming activities.
  List<PendingRequestItem> get outgoingRequests;

  /// Badge count for the My Walks tab.
  int get pendingIncomingCount;

  /// Owner accepts/declines a pending walk request or sitter offer.
  void reviewRequest(String requestId, {required bool accept});
  List<UpcomingItem> get upcomingForActiveUser;
  List<HistoryItem> get historyForActiveUser;
  List<CancellationNotice> get noticesForActiveUser;
  void dismissNotice(String noticeId);

  // ── Memories ──────────────────────────────────────────────────────────
  List<PawMemory> get memoriesForActiveUser;
  PawMemory? memoryFor(MemoryTargetKind kind, String targetId);

  /// Creates or updates the active user's memory of a completed activity.
  PawMemory saveMemory({
    required MemoryTargetKind kind,
    required String targetId,
    required MemoryMood mood,
    String note = '',
  });
  void deleteMemory(String memoryId);
  List<PawDexEntry> pawDexForActiveUser();

  /// A happy/amazing memory when there is one, else any; null when none.
  PawMemory? randomSunshineMemory([Random? random]);

  // ── Meetup chat & icebreakers ─────────────────────────────────────────
  List<ActivityMessage> messagesFor(MemoryTargetKind kind, String activityId);
  ActivityMessage addActivityMessage(
    MemoryTargetKind kind,
    String activityId,
    String text, {
    bool isQuickStatus = false,
  });
  List<String> icebreakersForWalk(String walkId);
  List<String> icebreakersForEvent(String eventId);
  List<String> icebreakersForBabysit(String listingId);

  // ── Optimism features ─────────────────────────────────────────────────
  /// Best-fit open activities lasting at most [maxMinutes], best first.
  List<QuickMatchRecommendation> recommendForStudyBreak({int maxMinutes = 30, FeelingVibe? vibe});
  AachenForecast todayAachenForecast();
}
