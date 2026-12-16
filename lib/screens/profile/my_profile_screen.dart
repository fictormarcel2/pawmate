import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'demo_switcher_overlay.dart';

/// White rounded card with a section title, shared by the profile screens.
class ProfileSectionCard extends StatelessWidget {
  const ProfileSectionCard({super.key, required this.title, required this.children, this.color, this.border});
  final String title;
  final List<Widget> children;
  final Color? color, border;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color ?? PawMateColors.cardSurface,
      borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
      border: Border.all(color: border ?? PawMateColors.cardBorder),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      ...children,
    ]),
  );
}

/// Label/value line used in profile cards.
class ProfileFact extends StatelessWidget {
  const ProfileFact(this.label, this.value, {super.key});
  final String label, value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      Text(value.isEmpty ? '—' : value, style: Theme.of(context).textTheme.bodyMedium),
    ]),
  );
}

/// Sky-blue header card with a faint paw motif.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: PawMateColors.skySoft,
      borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
    ),
    child: Stack(children: [
      const Positioned(right: -10, top: -10, child: Icon(Icons.pets, size: 120, color: Colors.white54)),
      Padding(padding: const EdgeInsets.all(20), child: Column(children: children)),
    ]),
  );
}

/// Awaits a router push typed `Future<void>` whose route may pop with a message.
Future<String?> awaitMessage(Future<void> push) async {
  final r = await (push as Future<Object?>);
  return r is String ? r : null;
}

/// Screen 12: the active user's own profile.
class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  String? _banner;

  Future<void> _go(Future<void> push) async {
    final msg = await awaitMessage(push);
    if (msg != null && mounted) setState(() => _banner = msg);
  }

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
          final user = store.activeUser;
          final dogs = store.activeUserDogs;
          final list = ListView(padding: const EdgeInsets.all(16), children: [
            ProfileHeaderCard(children: [
              Text('My profile', style: t.labelMedium),
              const SizedBox(height: 8),
              ProfileAvatar(user: user, radius: 42),
              const SizedBox(height: 10),
              Text('${user.displayName}, ${user.age}', style: t.headlineSmall, textAlign: TextAlign.center),
              Text(user.city, style: t.bodyMedium),
              Text(dogs.isEmpty ? 'Student · Aachen' : "${dogs.first.name}'s owner", style: t.bodySmall),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Edit Profile',
                icon: Icons.edit,
                onPressed: () => _go(router.openEditProfile(context)),
              ),
            ]),
            ProfileSectionCard(title: 'About me', children: [
              Text(user.bio.isEmpty ? 'No bio yet.' : user.bio),
              ProfileFact('Dog experience', user.dogExperience),
              ProfileFact('Preferred dog size', user.preferredDogSize),
              ProfileFact('Languages', user.languages.join(', ')),
              ProfileFact('Walking preferences', user.walkingPreferences.join(', ')),
              ProfileFact('Availability', user.availability.join(', ')),
            ]),
            ProfileSectionCard(title: 'PawTrust & Student PawSitter', children: [
              if (user.trustBadges.isEmpty)
                Text('No trust badges yet.', style: t.bodySmall)
              else
                PawTrustBadgeRow(badges: user.trustBadges),
              if (user.isSitterAvailable) ...[
                const SizedBox(height: 10),
                const StatusPill('PawSitter available', tone: PillTone.success, icon: Icons.check),
                if (user.sitterBio.isNotEmpty) ...[const SizedBox(height: 6), Text(user.sitterBio)],
              ],
            ]),
            ProfileSectionCard(title: 'My Dogs', children: [
              if (dogs.isEmpty)
                EmptyState(
                  title: 'No dogs added yet',
                  message: 'Add your dog to host walks and gatherings.',
                  action: PrimaryButton(label: 'Add Dog', onPressed: () => _go(router.openAddDog(context))),
                )
              else ...[
                for (final d in dogs) ...[
                  DogSummary(dog: d.snapshot()),
                  const SizedBox(height: 8),
                  SecondaryButton(
                    label: 'Edit Dog',
                    icon: Icons.edit,
                    onPressed: () => _go(router.openEditDog(context, d.id)),
                  ),
                  const SizedBox(height: 16),
                ],
                SecondaryButton(
                  label: 'Add another dog',
                  icon: Icons.add,
                  onPressed: () => _go(router.openAddDog(context)),
                ),
              ],
            ]),
            Card(
              child: ListTile(
                leading: const Icon(Icons.tune, color: PawMateColors.oceanPrimary),
                title: const Text('Demo Settings'),
                subtitle: const Text('Manage demo profiles'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDemoSwitcherOverlay(context),
              ),
            ),
          ]);
          if (_banner == null) return list;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SuccessBanner(message: _banner!, onClose: () => setState(() => _banner = null)),
            ),
            Expanded(child: list),
          ]);
        },
      ),
    );
  }
}
