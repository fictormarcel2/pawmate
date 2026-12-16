import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';
import '../discover/discover_screen.dart';
import '../host/host_screen.dart';
import '../map/aachen_map_screen.dart';
import '../memories/memories_screen.dart';
import '../my_walks/my_walks_screen.dart';
import 'pawmate_router.dart';

/// 5-tab home: Discover, Map, Host, My Walks (pending badge), Memories.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final router = PawMateScope.of(context);
    return ListenableBuilder(
      listenable: router.store,
      builder: (context, _) => PawMateScaffold(
        body: IndexedStack(
          index: router.currentTabIndex,
          children: [
            const DiscoverScreen(),
            const AachenMapScreen(),
            HostScreen(key: ValueKey(router.hostInitialSegment), initialSegment: router.hostInitialSegment),
            const MyWalksScreen(),
            const MemoriesScreen(),
          ],
        ),
        bottomBar: PawMateBottomNavBar(
          currentIndex: router.currentTabIndex,
          onTap: router.switchTab,
          pendingCount: router.store.pendingIncomingCount,
        ),
      ),
    );
  }
}
