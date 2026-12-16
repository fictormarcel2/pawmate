import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'create_walk_form.dart';

const kEventHighlights = ['Water bowls provided', 'Puppy friendly', 'Coffee nearby', 'Study break'];

/// Issue #25 · Community dog gathering composer.
class CreateEventForm extends StatefulWidget {
  const CreateEventForm({super.key});

  @override
  State<CreateEventForm> createState() => _CreateEventFormState();
}

class _CreateEventFormState extends State<CreateEventForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  var _category = EventCategory.packWalk;
  String? _spotId;
  DateTime? _start;
  var _duration = 60;
  var _max = 8;
  var _welcomesNoDog = true;
  var _highlights = <String>{};
  var _submitted = false;
  DogEvent? _published;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  List<String> get _errors => [
    if (_title.text.trim().isEmpty) 'Give your gathering a title.',
    ...whenWhereErrors(_spotId, _start),
  ];

  void _publish(PawMateRepository store) {
    setState(() => _submitted = true);
    if (_errors.isNotEmpty) return;
    try {
      final e = store.publishEvent(
        title: _title.text,
        category: _category,
        spotId: _spotId!,
        startTime: _start!,
        durationMinutes: _duration,
        maxAttendees: _max,
        // Hosts without a dog cannot run an owners-only social.
        welcomesNoDogGuests: store.activeUserHasDog ? _welcomesNoDog : true,
        description: _description.text,
        highlights: _highlights.toList(),
        dogId: store.activeUserDogs.firstOrNull?.id,
      );
      setState(() => _published = e);
    } on PawMateException catch (e) {
      showStoreError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final t = Theme.of(context).textTheme;
    if (_published != null) {
      return PublishedCard(
        message: '“${_published!.title}” is live for ${fmtDateTime(_published!.startTime)}!',
        anotherLabel: 'Host another gathering',
        onAnother: () => setState(() {
          _title.clear();
          _description.clear();
          _spotId = null;
          _start = null;
          _highlights = {};
          _submitted = false;
          _published = null;
        }),
      );
    }
    final hasDog = store.activeUserHasDog;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Host a gathering', style: t.headlineSmall),
      const SizedBox(height: 4),
      Text('Bring Aachen dog lovers together — no dog needed to host.', style: t.bodyMedium),
      const SizedBox(height: 12),
      TextField(
        controller: _title,
        maxLength: 60,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: 'Event title',
          errorText: _submitted && _title.text.trim().isEmpty ? 'Required' : null,
        ),
      ),
      FormSection(
        'Category',
        child: ChoiceChipGroup<EventCategory>(
          options: EventCategory.values,
          selected: _category,
          labelOf: (c) => '${c.emoji} ${c.label}',
          onSelected: (c) => setState(() => _category = c),
        ),
      ),
      FormSection(
        'Public meeting location',
        child: SpotPickerField(
          spotId: _spotId,
          errorText: _submitted && _spotId == null ? 'Required' : null,
          onChanged: (id) => setState(() => _spotId = id),
        ),
      ),
      FormSection('Date & time', child: DateTimeFields(value: _start, onChanged: (d) => setState(() => _start = d))),
      FormSection(
        'Duration',
        child: ChoiceChipGroup<int>(
          options: const [45, 60, 90, 120],
          selected: _duration,
          labelOf: (m) => '$m min',
          onSelected: (m) => setState(() => _duration = m),
        ),
      ),
      FormSection(
        'Max attendees',
        child: ChoiceChipGroup<int>(
          options: const [4, 6, 8, 12, 16],
          selected: _max,
          labelOf: (n) => '$n',
          onSelected: (n) => setState(() => _max = n),
        ),
      ),
      const SizedBox(height: 8),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Students without dogs welcome'),
        subtitle: hasDog ? null : const Text('Always on when you host without a dog.'),
        value: hasDog ? _welcomesNoDog : true,
        onChanged: hasDog ? (v) => setState(() => _welcomesNoDog = v) : null,
      ),
      FormSection(
        'Highlights',
        child: FilterChipGroup<String>(
          options: kEventHighlights,
          selected: _highlights,
          labelOf: (h) => h,
          onChanged: (s) => setState(() => _highlights = s),
        ),
      ),
      const SizedBox(height: 12),
      CharacterCountField(controller: _description, label: 'Description', maxLength: 240, maxLines: 4),
      if (_submitted && _errors.isNotEmpty) FormErrorBanner(errors: _errors),
      const SizedBox(height: 16),
      PrimaryButton(label: 'Publish gathering', icon: Icons.celebration, onPressed: () => _publish(store)),
    ]);
  }
}
