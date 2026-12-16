import 'package:flutter_test/flutter_test.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/data/pawmate_repository.dart';
import 'package:pawmate/data/seed_data.dart';
import 'package:pawmate/models/models.dart';

final _throws = throwsA(isA<PawMateException>());
DateTime _inDays(int d, [int h = 10]) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day + d, h);
}

CareChecklist _checklist() => CareChecklist(
  feedingInstructions: 'Kibble at 18:00',
  leashRules: 'Always on leash',
  allergiesOrTriggers: 'None',
  emergencyContact: 'Owner · demo',
);

void main() {
  late InMemoryPawMateStore s;
  setUp(() => s = InMemoryPawMateStore());
  void as(DemoIdentity id) => s.switchDemoIdentity(id);

  group('seed', () {
    test('Maya sees walk_1 open; Lea has one incoming request', () {
      expect(s.activeUserId, 'user_maya');
      expect(s.discoverWalks.map((w) => w.id), contains('walk_1'));
      expect(s.walkIneligibilityReason('walk_1'), isNull);
      as(DemoIdentity.lea);
      expect(s.pendingIncomingCount, 1);
      expect(s.incomingRequests.single.requestId, 'req_walk5_clara');
    });

    test('Maya history: past_2 has no memory yet, past_1 has one', () {
      final h = {for (final i in s.historyForActiveUser) i.id: i};
      expect(h['walk_past_1']!.memory?.note, contains('stick'));
      expect(h['walk_past_2']!.canAddMemory, isTrue);
    });
  });

  group('walks', () {
    test('publish → request → accept → leave → reopen → cancel', () {
      as(DemoIdentity.lea);
      final w = s.publishWalk(
        spotId: 'westpark_main',
        startTime: _inDays(3),
        durationMinutes: 25,
        type: InvitationType.sharedWalk,
        vibe: FeelingVibe.freshAir,
      );
      expect(() => s.requestWalk(w.id), _throws, reason: 'own walk');

      as(DemoIdentity.maya);
      final r = s.requestWalk(w.id, message: 'Hi!');
      expect(s.walkById(w.id)!.isOpen, isFalse);
      expect(() => s.requestWalk(w.id), _throws, reason: 'duplicate');
      as(DemoIdentity.jonas);
      expect(s.walkIneligibilityReason(w.id), isNotNull);

      as(DemoIdentity.lea);
      s.reviewRequest(r.id, accept: true);
      expect(s.walkById(w.id)!.confirmedGuestId, 'user_maya');

      as(DemoIdentity.maya);
      expect(s.upcomingForActiveUser.any((u) => u.id == w.id && u.status == RequestStatus.confirmed), isTrue);
      s.leaveWalk(w.id);
      expect(s.walkById(w.id)!.isOpen, isTrue);
      as(DemoIdentity.lea);
      expect(s.noticesForActiveUser, isNotEmpty);

      as(DemoIdentity.jonas);
      s.requestWalk(w.id);
      as(DemoIdentity.lea);
      s.cancelWalk(w.id);
      as(DemoIdentity.jonas);
      expect(s.noticesForActiveUser.single.activityId, w.id);
      expect(s.historyForActiveUser.any((h) => h.id == w.id && !h.completed), isTrue);
    });

    test('decline and withdraw pending request', () {
      final r = s.requestWalk('walk_1');
      s.withdrawWalkRequest(r.id);
      expect(s.walkById('walk_1')!.isOpen, isTrue);
      final r2 = s.requestWalk('walk_1');
      as(DemoIdentity.lea);
      s.reviewRequest(r2.id, accept: false);
      expect(s.walkById('walk_1')!.isOpen, isTrue);
      expect(() => s.reviewRequest(r2.id, accept: true), _throws);
    });

    test('validation: Maya has no dog to host, past time rejected', () {
      Object publish(int days) => s.publishWalk(
        spotId: 'westpark_main',
        startTime: _inDays(days),
        durationMinutes: 20,
        type: InvitationType.sharedWalk,
        vibe: FeelingVibe.freshAir,
      );
      expect(() => publish(2), _throws);
      as(DemoIdentity.lea);
      expect(() => publish(-1), _throws);
    });

    test('playdate needs a dog', () {
      expect(s.walkIneligibilityReason('walk_2'), contains('dog'));
      expect(() => s.requestWalk('walk_2'), _throws);
      as(DemoIdentity.lea);
      expect(s.requestWalk('walk_2').guestDogSnapshot?.name, 'Milo');
    });
  });

  group('events', () {
    test('create, RSVP, capacity, leave, cancel', () {
      as(DemoIdentity.jonas);
      final e = s.publishEvent(
        title: 'Tiny meetup',
        category: EventCategory.parkPicnic,
        spotId: 'kurpark_main',
        startTime: _inDays(4),
        durationMinutes: 30,
        maxAttendees: 2,
        welcomesNoDogGuests: true,
        dogId: 'dog_nala',
      );
      expect(() => s.rsvpEvent(e.id), _throws, reason: 'host');
      as(DemoIdentity.maya);
      s.rsvpEvent(e.id);
      expect(() => s.rsvpEvent(e.id), _throws, reason: 'twice');
      as(DemoIdentity.lea);
      s.rsvpEvent(e.id, dogId: 'dog_milo');
      expect(s.eventById(e.id)!.isFull, isTrue);
      s.leaveEvent(e.id);
      expect(s.eventById(e.id)!.spotsLeft, 1);
      as(DemoIdentity.jonas);
      s.cancelEvent(e.id);
      as(DemoIdentity.maya);
      expect(s.noticesForActiveUser.single.kind, MemoryTargetKind.event);
    });

    test('full event rejects new RSVP', () {
      final seed = buildSeedData();
      final e1 = seed.events.firstWhere((e) => e.id == 'event_1');
      e1.rsvps.addAll([for (var i = 0; i < 5; i++) EventRsvp(userId: 'npc_$i', rsvpAt: DateTime.now())]);
      final full = InMemoryPawMateStore(seed: seed);
      expect(full.eventIneligibilityReason('event_1'), 'This event is full.');
      expect(() => full.rsvpEvent('event_1'), _throws);
    });

    test('dog-owners-only social rejects Maya', () {
      expect(s.eventIneligibilityReason('event_3'), isNotNull);
      expect(() => s.rsvpEvent('event_3'), _throws);
      expect(s.eventIneligibilityReason('event_1'), isNull);
    });
  });

  group('babysitting', () {
    test('publish, offer, accept, checklist, check-in', () {
      as(DemoIdentity.jonas);
      final b = s.publishBabysit(
        dogId: 'dog_nala',
        title: 'Evening sit',
        careType: CareType.eveningCare,
        spotId: 'frankenberger',
        startTime: _inDays(4, 19),
        durationMinutes: 90,
        checklist: _checklist(),
      );
      expect(
        () => s.publishBabysit(
          dogId: 'dog_nala',
          title: 'x',
          careType: CareType.homeSit,
          spotId: 'frankenberger',
          startTime: _inDays(4),
          durationMinutes: 60,
          checklist: CareChecklist(feedingInstructions: '', leashRules: '', allergiesOrTriggers: '', emergencyContact: ''),
        ),
        _throws,
      );

      as(DemoIdentity.maya);
      final offer = s.offerBabysit(b.id, pitch: 'Happy to help');
      expect(() => s.toggleCareChecklistItem(b.id, 'feeding'), _throws, reason: 'not confirmed yet');
      as(DemoIdentity.lea);
      final other = s.offerBabysit(b.id);

      as(DemoIdentity.jonas);
      expect(s.pendingIncomingCount, 2);
      s.reviewRequest(offer.id, accept: true);
      expect(s.babysitById(b.id)!.confirmedSitterId, 'user_maya');
      expect(s.requestById(other.id)!.status, RequestStatus.declined);

      as(DemoIdentity.maya);
      s.toggleCareChecklistItem(b.id, 'feeding');
      expect(s.babysitById(b.id)!.checklist.completedItems, {'feeding'});
      s.toggleCareChecklistItem(b.id, 'feeding');
      expect(s.babysitById(b.id)!.checklist.completedItems, isEmpty);
      s.addCareCheckIn(b.id, 'Nala is napping 💤');
      expect(s.babysitById(b.id)!.checkIns.single.authorId, 'user_maya');
      as(DemoIdentity.lea);
      expect(() => s.addCareCheckIn(b.id, 'hi'), _throws);
    });
  });

  group('removeDog', () {
    test('cancels only upcoming dog-dependent items, keeps history, new dog does not revive', () {
      s.offerBabysit('sit_1');
      s.requestWalk('walk_1');
      as(DemoIdentity.lea);
      s.removeDog('dog_milo');

      for (final id in ['walk_1', 'walk_5']) {
        expect(s.walkById(id)!.cancelled, isTrue);
      }
      expect(s.eventById('event_3')!.cancelled, isTrue);
      expect(s.babysitById('sit_1')!.cancelled, isTrue);
      expect(s.babysitById('sit_3')!.cancelled, isTrue);
      expect(s.walkById('walk_past_1')!.cancelled, isFalse);
      expect(s.walkById('walk_past_1')!.hostDogSnapshot.name, 'Milo');
      expect(s.eventById('event_1')!.cancelled, isFalse, reason: "Clara's event is not Milo-dependent");
      expect(s.activeUserHasDog, isFalse);
      expect(s.dogById('dog_milo')!.isRemoved, isTrue);

      s.addDog(DogProfileDraft(name: 'Pepper', breed: 'Poodle', photoKey: 'poodle'));
      expect(s.walkById('walk_1')!.cancelled, isTrue);
      expect(s.walksHostedBy('user_lea'), isEmpty);

      as(DemoIdentity.maya);
      expect(s.noticesForActiveUser.length, 3, reason: 'walk_1, sit_1, sit_3');
      expect(s.memoriesForActiveUser.single.dogSnapshot!.name, 'Milo');
      expect(s.discoverWalks.any((w) => w.hostDogId == 'dog_milo'), isFalse);
    });
  });

  group('memories & extras', () {
    test('save, update, delete memory; only for completed activities', () {
      final m =
          s.saveMemory(kind: MemoryTargetKind.walk, targetId: 'walk_past_2', mood: MemoryMood.amazing, note: 'Corgi!');
      expect(m.dogSnapshot!.name, 'Barnaby');
      final again = s.saveMemory(kind: MemoryTargetKind.walk, targetId: 'walk_past_2', mood: MemoryMood.okay);
      expect(again.id, m.id);
      expect(s.memoriesForActiveUser.length, 2);
      expect(() => s.saveMemory(kind: MemoryTargetKind.walk, targetId: 'walk_1', mood: MemoryMood.happy), _throws);
      s.deleteMemory(m.id);
      expect(s.memoryFor(MemoryTargetKind.walk, 'walk_past_2'), isNull);
      expect(s.randomSunshineMemory()!.mood, MemoryMood.happy);
    });

    test('PawDex counts dogs met on completed activities', () {
      final dex = {for (final e in s.pawDexForActiveUser()) e.dog.name: e};
      expect(dex['Milo']!.timesMet, 2, reason: 'walk_past_1 + event_past_1 RSVP');
      expect(dex['Milo']!.tier, PawDexTier.walkingBuddy);
      expect(dex.keys, containsAll(['Barnaby', 'Nala']));
    });

    test('recommendForStudyBreak respects duration and vibe', () {
      final recs = s.recommendForStudyBreak(maxMinutes: 30, vibe: FeelingVibe.quietCompany);
      expect(recs.first.id, 'walk_1');
      expect(recs.map((r) => r.id), isNot(contains('walk_2')));
      expect(recs.map((r) => r.id), isNot(contains('walk_3')));
    });

    test('addActivityMessage only for participants', () {
      s.addActivityMessage(MemoryTargetKind.babysit, 'sit_3', 'On my way 🐾', isQuickStatus: true);
      expect(s.messagesFor(MemoryTargetKind.babysit, 'sit_3').single.isQuickStatus, isTrue);
      expect(() => s.addActivityMessage(MemoryTargetKind.walk, 'walk_2', 'hi'), _throws);
      expect(() => s.addActivityMessage(MemoryTargetKind.babysit, 'sit_3', '  '), _throws);
      expect(s.icebreakersForWalk('walk_1').first, contains('Milo'));
      expect(s.todayAachenForecast().headline, isNotEmpty);
    });
  });
}
