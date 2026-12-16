import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Add dog (null [dogId]) or edit dog (Wave 3 replaces this placeholder).
class DogFormScreen extends StatelessWidget {
  const DogFormScreen({super.key, this.dogId});
  final String? dogId;

  @override
  Widget build(BuildContext context) => PawMateScaffold(
    title: dogId == null ? 'Add dog' : 'Edit dog',
    body: const Center(child: EmptyState(title: 'Dog profile', message: 'Coming soon.')),
  );
}
