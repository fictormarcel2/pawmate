/// The three switchable demo identities. Clara is a non-switchable NPC.
enum DemoIdentity {
  maya('user_maya', 'Maya', 22),
  lea('user_lea', 'Lea', 29),
  jonas('user_jonas', 'Jonas', 25);

  const DemoIdentity(this.userId, this.label, this.age);
  final String userId, label;
  final int age;
}

/// Saved user profile. Edit screens should work on [copy] and hand it back
/// through `PawMateRepository.updateProfile`.
class UserProfile {
  UserProfile({
    required this.id,
    required this.displayName,
    required this.age,
    this.city = 'Aachen',
    this.bio = '',
    required this.photoKey,
    this.languages = const [],
    this.walkingPreferences = const [],
    this.availability = const [],
    this.dogExperience = '',
    this.preferredDogSize = '',
    this.trustBadges = const [],
    this.isSitterAvailable = false,
    this.sitterBio = '',
    this.sitterSlots = const [],
    this.completedSits = 0,
  });

  static const maxBio = 200;

  final String id;
  String displayName, city, bio, photoKey, dogExperience, preferredDogSize, sitterBio;
  int age, completedSits;
  List<String> languages, walkingPreferences, availability, trustBadges, sitterSlots;
  bool isSitterAvailable;

  String get initials => displayName.isEmpty ? '?' : displayName.trim()[0].toUpperCase();

  UserProfile copy() => UserProfile(
    id: id,
    displayName: displayName,
    age: age,
    city: city,
    bio: bio,
    photoKey: photoKey,
    languages: [...languages],
    walkingPreferences: [...walkingPreferences],
    availability: [...availability],
    dogExperience: dogExperience,
    preferredDogSize: preferredDogSize,
    trustBadges: [...trustBadges],
    isSitterAvailable: isSitterAvailable,
    sitterBio: sitterBio,
    sitterSlots: [...sitterSlots],
    completedSits: completedSits,
  );

  /// Field → message. Empty when valid.
  Map<String, String> validate() => {
    if (displayName.trim().isEmpty) 'displayName': 'Display name is required.',
    if (age < 18) 'age': 'You must be 18 or older.',
    if (bio.length > maxBio) 'bio': 'Keep your bio to $maxBio characters.',
  };
}
