import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Edit the active user's profile (Wave 3 replaces this placeholder).
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'Edit profile',
    body: Center(child: EmptyState(icon: Icons.edit, title: 'Edit profile', message: 'Coming soon.')),
  );
}
