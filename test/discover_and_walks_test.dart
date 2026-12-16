import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/data/pawmate_repository.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/screens/discover/walk_details_screen.dart';
import 'package:pawmate/screens/profile/public_profile_screen.dart';
import 'package:pawmate/screens/shell/pawmate_router.dart';

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(393, 852), Size(800, 600)]) {
    testWidgets('Discover renders forecast, filters, categories, empty state and Quick Match at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await _setViewport(tester, size);
      final store = InMemoryPawMateStore();
      await tester.pumpWidget(PawMateApp(repository: store));
      await tester.pumpAndSettle();

      // Hero header & Today in Aachen forecast.
      final forecast = store.todayAachenForecast();
      expect(find.text('Aachen, Germany'), findsOneWidget);
      expect(find.text("Who's up for a walk?"), findsOneWidget);
      expect(find.text("No dog? You're welcome too."), findsOneWidget);
      expect(find.text(forecast.headline), findsOneWidget);
      expect(find.text('30-min Study Break Match'), findsOneWidget);

      // Default All category shows 4 open walks + 3 events + 2 open babysits = 9 open.
      expect(find.text('Activities near you'), findsOneWidget);
      expect(find.text('9 open'), findsOneWidget);
      expect(find.text('Milo, 3'), findsOneWidget);

      // Category pills switch counts cleanly.
      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Walks'));
      expect(find.text('Walks near you'), findsOneWidget);
      expect(find.text('4 walks'), findsOneWidget);

      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Events'));
      expect(find.text('Gatherings near you'), findsOneWidget);
      expect(find.text('3 events'), findsOneWidget);
      expect(find.text('Exam-Break Golden Sunshine Circle'), findsOneWidget);

      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Babysitting'));
      expect(find.text('PawSit requests near you'), findsOneWidget);
      expect(find.text('2 open'), findsOneWidget);
      expect(find.text('2h Afternoon Study-Friendly Sit for Milo'), findsOneWidget);

      await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'All'));
      expect(find.text('9 open'), findsOneWidget);

      // Feeling vibe tile toggles filtering on and off.
      await _tapVisible(tester, find.text('Quiet company').first);
      expect(find.text('Milo, 3'), findsOneWidget);
      expect(find.text('9 open'), findsNothing);
      await _tapVisible(tester, find.text('Quiet company').first);
      expect(find.text('9 open'), findsOneWidget);

      // Single-choice dog eligibility filter + independent 30-min filter -> empty state -> Clear filters.
      await _tapVisible(tester, find.widgetWithText(FilterChip, 'Come without a dog'));
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Come without a dog')).selected, isTrue);

      await _tapVisible(tester, find.widgetWithText(FilterChip, 'Bring your dog'));
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Come without a dog')).selected, isFalse);
      expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Bring your dog')).selected, isTrue);

      await _tapVisible(tester, find.widgetWithText(FilterChip, '30 min or less'));
      expect(find.text('No matching activities right now'), findsOneWidget);
      expect(find.text('Clear filters'), findsOneWidget);

      await _tapVisible(tester, find.text('Clear filters'));
      expect(find.text('9 open'), findsOneWidget);

      // 30-Min Study Break Quick Match sheet -> tap Barnaby -> opens WalkDetailsScreen.
      await _tapVisible(tester, find.text('30-min Study Break Match'));

      expect(find.text('Study Break Quick Match'), findsOneWidget);
      expect(find.text('Walk with Milo'), findsOneWidget);
      expect(find.text('Walk with Barnaby'), findsOneWidget);

      await tester.tap(find.text('Walk with Barnaby'));
      await tester.pumpAndSettle();

      expect(find.byType(WalkDetailsScreen), findsOneWidget);
      expect(find.text('Barnaby, 4'), findsOneWidget);
      expect(find.text('Elisengarten'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Discover host link opens PublicProfile without triggering WalkDetails', (tester) async {
    await _setViewport(tester, const Size(393, 852));
    final store = InMemoryPawMateStore();
    await tester.pumpWidget(PawMateApp(repository: store));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('With Lea').first);
    expect(find.byType(PublicProfileScreen), findsOneWidget);
    expect(find.byType(WalkDetailsScreen), findsNothing);

    // Pop back to Discover and open walk details via View walk button.
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('View walk').first);
    expect(find.byType(WalkDetailsScreen), findsOneWidget);
    expect(find.text('Milo, 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Shared walk request flow: Maya requests Milo walk and navigates to My Walks', (tester) async {
    await _setViewport(tester, const Size(393, 852));
    final store = InMemoryPawMateStore();
    await tester.pumpWidget(PawMateApp(repository: store));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('View walk').first);
    expect(find.byType(WalkDetailsScreen), findsOneWidget);
    expect(find.text('Milo, 3'), findsOneWidget);
    expect(find.text('Golden Retriever'), findsOneWidget);
    expect(find.text('Large • Medium energy'), findsOneWidget);
    expect(find.text('About Milo'), findsOneWidget);
    expect(find.text('Request to join'), findsOneWidget);

    await tester.tap(find.text('Request to join'));
    await tester.pumpAndSettle();

    // Request persisted as pending and router switched to My Walks tab.
    final req = store.walkById('walk_1')!.requestOf('user_maya');
    expect(req, isNotNull);
    expect(req!.status, RequestStatus.pending);

    final shellContext = tester.element(find.byType(NavigationBar));
    expect(PawMateScope.of(shellContext).currentTabIndex, PawMateTabs.myWalks);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Screen 03 Dog Playdate guard: Maya sees callout and Find walks without a dog filters Discover', (tester) async {
    await _setViewport(tester, const Size(393, 852));
    final store = InMemoryPawMateStore();
    await tester.pumpWidget(PawMateApp(repository: store));
    await tester.pumpAndSettle();

    // Filter to Bring your dog so Jonas & Nala's playdate (walk_2) is right on top.
    await _tapVisible(tester, find.widgetWithText(FilterChip, 'Bring your dog'));
    await _tapVisible(tester, find.text('View walk').first);

    expect(find.byType(WalkDetailsScreen), findsOneWidget);
    expect(find.text('Nala, 2'), findsOneWidget);
    expect(find.text('Dog playdate'), findsOneWidget);
    expect(find.text('This walk is for two dog owners.'), findsOneWidget);
    expect(find.text('Find walks without a dog'), findsOneWidget);
    expect(find.text('Request to join'), findsNothing);

    await tester.tap(find.text('Find walks without a dog'));
    await tester.pumpAndSettle();

    // Returned to Discover with "Come without a dog" active and "Bring your dog" cleared.
    expect(find.byType(WalkDetailsScreen), findsNothing);
    expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Come without a dog')).selected, isTrue);
    expect(tester.widget<FilterChip>(find.widgetWithText(FilterChip, 'Bring your dog')).selected, isFalse);

    // Switch to Lea (who has Milo) and verify she CAN request Nala's dog playdate.
    store.switchDemoIdentity(DemoIdentity.lea);
    await tester.pumpAndSettle();
    final shellContext = tester.element(find.byType(NavigationBar));
    PawMateScope.of(shellContext).openWalkDetails(shellContext, 'walk_2');
    await tester.pumpAndSettle();

    expect(find.text('Request with Milo'), findsOneWidget);
    expect(find.text('This walk is for two dog owners.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(393, 852), Size(800, 600)]) {
    testWidgets('WalkDetailsScreen icebreakers, MeetupChat quick status persistence, and cancellation at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await _setViewport(tester, size);
      final store = InMemoryPawMateStore();
      store.switchDemoIdentity(DemoIdentity.lea);
      await tester.pumpWidget(PawMateApp(repository: store));
      await tester.pumpAndSettle();

      final shellContext = tester.element(find.byType(NavigationBar));
      PawMateScope.of(shellContext).openWalkDetails(shellContext, 'walk_1');
      await tester.pumpAndSettle();

      expect(find.text("You're hosting this walk"), findsOneWidget);
      expect(find.text('Manage in My Walks'), findsOneWidget);

      // Scroll to Conversation starters & Meetup chat.
      final icebreakers = store.icebreakersForWalk('walk_1');
      expect(icebreakers, isNotEmpty);
      await tester.ensureVisible(find.text('Conversation starters'));
      await tester.pumpAndSettle();
      expect(find.text(icebreakers.first), findsOneWidget);

      // Tap quick meetup status chip and verify persistence in store and UI.
      final quickChip = kQuickMeetupStatuses.first;
      await _tapVisible(tester, find.text(quickChip));
      expect(
        store.messagesFor(MemoryTargetKind.walk, 'walk_1').any((m) => m.text == quickChip && m.isQuickStatus),
        isTrue,
      );
      expect(find.text('Lea: $quickChip'), findsOneWidget);

      // Cancel walk and verify sticky bottom updates reactively.
      store.cancelWalk('walk_1');
      await tester.pumpAndSettle();
      expect(find.text('This walk was cancelled'), findsOneWidget);
      expect(find.text('Manage in My Walks'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
