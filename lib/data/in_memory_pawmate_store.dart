import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'pawmate_repository.dart';
import 'seed_data.dart';

/// In-memory [PawMateRepository] seeded with Aachen demo data.
class InMemoryPawMateStore extends ChangeNotifier implements PawMateRepository {
  InMemoryPawMateStore({PawMateSeed? seed}) {
    final s = seed ?? buildSeedData();
    _users.addAll(s.users);
    _dogs.addAll(s.dogs);
    _walks.addAll(s.walks);
    _events.addAll(s.events);
    _babysits.addAll(s.babysits);
    _memories.addAll(s.memories);
  }

  DemoIdentity _identity = DemoIdentity.maya;
  final _users = <UserProfile>[];
  final _dogs = <DogProfile>[];
  final _walks = <WalkActivity>[];
  final _events = <DogEvent>[];
  final _babysits = <BabysitListing>[];
  final _memories = <PawMemory>[];
  final _notices = <CancellationNotice>[];
  int _seq = 0;

  String _id(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_seq++}';
  Never _fail(String message) => throw PawMateException(message);
  String get _me => _identity.userId;
  String _name(String userId) => userById(userId)?.displayName ?? 'Someone';
  int _bySoonest(DateTime a, DateTime b) => a.compareTo(b);

  void _notice(String to, MemoryTargetKind kind, String id, String title, String reason) {
    _notices.add(CancellationNotice(
      id: _id('notice'),
      recipientId: to,
      kind: kind,
      activityId: id,
      title: title,
      reason: reason,
      createdAt: DateTime.now(),
    ));
  }

  String _walkTitle(WalkActivity w) => '${w.hostDogSnapshot.name} · ${spotById(w.spotId).shortName}';

  // ── Identity & profile ────────────────────────────────────────────────
  @override
  DemoIdentity get activeIdentity => _identity;
  @override
  String get activeUserId => _me;
  @override
  UserProfile get activeUser => userById(_me)!;
  @override
  List<UserProfile> get users => List.unmodifiable(_users);
  @override
  UserProfile? userById(String id) => _users.where((u) => u.id == id).firstOrNull;

  @override
  void switchDemoIdentity(DemoIdentity identity) {
    if (identity == _identity) return;
    _identity = identity;
    notifyListeners();
  }

  @override
  void updateProfile(UserProfile profile) {
    if (profile.id != _me) _fail('You can only edit your own profile.');
    final errors = profile.validate();
    if (errors.isNotEmpty) _fail(errors.values.first);
    _users[_users.indexWhere((u) => u.id == _me)] = profile.copy();
    notifyListeners();
  }

  @override
  void updateSitterProfile({bool? isSitterAvailable, String? sitterBio, List<String>? sitterSlots}) {
    final u = activeUser;
    if (isSitterAvailable != null) u.isSitterAvailable = isSitterAvailable;
    if (sitterBio != null) u.sitterBio = sitterBio;
    if (sitterSlots != null) u.sitterSlots = [...sitterSlots];
    notifyListeners();
  }

  // ── Dogs ──────────────────────────────────────────────────────────────
  @override
  List<DogProfile> dogsOf(String userId) => _dogs.where((d) => d.ownerId == userId && !d.isRemoved).toList();
  @override
  List<DogProfile> get activeUserDogs => dogsOf(_me);
  @override
  bool get activeUserHasDog => activeUserDogs.isNotEmpty;
  @override
  DogProfile? dogById(String id) => _dogs.where((d) => d.id == id).firstOrNull;

  DogProfile _myDog(String? dogId) {
    final d = dogId == null ? null : dogById(dogId);
    if (d == null || d.isRemoved || d.ownerId != _me) _fail('Choose one of your own dogs.');
    return d;
  }

  void _checkDraft(DogProfileDraft draft) {
    final errors = draft.validate();
    if (errors.isNotEmpty) _fail(errors.values.first);
  }

  void _apply(DogProfile d, DogProfileDraft draft) {
    d
      ..name = draft.name.trim()
      ..breed = draft.breed.trim()
      ..ageYears = draft.ageYears
      ..gender = draft.gender
      ..size = draft.size
      ..energy = draft.energy
      ..personalityTraits = [...draft.personalityTraits]
      ..socialPreferences = [...draft.socialPreferences]
      ..favoriteActivities = [...draft.favoriteActivities]
      ..photoKey = draft.photoKey
      ..description = draft.description.trim();
  }

