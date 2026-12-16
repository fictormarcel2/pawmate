import 'package:material_ui/material_ui.dart';

import 'data/pawmate_repository.dart';
import 'screens/shell/main_shell.dart';
import 'screens/shell/pawmate_router.dart';
import 'theme/pawmate_theme.dart';

class PawMateApp extends StatefulWidget {
  const PawMateApp({super.key, required this.repository});
  final PawMateRepository repository;

  @override
  State<PawMateApp> createState() => _PawMateAppState();
}

class _PawMateAppState extends State<PawMateApp> {
  late final _router = PawMateRouter(widget.repository);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PawMate',
    debugShowCheckedModeBanner: false,
    theme: PawMateTheme.light(),
    // Scope above the Navigator so pushed routes can reach the router too.
    builder: (context, child) => PawMateScope(router: _router, child: child!),
    home: const MainShell(),
  );
}
