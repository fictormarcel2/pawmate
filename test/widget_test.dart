import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawmate/app.dart';
import 'package:pawmate/data/in_memory_pawmate_store.dart';
import 'package:pawmate/models/models.dart';
import 'package:pawmate/widgets/primitives.dart';

void main() {
  for (final size in const [Size(393, 852), Size(800, 600)]) {
    testWidgets('boots into the 5-tab shell at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final store = InMemoryPawMateStore();
      await tester.pumpWidget(PawMateApp(repository: store));
      await tester.pumpAndSettle();

      for (final tab in ['Discover', 'Map', 'Host', 'My Walks', 'Memories']) {
        expect(find.text(tab), findsWidgets);
      }
      expect(find.text('PawMate'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      for (final tab in ['Map', 'Host', 'My Walks', 'Memories', 'Discover']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
      }

      // Lea has a seeded pending request → My Walks badge shows 1.
      store.switchDemoIdentity(DemoIdentity.lea);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(PawMateBottomNavBar), matching: find.text('1')),
        findsOneWidget,
      );

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('My profile'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
