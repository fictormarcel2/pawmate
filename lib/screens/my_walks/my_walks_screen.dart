import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Tab 3 · My Walks (Wave 2 replaces this placeholder). Body content only.
class MyWalksScreen extends StatelessWidget {
  const MyWalksScreen({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SingleChildScrollView(
      child: EmptyState(icon: Icons.calendar_today, title: 'My Walks', message: 'Upcoming, requests and history.'),
    ),
  );
}
