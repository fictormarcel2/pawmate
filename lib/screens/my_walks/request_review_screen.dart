import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';

/// Review an incoming walk request or sitter offer (Wave 2 replaces this placeholder).
class RequestReviewScreen extends StatelessWidget {
  const RequestReviewScreen({super.key, required this.requestId});
  final String requestId;

  @override
  Widget build(BuildContext context) => const PawMateScaffold(
    title: 'Review request',
    body: Center(child: EmptyState(icon: Icons.mark_email_unread, title: 'Review request', message: 'Coming soon.')),
  );
}