  @override
  DogProfile addDog(DogProfileDraft draft) {
    _checkDraft(draft);
    final dog = DogProfile(id: _id('dog'), ownerId: _me, name: draft.name.trim());
    _apply(dog, draft);
    _dogs.add(dog);
    notifyListeners();
    return dog;
  }

  @override
  void updateDog(String dogId, DogProfileDraft draft) {
    final dog = _myDog(dogId);
    _checkDraft(draft);
    _apply(dog, draft);
    final snap = dog.snapshot();
    for (final w in _walks.where((w) => w.hostDogId == dogId && w.isUpcoming)) {
      w.hostDogSnapshot = snap;
    }
    for (final e in _events.where((e) => e.hostDogId == dogId && e.isUpcoming)) {
      e.hostDogSnapshot = snap;
    }
    for (final b in _babysits.where((b) => b.dogId == dogId && b.isUpcoming)) {
      b.dogSnapshot = snap;
    }
    notifyListeners();
  }

  @override
  void removeDog(String dogId) {
    final dog = _myDog(dogId);
    final reason = '${dog.name} is no longer available, so ${_name(_me)} cancelled this.';
    for (final w in _walks.where((w) => w.hostDogId == dogId && w.isUpcoming)) {
      w.cancelled = true;
      for (final r in w.requests.where((r) => r.status.isActive)) {
        _notice(r.guestId, MemoryTargetKind.walk, w.id, _walkTitle(w), reason);
      }
    }
    for (final e in _events.where((e) => e.hostDogId == dogId && e.isUpcoming)) {
      e.cancelled = true;
      for (final r in e.rsvps) {
        _notice(r.userId, MemoryTargetKind.event, e.id, e.title, reason);
      }
    }
    for (final b in _babysits.where((b) => b.dogId == dogId && b.isUpcoming)) {
      b.cancelled = true;
      for (final r in b.requests.where((r) => r.status.isActive)) {
        _notice(r.sitterId, MemoryTargetKind.babysit, b.id, b.title, reason);
      }
    }
    dog.isRemoved = true;
    notifyListeners();
  }

  // ── Walks ─────────────────────────────────────────────────────────────
  @override
  List<WalkActivity> get discoverWalks =>
      _walks.where((w) => w.isOpen && w.hostId != _me).toList()..sort((a, b) => _bySoonest(a.startTime, b.startTime));
  @override
  List<WalkActivity> walksHostedBy(String userId) =>
      _walks.where((w) => w.hostId == userId && w.isUpcoming).toList()
        ..sort((a, b) => _bySoonest(a.startTime, b.startTime));
  @override
  WalkActivity? walkById(String id) => _walks.where((w) => w.id == id).firstOrNull;

  WalkActivity _walk(String id) => walkById(id) ?? _fail('This walk no longer exists.');

  @override
  String? walkIneligibilityReason(String walkId) {
    final w = walkById(walkId);
    if (w == null) return 'This walk no longer exists.';
    if (w.hostId == _me) return 'This is your own walk.';
    if (!w.isUpcoming) return 'This walk is no longer available.';
    if (w.requestOf(_me)?.status.isActive ?? false) return 'You already requested this walk.';
    if (!w.isOpen) return 'Someone else already joined this walk.';
    if (w.type == InvitationType.dogPlaydate && !activeUserHasDog) {
      return 'Dog playdates need a dog of your own. Try a shared walk instead.';
    }
    return null;
  }

  @override
  WalkActivity publishWalk({
    required String spotId,
    required DateTime startTime,
    required int durationMinutes,
    required InvitationType type,
    required FeelingVibe vibe,
    String note = '',
    String? dogId,
  }) {
    final dog = _myDog(dogId ?? activeUserDogs.firstOrNull?.id);
    spotById(spotId);
    if (!startTime.isAfter(DateTime.now())) _fail('Pick a time in the future.');
    if (durationMinutes < 10 || durationMinutes > 180) _fail('Walks last between 10 and 180 minutes.');
    if (note.length > WalkActivity.maxNote) _fail('Keep the note to ${WalkActivity.maxNote} characters.');
    final w = WalkActivity(
      id: _id('walk'),
      hostId: _me,
      hostDogId: dog.id,
      hostDogSnapshot: dog.snapshot(),
      spotId: spotId,
      startTime: startTime,
      durationMinutes: durationMinutes,
      type: type,
      vibe: vibe,
      note: note.trim(),
    );
    _walks.add(w);
    notifyListeners();
    return w;
  }

