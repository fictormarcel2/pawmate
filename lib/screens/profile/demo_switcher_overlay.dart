import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../shell/pawmate_router.dart';

/// Demo profile switcher: Maya, Lea or Jonas only (Wave 3 may restyle it).
Future<void> showDemoSwitcherOverlay(BuildContext context) {
  final store = context.store;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Switch demo profile', style: Theme.of(sheet).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final id in DemoIdentity.values)
          ListTile(
            title: Text('Demo · ${id.label}, ${id.age}'),
            trailing: id == store.activeIdentity ? const Icon(Icons.check) : null,
            onTap: () {
              store.switchDemoIdentity(id);
              Navigator.pop(sheet);
            },
          ),
        const SizedBox(height: 8),
      ]),
    ),
  );
}
