import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/screens/shell/main_shell.dart';
import 'package:pawmate/screens/shell/pawmate_router.dart';

Future<InMemoryPawMateStore> boot(WidgetTester tester, Size size, DemoIdentity who) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = InMemoryPawMateStore()..switchDemoIdentity(who);
  await tester.pumpWidget(PawMateApp(repository: store));
  await tester.pumpAndSettle();
  return store;
}

PawMateRouter routerOf(WidgetTester tester) => PawMateScope.of(tester.element(find.byType(MainShell)));

Future<void> tapIt(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Scrolls the details ListView until [f] is built and visible.
Future<void> scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    200,
    scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
  );
  await tester.pumpAndSettle();
}

Future<void> openHost(WidgetTester tester, [String segment = 'Walk']) async {
  await tester.tap(find.text('Host').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(segment).first);
  await tester.pumpAndSettle();
}

Future<void> pickSpotAndTomorrow(WidgetTester tester) async {
  await tapIt(tester, find.byType(DropdownButtonFormField<String>));
  await tester.tap(find.text('Westpark · Main entrance').last);
  await tester.pumpAndSettle();
  await tapIt(tester, find.text('Tomorrow'));
}

Future<void> enter(WidgetTester tester, String label, String text) async {
  final f = find.widgetWithText(TextField, label);
  await tester.ensureVisible(f);
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(393, 852), Size(800, 600)]) {
    final s = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('Screen 04 · Host without dog (Maya) $s', (tester) async {
      await boot(tester, size, DemoIdentity.maya);
      await openHost(tester);
      expect(find.text('HOSTING ON PAWMATE'), findsOneWidget);
      expect(find.text('Want to host a walk?'), findsOneWidget);
      expect(find.text('Add a dog in Profile'), findsOneWidget);
      await tapIt(tester, find.text('Discover walks'));
      expect(routerOf(tester).currentTabIndex, PawMateTabs.discover);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Screen 05 · Create walk validation + publish (Lea) $s', (tester) async {
      final store = await boot(tester, size, DemoIdentity.lea);
      final before = store.walksHostedBy('user_lea').length;
      await openHost(tester);
      expect(find.text('Host a walk'), findsOneWidget);
      await tapIt(tester, find.text('Publish walk'));
      expect(find.text('Choose a public meeting location.'), findsOneWidget);
      expect(find.text('Pick a date and time in the future.'), findsOneWidget);
      expect(store.walksHostedBy('user_lea').length, before);

      await pickSpotAndTomorrow(tester);
      await tapIt(tester, find.text('45 min'));
      expect(find.text('45 min · 🌿 Fresh air'), findsOneWidget); // live summary
      await tapIt(tester, find.text('Publish walk'));
      expect(find.text('View in My Walks'), findsOneWidget);
      expect(store.walksHostedBy('user_lea').length, before + 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CreateEventForm publishes a gathering (Maya) $s', (tester) async {
      final store = await boot(tester, size, DemoIdentity.maya);
      await openHost(tester, 'Event');
      await tapIt(tester, find.text('Publish gathering'));
      expect(find.text('Give your gathering a title.'), findsOneWidget);
      await enter(tester, 'Event title', 'Mensa study-break pack');
      await pickSpotAndTomorrow(tester);
      await tapIt(tester, find.text('Publish gathering'));
      expect(find.textContaining('is live'), findsOneWidget);
      final e = store.eventsHostedBy('user_maya').single;
      expect(e.welcomesNoDogGuests, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EventDetails join, capacity, leave (Maya) + host cancel (Lea) $s', (tester) async {
      final store = await boot(tester, size, DemoIdentity.maya);
      routerOf(tester).openEventDetails(tester.element(find.byType(MainShell)), 'event_1');
      await tester.pumpAndSettle();
      expect(find.text('3 / 8 going · 5 spots left'), findsOneWidget);
      await tester.tap(find.text('Join gathering'));
      await tester.pumpAndSettle();
      expect(find.text('4 / 8 going · 4 spots left'), findsOneWidget);
      expect(find.text('Going ✓'), findsOneWidget);
      await tester.tap(find.text('Leave gathering'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 8 going · 5 spots left'), findsOneWidget);

      // Owners-only social: Maya has no dog.
      Navigator.of(tester.element(find.text('Gathering'))).pop();
      await tester.pumpAndSettle();
      routerOf(tester).openEventDetails(tester.element(find.byType(MainShell)), 'event_3');
      await tester.pumpAndSettle();
      expect(find.text('This social is for dog owners.'), findsOneWidget);

      store.switchDemoIdentity(DemoIdentity.lea);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel gathering'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cancel gathering').last);
      await tester.pumpAndSettle();
      expect(store.eventById('event_3')!.cancelled, isTrue);
      expect(find.text('This gathering was cancelled'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('StudentSitterHub (Maya) → offer, withdraw $s', (tester) async {
      final store = await boot(tester, size, DemoIdentity.maya);
      await openHost(tester, 'Babysit');
      expect(find.text('Trusted Student PawSitter Hub'), findsOneWidget);
      expect(find.text('Available for Student PawSits'), findsOneWidget);
      await enter(tester, 'Sitter bio', 'Calm, careful, loves corgis.');
      await tapIt(tester, find.text('Save sitter card'));
      expect(find.text('Sitter card saved!'), findsOneWidget);
      expect(store.activeUser.sitterBio, 'Calm, careful, loves corgis.');

      await tapIt(tester, find.text('2h Afternoon Study-Friendly Sit for Milo'));
      await scrollTo(tester, find.text('Paw Care & Safety Handover Checklist'));
      await tester.tap(find.text('Offer to Babysit'));
      await tester.pumpAndSettle();
      expect(find.text('Calm, careful, loves corgis.'), findsWidgets); // pitch prefilled
      await tester.tap(find.text('Send offer'));
      await tester.pumpAndSettle();
      expect(find.text('Offer Pending'), findsOneWidget);
      expect(store.babysitById('sit_1')!.requestOf('user_maya')!.pitch, 'Calm, careful, loves corgis.');
      await tester.tap(find.text('Withdraw offer'));
      await tester.pumpAndSettle();
      expect(find.text('Offer to Babysit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('BabysitDetails confirmed sitter: checklist + check-in (Maya) $s', (tester) async {
      final store = await boot(tester, size, DemoIdentity.maya);
      routerOf(tester).openBabysitDetails(tester.element(find.byType(MainShell)), 'sit_3');
      await tester.pumpAndSettle();
      expect(find.text('Confirmed Sitter'), findsOneWidget);
      await scrollTo(tester, find.text('1/4 checked'));
      await scrollTo(tester, find.widgetWithText(CheckboxListTile, 'Leash rules'));
      await tapIt(tester, find.widgetWithText(CheckboxListTile, 'Leash rules'));
      expect(find.text('2/4 checked'), findsOneWidget);
      await scrollTo(tester, find.text('Post check-in'));
      await enter(tester, 'e.g. Milo is napping happily 🐾', 'Milo had his dinner!');
      await tapIt(tester, find.text('Post check-in'));
      expect(find.text('Milo had his dinner!'), findsOneWidget);
      expect(store.babysitById('sit_3')!.checkIns.single.authorId, 'user_maya');
      expect(tester.takeException(), isNull);
    });

    testWidgets('CreateBabysitForm requires safety checklist (Lea) $s', (tester) async {
      final store = await boot(tester, size, DemoIdentity.lea);
      final before = store.babysitsOwnedBy('user_lea').length;
      await openHost(tester, 'Babysit');
      await tapIt(tester, find.text('Publish PawSit'));
      expect(find.text('Fill in every care & safety item.'), findsOneWidget);
      await enter(tester, 'Listing title', 'Saturday morning sit');
      await pickSpotAndTomorrow(tester);
      await enter(tester, 'Feeding instructions', 'Kibble at 9');
      await enter(tester, 'Leash rules', 'Always leashed');
      await enter(tester, 'Allergies or triggers', 'Chicken');
      await enter(tester, 'Emergency contact', 'Lea (demo)');
      await tapIt(tester, find.text('Publish PawSit'));
      expect(find.textContaining('PawSit posted'), findsOneWidget);
      expect(store.babysitsOwnedBy('user_lea').length, before + 1);
      expect(tester.takeException(), isNull);
    });
  }
}
