# PawMate

Flutter coursework prototype for FH Aachen. All people, meetings and notes are simulated locally. No accounts, network, location permissions or database are needed to try the flows. Closing and restarting the app resets the data.

## Start

From this directory with Flutter 3.50.0 and Dart 3.14 or compatible dependencies installed, run

```sh
flutter pub get
flutter run -d chrome
```

For a phone or emulator, use `flutter devices` then `flutter run -d <device-id>`.

## Walkthrough

1. Start as Maya. Filter to 30 minutes or less. View Milo's walk and request to join.
2. On My walks, use the Demo menu to switch to Lea. Accept Maya. Switch back to Maya to check confirmation.
3. Scroll to yesterday's walk. Add a memory and switch to Lea to see that her Memories list is separate.
4. As Lea, host a new walk for tomorrow with Bring your dog selected. Switch to Jonas, select Discover and request with Nala. Switch to Lea in My walks to review.
5. Try declining, withdrawing or cancelling. To reset, perform a full restart.

## Development

- `lib/main.dart` contains the Material interface, navigation, host form and profile switcher.
- `lib/walks.dart` contains the WalkRepository contract, LocalWalks implementation and sample records. Reads and writes are synchronous for this prototype. Remote storage would need asynchronous loading and errors as well as real access controls.
- `test/widget_test.dart` exercises the state transitions and student-to-host flow. Run `flutter test` and `flutter analyze` before merging.

There is one active request per outing. A request temporarily hides the outing from Discover. Withdrawal or decline frees the place. Completed walks use the scheduled end time and confirmed status as a stand-in for attendance. Private notes are filtered by demo profile, and the profile switcher provides no authentication. Meeting points are illustrative. Do not use the prototype to arrange actual meetings.
