import 'package:material_ui/material_ui.dart';

import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'create_babysit_form.dart';
import 'create_event_form.dart';
import 'create_walk_form.dart';
import 'student_sitter_hub.dart';

/// Tab 2 · Host. Body content only.
/// [initialSegment]: 0 = walk, 1 = event, 2 = PawSit.
class HostScreen extends StatefulWidget {
  const HostScreen({super.key, this.initialSegment = 0});
  final int initialSegment;

  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen> {
  late int _segment = widget.initialSegment.clamp(0, 2);

  @override
  void didUpdateWidget(HostScreen old) {
    super.didUpdateWidget(old);
    if (old.initialSegment != widget.initialSegment) _segment = widget.initialSegment.clamp(0, 2);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: PawMateColors.brandSky,
              selectedForegroundColor: Colors.white,
              backgroundColor: PawMateColors.skySoft,
            ),
            segments: const [
              ButtonSegment(value: 0, label: Text('Walk'), icon: Icon(Icons.pets)),
              ButtonSegment(value: 1, label: Text('Event'), icon: Icon(Icons.celebration)),
              ButtonSegment(value: 2, label: Text('Babysit'), icon: Icon(Icons.home)),
            ],
            selected: {_segment},
            onSelectionChanged: (s) => setState(() => _segment = s.first),
          ),
        ),
      ),
      Expanded(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final hasDog = store.activeUserHasDog;
            // Keyed per identity so form state never leaks across demo users.
            final key = ValueKey('${store.activeUserId}-$_segment-$hasDog');
            final child = switch (_segment) {
              0 => hasDog ? const CreateWalkForm() : const _HostWithoutDog(),
              1 => const CreateEventForm(),
              _ => hasDog ? const _OwnerBabysit() : const StudentSitterHub(),
            };
            return SingleChildScrollView(
              key: key,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Center(
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: child),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

/// Screen 04 · Host - Without Dog.
class _HostWithoutDog extends StatelessWidget {
  const _HostWithoutDog();

  @override
  Widget build(BuildContext context) {
    final router = context.router;
    return Column(children: [
      const SizedBox(height: 8),
      Text(
        'HOSTING ON PAWMATE',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: PawMateColors.oceanPrimary,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w800,
        ),
      ),
      IllustratedEmptyState(
        title: 'Want to host a walk?',
        message: "Hosting requires a dog profile. You can still join other people's walks anytime.",
        action: Column(children: [
          PrimaryButton(label: 'Discover walks', onPressed: () => router.switchTab(PawMateTabs.discover)),
          const SizedBox(height: 8),
          TextButton(onPressed: () => router.openAddDog(context), child: const Text('Add a dog in Profile')),
        ]),
      ),
    ]);
  }
}

/// Babysit segment for owners: listing composer + own sitter-card toggle.
class _OwnerBabysit extends StatelessWidget {
  const _OwnerBabysit();

  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    CreateBabysitForm(),
    Divider(height: 40),
    SitterProfileEditor(),
  ]);
}
