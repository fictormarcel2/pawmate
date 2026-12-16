import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Tab 0 · Discover (Wave 2 replaces this placeholder). Rendered inside the
/// shell scaffold, so it returns body content only.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: EmptyState(icon: Icons.explore, title: 'Discover', message: 'Walks near campus are coming soon.'),
    ),
  );
}
