import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Walk details (Wave 2 replaces this placeholder).
class WalkDetailsScreen extends StatelessWidget {
  const WalkDetailsScreen({super.key, required this.walkId});
  final String walkId;

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'Walk details',
    body: Center(child: EmptyState(title: 'Walk details', message: 'Coming soon.')),
  );
}
