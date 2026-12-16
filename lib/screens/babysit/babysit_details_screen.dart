import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// PawSit details (Wave 3 replaces this placeholder).
class BabysitDetailsScreen extends StatelessWidget {
  const BabysitDetailsScreen({super.key, required this.listingId});
  final String listingId;

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'PawSit',
    body: Center(child: EmptyState(icon: Icons.home, title: 'PawSit details', message: 'Coming soon.')),
  );
}
