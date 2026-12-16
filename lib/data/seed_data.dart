import '../models/models.dart';

/// Everything the in-memory store starts with.
class PawMateSeed {
  PawMateSeed({
    required this.users,
    required this.dogs,
    required this.walks,
    required this.events,
    required this.babysits,
    required this.memories,
  });
  final List<UserProfile> users;
  final List<DogProfile> dogs;
  final List<WalkActivity> walks;
  final List<DogEvent> events;
  final List<BabysitListing> babysits;
  final List<PawMemory> memories;
}

/// Aachen demo data with dates relative to [now] (default: `DateTime.now()`).
PawMateSeed buildSeedData([DateTime? now]) {
  now ??= DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime at(int days, int h, [int m = 0]) => DateTime(today.year, today.month, today.day + days, h, m);

  final users = [
    UserProfile(
      id: 'user_maya',
      displayName: 'Maya',
      age: 22,
      bio: 'Psychology student at RWTH. I miss my family dog and love calm walks between lectures.',
      photoKey: 'maya',
      languages: ['English', 'German'],
      walkingPreferences: ['Calm pace', 'Short breaks'],
      availability: ['Weekday afternoons', 'Weekends'],
      dogExperience: 'Grew up with dogs',
      preferredDogSize: 'Any size',
      trustBadges: ['Verified Student (Demo)', 'Puppy-Safe Sitter', 'Gentle Leash Handler'],
      isSitterAvailable: true,
      sitterBio: 'Happy to study next to a snoozing pup — I know my way around leashes and treats.',
      sitterSlots: ['Weekday afternoons', 'Sunday mornings'],
      completedSits: 4,
    ),
    UserProfile(
      id: 'user_lea',
      displayName: 'Lea',
      age: 29,
      bio: 'UX designer, Westpark regular. Milo and I like slow sniffy walks and good company.',
      photoKey: 'lea',
      languages: ['German', 'English', 'French'],
      walkingPreferences: ['Calm pace', 'Parks'],
      availability: ['Weekday evenings', 'Weekends'],
      dogExperience: 'Dog owner',
      preferredDogSize: 'Medium to large',
      trustBadges: ['Verified Host', 'Calm Walk Mentor', 'Punctual Buddy'],
    ),
    UserProfile(
      id: 'user_jonas',
      displayName: 'Jonas',
      age: 25,
      bio: 'Mechanical engineering master student. Nala needs to run — come along on the Lousberg!',
      photoKey: 'jonas',
      languages: ['German', 'English'],
      walkingPreferences: ['Brisk pace', 'Trails'],
      availability: ['Late afternoons', 'Weekends'],
      dogExperience: 'Dog owner',
      preferredDogSize: 'Any size',
      trustBadges: ['Verified Host', 'Trail Explorer', 'Dog Playdate Pro'],
    ),
    UserProfile(
      id: 'user_clara',
      displayName: 'Clara',
      age: 24,
      bio: 'Organizes exam-break dog circles on campus. Barnaby is the official mood booster.',
      photoKey: 'clara',
      languages: ['German', 'English', 'Spanish'],
      walkingPreferences: ['Social walks'],
      availability: ['Weekdays'],
      dogExperience: 'Dog owner',
      preferredDogSize: 'Small to medium',
      trustBadges: ['Community Organizer', 'First-Aid Aware'],
    ),
    UserProfile(id: 'user_tobi', displayName: 'Tobi', age: 23, photoKey: 'sunshine', languages: ['German']),
    UserProfile(id: 'user_sofia', displayName: 'Sofia', age: 21, photoKey: 'lavender', languages: ['Italian', 'English']),
  ];

  final milo = DogProfile(
    id: 'dog_milo',
    ownerId: 'user_lea',
    name: 'Milo',
    breed: 'Golden Retriever',
    ageYears: 3,
    gender: DogGender.male,
    size: DogSize.large,
    energy: DogEnergy.medium,
    personalityTraits: ['Gentle', 'Friendly', 'Curious'],
    socialPreferences: ['Good with people', 'Good with dogs'],
    favoriteActivities: ['Sniffing', 'Fetch'],
    photoKey: 'milo',
    description: 'Gentle, curious and always stopping to sniff. Loves sticks far too big for him.',
  );
  final nala = DogProfile(
    id: 'dog_nala',
    ownerId: 'user_jonas',
    name: 'Nala',
    breed: 'Border Collie',
    ageYears: 2,
    gender: DogGender.female,
    size: DogSize.medium,
    energy: DogEnergy.high,
    personalityTraits: ['Energetic', 'Intelligent', 'Playful'],
    socialPreferences: ['Good with dogs'],
    favoriteActivities: ['Frisbee', 'Trail runs'],
    photoKey: 'nala',
    description: 'Playful and energetic. Likes a brisk pace and anything that flies.',
  );
  final barnaby = DogProfile(
    id: 'dog_barnaby',
    ownerId: 'user_clara',
    name: 'Barnaby',
    breed: 'Pembroke Welsh Corgi',
    ageYears: 4,
    gender: DogGender.male,
    size: DogSize.small,
    energy: DogEnergy.medium,
    personalityTraits: ['Cheerful', 'Social', 'Snack-motivated'],
    socialPreferences: ['Good with people', 'Good with kids'],
    favoriteActivities: ['Zoomies', 'Belly rubs'],
    photoKey: 'corgi',
    description: 'Short legs, big heart. Greets every student like an old friend.',
  );
  final m = milo.snapshot(), n = nala.snapshot(), b = barnaby.snapshot();

  WalkActivity walk(String id, String host, DogSnapshot dog, String spot, DateTime start, int minutes,
          InvitationType type, FeelingVibe vibe, String note,
          {List<WalkRequest>? requests, bool completed = false}) =>
      WalkActivity(
        id: id,
        hostId: host,
        hostDogId: dog.id,
        hostDogSnapshot: dog,
        spotId: spot,
        startTime: start,
        durationMinutes: minutes,
        type: type,
        vibe: vibe,
        note: note,
        requests: requests,
        completed: completed,
      );

  final walks = [
    walk('walk_1', 'user_lea', m, 'westpark_main', at(1, 16), 25, InvitationType.sharedWalk,
        FeelingVibe.quietCompany, 'Slow loop around the pond — Milo sniffs everything.'),
    walk('walk_2', 'user_jonas', n, 'lousberg_belvedere', at(1, 17), 45, InvitationType.dogPlaydate,
        FeelingVibe.getMoving, 'Frisbee on the top meadow. Bring a dog with energy!'),
    walk('walk_3', 'user_jonas', n, 'kurpark_main', at(2, 11), 45, InvitationType.sharedWalk,
        FeelingVibe.meetSomeone, 'Easy Sunday-style loop, happy to chat about anything.'),
    walk('walk_4', 'user_clara', b, 'elisengarten', at(2, 13, 15), 15, InvitationType.sharedWalk,
        FeelingVibe.freshAir, 'Quick lunch-break stroll with Barnaby.'),
    walk('walk_5', 'user_lea', m, 'westpark_main', at(5, 10), 30, InvitationType.sharedWalk,
        FeelingVibe.freshAir, 'Morning coffee walk.', requests: [
      WalkRequest(id: 'req_walk5_clara', walkId: 'walk_5', guestId: 'user_clara',
          guestDogSnapshot: b, createdAt: at(0, 8), message: 'Barnaby would love to meet Milo!'),
    ]),
    walk('walk_past_1', 'user_lea', m, 'westpark_main', at(-1, 16), 25, InvitationType.sharedWalk,
        FeelingVibe.quietCompany, 'Pond loop.', completed: true, requests: [
      WalkRequest(id: 'req_past1_maya', walkId: 'walk_past_1', guestId: 'user_maya',
          createdAt: at(-3, 12), status: RequestStatus.confirmed),
    ]),
    walk('walk_past_2', 'user_clara', b, 'elisengarten', at(-3, 13), 15, InvitationType.sharedWalk,
        FeelingVibe.freshAir, 'Lunch stroll.', completed: true, requests: [
      WalkRequest(id: 'req_past2_maya', walkId: 'walk_past_2', guestId: 'user_maya',
          createdAt: at(-4, 9), status: RequestStatus.confirmed),
    ]),
  ];

  final events = [
    DogEvent(
      id: 'event_1',
      hostId: 'user_clara',
      hostDogId: barnaby.id,
      hostDogSnapshot: b,
      title: 'Exam-Break Golden Sunshine Circle',
      category: EventCategory.campusDeStress,
      spotId: 'rwth_melaten',
      startTime: at(2, 14, 30),
      durationMinutes: 45,
      maxAttendees: 8,
      welcomesNoDogGuests: true,
      description: 'Pet a corgi, breathe, eat a cookie. No dog needed — just bring your exam brain.',
      highlights: ['Students without dogs welcome', 'Free cookies', 'Quiet zone for anxious pups'],
      rsvps: [
        EventRsvp(userId: 'user_lea', dogSnapshot: m, rsvpAt: at(0, 9)),
        EventRsvp(userId: 'user_tobi', rsvpAt: at(0, 10)),
        EventRsvp(userId: 'user_sofia', rsvpAt: at(0, 11)),
      ],
    ),
    DogEvent(
      id: 'event_2',
      hostId: 'user_jonas',
      hostDogId: nala.id,
      hostDogSnapshot: n,
      title: 'Lousberg Sunset Pack Hike',
      category: EventCategory.packWalk,
      spotId: 'lousberg_belvedere',
      startTime: at(3, 17, 30),
      durationMinutes: 60,
      maxAttendees: 10,
      welcomesNoDogGuests: true,
      description: 'Brisk hike up to the Belvedere for golden hour over Aachen.',
      highlights: ['Sunset view', 'Water break at the top', 'All paces welcome'],
    ),
    DogEvent(
      id: 'event_3',
      hostId: 'user_lea',
      hostDogId: milo.id,
      hostDogSnapshot: m,
      title: 'Frankenberger Puppy & Coffee Social',
      category: EventCategory.puppySocial,
      spotId: 'frankenberger',
      startTime: at(5, 10, 30),
      durationMinutes: 60,
      maxAttendees: 6,
      welcomesNoDogGuests: false,
      description: 'Dog owners meet for coffee while the pups socialise on the lawn.',
      highlights: ['Dog owners social', 'Coffee from the corner café'],
    ),
    DogEvent(
      id: 'event_past_1',
      hostId: 'user_jonas',
      hostDogId: nala.id,
      hostDogSnapshot: n,
      title: 'Westpark Frisbee Morning',
      category: EventCategory.tricksAndPlay,
      spotId: 'westpark_meadow',
      startTime: at(-7, 10),
      durationMinutes: 60,
      maxAttendees: 8,
      welcomesNoDogGuests: true,
      completed: true,
      rsvps: [
        EventRsvp(userId: 'user_maya', rsvpAt: at(-9, 12)),
        EventRsvp(userId: 'user_lea', dogSnapshot: m, rsvpAt: at(-9, 13)),
      ],
    ),
  ];

  final babysits = [
    BabysitListing(
      id: 'sit_1',
      ownerId: 'user_lea',
      dogId: milo.id,
      dogSnapshot: m,
      title: '2h Afternoon Study-Friendly Sit for Milo',
      careType: CareType.studyFriendlySit,
      spotId: 'elisengarten',
      startTime: at(2, 14),
      durationMinutes: 120,
      notes: 'Milo naps while you study — one short loop in the garden halfway through.',
      checklist: CareChecklist(
        feedingInstructions: 'One handful of kibble at 15:00, fresh water always.',
        leashRules: 'Always on leash near the Elisenbrunnen traffic.',
        allergiesOrTriggers: 'Allergic to chicken treats. Scooters startle him.',
        emergencyContact: 'Lea · +49 151 0000 0001 (demo)',
      ),
    ),
    BabysitListing(
      id: 'sit_2',
      ownerId: 'user_jonas',
      dogId: nala.id,
      dogSnapshot: n,
      title: '90m Early-Evening Patio Care for Nala',
      careType: CareType.parkAndPatio,
      spotId: 'frankenberger',
      startTime: at(3, 18),
      durationMinutes: 90,
      notes: 'Fetch on the lawn, then chill on the café patio.',
      checklist: CareChecklist(
        feedingInstructions: 'No food — treats from the pouch only.',
        leashRules: 'Off-leash only in the fenced corner.',
        allergiesOrTriggers: 'Herds bikes — keep her close on paths.',
        emergencyContact: 'Jonas · +49 151 0000 0002 (demo)',
      ),
    ),
    BabysitListing(
      id: 'sit_3',
      ownerId: 'user_lea',
      dogId: milo.id,
      dogSnapshot: m,
      title: 'Evening Home Sit for Milo',
      careType: CareType.homeSit,
      spotId: 'westpark_main',
      startTime: at(1, 19),
      durationMinutes: 120,
      checklist: CareChecklist(
        feedingInstructions: 'Dinner bowl at 19:30.',
        leashRules: 'Short evening loop on leash.',
        allergiesOrTriggers: 'Chicken treats.',
        emergencyContact: 'Lea · +49 151 0000 0001 (demo)',
        completedItems: {'feeding'},
      ),
      requests: [
        BabysitRequest(id: 'sitreq_3_maya', listingId: 'sit_3', sitterId: 'user_maya',
            pitch: 'I live five minutes from Westpark!', createdAt: at(-1, 10), status: RequestStatus.confirmed),
      ],
    ),
  ];

  final memories = [
    PawMemory(
      id: 'mem_past1_maya',
      ownerId: 'user_maya',
      targetKind: MemoryTargetKind.walk,
      targetId: 'walk_past_1',
      mood: MemoryMood.happy,
      note: 'Milo tried to carry a stick twice his size!',
      dogSnapshot: m,
      spotId: 'westpark_main',
      activityDate: at(-1, 16),
      createdAt: at(-1, 18),
      updatedAt: at(-1, 18),
    ),
  ];

  return PawMateSeed(
    users: users,
    dogs: [milo, nala, barnaby],
    walks: walks,
    events: events,
    babysits: babysits,
    memories: memories,
  );
}
