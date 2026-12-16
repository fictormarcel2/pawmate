import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';

const _subtitles = {
  DemoIdentity.maya: 'Student · no dog',
  DemoIdentity.lea: 'Owner of Milo · Golden Retriever',
  DemoIdentity.jonas: 'Owner of Nala · Border Collie',
};

/// Screen 18: anchored "DEMO SETTINGS" menu. Only Maya, Lea and Jonas.
/// Picking one switches identity, pops to the shell and opens Discover;
/// X or the barrier closes it with nothing changed.
Future<void> showDemoSwitcherOverlay(BuildContext context) {
  final router = context.router;
  final store = router.store;
  final navigator = Navigator.of(context);
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialog) => SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Material(
              color: Colors.white,
              elevation: 8,
              borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    const Expanded(
                      child: Text(
                        'DEMO SETTINGS',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, letterSpacing: 1.2, color: PawMateColors.slateMuted),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(dialog),
                    ),
                  ]),
                  for (final id in DemoIdentity.values)
                    ListTile(
                      contentPadding: const EdgeInsets.only(right: 8),
                      leading: store.userById(id.userId) == null
                          ? null
                          : ProfileAvatar(user: store.userById(id.userId)!, radius: 20),
                      title: Text('${id.label}, ${id.age}'),
                      subtitle: Text(_subtitles[id]!),
                      trailing: id == store.activeIdentity
                          ? const Icon(Icons.check_circle, color: PawMateColors.oceanPrimary)
                          : null,
                      onTap: () {
                        store.switchDemoIdentity(id);
                        Navigator.pop(dialog);
                        navigator.popUntil((r) => r.isFirst);
                        router.switchTab(PawMateTabs.discover);
                      },
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
