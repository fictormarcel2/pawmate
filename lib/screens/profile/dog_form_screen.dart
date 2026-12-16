import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'my_profile_screen.dart';

const kDogPhotoKeys = ['milo', 'nala', 'corgi', 'golden', 'collie', 'dachshund', 'husky', 'poodle'];
const kPersonalityOptions = [
  'Gentle', 'Friendly', 'Curious', 'Energetic', 'Intelligent', 'Playful', 'Calm', 'Shy at first', //
];
const kSocialOptions = ['Good with people', 'Good with dogs', 'Good with kids', 'Needs a slow introduction'];
const kActivityOptions = ['Walking', 'Running', 'Fetch', 'Sniffing', 'Frisbee', 'Trail runs', 'Belly rubs'];

/// Screens 15/16/17: Add Dog (null [dogId]) or Edit Dog Profile with remove.
class DogFormScreen extends StatefulWidget {
  const DogFormScreen({super.key, this.dogId});
  final String? dogId;

  @override
  State<DogFormScreen> createState() => _DogFormScreenState();
}

class _DogFormScreenState extends State<DogFormScreen> {
  late final DogProfile? _dog = widget.dogId == null ? null : context.store.dogById(widget.dogId!);
  late final DogProfileDraft _draft = _dog == null ? DogProfileDraft() : DogProfileDraft.fromDog(_dog);
  late final _name = TextEditingController(text: _draft.name);
  late final _age = TextEditingController(text: _draft.ageYears?.toString() ?? '');
  late final _breed = TextEditingController(text: _draft.breed);
  late final _about = TextEditingController(text: _draft.description);
  bool _isDirty = false;
  Map<String, String> _errors = {};

  bool get _editing => _dog != null;

  @override
  void dispose() {
    for (final c in [_name, _age, _breed, _about]) {
      c.dispose();
    }
    super.dispose();
  }

  void _touch([VoidCallback? change]) => setState(() {
    change?.call();
    _isDirty = true;
  });

