import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/screens/memories/memory_editor_sheet.dart';
import 'package:pawmate/screens/my_walks/request_review_screen.dart';
import 'package:pawmate/screens/shell/pawmate_router.dart';

Future<void> _pumpApp(WidgetTester tester, InMemoryPawMateStore store, {Size size = const Size(393, 852)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(PawMateApp(repository: store));
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String tabLabel) async {
  await tester.tap(find.text(tabLabel).last);
  await tester.pumpAndSettle();
}

Future<void> _scrollToAndTap(WidgetTester tester, Finder finder, {Finder? scrollable}) async {
  final list = scrollable ?? find.byType(Scrollable).first;
  await tester.scrollUntilVisible(finder, 180, scrollable: list);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('MyWalksScreen', () {
    testWidgets('Upcoming shows CancellationNotice dismiss and Leave/Cancel confirmation', (tester) async {
      final store = InMemoryPawMateStore();
      // Maya requests walk_1; Lea removes Milo to create CancellationNotices for Maya.
      store.requestWalk('walk_1');
      // Also RSVP to event_1 so Maya has an upcoming gathering to leave.
      store.rsvpEvent('event_1');
      store.switchDemoIdentity(DemoIdentity.lea);
      store.removeDog('dog_milo');
      store.switchDemoIdentity(DemoIdentity.maya);

      await _pumpApp(tester, store);
      await _openTab(tester, 'My Walks');

      expect(find.text('My Walks'), findsWidgets);
      expect(find.text('Good things to look forward to.'), findsOneWidget);
      expect(store.noticesForActiveUser, isNotEmpty);
      expect(find.text('Dismiss'), findsWidgets);

      // Dismiss one notice and confirm count drops.
      final initialNotices = store.noticesForActiveUser.length;
      await tester.tap(find.text('Dismiss').first);
      await tester.pumpAndSettle();
      expect(store.noticesForActiveUser.length, initialNotices - 1);

      // Scroll to upcoming event card and test Leave gathering confirmation dialog.
      await _scrollToAndTap(tester, find.text('Leave gathering'));
      expect(find.text('Leave this gathering?'), findsOneWidget);

      // Keep keeps the RSVP.
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(store.upcomingForActiveUser.any((u) => u.id == 'event_1'), isTrue);

      // Confirm actually leaves.
      await _scrollToAndTap(tester, find.text('Leave gathering'));
      await tester.tap(find.text('Leave gathering').last);
      await tester.pumpAndSettle();
      expect(store.upcomingForActiveUser.any((u) => u.id == 'event_1'), isFalse);

      // Now Maya has no upcoming activities → empty state with Discover walks CTA.
      await _scrollToAndTap(tester, find.text('Discover walks'));
      expect(find.text('Walks near campus are coming soon.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Requests shows live incoming badge, review entry, and outgoing withdraw', (tester) async {
      final store = InMemoryPawMateStore();
      // Maya starts with seeded sitreq_3_maya (confirmed) and adds a walk_1 request -> 2 outgoing requests.
      final req = store.requestWalk('walk_1', message: 'Excited to meet Milo!');
      expect(store.outgoingRequests.length, 2);

      await _pumpApp(tester, store);
      await _openTab(tester, 'My Walks');

      await tester.tap(find.text('Requests'));
      await tester.pumpAndSettle();
      expect(find.text('No incoming requests right now.'), findsOneWidget);
      expect(find.text('Withdraw'), findsWidgets);

      // Withdraw first outgoing request (walk_1 is soonest).
      await _scrollToAndTap(tester, find.text('Withdraw').first);
      expect(store.requestById(req.id)!.status, RequestStatus.withdrawn);
      expect(store.outgoingRequests.length, 1);

      // Withdraw remaining outgoing sit offer -> empty state shown.
      await _scrollToAndTap(tester, find.text('Withdraw').first);
      expect(store.outgoingRequests, isEmpty);
      expect(find.text('No outgoing requests right now.'), findsOneWidget);

      // Switch to Lea → sees incoming request badge (1) and Review request button.
      store.switchDemoIdentity(DemoIdentity.lea);
      await tester.pumpAndSettle();
      expect(store.pendingIncomingCount, 1);
      expect(find.text('Review request'), findsOneWidget);
      expect(find.textContaining('Barnaby would love to meet Milo!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('History preserves DogSnapshot after dog removal and toggles Add/Edit Memory', (tester) async {
      final store = InMemoryPawMateStore();
      // Lea removes Milo; Maya's historical walk_past_1 must still show Milo.
      store.switchDemoIdentity(DemoIdentity.lea);
      store.removeDog('dog_milo');
      store.switchDemoIdentity(DemoIdentity.maya);

      await _pumpApp(tester, store);
      await _openTab(tester, 'My Walks');

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      expect(find.text('Past activity'), findsOneWidget);
      // Milo is preserved from snapshot despite dog removal!
      expect(find.textContaining('Milo'), findsWidgets);
      expect(find.text('Completed'), findsWidgets);

      // walk_past_1 already has a memory → Edit Memory.
      await tester.scrollUntilVisible(find.text('Edit Memory'), 180, scrollable: find.byType(Scrollable).first);
      expect(find.text('Edit Memory'), findsOneWidget);

      // walk_past_2 (Barnaby) has no memory yet → Add Memory.
      await tester.scrollUntilVisible(
        find.text('Barnaby · Elisengarten'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(find.text('Add Memory'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('RequestReviewScreen', () {
    testWidgets('Accept request confirms walk and pops back', (tester) async {
      final store = InMemoryPawMateStore();
      store.switchDemoIdentity(DemoIdentity.lea);

      await _pumpApp(tester, store);
      await _openTab(tester, 'My Walks');
      await tester.tap(find.text('Requests'));
      await tester.pumpAndSettle();

      await _scrollToAndTap(tester, find.text('Review request'));

      expect(find.text('Request Review'), findsWidgets);
      expect(find.text('Clara, 24'), findsOneWidget);
      expect(find.text('Brings a dog: Yes (Barnaby)'), findsOneWidget);
      expect(find.text('Community Organizer'), findsOneWidget);

      await _scrollToAndTap(tester, find.text('Accept request'));

      expect(store.walkById('walk_5')!.confirmedGuestId, 'user_clara');
      expect(store.pendingIncomingCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Decline request updates status and unavailable guard blocks duplicate decisions', (tester) async {
      final store = InMemoryPawMateStore();
      store.switchDemoIdentity(DemoIdentity.lea);

      await _pumpApp(tester, store);
      await _openTab(tester, 'My Walks');
      await tester.tap(find.text('Requests'));
      await tester.pumpAndSettle();

      await _scrollToAndTap(tester, find.text('Review request'));
      await _scrollToAndTap(tester, find.text('Decline'));

      expect(store.requestById('req_walk5_clara')!.status, RequestStatus.declined);

      // Opening the already-declined request directly shows non-actionable guard.
      final context = tester.element(find.text('My Walks').first);
      context.router.openRequestReview(context, 'req_walk5_clara');
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Request declined'), 180, scrollable: find.byType(Scrollable).first);
      expect(find.text('Request declined'), findsOneWidget);
      expect(find.text('Accept request'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Cancelled activity shows Activity unavailable guard and babysit care type renders', (tester) async {
      final store = InMemoryPawMateStore();
      final offer = store.offerBabysit('sit_1', pitch: 'Happy to study beside Milo!');
      store.switchDemoIdentity(DemoIdentity.lea);

      await _pumpApp(tester, store);
      final navContext = tester.element(find.text('PawMate'));
      navContext.router.openRequestReview(navContext, offer.id);
      await tester.pumpAndSettle();

      expect(find.byType(RequestReviewScreen), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Accept request'), 180, scrollable: find.byType(Scrollable).first);
      expect(find.text('Care type: Study-friendly sit'), findsOneWidget);
      expect(find.text('Accept request'), findsOneWidget);

      // Cancel the babysit while viewing -> immediately updates to unavailable guard.
      store.cancelBabysit('sit_1');
      await tester.pumpAndSettle();

      expect(find.text('Activity unavailable'), findsOneWidget);
      expect(find.text('Accept request'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('MemoriesScreen & MemoryEditorSheet', () {
    testWidgets('Shows scrapbook stats, PawDex modal, Sunshine Shuffle, and Edit/Delete confirmation', (tester) async {
      final store = InMemoryPawMateStore();
      await _pumpApp(tester, store);
      await _openTab(tester, 'Memories');

      expect(find.text('YOUR PRIVATE SCRAPBOOK'), findsOneWidget);
      expect(find.text('Paw Memories'), findsOneWidget);
      expect(find.text('Walks completed'), findsOneWidget);
      expect(find.text('Dogs met'), findsOneWidget);
      expect(find.text('Minutes outdoors'), findsOneWidget);
      // Seeded Maya has 3 completed activities (25 + 15 + 60 = 100 min) and 3 dogs met.
      expect(find.text('100'), findsOneWidget);

      // Sunshine Moment Shuffle dialog.
      await _scrollToAndTap(tester, find.text('Remind me of a good moment'));
      expect(find.text('Sunshine Moment'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Sunshine Moment'), findsNothing);

      // PawDex strip & snapshot modal (survives dog removal).
      store.switchDemoIdentity(DemoIdentity.lea);
      store.removeDog('dog_milo');
      store.switchDemoIdentity(DemoIdentity.maya);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Walking Buddy'), 180, scrollable: find.byType(Scrollable).first);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
      await tester.pumpAndSettle();
      expect(find.text('Walking Buddy'), findsOneWidget);
      expect(find.text('Met 2x'), findsOneWidget);

      await tester.tap(find.text('Walking Buddy'));
      await tester.pumpAndSettle();
      expect(find.text('Golden Retriever · 3 yrs · Large'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Postcard Edit opens MemoryEditorSheet prefilled with existing note.
      await _scrollToAndTap(tester, find.text('Edit'));
      expect(find.byType(MemoryEditorSheet), findsOneWidget);
      expect(find.text('Milo tried to carry a stick twice his size!'), findsWidgets);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Postcard Delete confirmation: Keep preserves, Delete removes.
      await _scrollToAndTap(tester, find.text('Delete'));
      expect(find.text('Delete memory?'), findsOneWidget);
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(store.memoriesForActiveUser.length, 1);

      await _scrollToAndTap(tester, find.text('Delete'));
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(store.memoriesForActiveUser, isEmpty);
      expect(find.text('No postcards yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('MemoryEditorSheet validates mood, respects Cancel, and saves private memory', (tester) async {
      final store = InMemoryPawMateStore();
      await _pumpApp(tester, store);
      await _openTab(tester, 'My Walks');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      // Open Add Memory for walk_past_2 (Barnaby at Elisengarten).
      final ctx = tester.element(find.text('Past activity'));
      showMemoryEditorSheet(ctx, kind: MemoryTargetKind.walk, targetId: 'walk_past_2');
      await tester.pumpAndSettle();

      final sheet = find.byType(MemoryEditorSheet);
      expect(sheet, findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('YOUR REFLECTION')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Barnaby · Elisengarten')), findsOneWidget);

      // Saving without mood shows inline validation and does NOT mutate store.
      final sheetScroll = find.descendant(of: sheet, matching: find.byType(Scrollable)).first;
      await _scrollToAndTap(tester, find.text('Save memory'), scrollable: sheetScroll);
      expect(find.text('Choose a feeling before saving.'), findsOneWidget);
      expect(store.memoryFor(MemoryTargetKind.walk, 'walk_past_2'), isNull);

      // Cancel closes without saving even after entering a note.
      await tester.enterText(find.descendant(of: sheet, matching: find.byType(TextField)), 'Should not save');
      await _scrollToAndTap(tester, find.text('Cancel'), scrollable: sheetScroll);
      expect(store.memoryFor(MemoryTargetKind.walk, 'walk_past_2'), isNull);

      // Reopen, pick Amazing mood, enter note, and Save.
      showMemoryEditorSheet(ctx, kind: MemoryTargetKind.walk, targetId: 'walk_past_2');
      await tester.pumpAndSettle();
      final sheet2Scroll = find.descendant(of: sheet, matching: find.byType(Scrollable)).first;
      await _scrollToAndTap(tester, find.text('Amazing'), scrollable: sheet2Scroll);
      await tester.enterText(
        find.descendant(of: sheet, matching: find.byType(TextField)),
        'Barnaby made everyone smile!',
      );
      await _scrollToAndTap(tester, find.text('Save memory'), scrollable: sheet2Scroll);

      final saved = store.memoryFor(MemoryTargetKind.walk, 'walk_past_2');
      expect(saved, isNotNull);
      expect(saved!.mood, MemoryMood.amazing);
      expect(saved.note, 'Barnaby made everyone smile!');
      expect(tester.takeException(), isNull);
    });
  });

  group('Responsive layout safety', () {
    for (final size in const [Size(393, 852), Size(800, 600)]) {
      testWidgets(
        'Zero overflows across My Walks, Request Review, Memories, and Editor at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          final store = InMemoryPawMateStore();
          store.requestWalk('walk_1', message: 'Would love a calm walk!');
          store.switchDemoIdentity(DemoIdentity.lea);

          await _pumpApp(tester, store, size: size);
          await _openTab(tester, 'My Walks');
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Requests'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await _scrollToAndTap(tester, find.text('Review request').first);
          expect(tester.takeException(), isNull);

          await tester.pageBack();
          await tester.pumpAndSettle();

          await tester.scrollUntilVisible(find.text('History'), -200, scrollable: find.byType(Scrollable).first);
          await tester.tap(find.text('History'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Switch to Maya for Memories & MemoryEditorSheet.
          store.switchDemoIdentity(DemoIdentity.maya);
          await tester.pumpAndSettle();
          await _openTab(tester, 'Memories');
          expect(tester.takeException(), isNull);

          final ctx = tester.element(find.text('Paw Memories'));
          showMemoryEditorSheet(ctx, kind: MemoryTargetKind.walk, targetId: 'walk_past_1');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
