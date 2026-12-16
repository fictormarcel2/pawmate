import 'package:flutter_test/flutter_test.dart';
import 'package:pawmate/main.dart';
import 'package:pawmate/walks.dart';

void main() {
  const maya = Person.maya, lea = Person.lea, jonas = Person.jonas;
  test('One place, approval, withdrawal and cancellation', () {
    final db = LocalWalks();
    final w = db.discover(maya).first;
    expect(db.request(w, lea), false);
    expect(db.request(w, maya), true);
    expect(db.request(w, jonas), false);
    expect(db.review(w, maya, true), false);
    expect(db.review(w, lea, true), true);
    expect(w.reply(maya), Reply.confirmed);
    expect(db.withdraw(w, maya), true);
    expect(w.open, true);
    expect(db.cancel(w, lea), true);
    expect(w.open, false);
  });
  test('Playdates, validation and decline', () {
    final db = LocalWalks();
    expect(
      () => db.publish(maya, places.first, DateTime.now(), 15, true, ''),
      throwsArgumentError,
    );
    final w = db.publish(
      lea,
      places.first,
      DateTime.now().add(const Duration(days: 2)),
      25,
      true,
      '',
    );
    expect(db.request(w, maya), false);
    expect(db.request(w, jonas), true);
    expect(db.review(w, lea, false), true);
    expect(w.open, true);
  });
  test('Notes stay with participants', () {
    final db = LocalWalks();
    final w = db.mine(maya).first;
    db.save(w, maya, 'Big stick');
    expect(db.memory(w, lea), isNull);
    expect(db.memory(w, maya), 'Big stick');
    expect(() => db.save(w, jonas, 'No'), throwsStateError);
  });
  testWidgets('Student filters and requests a walk', (tester) async {
    await tester.pumpWidget(PawMate(data: LocalWalks()));
    await tester.tap(find.text('30 min or less'));
    await tester.pumpAndSettle();
    expect(find.text('View walk'), findsOneWidget);
    await tester.ensureVisible(find.text('View walk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View walk'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Request to join'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request to join'));
    await tester.pumpAndSettle();
    expect(find.text('Pending'), findsOneWidget);
    await tester.tap(find.text('Demo · Maya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demo · Lea').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmed'), findsOneWidget);
  });
}
