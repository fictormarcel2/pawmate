import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Tab 1 · PawMap (Wave 2 replaces this placeholder). Body content only.
class AachenMapScreen extends StatelessWidget {
  const AachenMapScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: EmptyState(icon: Icons.map, title: 'PawMap', message: 'Aachen dog spots are coming soon.'),
    ),
  );
}
