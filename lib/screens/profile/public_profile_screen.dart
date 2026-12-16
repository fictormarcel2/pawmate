import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'my_profile_screen.dart';

String _when(DateTime d) {
  const wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${wd[d.weekday - 1]} ${two(d.day)}.${two(d.month)} · ${two(d.hour)}:${two(d.minute)}';
}

/// Screen 14: someone else's public profile. No contact details, memories
/// or demo settings.
class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) {
    final router = context.router;
    final store = router.store;
    final t = Theme.of(context).textTheme;
    return PawMateScaffold(
      title: 'Profile',
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final user = store.userById(userId);
          if (user == null) return const Center(child: EmptyState(title: 'Profile not found'));
          final dogs = store.dogsOf(user.id);
          final walks = store.walksHostedBy(user.id);
          final events = store.eventsHostedBy(user.id).where((e) => e.isUpcoming).toList();
          return ListView(padding: const EdgeInsets.all(16), children: [
            ProfileHeaderCard(children: [
              ProfileAvatar(user: user, radius: 42),
              const SizedBox(height: 10),
              Text('${user.displayName}, ${user.age}', style: t.headlineSmall, textAlign: TextAlign.center),
              Text('${user.city}, Germany', style: t.bodyMedium),
            ]),
            ProfileSectionCard(title: 'About me', children: [
              Text(user.bio.isEmpty ? 'No bio yet.' : user.bio),
              if (user.languages.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Languages', style: t.bodySmall),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final l in user.languages) TraitChip(l)]),
              ],
              if (user.trustBadges.isNotEmpty) ...[
                const SizedBox(height: 12),
                PawTrustBadgeRow(badges: user.trustBadges),
              ],
            ]),
            ProfileSectionCard(title: 'Walking preferences', children: [
              Text(user.walkingPreferences.isEmpty ? '—' : user.walkingPreferences.join(', ')),
              ProfileFact('Dog experience', user.dogExperience),
            ]),
            if (dogs.isNotEmpty)
              ProfileSectionCard(title: 'My Dogs', children: [
                for (final d in dogs)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showDogProfileSheet(context, d),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: DogSummary(dog: d.snapshot()),
                    ),
                  ),
              ]),
            ProfileSectionCard(title: 'Upcoming walks & events', children: [
              if (walks.isEmpty && events.isEmpty) Text('Nothing planned right now.', style: t.bodySmall),
              for (final w in walks)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.directions_walk, color: PawMateColors.oceanPrimary),
                  title: Text('Walk at ${spotById(w.spotId).shortName}'),
                  subtitle: Text(_when(w.startTime)),
                  trailing: TextButton(
                    onPressed: () => router.openWalkDetails(context, w.id),
                    child: const Text('View walk'),
                  ),
                ),
              for (final e in events)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.celebration, color: PawMateColors.oceanPrimary),
                  title: Text(e.title),
                  subtitle: Text(_when(e.startTime)),
                  trailing: TextButton(
                    onPressed: () => router.openEventDetails(context, e.id),
                    child: const Text('View gathering'),
                  ),
                ),
            ]),
          ]);
        },
      ),
    );
  }
}

/// Read-only dog profile sheet (no edit/remove controls).
Future<void> showDogProfileSheet(BuildContext context, DogProfile dog) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (sheet) {
    final t = Theme.of(sheet).textTheme;
    Widget chips(String title, List<String> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: t.labelLarge),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final i in items) TraitChip(i)]),
            ]),
          );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .85),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: PawMateDogImage(photoKey: dog.photoKey, width: 140, height: 140),
            ),
          ),
          const SizedBox(height: 12),
          Text(dog.name, style: t.headlineSmall),
          Text(
            [
              if (dog.breed.isNotEmpty) dog.breed,
              if (dog.ageYears != null) '${dog.ageYears} yrs',
              '${dog.size.label} size',
              '${dog.energy.label} energy',
            ].join(' · '),
            style: t.bodyMedium,
          ),
          chips('Personality', dog.personalityTraits),
          chips('Social preferences', dog.socialPreferences),
          chips('Favorite activities', dog.favoriteActivities),
          if (dog.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('About', style: t.labelLarge),
            Text(dog.description),
          ],
        ]),
      ),
    );
  },
);