  void _save() {
    final ageText = _age.text.trim();
    final age = int.tryParse(ageText);
    _draft
      ..name = _name.text.trim()
      ..breed = _breed.text.trim()
      ..description = _about.text
      ..ageYears = ageText.isEmpty ? null : (age ?? -1);
    final errors = _draft.validate();
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    final store = context.store;
    try {
      if (_editing) {
        store.updateDog(_dog!.id, _draft);
        Navigator.pop(context, '${_draft.name} updated');
      } else {
        final dog = store.addDog(_draft);
        Navigator.pop(context, '${dog.name} added to your profile');
      }
    } on PawMateException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _remove() async {
    final dog = _dog!;
    final removed = await showDialog<bool>(context: context, builder: (_) => RemoveDogConfirmation(dog: dog));
    if (removed == true && mounted) Navigator.pop(context, '${dog.name} removed from your profile');
  }

  Widget _multi(List<String> options, List<String> target, void Function(List<String>) set) =>
      FilterChipGroup<String>(
        options: options,
        selected: target.toSet(),
        labelOf: (s) => s,
        onChanged: (v) => _touch(() => set([for (final o in options) if (v.contains(o)) o])),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget label(String s) =>
        Padding(padding: const EdgeInsets.only(top: 14, bottom: 8), child: Text(s, style: t.labelLarge));
    if (widget.dogId != null && _dog == null) {
      return const PawMateScaffold(title: 'Edit Dog Profile', body: Center(child: EmptyState(title: 'Dog not found')));
    }
    return PopScope(
      canPop: !(_editing && _isDirty),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await DiscardChangesDialog.show(context);
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: PawMateScaffold(
        title: _editing ? 'Edit Dog Profile' : 'Add Dog',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
              onPressed: _save,
              child: const Text('Save'),
            ),
          ),
        ],
        stickyBottom: StickyActionBar(children: [PrimaryButton(label: 'Save changes', onPressed: _save)]),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          ProfileHeaderCard(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: PawMateDogImage(photoKey: _draft.photoKey, width: 110, height: 110),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              for (final k in kDogPhotoKeys)
                Semantics(
                  button: true,
                  selected: k == _draft.photoKey,
                  label: 'Dog photo $k',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _touch(() => _draft.photoKey = k),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 2,
                          color: k == _draft.photoKey ? PawMateColors.oceanPrimary : Colors.transparent,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: PawMateDogImage(photoKey: k, width: 40, height: 40),
                      ),
                    ),
                  ),
                ),
            ]),
          ]),
          ProfileSectionCard(title: 'Basic information', children: [
            TextField(
              controller: _name,
              onChanged: (_) => _touch(),
              decoration: InputDecoration(labelText: 'Dog name *', errorText: _errors['name']),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _age,
              onChanged: (_) => _touch(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Age (years)', errorText: _errors['age']),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _breed,
              onChanged: (_) => _touch(),
              decoration: const InputDecoration(labelText: 'Breed'),
            ),
            label('Gender'),
            ChoiceChipGroup<DogGender>(
              options: DogGender.values,
              selected: _draft.gender,
              labelOf: (g) => g.label,
              onSelected: (g) => _touch(() => _draft.gender = g),
            ),
            label('Size'),
            ChoiceChipGroup<DogSize>(
              options: DogSize.values,
              selected: _draft.size,
              labelOf: (s) => s.label,
              onSelected: (s) => _touch(() => _draft.size = s),
            ),
            label('Energy level'),
            ChoiceChipGroup<DogEnergy>(
              options: DogEnergy.values,
              selected: _draft.energy,
              labelOf: (e) => e.label,
              onSelected: (e) => _touch(() => _draft.energy = e),
            ),
          ]),
          ProfileSectionCard(title: 'Personality', children: [
            _multi(kPersonalityOptions, _draft.personalityTraits, (v) => _draft.personalityTraits = v),
          ]),
          ProfileSectionCard(title: 'Social preferences', children: [
            _multi(kSocialOptions, _draft.socialPreferences, (v) => _draft.socialPreferences = v),
          ]),
          ProfileSectionCard(title: 'Favorite activities', children: [
            _multi(kActivityOptions, _draft.favoriteActivities, (v) => _draft.favoriteActivities = v),
          ]),
          ProfileSectionCard(title: 'About your dog', children: [
            CharacterCountField(
              controller: _about,
              label: 'About your dog',
              maxLength: DogProfileDraft.maxDescription,
              errorText: _errors['description'],
              onChanged: (_) => _touch(),
            ),
          ]),
          if (_editing)
            ProfileSectionCard(
              title: 'Remove dog',
              color: PawMateColors.dangerSurface,
              border: PawMateColors.dangerCrimson.withValues(alpha: .3),
              children: [
                const Text('Upcoming walks with this dog will be cancelled. Past walks and memories will stay.'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: PawMateColors.dangerCrimson),
                  onPressed: _remove,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove dog'),
                ),
              ],
            ),
        ]),
      ),
    );
  }
}

/// Screen 17: confirm dog removal. Pops true after removing.
class RemoveDogConfirmation extends StatefulWidget {
  const RemoveDogConfirmation({super.key, required this.dog});
  final DogProfile dog;

  @override
  State<RemoveDogConfirmation> createState() => _RemoveDogConfirmationState();
}

class _RemoveDogConfirmationState extends State<RemoveDogConfirmation> {
  bool _pending = false;

  void _confirm() {
    if (_pending) return;
    setState(() => _pending = true);
    try {
      context.store.removeDog(widget.dog.id);
      Navigator.pop(context, true);
    } on PawMateException catch (e) {
      setState(() => _pending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.dog.name;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PawMateTheme.cardRadius)),
      icon: const Icon(Icons.warning_amber_rounded, color: PawMateColors.dangerCrimson),
      title: Text('Remove $name from your profile?'),
      content: Text(
        'Removing $name will cancel upcoming walks involving $name. '
        'Your previous walks and memories will be preserved.',
      ),
      actions: [
        TextButton(onPressed: _pending ? null : () => Navigator.pop(context, false), child: Text('Keep $name')),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: PawMateColors.dangerCrimson,
            minimumSize: const Size(64, 44),
          ),
          onPressed: _pending ? null : _confirm,
          child: const Text('Remove dog'),
        ),
      ],
    );
  }
}
