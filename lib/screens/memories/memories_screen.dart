import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Tab 4 · Memories (Wave 3 replaces this placeholder). Body content only.
class MemoriesScreen extends StatelessWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: EmptyState(icon: Icons.photo_album, title: 'Memories', message: 'Your paw postcards live here.'),
    ),
  );
}