  @override
  WalkRequest requestWalk(String walkId, {String? dogId, String message = ''}) {
    final w = _walk(walkId);
    final why = walkIneligibilityReason(walkId);
    if (why != null) _fail(why);
    DogSnapshot? snap;
    if (dogId != null || w.type == InvitationType.dogPlaydate) {
      snap = _myDog(dogId ?? activeUserDogs.first.id).snapshot();
    }
    final r = WalkRequest(
      id: _id('req'),
      walkId: walkId,
      guestId: _me,
      guestDogSnapshot: snap,
      createdAt: DateTime.now(),
      message: message.trim(),
    );
    w.requests.add(r);
    notifyListeners();
    return r;
  }

  @override
  void withdrawWalkRequest(String requestId) {
    final w = _walks.where((w) => w.requests.any((r) => r.id == requestId)).firstOrNull;
    final r = w?.requests.firstWhere((r) => r.id == requestId);
    if (w == null || r == null || r.guestId != _me) _fail('Request not found.');
    if (!r.status.isActive) _fail('This request is already closed.');
    if (r.status == RequestStatus.confirmed) {
      _notice(w.hostId, MemoryTargetKind.walk, w.id, _walkTitle(w), '${_name(_me)} can no longer join.');
    }
    r.status = RequestStatus.withdrawn;
    notifyListeners();
  }

  @override
  void leaveWalk(String walkId) {
    final r = _walk(walkId).requestOf(_me);
    if (r == null || r.status != RequestStatus.confirmed) _fail('You are not confirmed on this walk.');
    withdrawWalkRequest(r.id);
  }

  @override
  void cancelWalk(String walkId) {
    final w = _walk(walkId);
    if (w.hostId != _me) _fail('Only the host can cancel this walk.');
    if (!w.isUpcoming) _fail('This walk can no longer be cancelled.');
    w.cancelled = true;
    for (final r in w.requests.where((r) => r.status.isActive)) {
      _notice(r.guestId, MemoryTargetKind.walk, w.id, _walkTitle(w), '${_name(_me)} cancelled this walk.');
    }
    notifyListeners();
  }

  // ── Events ────────────────────────────────────────────────────────────
  @override
  List<DogEvent> get upcomingEvents =>
      _events.where((e) => e.isUpcoming).toList()..sort((a, b) => _bySoonest(a.startTime, b.startTime));
  @override
  List<DogEvent> eventsHostedBy(String userId) => upcomingEvents.where((e) => e.hostId == userId).toList();
  @override
  DogEvent? eventById(String id) => _events.where((e) => e.id == id).firstOrNull;
  DogEvent _event(String id) => eventById(id) ?? _fail('This event no longer exists.');

  @override
  String? eventIneligibilityReason(String eventId) {
    final e = eventById(eventId);
    if (e == null) return 'This event no longer exists.';
    if (e.hostId == _me) return 'You are hosting this event.';
    if (!e.isUpcoming) return 'This event is no longer available.';
    if (e.hasRsvp(_me)) return 'You are already going.';
    if (e.isFull) return 'This event is full.';
    if (!e.welcomesNoDogGuests && !activeUserHasDog) return 'This social is for dog owners.';
    return null;
  }

