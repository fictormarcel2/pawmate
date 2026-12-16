import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/screens/profile/edit_profile_screen.dart';
import 'package:pawmate/screens/profile/my_profile_screen.dart';
import 'package:pawmate/screens/profile/public_profile_screen.dart';
import 'package:pawmate/screens/shell/main_shell.dart';
import 'package:pawmate/screens/shell/pawmate_router.dart';

void main() {
  for (final size in const [Size(393, 852), Size(800, 600)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    late InMemoryPawMateStore store;

    Future<PawMateRouter> boot(WidgetTester tester, [DemoIdentity who = DemoIdentity.maya]) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      store = InMemoryPawMateStore()..switchDemoIdentity(who);
      await tester.pumpWidget(PawMateApp(repository: store));
      await tester.pumpAndSettle();
      return PawMateScope.of(tester.element(find.byType(MainShell)));
    }

    BuildContext shellCtx(WidgetTester tester) => tester.element(find.byType(MainShell));

    Future<void> openProfile(WidgetTester tester, PawMateRouter router) async {
      router.openMyProfile(shellCtx(tester));
      await tester.pumpAndSettle();
    }

    Future<void> scrollTo(WidgetTester tester, Finder f) async {
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
    }

    Future<void> tapVisible(WidgetTester tester, Finder f) async {
      await scrollTo(tester, f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.widgetWithText(TextField, label);

    testWidgets('MyProfile shows header, My Dogs empty state, Demo Settings ($tag)', (tester) async {
      final router = await boot(tester);
      await openProfile(tester, router);
      expect(find.text('Maya, 22'), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);
      await scrollTo(tester, find.text('No dogs added yet'));
      expect(find.text('Add Dog'), findsOneWidget);
      await scrollTo(tester, find.text('Demo Settings'));
      expect(find.text('Manage demo profiles'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EditProfile validates, saves, prefills on reopen ($tag)', (tester) async {
      final router = await boot(tester);
      await openProfile(tester, router);
      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);

      await tester.enterText(field('Display name *'), '');
      await tester.enterText(field('Age · 18+'), '16');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Display name is required.'), findsOneWidget);
      expect(find.text('You must be 18 or older.'), findsOneWidget);
      expect(store.activeUser.displayName, 'Maya');

      await tester.enterText(field('Display name *'), 'Maya B');
      await tester.enterText(field('Age · 18+'), '23');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(find.text('Profile saved!'), findsOneWidget);
      expect(find.text('Maya B, 23'), findsOneWidget);
      expect(store.activeUser.age, 23);

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Maya B'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EditProfile dirty back asks Keep editing / Discard ($tag)', (tester) async {
      final router = await boot(tester);
      await openProfile(tester, router);
      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Display name *'), 'Changed');
      await tester.pump();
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
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(store.activeUser.displayName, 'Maya');
      expect(tester.takeException(), isNull);
    });

    testWidgets('PublicProfile: Lea shows Milo read-only sheet ($tag)', (tester) async {
      final router = await boot(tester);
      router.openPublicProfile(shellCtx(tester), 'user_lea');
      await tester.pumpAndSettle();
      expect(find.text('Lea, 29'), findsOneWidget);
      await tapVisible(tester, find.text('Milo'));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Edit Dog'), findsNothing);
      expect(find.text('Remove dog'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('PublicProfile: Maya hides My Dogs and Demo Settings ($tag)', (tester) async {
      await boot(tester, DemoIdentity.lea);
      Navigator.of(shellCtx(tester))
          .push(MaterialPageRoute<void>(builder: (_) => const PublicProfileScreen(userId: 'user_maya')));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('Upcoming walks & events'));
      expect(find.text('My Dogs'), findsNothing);
      expect(find.text('Demo Settings'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Add Dog starts empty, restores hosting, keeps cancelled walks ($tag)', (tester) async {
      final router = await boot(tester, DemoIdentity.lea);
      store.removeDog('dog_milo');
      expect(store.activeUserHasDog, isFalse);
      await openProfile(tester, router);
      await tapVisible(tester, find.text('Add Dog'));
      expect(find.text('Remove dog'), findsNothing);
      expect(tester.widget<TextField>(field('Dog name *')).controller!.text, isEmpty);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Dog name is required.'), findsOneWidget);

      await tester.enterText(field('Dog name *'), 'Pepper');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();
      expect(find.text('Pepper added to your profile'), findsOneWidget);
      expect(store.activeUserHasDog, isTrue);
      expect(store.walkById('walk_1')!.cancelled, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Edit Dog prefill, validation, Keep vs Remove ($tag)', (tester) async {
      final router = await boot(tester, DemoIdentity.lea);
      await openProfile(tester, router);
      await tapVisible(tester, find.text('Edit Dog'));
      expect(find.text('Edit Dog Profile'), findsOneWidget);
      expect(tester.widget<TextField>(field('Dog name *')).controller!.text, 'Milo');

      await tester.enterText(field('Age (years)'), '40');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid age in years.'), findsOneWidget);
      expect(store.dogById('dog_milo')!.ageYears, isNot(40));

      final removeBtn = find.widgetWithText(OutlinedButton, 'Remove dog');
      await tapVisible(tester, removeBtn);
      expect(find.text('Remove Milo from your profile?'), findsOneWidget);
      await tester.tap(find.text('Keep Milo'));
      await tester.pumpAndSettle();
      expect(store.dogById('dog_milo')!.isRemoved, isFalse);

      await tapVisible(tester, removeBtn);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove dog'));
      await tester.pumpAndSettle();
      expect(find.byType(MyProfileScreen), findsOneWidget);
      expect(find.text('Milo removed from your profile'), findsOneWidget);
      expect(store.dogById('dog_milo')!.isRemoved, isTrue);
      expect(store.walkById('walk_1')!.cancelled, isTrue);
      expect(store.walkById('walk_past_1')!.cancelled, isFalse);
      store.switchDemoIdentity(DemoIdentity.maya);
      expect(store.memoriesForActiveUser.single.dogSnapshot!.name, 'Milo');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Demo switcher: only 3 identities, X keeps, pick opens Discover ($tag)', (tester) async {
      final router = await boot(tester);
      router.switchTab(PawMateTabs.map);
      await openProfile(tester, router);
      await tapVisible(tester, find.text('Demo Settings'));
      expect(find.text('DEMO SETTINGS'), findsOneWidget);
      for (final s in ['Lea, 29', 'Jonas, 25', 'Student · no dog']) {
        expect(find.text(s), findsOneWidget);
      }
      expect(find.textContaining('Clara'), findsNothing);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('DEMO SETTINGS'), findsNothing);
      expect(store.activeIdentity, DemoIdentity.maya);
      expect(find.byType(MyProfileScreen), findsOneWidget);

      await tapVisible(tester, find.text('Demo Settings'));
      await tester.tap(find.text('Jonas, 25'));
      await tester.pumpAndSettle();
      expect(store.activeIdentity, DemoIdentity.jonas);
      expect(find.byType(MyProfileScreen), findsNothing);
      expect(router.currentTabIndex, PawMateTabs.discover);
      expect(tester.takeException(), isNull);
    });
  }
}
