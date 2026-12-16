import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../screens/shell/pawmate_router.dart';
import '../theme/pawmate_assets.dart';
import '../theme/pawmate_theme.dart';

/// Circular person avatar for a [UserProfile].
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.user, this.radius = 24, this.onTap});
  final UserProfile user;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = Semantics(
      label: '${user.displayName} profile photo',
      child: PawMatePersonAvatar(photoKey: user.photoKey, initials: user.initials, radius: radius),
    );
    return onTap == null ? avatar : InkWell(customBorder: const CircleBorder(), onTap: onTap, child: avatar);
  }
}

/// Small rounded pill for a personality trait or tag.
class TraitChip extends StatelessWidget {
  const TraitChip(this.label, {super.key, this.background = PawMateColors.skySoft, this.foreground});
  final String label;
  final Color background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
    child: Text(
      label,
      style: TextStyle(color: foreground ?? PawMateColors.oceanPrimary, fontSize: 12, fontWeight: FontWeight.w700),
    ),
  );
}

/// Dog photo + name + breed/age/size line + traits. [compact] drops traits.
class DogSummary extends StatelessWidget {
  const DogSummary({super.key, required this.dog, this.compact = false, this.photoSize = 64});
  final DogSnapshot dog;
  final bool compact;
  final double photoSize;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final facts = [
      if (dog.breed.isNotEmpty) dog.breed,
      if (dog.ageYears != null) '${dog.ageYears} yrs',
      dog.size.label,
    ].join(' · ');
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: PawMateDogImage(photoKey: dog.photoKey, width: photoSize, height: photoSize),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(dog.name, style: t.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(facts, style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          if (!compact && dog.personalityTraits.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final tr in dog.personalityTraits) TraitChip(tr)]),
          ],
        ]),
      ),
    ]);
  }
}

/// Trust badges as small verified pills.
class PawTrustBadgeRow extends StatelessWidget {
  const PawTrustBadgeRow({super.key, required this.badges});
  final List<String> badges;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 6, runSpacing: 6, children: [
    for (final b in badges)
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: PawMateColors.emeraldBg, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.verified, size: 14, color: PawMateColors.emeraldInk),
          const SizedBox(width: 4),
          Text(b, style: const TextStyle(color: PawMateColors.emeraldInk, fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
      ),
  ]);
}

/// Avatar + name row that opens the person's profile.
class ProfileLink extends StatelessWidget {
  const ProfileLink({super.key, required this.userId, this.subtitle});
  final String userId;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final router = PawMateScope.of(context);
    final user = router.store.userById(userId);
    if (user == null) return const SizedBox.shrink();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ProfileAvatar(user: user, radius: 22),
      title: Text('${user.displayName}, ${user.age}', style: Theme.of(context).textTheme.titleMedium),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => router.openPublicProfile(context, userId),
    );
  }
}
