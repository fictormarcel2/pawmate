import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// The active user's own profile (Wave 3 replaces this placeholder).
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'My profile',
    body: Center(child: EmptyState(icon: Icons.person, title: 'My profile', message: 'Coming soon.')),
  );
}
