import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Tab 2 · Host (Wave 2 replaces this placeholder). Body content only.
/// [initialSegment]: 0 = walk, 1 = event, 2 = PawSit.
class HostScreen extends StatelessWidget {
  const HostScreen({super.key, this.initialSegment = 0});
  final int initialSegment;

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: IllustratedEmptyState(title: 'Host a walk', message: 'Hosting is coming soon.'),
    ),
  );
}
