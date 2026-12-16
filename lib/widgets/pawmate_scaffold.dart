import 'package:material_ui/material_ui.dart';

import '../screens/profile/demo_switcher_overlay.dart';
import '../screens/shell/pawmate_router.dart';
import '../theme/pawmate_theme.dart';

/// Page frame: PawMate top bar (or a back-button title bar), body,
/// optional sticky bottom action area and optional bottom navigation.
class PawMateScaffold extends StatelessWidget {
  const PawMateScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.bottomBar,
    this.stickyBottom,
  });

  final Widget body;

  /// Null → brand top bar; otherwise a title bar with back button.
  final String? title;
  final List<Widget>? actions;
  final Widget? bottomBar;
  final Widget? stickyBottom;

  @override
  Widget build(BuildContext context) {
    final bottom = [?stickyBottom, ?bottomBar];
    return Scaffold(
      appBar: title == null
          ? const PawMateTopBar()
          : AppBar(title: Text(title!, style: Theme.of(context).textTheme.titleLarge), actions: actions),
      body: SafeArea(bottom: bottom.isEmpty, child: body),
      bottomNavigationBar: bottom.isEmpty ? null : Column(mainAxisSize: MainAxisSize.min, children: bottom),
    );
  }
}

/// Brand bar: heart-paw badge (tap → demo switcher) + "PawMate" + Profile pill.
class PawMateTopBar extends StatelessWidget implements PreferredSizeWidget {
  const PawMateTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final router = PawMateScope.maybeOf(context);
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(children: [
        Semantics(
          button: true,
          label: 'Switch demo profile',
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: router == null ? null : () => showDemoSwitcherOverlay(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: PawMateColors.brandSky, borderRadius: BorderRadius.circular(14)),
              child: const Stack(alignment: Alignment.center, children: [
                Icon(Icons.favorite, color: Colors.white, size: 26),
                Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.pets, color: PawMateColors.brandSky, size: 13),
                ),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'PawMate',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: PawMateColors.navyInk, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -.5),
          ),
        ),
      ]),
      actions: [
        if (router != null)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ActionChip(
              avatar: const Icon(Icons.person_outline, size: 18, color: PawMateColors.oceanPrimary),
              label: const Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Profile'),
                Icon(Icons.chevron_right, size: 18),
              ]),
              onPressed: () => router.openMyProfile(context),
            ),
          ),
      ],
    );
  }
}

/// The 5 main tabs. [pendingCount] badges My Walks.
class PawMateBottomNavBar extends StatelessWidget {
  const PawMateBottomNavBar({super.key, required this.currentIndex, required this.onTap, this.pendingCount = 0});
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    Widget badged(IconData icon) =>
        Badge(isLabelVisible: pendingCount > 0, label: Text('$pendingCount'), child: Icon(icon));
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      backgroundColor: Colors.white,
      indicatorColor: PawMateColors.iceMintBg,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: [
        const NavigationDestination(
            icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
        const NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Map'),
        const NavigationDestination(
            icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Host'),
        NavigationDestination(
            icon: badged(Icons.calendar_today_outlined), selectedIcon: badged(Icons.calendar_today), label: 'My Walks'),
        const NavigationDestination(
            icon: Icon(Icons.photo_album_outlined), selectedIcon: Icon(Icons.photo_album), label: 'Memories'),
      ],
    );
  }
}
