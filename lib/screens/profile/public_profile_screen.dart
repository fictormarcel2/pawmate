import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Someone else's public profile (Wave 3 replaces this placeholder).
class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'Profile',
    body: Center(child: EmptyState(icon: Icons.person, title: 'Public profile', message: 'Coming soon.')),
  );
}
