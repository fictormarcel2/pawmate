import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/screens/babysit/babysit_details_screen.dart';
import 'package:pawmate/screens/discover/walk_details_screen.dart';
import 'package:pawmate/screens/events/event_details_screen.dart';
import 'package:pawmate/screens/memories/memory_editor_sheet.dart';
import 'package:pawmate/screens/my_walks/request_review_screen.dart';
import 'package:pawmate/screens/profile/dog_form_screen.dart';
import 'package:pawmate/screens/profile/edit_profile_screen.dart';
import 'package:pawmate/screens/profile/my_profile_screen.dart';
import 'package:pawmate/screens/profile/public_profile_screen.dart';
import 'package:pawmate/screens/shell/main_shell.dart';
import 'package:pawmate/screens/shell/pawmate_router.dart';
import 'package:pawmate/widgets/primitives.dart';

/// End-to-end acceptance suite covering all 8 PawMate journeys (Issues #22 & #30)
/// across both mobile (393x852) and desktop/test default (800x600) viewports.
void main() {
  for (final size in const [Size(393, 852), Size(800, 600)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';

    Future<InMemoryPawMateStore> bootApp(WidgetTester tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = InMemoryPawMateStore();
      await tester.pumpWidget(PawMateApp(repository: store));
      await tester.pumpAndSettle();
      return store;
    }

    PawMateRouter routerOf(WidgetTester tester) => PawMateScope.of(tester.element(find.byType(MainShell)));

    Finder verticalScrollable([Finder? within]) {
      final pred = find.byWidgetPredicate(
        (w) => w is Scrollable && (w.axisDirection == AxisDirection.down || w.axisDirection == AxisDirection.up),
        description: 'vertical Scrollable',
      );
      return within == null ? pred : find.descendant(of: within, matching: pred);
    }

    Future<void> scrollTo(WidgetTester tester, Finder target, {Finder? scrollable, double delta = 220}) async {
      final scroller = scrollable ?? verticalScrollable().first;
      if (target.evaluate().isEmpty) {
        try {
          await tester.scrollUntilVisible(target, delta, scrollable: scroller);
        } on StateError {
          await tester.scrollUntilVisible(target, -delta, scrollable: scroller);
        }
      }
      await tester.ensureVisible(target.first);
      await tester.pumpAndSettle();
    }

    Future<void> tapVisible(WidgetTester tester, Finder target, {Finder? scrollable, double delta = 220}) async {
      await scrollTo(tester, target, scrollable: scrollable, delta: delta);
      await tester.tap(target.first);
      await tester.pumpAndSettle();
    }

    Future<void> switchTab(WidgetTester tester, String label) async {
      final navItem = find.descendant(of: find.byType(PawMateBottomNavBar), matching: find.text(label));
      await tester.tap(navItem);
      await tester.pumpAndSettle();
    }

    Future<void> openMyProfile(WidgetTester tester) async {
      final pill = find.descendant(of: find.byType(PawMateTopBar), matching: find.text('Profile'));
      await tester.tap(pill);
      await tester.pumpAndSettle();
    }

    Future<void> pickDemoIdentityFromDialog(WidgetTester tester, String identityLabel) async {
      final menu = find.ancestor(of: find.text('DEMO SETTINGS'), matching: find.byType(Material)).first;
      expect(find.descendant(of: menu, matching: find.text('Maya, 22')), findsOneWidget);
      expect(find.descendant(of: menu, matching: find.text('Lea, 29')), findsOneWidget);
      expect(find.descendant(of: menu, matching: find.text('Jonas, 25')), findsOneWidget);
      expect(find.descendant(of: menu, matching: find.textContaining('Clara')), findsNothing);
      await tester.tap(find.descendant(of: menu, matching: find.text(identityLabel)));
      await tester.pumpAndSettle();
      expect(routerOf(tester).currentTabIndex, PawMateTabs.discover);
    }

    Future<void> switchDemoViaProfile(WidgetTester tester, String identityLabel) async {
      if (find.byType(MyProfileScreen).evaluate().isEmpty) {
        await openMyProfile(tester);
      }
      await tapVisible(tester, find.text('Demo Settings'));
      await pickDemoIdentityFromDialog(tester, identityLabel);
    }

    Future<void> switchDemoViaTopBar(WidgetTester tester, String identityLabel) async {
      await tester.tap(find.descendant(of: find.byType(PawMateTopBar), matching: find.byIcon(Icons.pets)));
      await tester.pumpAndSettle();
      await pickDemoIdentityFromDialog(tester, identityLabel);
    }

    Future<void> enterField(WidgetTester tester, String label, String text, {Finder? within}) async {
      final field = within == null
          ? find.widgetWithText(TextField, label)
          : find.descendant(of: within, matching: find.widgetWithText(TextField, label));
      await scrollTo(tester, field);
      await tester.enterText(field, text);
      await tester.pumpAndSettle();
    }

    Finder cardContaining(String text) => find.ancestor(of: find.text(text).first, matching: find.byType(Card)).first;

    testWidgets('Journey 1: Discover -> Request -> Host Review -> Upcoming, Decline, Playdate Guard ($tag)', (
      tester,
    ) async {
      final store = await bootApp(tester);

      // Host link opens PublicProfileScreen without triggering WalkDetailsScreen.
      await tapVisible(tester, find.text('With Lea'));
      expect(find.byType(PublicProfileScreen), findsOneWidget);
      expect(find.byType(WalkDetailsScreen), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Maya filters Discover for shared walks without a dog and requests Lea's walk with Milo.
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Walks'));
      await tapVisible(tester, find.widgetWithText(FilterChip, 'Come without a dog'));
      expect(find.text('Milo, 3'), findsOneWidget);
      expect(find.text('Lousberg'), findsNothing); // Jonas's dog playdate hidden.

      await tapVisible(tester, find.descendant(of: cardContaining('Milo, 3'), matching: find.text('View walk')));
      expect(find.byType(WalkDetailsScreen), findsOneWidget);
      await tester.tap(find.text('Request to join'));
      await tester.pumpAndSettle();

      // Lands on My Walks -> Upcoming showing Pending.
      expect(routerOf(tester).currentTabIndex, PawMateTabs.myWalks);
      await scrollTo(tester, find.text('Milo · Westpark'));
      expect(find.descendant(of: cardContaining('Milo · Westpark'), matching: find.text('Pending')), findsOneWidget);

      // Switch to Lea via Profile -> Demo Settings.
      await switchDemoViaProfile(tester, 'Lea, 29');
      expect(find.descendant(of: find.byType(PawMateBottomNavBar), matching: find.text('2')), findsOneWidget);

      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('Requests'));

      // Review Maya's incoming request on walk_1 and Accept.
      await scrollTo(tester, find.text('Maya, 22'));
      await tapVisible(tester, find.descendant(of: cardContaining('Maya, 22'), matching: find.text('Review request')));
      expect(find.byType(RequestReviewScreen), findsOneWidget);
      expect(find.text('Brings a dog: No'), findsOneWidget);
      await tapVisible(tester, find.text('Accept request'));
      expect(store.walkById('walk_1')!.confirmedGuestId, 'user_maya');
      expect(store.pendingIncomingCount, 1);

      // Decline Clara's seeded request on walk_5 and confirm walk reopens.
      await scrollTo(tester, find.text('Clara, 24'));
      await tapVisible(tester, find.descendant(of: cardContaining('Clara, 24'), matching: find.text('Review request')));
      expect(find.byType(RequestReviewScreen), findsOneWidget);
      await tapVisible(tester, find.text('Decline'));
      expect(store.walkById('walk_5')!.isOpen, isTrue);
      expect(store.pendingIncomingCount, 0);

      // Switch back to Maya -> Confirmed in My Walks -> Upcoming.
      await switchDemoViaProfile(tester, 'Maya, 22');
      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('Upcoming'));
      await scrollTo(tester, find.text('Milo · Westpark'));
      expect(find.descendant(of: cardContaining('Milo · Westpark'), matching: find.text('Confirmed')), findsOneWidget);

      // Playdate guard (Screen 03): Maya views Jonas's Dog Playdate -> callout -> Find walks without a dog.
      await switchTab(tester, 'Discover');
      await tapVisible(tester, find.widgetWithText(FilterChip, 'Bring your dog'));
      expect(find.text('Nala, 2'), findsOneWidget);
      await tapVisible(tester, find.descendant(of: cardContaining('Nala, 2'), matching: find.text('View walk')));
      expect(find.byType(WalkDetailsScreen), findsOneWidget);
      expect(find.text('This walk is for two dog owners.'), findsOneWidget);

      await tester.tap(find.text('Find walks without a dog'));
      await tester.pumpAndSettle();
      expect(routerOf(tester).currentTabIndex, PawMateTabs.discover);
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Come without a dog')).selected, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 2: Host Validation & Publish -> Live Visibility ($tag)', (tester) async {
      final store = await bootApp(tester);

      // Switch to Lea via top-bar brand switcher.
      await switchDemoViaTopBar(tester, 'Lea, 29');
      await switchTab(tester, 'Host');
      expect(find.text('Host a walk'), findsOneWidget);

      // Pick a public location via MapLocationPickerSheet.
      await tapVisible(tester, find.byTooltip('Pick on Map'));
      expect(find.text('Choose a public meeting point'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pin_hangeweiher')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use this spot'));
      await tester.pumpAndSettle();

      // Choose 00:00 today (always in the past) via time picker and verify validation blocks publish.
      final beforeWalks = store.walksHostedBy('user_lea').length;
      await tapVisible(tester, find.text('Time (24-hour)'));
      await tester.tap(find.byTooltip('Switch to text input mode'));
      await tester.pumpAndSettle();
      final timeFields = find.byType(TextFormField);
      await tester.enterText(timeFields.at(0), '00');
      await tester.enterText(timeFields.at(1), '00');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Publish walk'));
      expect(find.text('Pick a date and time in the future.'), findsOneWidget);
      expect(store.walksHostedBy('user_lea').length, beforeWalks);

      // Select valid future time (+2 days), add note, and publish.
      await tapVisible(tester, find.text('+2 days'), delta: -220);
      await enterField(tester, 'Note for walkers', 'Duck pond stroll at Hangeweiher!');
      await tapVisible(tester, find.text('Publish walk'));
      expect(find.textContaining('Walk published for'), findsOneWidget);
      expect(store.walksHostedBy('user_lea').length, beforeWalks + 1);

      // Visible in Lea's My Walks.
      await tapVisible(tester, find.text('View in My Walks'));
      expect(routerOf(tester).currentTabIndex, PawMateTabs.myWalks);
      await scrollTo(tester, find.text('Milo · Hangeweiher'));
      expect(find.text('Milo · Hangeweiher'), findsOneWidget);

      // Switch to Maya -> visible in Discover, Map, and Lea's PublicProfileScreen.
      await switchDemoViaTopBar(tester, 'Maya, 22');
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Walks'));
      await scrollTo(tester, find.text('Hangeweiher'));
      expect(find.text('Hangeweiher'), findsWidgets);

      await switchTab(tester, 'Map');
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Walks'));
      expect(find.byKey(const ValueKey('pin_hangeweiher')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pin_hangeweiher')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Shared walk with Milo'), findsOneWidget);

      await switchTab(tester, 'Discover');
      await tapVisible(tester, find.text('With Lea'), delta: -220);
      expect(find.byType(PublicProfileScreen), findsOneWidget);
      await scrollTo(tester, find.text('Walk at Hangeweiher'));
      expect(find.text('Walk at Hangeweiher'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 3: History -> Add Memory -> Memories & PawDex -> Snapshot Preservation ($tag)', (
      tester,
    ) async {
      final store = await bootApp(tester);

      // Maya opens My Walks -> History and taps Add Memory on Barnaby's completed walk.
      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('History'));
      await scrollTo(tester, find.text('Barnaby · Elisengarten'));
      await tapVisible(
        tester,
        find.descendant(of: cardContaining('Barnaby · Elisengarten'), matching: find.text('Add Memory')),
      );

      final sheet = find.byType(MemoryEditorSheet);
      expect(sheet, findsOneWidget);
      final sheetScroll = verticalScrollable(sheet).first;

      // Mood-required validation blocks save without a mood.
      await tapVisible(tester, find.text('Save memory'), scrollable: sheetScroll);
      expect(find.text('Choose a feeling before saving.'), findsOneWidget);
      expect(store.memoryFor(MemoryTargetKind.walk, 'walk_past_2'), isNull);

      // Pick mood + enter note -> save.
      await tapVisible(tester, find.text('Amazing'), scrollable: sheetScroll, delta: -200);
      await tester.enterText(
        find.descendant(of: sheet, matching: find.byType(TextField)),
        'Barnaby chased golden leaves!',
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Save memory'), scrollable: sheetScroll);
      expect(find.byType(MemoryEditorSheet), findsNothing);

      // Verify postcard & PawDex entry in Memories.
      await switchTab(tester, 'Memories');
      expect(find.text('Paw Memories'), findsOneWidget);
      await scrollTo(tester, find.text("PawDex — Dogs You've Met"));
      expect(find.text('Milo'), findsWidgets);
      expect(find.text('Barnaby'), findsWidgets);

      await scrollTo(tester, find.text('Barnaby chased golden leaves!'));
      expect(find.text('Barnaby chased golden leaves!'), findsOneWidget);

      // Edit Milo's memory postcard.
      await scrollTo(tester, find.text('A walk with Milo'), delta: -220);
      await tapVisible(tester, find.descendant(of: cardContaining('A walk with Milo'), matching: find.text('Edit')));
      final editSheet = find.byType(MemoryEditorSheet);
      final editScroll = verticalScrollable(editSheet).first;
      await tester.enterText(
        find.descendant(of: editSheet, matching: find.byType(TextField)),
        'Milo carried the biggest stick in Westpark!',
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Save memory'), scrollable: editScroll);
      await scrollTo(tester, find.text('Milo carried the biggest stick in Westpark!'));
      expect(find.text('Milo carried the biggest stick in Westpark!'), findsOneWidget);

      // Switch to Lea and remove Milo.
      await switchDemoViaTopBar(tester, 'Lea, 29');
      await openMyProfile(tester);
      await tapVisible(tester, find.text('Edit Dog'));
      await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Remove dog'));
      await tester.tap(find.widgetWithText(FilledButton, 'Remove dog'));
      await tester.pumpAndSettle();
      expect(store.dogById('dog_milo')!.isRemoved, isTrue);

      // Switch back to Maya -> Milo's Memory postcard and History snapshot still show Milo!
      await switchDemoViaProfile(tester, 'Maya, 22');
      await switchTab(tester, 'Memories');
      await scrollTo(tester, find.text('Milo carried the biggest stick in Westpark!'));
      expect(find.text('A walk with Milo'), findsWidgets);
      expect(find.text('Milo carried the biggest stick in Westpark!'), findsOneWidget);

      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('History'));
      await scrollTo(tester, find.text('Milo · Westpark'));
      expect(find.text('Milo · Westpark'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 4: Edit Profile & Edit Dog Validation, Prefill, Discard Dialog ($tag)', (tester) async {
      final store = await bootApp(tester);

      // Maya -> Edit Profile validation.
      await openMyProfile(tester);
      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);

      await enterField(tester, 'Display name *', '');
      await enterField(tester, 'Age · 18+', '16');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Display name is required.'), findsOneWidget);
      expect(find.text('You must be 18 or older.'), findsOneWidget);
      expect(store.activeUser.displayName, 'Maya');

      // Valid save + reopen prefill check.
      await enterField(tester, 'Display name *', 'Maya K.');
      await enterField(tester, 'Age · 18+', '23');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(find.byType(MyProfileScreen), findsOneWidget);
      expect(find.text('Profile saved!'), findsOneWidget);
      expect(find.text('Maya K., 23'), findsOneWidget);

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.widgetWithText(TextField, 'Display name *')).controller!.text, 'Maya K.');
      expect(tester.widget<TextField>(find.widgetWithText(TextField, 'Age · 18+')).controller!.text, '23');

      // Dirty edit -> DiscardChangesDialog: Keep editing, then Discard.
      await enterField(tester, 'Display name *', 'Unsaved Maya');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(MyProfileScreen), findsOneWidget);
      expect(store.activeUser.displayName, 'Maya K.');

      // Switch to Lea -> Edit Dog validation, prefill, and DiscardChangesDialog.
      await tapVisible(tester, find.text('Demo Settings'));
      await tester.tap(find.text('Lea, 29'));
      await tester.pumpAndSettle();

      await openMyProfile(tester);
      await tapVisible(tester, find.text('Edit Dog'));
      expect(find.byType(DogFormScreen), findsOneWidget);
      expect(tester.widget<TextField>(find.widgetWithText(TextField, 'Dog name *')).controller!.text, 'Milo');

      await enterField(tester, 'Dog name *', '');
      await enterField(tester, 'Age (years)', '40');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Dog name is required.'), findsOneWidget);
      expect(find.text('Enter a valid age in years.'), findsOneWidget);

      await enterField(tester, 'Dog name *', 'Milo Bean');
      await enterField(tester, 'Age (years)', '4');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(find.text('Milo Bean updated'), findsOneWidget);

      await tapVisible(tester, find.text('Edit Dog'));
      expect(tester.widget<TextField>(find.widgetWithText(TextField, 'Dog name *')).controller!.text, 'Milo Bean');
      expect(tester.widget<TextField>(find.widgetWithText(TextField, 'Age (years)')).controller!.text, '4');

      await enterField(tester, 'Dog name *', 'Unsaved Dog');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(DogFormScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(MyProfileScreen), findsOneWidget);
      expect(store.dogById('dog_milo')!.name, 'Milo Bean');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 5: Remove Dog -> Cancellation Notice -> Add Dog Empty State ($tag)', (tester) async {
      final store = await bootApp(tester);

      // Maya requests Lea's walk_1 and offers on Lea's sit_1.
      await tapVisible(tester, find.descendant(of: cardContaining('Milo, 3'), matching: find.text('View walk')));
      await tester.tap(find.text('Request to join'));
      await tester.pumpAndSettle();

      await switchTab(tester, 'Discover');
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Babysitting'));
      await tapVisible(tester, find.text('2h Afternoon Study-Friendly Sit for Milo'));
      expect(find.byType(BabysitDetailsScreen), findsOneWidget);
      await tester.tap(find.text('Offer to Babysit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send offer'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Lea removes Milo via Screen 17 confirmation dialog.
      await switchDemoViaTopBar(tester, 'Lea, 29');
      await openMyProfile(tester);
      await tapVisible(tester, find.text('Edit Dog'));
      await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Remove dog'));
      expect(find.text('Remove Milo from your profile?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove dog'));
      await tester.pumpAndSettle();

      // Lea sees empty dogs state in Profile and Screen 04 Host - Without Dog.
      expect(find.text('Milo removed from your profile'), findsOneWidget);
      await scrollTo(tester, find.text('No dogs added yet'));
      expect(find.text('Add Dog'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await switchTab(tester, 'Host');
      expect(find.text('HOSTING ON PAWMATE'), findsOneWidget);
      expect(find.text('Want to host a walk?'), findsOneWidget);

      // Switch to Maya -> sees CancellationNotices in My Walks.
      await switchDemoViaTopBar(tester, 'Maya, 22');
      await switchTab(tester, 'My Walks');
      expect(store.noticesForActiveUser.length, greaterThanOrEqualTo(2));
      expect(find.textContaining('Milo is no longer available'), findsWidgets);

      // Switch back to Lea -> Add a dog via Host CTA (starts empty) -> hosting restored, old cancelled stay cancelled.
      await switchDemoViaTopBar(tester, 'Lea, 29');
      await switchTab(tester, 'Host');
      await tapVisible(tester, find.text('Add a dog in Profile'));
      expect(find.byType(DogFormScreen), findsOneWidget);
      expect(find.text('Add Dog'), findsOneWidget);
      expect(tester.widget<TextField>(find.widgetWithText(TextField, 'Dog name *')).controller!.text, isEmpty);
      expect(find.text('Remove dog'), findsNothing);

      await enterField(tester, 'Dog name *', 'Pepper');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(find.text('Host a walk'), findsOneWidget);
      expect(find.text('Pepper'), findsWidgets);
      expect(store.walkById('walk_1')!.cancelled, isTrue);
      expect(store.babysitById('sit_1')!.cancelled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 6: Community Dog Gatherings / Events ($tag)', (tester) async {
      final store = await bootApp(tester);

      // Switch to Jonas -> Host -> Event -> publish a Community Dog Gathering.
      await switchDemoViaTopBar(tester, 'Jonas, 25');
      await switchTab(tester, 'Host');
      await tester.tap(find.text('Event'));
      await tester.pumpAndSettle();
      expect(find.text('Host a gathering'), findsOneWidget);

      await enterField(tester, 'Event title', 'Aachen Autumn Paw Picnic');
      await tapVisible(tester, find.byTooltip('Pick on Map'));
      await tester.tap(find.byKey(const ValueKey('pin_kurpark_main')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use this spot'));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('+2 days'));
      await tapVisible(tester, find.text('Publish gathering'));
      expect(find.textContaining('Aachen Autumn Paw Picnic'), findsOneWidget);
      expect(store.eventsHostedBy('user_jonas').any((e) => e.title == 'Aachen Autumn Paw Picnic'), isTrue);

      // Switch to Maya -> browse Events in Discover -> open EventDetailsScreen -> Join gathering.
      await switchDemoViaTopBar(tester, 'Maya, 22');
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Events'));
      await scrollTo(tester, find.text('Aachen Autumn Paw Picnic'));
      await tapVisible(
        tester,
        find.descendant(of: cardContaining('Aachen Autumn Paw Picnic'), matching: find.text('View gathering')),
      );

      expect(find.byType(EventDetailsScreen), findsOneWidget);
      expect(find.text('0 / 8 going · 8 spots left'), findsOneWidget);
      await tester.tap(find.text('Join gathering'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 8 going · 7 spots left'), findsOneWidget);
      expect(find.text('Going ✓'), findsOneWidget);

      // Event appears in Maya's My Walks -> Upcoming.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await switchTab(tester, 'My Walks');
      await scrollTo(tester, find.text('Aachen Autumn Paw Picnic'));
      expect(find.text('Aachen Autumn Paw Picnic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 7: Interactive Aachen PawMap ($tag)', (tester) async {
      await bootApp(tester);

      await switchTab(tester, 'Map');
      expect(find.text('Near Campus'), findsOneWidget);

      // Toggle map layer filters & "No dog needed".
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Dog Spots'));
      expect(find.byKey(const ValueKey('pin_ponttor_cafe')), findsOneWidget);
      expect(find.byKey(const ValueKey('pin_kaiserplatz_water')), findsOneWidget);

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Walks'));
      expect(find.byKey(const ValueKey('pin_lousberg_belvedere')), findsOneWidget);

      await tapVisible(tester, find.widgetWithText(FilterChip, 'No dog needed'));
      expect(find.byKey(const ValueKey('pin_lousberg_belvedere')), findsNothing); // Playdate filtered out.

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Events'));
      expect(find.byKey(const ValueKey('pin_rwth_melaten')), findsOneWidget);
      expect(find.byKey(const ValueKey('pin_frankenberger')), findsNothing); // Owners-only social filtered out.

      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Babysitting'));
      expect(find.byKey(const ValueKey('pin_elisengarten')), findsOneWidget);

      // Tap Westpark pin on Walks layer -> slide-up preview card with campus distance & walking loop -> open details.
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Walks'));
      await tester.tap(find.byKey(const ValueKey('pin_westpark_main')));
      await tester.pumpAndSettle();

      final westpark = spotById('westpark_main');
      expect(find.byKey(const ValueKey('spot_panel')), findsOneWidget);
      expect(find.textContaining('${westpark.campusWalkMinutes} min walk from campus'), findsOneWidget);
      expect(find.text('Show walking loop'), findsOneWidget);
      await tester.tap(find.text('Show walking loop'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Shared walk with Milo'));
      await tester.pumpAndSettle();
      expect(find.byType(WalkDetailsScreen), findsOneWidget);
      expect(find.text('Milo, 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Journey 8: Dog Babysitting / PawSit & Live Pawsitive Check-Ins ($tag)', (tester) async {
      final store = await bootApp(tester);

      // Maya opens Trusted Student PawSitter Hub on Host -> Babysit, then opens Lea's open PawSit.
      await switchTab(tester, 'Host');
      await tester.tap(find.text('Babysit'));
      await tester.pumpAndSettle();
      expect(find.text('Trusted Student PawSitter Hub'), findsOneWidget);

      await tapVisible(tester, find.text('2h Afternoon Study-Friendly Sit for Milo'));
      expect(find.byType(BabysitDetailsScreen), findsOneWidget);
      await tester.tap(find.text('Offer to Babysit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send offer'));
      await tester.pumpAndSettle();
      expect(find.text('Offer Pending'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Switch to Lea -> My Walks -> Requests -> review Maya's sitter profile & Accept.
      await switchDemoViaTopBar(tester, 'Lea, 29');
      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('Requests'));
      await scrollTo(tester, find.text('2h Afternoon Study-Friendly Sit for Milo'));
      await tapVisible(
        tester,
        find.descendant(
          of: cardContaining('2h Afternoon Study-Friendly Sit for Milo'),
          matching: find.text('Review request'),
        ),
      );

      expect(find.byType(RequestReviewScreen), findsOneWidget);
      expect(find.text('Maya, 22'), findsOneWidget);
      expect(find.text('Puppy-Safe Sitter'), findsOneWidget);
      expect(find.text('Care type: Study-friendly sit'), findsOneWidget);
      await tapVisible(tester, find.text('Accept request'));
      expect(store.babysitById('sit_1')!.confirmedSitterId, 'user_maya');

      // Switch to Maya -> open confirmed PawSit -> toggle CareChecklist & post Pawsitive Check-In.
      await switchDemoViaTopBar(tester, 'Maya, 22');
      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('Upcoming'));
      await scrollTo(tester, find.text('2h Afternoon Study-Friendly Sit for Milo'));
      await tapVisible(
        tester,
        find.descendant(
          of: cardContaining('2h Afternoon Study-Friendly Sit for Milo'),
          matching: find.text('View details'),
        ),
      );

      expect(find.byType(BabysitDetailsScreen), findsOneWidget);
      expect(find.text('Confirmed Sitter'), findsOneWidget);
      await scrollTo(tester, find.text('0/4 checked'));
      await tapVisible(tester, find.widgetWithText(CheckboxListTile, 'Feeding instructions'));
      expect(find.text('1/4 checked'), findsOneWidget);

      await scrollTo(tester, find.text('Post check-in'));
      await enterField(
        tester,
        'e.g. Milo is napping happily 🐾',
        'Milo is snoozing happily next to my textbook!',
      );
      await tapVisible(tester, find.text('Post check-in'));
      expect(find.text('Milo is snoozing happily next to my textbook!'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Switch to Lea -> open same PawSit -> verify checklist & check-in appear live!
      await switchDemoViaTopBar(tester, 'Lea, 29');
      await switchTab(tester, 'My Walks');
      await tapVisible(tester, find.text('Upcoming'));
      await scrollTo(tester, find.text('2h Afternoon Study-Friendly Sit for Milo'));
      await tapVisible(
        tester,
        find.descendant(
          of: cardContaining('2h Afternoon Study-Friendly Sit for Milo'),
          matching: find.text('View details'),
        ),
      );

      expect(find.byType(BabysitDetailsScreen), findsOneWidget);
      await scrollTo(tester, find.text('1/4 checked'));
      expect(find.text('1/4 checked'), findsOneWidget);
      await scrollTo(tester, find.text('Milo is snoozing happily next to my textbook!'));
      expect(find.text('Milo is snoozing happily next to my textbook!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
