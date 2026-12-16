enum DogGender {
  male('Male'),
  female('Female');

  const DogGender(this.label);
  final String label;
}

enum DogSize {
  small('Small'),
  medium('Medium'),
  large('Large');

  const DogSize(this.label);
  final String label;
}

enum DogEnergy {
  low('Low'),
  medium('Medium'),
  high('High');

  const DogEnergy(this.label);
  final String label;
}

/// A live dog profile. Mutated only through the repository.
class DogProfile {
  DogProfile({
    required this.id,
    required this.ownerId,
    required this.name,
    this.breed = '',
    this.ageYears,
    this.gender = DogGender.male,
    this.size = DogSize.medium,
    this.energy = DogEnergy.medium,
    this.personalityTraits = const [],
    this.socialPreferences = const [],
    this.favoriteActivities = const [],
    this.photoKey = 'golden',
    this.description = '',
    this.isRemoved = false,
  });

  final String id, ownerId;
  String name, breed, photoKey, description;
  int? ageYears;
  DogGender gender;
  DogSize size;
  DogEnergy energy;
  List<String> personalityTraits, socialPreferences, favoriteActivities;
  bool isRemoved;

  /// Immutable copy for history, memories and activity cards.
  DogSnapshot snapshot() => DogSnapshot(
    id: id,
    name: name,
    breed: breed,
    ageYears: ageYears,
    size: size,
    energy: energy,
    personalityTraits: List.unmodifiable(personalityTraits),
    photoKey: photoKey,
    description: description,
  );
}

/// Frozen view of a dog at the moment an activity/memory was recorded.
class DogSnapshot {
  const DogSnapshot({
    required this.id,
    required this.name,
    required this.breed,
    this.ageYears,
    required this.size,
    required this.energy,
    this.personalityTraits = const [],
    required this.photoKey,
    this.description = '',
  });

  final String id, name, breed, photoKey, description;
  final int? ageYears;
  final DogSize size;
  final DogEnergy energy;
  final List<String> personalityTraits;
}

/// Form draft for Add Dog / Edit Dog; kept apart from the saved [DogProfile].
class DogProfileDraft {
  DogProfileDraft({
    this.name = '',
    this.breed = '',
    this.ageYears,
    this.gender = DogGender.male,
    this.size = DogSize.medium,
    this.energy = DogEnergy.medium,
    List<String>? personalityTraits,
    List<String>? socialPreferences,
    List<String>? favoriteActivities,
    this.photoKey = 'golden',
    this.description = '',
  }) : personalityTraits = personalityTraits ?? [],
       socialPreferences = socialPreferences ?? [],
       favoriteActivities = favoriteActivities ?? [];

  factory DogProfileDraft.fromDog(DogProfile d) => DogProfileDraft(
    name: d.name,
    breed: d.breed,
    ageYears: d.ageYears,
    gender: d.gender,
    size: d.size,
    energy: d.energy,
    personalityTraits: [...d.personalityTraits],
    socialPreferences: [...d.socialPreferences],
    favoriteActivities: [...d.favoriteActivities],
    photoKey: d.photoKey,
    description: d.description,
  );

  static const maxDescription = 200;

  String name, breed, photoKey, description;
  int? ageYears;
  DogGender gender;
  DogSize size;
  DogEnergy energy;
  List<String> personalityTraits, socialPreferences, favoriteActivities;

  /// Field → message. Empty when valid.
  Map<String, String> validate() => {
    if (name.trim().isEmpty) 'name': 'Dog name is required.',
    if (ageYears != null && (ageYears! < 0 || ageYears! > 30)) 'age': 'Enter a valid age in years.',
    if (description.length > maxDescription) 'description': 'Keep the description to $maxDescription characters.',
  };
}
