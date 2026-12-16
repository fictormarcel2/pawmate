import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../babysit/babysit_details_screen.dart';
import '../discover/walk_details_screen.dart';
import '../events/event_details_screen.dart';
import '../my_walks/request_review_screen.dart';
import '../profile/dog_form_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../profile/my_profile_screen.dart';
import '../profile/public_profile_screen.dart';

/// Tab order of the 5-tab shell.
abstract final class PawMateTabs {
  static const discover = 0, map = 1, host = 2, myWalks = 3, memories = 4;
}

/// Discover quick filters another screen can force on (Screen 03 → "Come without a dog").
enum DiscoverFilter { withoutDog, playdates, thirtyMinOrLess }

/// App navigation state + helpers. Reach it with [PawMateScope.of].
class PawMateRouter extends ChangeNotifier {
  PawMateRouter(this.store);
  final PawMateRepository store;

  int _tab = PawMateTabs.discover;
  int get currentTabIndex => _tab;

  /// Segment the Host tab should show next (0 = walk, 1 = event, 2 = PawSit).
  int hostInitialSegment = 0;

  /// Set to make Discover apply a filter; Discover clears it after reading.
  final discoverFilterOverride = ValueNotifier<DiscoverFilter?>(null);

  void switchTab(int index) {
    if (index == _tab) return;
    _tab = index;
    notifyListeners();
  }

  /// Switches to Discover with [filter] active.
  void showDiscoverWith(DiscoverFilter filter) {
    discoverFilterOverride.value = filter;
    switchTab(PawMateTabs.discover);
  }

  Future<T?> _push<T>(BuildContext context, Widget page) =>
      Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

  Future<void> openPublicProfile(BuildContext context, String userId) =>
      userId == store.activeUserId ? openMyProfile(context) : _push(context, PublicProfileScreen(userId: userId));
  Future<void> openMyProfile(BuildContext context) => _push(context, const MyProfileScreen());
  Future<void> openEditProfile(BuildContext context) => _push(context, const EditProfileScreen());
  Future<void> openAddDog(BuildContext context) => _push(context, const DogFormScreen());
  Future<void> openEditDog(BuildContext context, String dogId) => _push(context, DogFormScreen(dogId: dogId));
  Future<void> openWalkDetails(BuildContext context, String walkId) =>
      _push(context, WalkDetailsScreen(walkId: walkId));
  Future<void> openEventDetails(BuildContext context, String eventId) =>
      _push(context, EventDetailsScreen(eventId: eventId));
  Future<void> openBabysitDetails(BuildContext context, String listingId) =>
      _push(context, BabysitDetailsScreen(listingId: listingId));
  Future<void> openRequestReview(BuildContext context, String requestId) =>
      _push(context, RequestReviewScreen(requestId: requestId));

  /// Pops back to the shell and shows the Host tab at [initialSegment].
  void openHostTab(BuildContext context, {int initialSegment = 0}) {
    hostInitialSegment = initialSegment;
    Navigator.of(context).popUntil((r) => r.isFirst);
    _tab = PawMateTabs.host;
    notifyListeners();
  }

  @override
  void dispose() {
    discoverFilterOverride.dispose();
    super.dispose();
  }
}

/// Provides the [PawMateRouter]; rebuilds dependents on tab changes.
class PawMateScope extends InheritedNotifier<PawMateRouter> {
  const PawMateScope({super.key, required PawMateRouter router, required super.child}) : super(notifier: router);

  static PawMateRouter of(BuildContext context) => maybeOf(context)!;
  static PawMateRouter? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PawMateScope>()?.notifier;
}

/// Shorthand for screens: `context.router`, `context.store`.
extension PawMateContext on BuildContext {
  PawMateRouter get router => PawMateScope.of(this);
  PawMateRepository get store => PawMateScope.of(this).store;
}