  @override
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
  }) {
    final dog = dogId == null ? null : _myDog(dogId);
    spotById(spotId);
    if (title.trim().isEmpty) _fail('Give your event a title.');
    if (!startTime.isAfter(DateTime.now())) _fail('Pick a time in the future.');
    if (maxAttendees < 2 || maxAttendees > 30) _fail('Events allow 2 to 30 attendees.');
    if (durationMinutes < 15) _fail('Events last at least 15 minutes.');
    final e = DogEvent(
      id: _id('event'),
      hostId: _me,
      hostDogId: dog?.id,
      hostDogSnapshot: dog?.snapshot(),
      title: title.trim(),
      category: category,
      spotId: spotId,
      startTime: startTime,
      durationMinutes: durationMinutes,
      maxAttendees: maxAttendees,
      welcomesNoDogGuests: welcomesNoDogGuests,
      description: description.trim(),
      highlights: [...highlights],
    );
    _events.add(e);
    notifyListeners();
    return e;
  }

  @override
  void rsvpEvent(String eventId, {String? dogId}) {
    final e = _event(eventId);
    final why = eventIneligibilityReason(eventId);
    if (why != null) _fail(why);
    final snap = dogId == null ? null : _myDog(dogId).snapshot();
    if (snap == null && !e.welcomesNoDogGuests) _fail('Bring one of your dogs to this social.');
    e.rsvps.add(EventRsvp(userId: _me, dogSnapshot: snap, rsvpAt: DateTime.now()));
    notifyListeners();
  }

  @override
  void leaveEvent(String eventId) {
    final e = _event(eventId);
    if (!e.hasRsvp(_me)) _fail('You are not going to this event.');
    e.rsvps.removeWhere((r) => r.userId == _me);
    notifyListeners();
  }

  @override
  void cancelEvent(String eventId) {
    final e = _event(eventId);
    if (e.hostId != _me) _fail('Only the host can cancel this event.');
    if (!e.isUpcoming) _fail('This event can no longer be cancelled.');
    e.cancelled = true;
    for (final r in e.rsvps) {
      _notice(r.userId, MemoryTargetKind.event, e.id, e.title, '${_name(_me)} cancelled this event.');
    }
    notifyListeners();
  }

  // ── Babysitting ───────────────────────────────────────────────────────
  @override
  List<BabysitListing> get openBabysits =>
      _babysits.where((b) => b.isOpen && b.ownerId != _me).toList()
        ..sort((a, b) => _bySoonest(a.startTime, b.startTime));
  @override
  List<BabysitListing> babysitsOwnedBy(String userId) =>
      _babysits.where((b) => b.ownerId == userId && b.isUpcoming).toList()
        ..sort((a, b) => _bySoonest(a.startTime, b.startTime));
  @override
  BabysitListing? babysitById(String id) => _babysits.where((b) => b.id == id).firstOrNull;
  BabysitListing _sit(String id) => babysitById(id) ?? _fail('This PawSit no longer exists.');
  @override
  List<UserProfile> get availableSitters => _users.where((u) => u.isSitterAvailable && u.id != _me).toList();

  @override
  BabysitListing publishBabysit({
    required String dogId,
    required String title,
    required CareType careType,
    required String spotId,
    required DateTime startTime,
    required int durationMinutes,
    required CareChecklist checklist,
    String notes = '',
  }) {
    final dog = _myDog(dogId);
    spotById(spotId);
    if (title.trim().isEmpty) _fail('Give your PawSit a title.');
    if (!startTime.isAfter(DateTime.now())) _fail('Pick a time in the future.');
    if (durationMinutes < 15 || durationMinutes > 480) _fail('PawSits last between 15 minutes and 8 hours.');
    if (!checklist.isFilled) _fail('Fill in every care & safety item.');
    final b = BabysitListing(
      id: _id('sit'),
      ownerId: _me,
      dogId: dog.id,
      dogSnapshot: dog.snapshot(),
      title: title.trim(),
      careType: careType,
      spotId: spotId,
      startTime: startTime,
      durationMinutes: durationMinutes,
      notes: notes.trim(),
      checklist: checklist,
    );
    _babysits.add(b);
    notifyListeners();
    return b;
  }

  @override
  BabysitRequest offerBabysit(String listingId, {String pitch = ''}) {
    final b = _sit(listingId);
    if (b.ownerId == _me) _fail('This is your own PawSit.');
    if (!b.isOpen) _fail('This PawSit already has a sitter.');
    if (b.requestOf(_me)?.status.isActive ?? false) _fail('You already offered to help.');
    final r = BabysitRequest(
      id: _id('sitreq'),
      listingId: listingId,
      sitterId: _me,
      pitch: pitch.trim(),
      createdAt: DateTime.now(),
    );
    b.requests.add(r);
    notifyListeners();
    return r;
  }

  @override
  void withdrawBabysitOffer(String requestId) {
    final b = _babysits.where((b) => b.requests.any((r) => r.id == requestId)).firstOrNull;
    final r = b?.requests.firstWhere((r) => r.id == requestId);
    if (b == null || r == null || r.sitterId != _me) _fail('Offer not found.');
    if (!r.status.isActive) _fail('This offer is already closed.');
    if (r.status == RequestStatus.confirmed) {
      _notice(b.ownerId, MemoryTargetKind.babysit, b.id, b.title, '${_name(_me)} can no longer sit.');
    }
    r.status = RequestStatus.withdrawn;
    notifyListeners();
  }

  @override
  void leaveBabysit(String listingId) {
    final r = _sit(listingId).requestOf(_me);
    if (r == null || r.status != RequestStatus.confirmed) _fail('You are not the sitter for this PawSit.');
    withdrawBabysitOffer(r.id);
  }

  @override
  void cancelBabysit(String listingId) {
    final b = _sit(listingId);
    if (b.ownerId != _me) _fail('Only the owner can cancel this PawSit.');
    if (!b.isUpcoming) _fail('This PawSit can no longer be cancelled.');
    b.cancelled = true;
    for (final r in b.requests.where((r) => r.status.isActive)) {
      _notice(r.sitterId, MemoryTargetKind.babysit, b.id, b.title, '${_name(_me)} cancelled this PawSit.');
    }
    notifyListeners();
  }

  void _checkCareParticipant(BabysitListing b) {
    if (b.ownerId != _me && b.confirmedSitterId != _me) _fail('Only the owner and the confirmed sitter can do this.');
  }

  @override
  void toggleCareChecklistItem(String listingId, String itemKey) {
    final b = _sit(listingId);
    _checkCareParticipant(b);
    if (!CareChecklist.itemKeys.contains(itemKey)) _fail('Unknown checklist item.');
    final done = b.checklist.completedItems;
    if (!done.remove(itemKey)) done.add(itemKey);
    notifyListeners();
  }

  @override
  CareCheckIn addCareCheckIn(String listingId, String text) {
    final b = _sit(listingId);
    _checkCareParticipant(b);
    if (text.trim().isEmpty) _fail('Write a short update.');
    final c = CareCheckIn(
      id: _id('checkin'),
      listingId: listingId,
      authorId: _me,
      text: text.trim(),
      createdAt: DateTime.now(),
    );
    b.checkIns.add(c);
    notifyListeners();
    return c;
  }

  // ── My Walks ──────────────────────────────────────────────────────────
  Iterable<PendingRequestItem> get _allRequests sync* {
    for (final w in _walks) {
      for (final r in w.requests) {
        yield PendingRequestItem(kind: ActivityRequestKind.walk, isIncoming: w.hostId == _me, walk: w, walkRequest: r);
      }
    }
    for (final b in _babysits) {
      for (final r in b.requests) {
        yield PendingRequestItem(
          kind: ActivityRequestKind.babysit,
          isIncoming: b.ownerId == _me,
          babysit: b,
          babysitRequest: r,
        );
      }
    }
  }

  bool _upcoming(PendingRequestItem i) => i.walk?.isUpcoming ?? i.babysit!.isUpcoming;

  @override
  PendingRequestItem? requestById(String requestId) => _allRequests.where((i) => i.requestId == requestId).firstOrNull;

  @override
  List<PendingRequestItem> get incomingRequests =>
      _allRequests.where((i) => i.isIncoming && i.status == RequestStatus.pending && _upcoming(i)).toList()
        ..sort((a, b) => _bySoonest(a.startTime, b.startTime));

  @override
  List<PendingRequestItem> get outgoingRequests =>
      _allRequests.where((i) => i.requesterId == _me && i.status.isActive && _upcoming(i)).toList()
        ..sort((a, b) => _bySoonest(a.startTime, b.startTime));

  @override
  int get pendingIncomingCount => incomingRequests.length;

  @override
  void reviewRequest(String requestId, {required bool accept}) {
    final item = requestById(requestId);
    if (item == null || !item.isIncoming) _fail('Request not found.');
    if (item.status != RequestStatus.pending) _fail('This request was already handled.');
    if (!_upcoming(item)) _fail('This activity is no longer upcoming.');
    final status = accept ? RequestStatus.confirmed : RequestStatus.declined;
    if (item.walkRequest != null) {
      item.walkRequest!.status = status;
    } else {
      item.babysitRequest!.status = status;
      if (accept) {
        for (final r in item.babysit!.requests.where((r) => r.status == RequestStatus.pending)) {
          r.status = RequestStatus.declined;
        }
      }
    }
    notifyListeners();
  }

  @override
  List<UpcomingItem> get upcomingForActiveUser {
    final out = <UpcomingItem>[];
    for (final w in _walks.where((w) => w.isUpcoming)) {
      final r = w.requestOf(_me);
      final isHost = w.hostId == _me;
      if (!isHost && (r == null || !r.status.isActive)) continue;
      out.add(UpcomingItem(
        kind: MemoryTargetKind.walk,
        title: _walkTitle(w),
        startTime: w.startTime,
        spotId: w.spotId,
        isHost: isHost,
        dogSnapshot: w.hostDogSnapshot,
        status: isHost ? (w.confirmedRequest != null ? RequestStatus.confirmed : RequestStatus.pending) : r!.status,
        walk: w,
      ));
    }
    for (final e in _events.where((e) => e.isUpcoming && (e.hostId == _me || e.hasRsvp(_me)))) {
      out.add(UpcomingItem(
        kind: MemoryTargetKind.event,
        title: e.title,
        startTime: e.startTime,
        spotId: e.spotId,
        isHost: e.hostId == _me,
        dogSnapshot: e.hostDogSnapshot,
        event: e,
      ));
    }
    for (final b in _babysits.where((b) => b.isUpcoming)) {
      final r = b.requestOf(_me);
      final isOwner = b.ownerId == _me;
      if (!isOwner && (r == null || !r.status.isActive)) continue;
      out.add(UpcomingItem(
        kind: MemoryTargetKind.babysit,
        title: b.title,
        startTime: b.startTime,
        spotId: b.spotId,
        isHost: isOwner,
        dogSnapshot: b.dogSnapshot,
        status: isOwner ? (b.confirmedRequest != null ? RequestStatus.confirmed : RequestStatus.pending) : r!.status,
        babysit: b,
      ));
    }
    return out..sort((a, b) => _bySoonest(a.startTime, b.startTime));
  }

  @override
  List<HistoryItem> get historyForActiveUser {
    final out = <HistoryItem>[];
    void add(MemoryTargetKind kind, String id, String title, DateTime date, String spotId, String ownerId,
        DogSnapshot? dog, bool past, bool cancelled, bool participated, bool wasInvolved) {
      if (past && participated) {
        out.add(_history(kind, id, title, date, spotId, ownerId, dog, completed: true));
      } else if (cancelled && wasInvolved) {
        out.add(_history(kind, id, title, date, spotId, ownerId, dog, completed: false, outcome: 'Cancelled'));
      }
    }

    for (final w in _walks) {
      add(MemoryTargetKind.walk, w.id, _walkTitle(w), w.startTime, w.spotId, w.hostId, w.hostDogSnapshot, w.isPast,
          w.cancelled, w.hostId == _me || w.confirmedGuestId == _me, w.hostId == _me || w.requestOf(_me) != null);
    }
    for (final e in _events) {
      final involved = e.hostId == _me || e.hasRsvp(_me);
      add(MemoryTargetKind.event, e.id, e.title, e.startTime, e.spotId, e.hostId, e.hostDogSnapshot, e.isPast,
          e.cancelled, involved, involved);
    }
    for (final b in _babysits) {
      add(MemoryTargetKind.babysit, b.id, b.title, b.startTime, b.spotId, b.ownerId, b.dogSnapshot, b.isPast,
          b.cancelled, b.ownerId == _me || b.confirmedSitterId == _me, b.ownerId == _me || b.requestOf(_me) != null);
    }
    return out..sort((a, b) => b.date.compareTo(a.date));
  }

  HistoryItem _history(MemoryTargetKind kind, String id, String title, DateTime date, String spotId, String ownerId,
          DogSnapshot? dog, {required bool completed, String? outcome}) =>
      HistoryItem(
        kind: kind,
        id: id,
        title: title,
        date: date,
        spotId: spotId,
        ownerId: ownerId,
        dogSnapshot: dog,
        completed: completed,
        outcome: outcome,
        memory: memoryFor(kind, id),
      );

  @override
  List<CancellationNotice> get noticesForActiveUser =>
      _notices.where((n) => n.recipientId == _me && !n.dismissed).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  void dismissNotice(String noticeId) {
    final n = _notices.where((n) => n.id == noticeId && n.recipientId == _me).firstOrNull;
    if (n == null) return;
    n.dismissed = true;
    notifyListeners();
  }

  // ── Memories ──────────────────────────────────────────────────────────
  @override
  List<PawMemory> get memoriesForActiveUser =>
      _memories.where((m) => m.ownerId == _me).toList()..sort((a, b) => b.activityDate.compareTo(a.activityDate));

  @override
  PawMemory? memoryFor(MemoryTargetKind kind, String targetId) =>
      _memories.where((m) => m.ownerId == _me && m.targetKind == kind && m.targetId == targetId).firstOrNull;

  @override
  PawMemory saveMemory({
    required MemoryTargetKind kind,
    required String targetId,
    required MemoryMood mood,
    String note = '',
  }) {
    if (note.length > PawMemory.maxNote) _fail('Keep your memory to ${PawMemory.maxNote} characters.');
    final h = historyForActiveUser.where((h) => h.kind == kind && h.id == targetId && h.completed).firstOrNull;
    if (h == null) _fail('You can only save memories of activities you completed.');
    final now = DateTime.now();
    final existing = h.memory;
    if (existing != null) {
      existing
        ..mood = mood
        ..note = note.trim()
        ..updatedAt = now;
      notifyListeners();
      return existing;
    }
    final m = PawMemory(
      id: _id('mem'),
      ownerId: _me,
      targetKind: kind,
      targetId: targetId,
      mood: mood,
      note: note.trim(),
      dogSnapshot: h.dogSnapshot,
      spotId: h.spotId,
      activityDate: h.date,
      createdAt: now,
      updatedAt: now,
    );
    _memories.add(m);
    notifyListeners();
    return m;
  }

  @override
  void deleteMemory(String memoryId) {
    final before = _memories.length;
    _memories.removeWhere((m) => m.id == memoryId && m.ownerId == _me);
    if (_memories.length == before) _fail('Memory not found.');
    notifyListeners();
  }

  @override
  List<PawDexEntry> pawDexForActiveUser() {
    final met = <String, List<(DogSnapshot, DateTime)>>{};
    void meet(DogSnapshot? d, DateTime at) {
      if (d == null || dogById(d.id)?.ownerId == _me) return;
      (met[d.id] ??= []).add((d, at));
    }

    for (final h in historyForActiveUser.where((h) => h.completed)) {
      meet(h.dogSnapshot, h.date);
      if (h.kind == MemoryTargetKind.walk) meet(walkById(h.id)?.confirmedRequest?.guestDogSnapshot, h.date);
      if (h.kind == MemoryTargetKind.event) {
        for (final r in eventById(h.id)!.rsvps) {
          meet(r.dogSnapshot, h.date);
        }
      }
    }
    return [
      for (final list in met.values)
        PawDexEntry(
          dog: list.first.$1,
          timesMet: list.length,
          lastMet: list.map((e) => e.$2).reduce((a, b) => a.isAfter(b) ? a : b),
        ),
    ]..sort((a, b) => b.timesMet != a.timesMet ? b.timesMet.compareTo(a.timesMet) : b.lastMet.compareTo(a.lastMet));
  }

  @override
  PawMemory? randomSunshineMemory([Random? random]) {
    final all = memoriesForActiveUser;
    if (all.isEmpty) return null;
    final sunny = all.where((m) => m.mood.index >= MemoryMood.happy.index).toList();
    final pool = sunny.isEmpty ? all : sunny;
    return pool[(random ?? Random()).nextInt(pool.length)];
  }

  // ── Meetup chat & icebreakers ─────────────────────────────────────────
  List<ActivityMessage> _messages(MemoryTargetKind kind, String id) => switch (kind) {
    MemoryTargetKind.walk => _walk(id).messages,
    MemoryTargetKind.event => _event(id).messages,
    MemoryTargetKind.babysit => _sit(id).messages,
  };

  bool _participates(MemoryTargetKind kind, String id) => switch (kind) {
    MemoryTargetKind.walk => _walk(id).hostId == _me || _walk(id).confirmedGuestId == _me,
    MemoryTargetKind.event => _event(id).hostId == _me || _event(id).hasRsvp(_me),
    MemoryTargetKind.babysit => _sit(id).ownerId == _me || _sit(id).confirmedSitterId == _me,
  };

  @override
  List<ActivityMessage> messagesFor(MemoryTargetKind kind, String activityId) =>
      List.unmodifiable(_messages(kind, activityId));

  @override
  ActivityMessage addActivityMessage(MemoryTargetKind kind, String activityId, String text,
      {bool isQuickStatus = false}) {
    if (!_participates(kind, activityId)) _fail('Only confirmed participants can chat here.');
    if (text.trim().isEmpty) _fail('Write a message first.');
    if (text.length > 200) _fail('Keep messages to 200 characters.');
    final m = ActivityMessage(
      id: _id('msg'),
      activityId: activityId,
      authorId: _me,
      text: text.trim(),
      sentAt: DateTime.now(),
      isQuickStatus: isQuickStatus,
    );
    _messages(kind, activityId).add(m);
    notifyListeners();
    return m;
  }

  @override
  List<String> icebreakersForWalk(String walkId) {
    final w = _walk(walkId);
    final dog = w.hostDogSnapshot;
    final spot = spotById(w.spotId);
    return [
      "What is ${dog.name}'s favourite part of ${spot.shortName}?",
      if (dog.personalityTraits.isNotEmpty) 'What makes ${dog.name} so ${dog.personalityTraits.first.toLowerCase()}?',
      'Any good study spots near ${spot.neighborhood}?',
      'How did you and ${dog.name} meet?',
    ];
  }

  @override
  List<String> icebreakersForEvent(String eventId) {
    final e = _event(eventId);
    return [
      'Is this your first ${e.category.label.toLowerCase()}?',
      'Which dog here would you adopt in a heartbeat?',
      'What is your favourite walk in ${spotById(e.spotId).neighborhood}?',
    ];
  }

  @override
  List<String> icebreakersForBabysit(String listingId) {
    final dog = _sit(listingId).dogSnapshot.name;
    return [
      'What does $dog love most on a walk?',
      'Any word or signal that calms $dog down?',
      'Where should I send photo updates?',
    ];
  }

  // ── Optimism features ─────────────────────────────────────────────────
  @override
  List<QuickMatchRecommendation> recommendForStudyBreak({int maxMinutes = 30, FeelingVibe? vibe}) {
    final now = DateTime.now();
    double soonBonus(DateTime t) => max(0, 1 - t.difference(now).inHours / 96);
    final out = <QuickMatchRecommendation>[];
    for (final w in discoverWalks.where((w) => w.durationMinutes <= maxMinutes)) {
      if (walkIneligibilityReason(w.id) != null) continue;
      final spot = spotById(w.spotId);
      final vibeMatch = vibe != null && w.vibe == vibe;
      out.add(QuickMatchRecommendation(
        kind: MemoryTargetKind.walk,
        id: w.id,
        title: 'Walk with ${w.hostDogSnapshot.name}',
        reason: vibeMatch
            ? '${w.vibe.emoji} Matches your "${w.vibe.label}" mood · ${spot.campusWalkMinutes} min from campus'
            : '${w.durationMinutes} min at ${spot.shortName} · ${spot.campusWalkMinutes} min from campus',
        score: (vibeMatch ? 2 : 0) + soonBonus(w.startTime) + (30 - spot.campusWalkMinutes) / 30,
        totalMinutes: w.durationMinutes + spot.campusWalkMinutes,
        spotId: w.spotId,
        startTime: w.startTime,
      ));
    }
    for (final e in upcomingEvents.where((e) => e.durationMinutes <= maxMinutes)) {
      if (eventIneligibilityReason(e.id) != null) continue;
      final spot = spotById(e.spotId);
      out.add(QuickMatchRecommendation(
        kind: MemoryTargetKind.event,
        id: e.id,
        title: e.title,
        reason: '${e.category.emoji} ${e.spotsLeft} spots left · ${spot.campusWalkMinutes} min from campus',
        score: soonBonus(e.startTime) + (30 - spot.campusWalkMinutes) / 30,
        totalMinutes: e.durationMinutes + spot.campusWalkMinutes,
        spotId: e.spotId,
        startTime: e.startTime,
      ));
    }
    return out..sort((a, b) => b.score.compareTo(a.score));
  }

  @override
  AachenForecast todayAachenForecast() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const options = [
      (14, 'Sunny spells', '🌤️', 'Great day for a Westpark loop!', '15:00 – 17:00'),
      (11, 'Light drizzle', '🌦️', 'Short dry window — perfect for a quick study break.', '12:30 – 13:30'),
      (17, 'Clear skies', '☀️', 'Golden hour on the Lousberg looks amazing today.', '17:00 – 19:00'),
      (9, 'Cloudy & calm', '☁️', 'Cosy weather for a quiet Kurpark stroll.', '11:00 – 13:00'),
    ];
    // ponytail: demo forecast rotates by day-of-year; swap for a weather API when there is a backend.
    final o = options[today.difference(DateTime(now.year)).inDays % options.length];
    return AachenForecast(
      date: today,
      temperatureC: o.$1,
      condition: o.$2,
      emoji: o.$3,
      headline: o.$4,
      bestWindow: o.$5,
    );
  }
}
