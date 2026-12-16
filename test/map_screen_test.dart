import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/screens/discover/walk_details_screen.dart';
import 'package:pawmate/widgets/mini_map_card.dart';

Finder pin(String id) => find.byKey(ValueKey('pin_$id'));

Future<InMemoryPawMateStore> openMap(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = InMemoryPawMateStore();
  await tester.pumpWidget(PawMateApp(repository: store));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Map').last);
  await tester.pumpAndSettle();
  return store;
}

Set<String> visiblePins(WidgetTester tester) => {
  for (final s in kAachenSpots)
    if (pin(s.id).evaluate().isNotEmpty) s.id,
};

void main() {
  for (final size in const [Size(393, 852), Size(800, 600)]) {
    testWidgets('renders pins and controls at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      await openMap(tester, size);
      expect(visiblePins(tester), {for (final s in kAachenSpots) s.id});
      expect(find.text('Near Campus'), findsOneWidget);
      expect(find.text('Reset View'), findsOneWidget);
      expect(find.textContaining('open activities'), findsOneWidget);

      await tester.tap(find.text('Near Campus'));
      await tester.pumpAndSettle();
      expect(find.textContaining('min walk from campus'), findsOneWidget);
      await tester.tap(find.text('Reset View'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('filters update visible pins', (tester) async {
    final store = await openMap(tester, const Size(393, 852));
    Future<void> filter(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await filter('Walks');
    expect(visiblePins(tester), store.discoverWalks.map((w) => w.spotId).toSet());
    await filter('Events');
    expect(visiblePins(tester), store.upcomingEvents.map((e) => e.spotId).toSet());
    await filter('Babysitting');
    expect(visiblePins(tester), store.openBabysits.map((b) => b.spotId).toSet());
    await filter('Dog Spots');
    expect(visiblePins(tester), {'westpark_meadow', 'rwth_melaten', 'ponttor_cafe', 'kaiserplatz_water'});

    await filter('Walks');
    await filter('No dog needed');
    expect(
      visiblePins(tester),
      store.discoverWalks.where((w) => w.type != InvitationType.dogPlaydate).map((w) => w.spotId).toSet(),
    );
    await filter('Events');
    expect(visiblePins(tester), store.upcomingEvents.where((e) => e.welcomesNoDogGuests).map((e) => e.spotId).toSet());
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a pin opens preview and navigates to details', (tester) async {
    final store = await openMap(tester, const Size(393, 852));
    await tester.tap(find.text('Walks'));
    await tester.pumpAndSettle();
    final walk = store.discoverWalks.firstWhere(
      (w) => spotById(w.spotId).trailPoints.isNotEmpty,
      orElse: () => store.discoverWalks.first,
    );
    final spot = spotById(walk.spotId);

    await tester.tap(pin(spot.id));
    await tester.pumpAndSettle();
    expect(find.text('${spot.neighborhood} · ${spot.campusWalkMinutes} min walk from campus'), findsOneWidget);
    if (spot.trailPoints.isNotEmpty) {
      expect(find.text('Show walking loop'), findsOneWidget);
      await tester.tap(find.text('Show walking loop'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.textContaining('with ${walk.hostDogSnapshot.name}').first);
    await tester.pumpAndSettle();
    expect(find.byType(WalkDetailsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picker sheet returns the spot tapped on the map', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await MapLocationPickerSheet.show(context),
              child: const Text('pick'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    expect(pin('ponttor_cafe'), findsNothing); // not a public meeting point

    await tester.tap(pin('kurpark_main'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use this spot'));
    await tester.pumpAndSettle();
    expect(result, 'kurpark_main');
  });
}
