import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'create_walk_form.dart';

/// Checklist key → (title, hint).
const kCareChecklistLabels = {
  'feeding': ('Feeding instructions', 'What, when and how much'),
  'leash': ('Leash rules', 'Where on/off leash is OK'),
  'allergies': ('Allergies or triggers', 'Foods, noises, other dogs…'),
  'emergency': ('Emergency contact', 'Name and phone'),
};

/// Issue #26 · PawSit listing composer for dog owners.
class CreateBabysitForm extends StatefulWidget {
  const CreateBabysitForm({super.key});

  @override
  State<CreateBabysitForm> createState() => _CreateBabysitFormState();
}

class _CreateBabysitFormState extends State<CreateBabysitForm> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _checklist = {for (final k in CareChecklist.itemKeys) k: TextEditingController()};
  String? _dogId, _spotId;
  DateTime? _start;
  var _careType = CareType.studyFriendlySit;
  var _duration = 120;
  var _submitted = false;
  BabysitListing? _published;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    for (final c in _checklist.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _blank(String key) => _checklist[key]!.text.trim().isEmpty;

  List<String> get _errors => [
    if (_title.text.trim().isEmpty) 'Give your PawSit a title.',
    ...whenWhereErrors(_spotId, _start),
    if (CareChecklist.itemKeys.any(_blank)) 'Fill in every care & safety item.',
  ];

  void _publish(PawMateRepository store, String dogId) {
    setState(() => _submitted = true);
    if (_errors.isNotEmpty) return;
    String v(String k) => _checklist[k]!.text;
    try {
      final b = store.publishBabysit(
        dogId: dogId,
        title: _title.text,
        careType: _careType,
        spotId: _spotId!,
        startTime: _start!,
        durationMinutes: _duration,
        notes: _notes.text,
        checklist: CareChecklist(
          feedingInstructions: v('feeding'),
          leashRules: v('leash'),
          allergiesOrTriggers: v('allergies'),
          emergencyContact: v('emergency'),
        ),
      );
      setState(() => _published = b);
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
        message: 'PawSit posted for ${fmtDateTime(_published!.startTime)} — sitters can now offer help!',
        anotherLabel: 'Post another PawSit',
        onAnother: () => setState(() {
          _title.clear();
          _notes.clear();
          for (final c in _checklist.values) {
            c.clear();
          }
          _spotId = null;
          _start = null;
          _submitted = false;
          _published = null;
        }),
      );
    }
    final dogs = store.activeUserDogs;
    final dog = dogs.where((d) => d.id == _dogId).firstOrNull ?? dogs.first;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Find a PawSitter', style: t.headlineSmall),
      const SizedBox(height: 4),
      Text('A trusted student keeps ${dog.name} company while you are busy.', style: t.bodyMedium),
      FormSection('Your dog', child: ActiveDogSelector(dogs: dogs, dogId: dog.id, onChanged: (id) => setState(() => _dogId = id))),
      const SizedBox(height: 12),
      TextField(
        controller: _title,
        maxLength: 60,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: 'Listing title',
          errorText: _submitted && _title.text.trim().isEmpty ? 'Required' : null,
        ),
      ),
      FormSection(
        'Care type',
        child: ChoiceChipGroup<CareType>(
          options: CareType.values,
          selected: _careType,
          labelOf: (c) => '${c.emoji} ${c.label}',
          onSelected: (c) => setState(() => _careType = c),
        ),
      ),
      FormSection(
        'Public handover spot',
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
          options: const [60, 90, 120, 180],
          selected: _duration,
          labelOf: (m) => '$m min',
          onSelected: (m) => setState(() => _duration = m),
        ),
      ),
      const SizedBox(height: 12),
      CharacterCountField(controller: _notes, label: 'Notes · optional', maxLength: 200),
      FormSection(
        'Paw Care & Safety Handover Checklist',
        child: Column(children: [
          for (final k in CareChecklist.itemKeys)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: _checklist[k],
                maxLength: 120,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: kCareChecklistLabels[k]!.$1,
                  hintText: kCareChecklistLabels[k]!.$2,
                  errorText: _submitted && _blank(k) ? 'Required' : null,
                ),
              ),
            ),
        ]),
      ),
      if (_submitted && _errors.isNotEmpty) FormErrorBanner(errors: _errors),
      const SizedBox(height: 16),
      PrimaryButton(label: 'Publish PawSit', icon: Icons.home, onPressed: () => _publish(store, dog.id)),
    ]);
  }
}
