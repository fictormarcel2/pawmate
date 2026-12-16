import 'dog_profile.dart';

enum MemoryMood {
  sad('Sad', '😢'),
  okay('Okay', '😐'),
  relaxed('Relaxed', '😌'),
  happy('Happy', '😊'),
  amazing('Amazing', '🤩');

  const MemoryMood(this.label, this.emoji);
  final String label, emoji;
}

/// Also used as the generic activity kind (notices, upcoming, history).
enum MemoryTargetKind { walk, event, babysit }

/// Private postcard. Details are copied at save time so they survive edits/removal.
class PawMemory {
  PawMemory({
    required this.id,
    required this.ownerId,
    required this.targetKind,
    required this.targetId,
    required this.mood,
    this.note = '',
    this.dogSnapshot,
    required this.spotId,
    required this.activityDate,
    required this.createdAt,
    required this.updatedAt,
  });

  static const maxNote = 160;

  final String id, ownerId, targetId, spotId;
  final MemoryTargetKind targetKind;
  MemoryMood mood;
  String note;
  final DogSnapshot? dogSnapshot;
  final DateTime activityDate, createdAt;
  DateTime updatedAt;
}

enum PawDexTier {
  newFriend('New Friend'),
  walkingBuddy('Walking Buddy'),
  trustedFavorite('Trusted Favorite');

  const PawDexTier(this.label);
  final String label;
  static PawDexTier forCount(int n) => n >= 3 ? trustedFavorite : (n == 2 ? walkingBuddy : newFriend);
}

/// A dog the user has met on completed activities.
class PawDexEntry {
  const PawDexEntry({required this.dog, required this.timesMet, required this.lastMet});
  final DogSnapshot dog;
  final int timesMet;
  final DateTime lastMet;
  PawDexTier get tier => PawDexTier.forCount(timesMet);
}
