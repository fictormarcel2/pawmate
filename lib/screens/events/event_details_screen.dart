import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Event details (Wave 3 replaces this placeholder).
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'Event',
    body: Center(child: EmptyState(icon: Icons.celebration, title: 'Event details', message: 'Coming soon.')),
  );
}
