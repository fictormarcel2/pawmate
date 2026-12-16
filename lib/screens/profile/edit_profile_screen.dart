import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'my_profile_screen.dart';

const kProfilePhotoKeys = ['maya', 'lea', 'jonas', 'clara', 'sunshine', 'lavender'];
const kLanguageOptions = ['English', 'German', 'French', 'Spanish', 'Other'];
const kWalkingPreferenceOptions = [
  'Calm pace',
  'Short breaks',
  'Parks',
  'Brisk pace',
  'Trails',
  'Social walks',
  'Exploring new places',
];
const kAvailabilityOptions = ['Weekday mornings', 'Weekday afternoons', 'Weekday evenings', 'Weekends'];
const kDogExperienceOptions = ['New to dogs', 'Grew up with dogs', 'Experienced walker', 'Dog owner'];
const kDogSizeOptions = ['Any size', 'Small', 'Medium', 'Large', 'Medium to large'];

/// Screen 13: edits a copy of the active profile; saved only on Save.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final UserProfile _draft = context.store.activeUser.copy();
  late final _name = TextEditingController(text: _draft.displayName);
  late final _age = TextEditingController(text: '${_draft.age}');
  late final _city = TextEditingController(text: _draft.city);
  late final _bio = TextEditingController(text: _draft.bio);
  late final _sitterBio = TextEditingController(text: _draft.sitterBio);
  bool _isDirty = false;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    for (final c in [_name, _age, _city, _bio, _sitterBio]) {
      c.dispose();
    }
    super.dispose();
  }

  void _touch([VoidCallback? change]) => setState(() {
    change?.call();
    _isDirty = true;
  });

  void _save() {
    final age = int.tryParse(_age.text.trim());
    _draft
      ..displayName = _name.text.trim()
      ..age = age ?? 0
      ..city = _city.text.trim()
      ..bio = _bio.text
      ..sitterBio = _sitterBio.text.trim();
    final errors = _draft.validate();
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    try {
      context.store.updateProfile(_draft);
      Navigator.pop(context, 'Profile saved!');
    } on PawMateException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _pickPhoto() async {
    final key = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Change photo', style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(spacing: 12, runSpacing: 12, children: [
              for (final k in kProfilePhotoKeys)
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(sheet, k),
                  child: Semantics(
                    label: 'Photo $k',
                    selected: k == _draft.photoKey,
                    child: PawMatePersonAvatar(photoKey: k, initials: _draft.initials, radius: 30),
                  ),
                ),
            ]),
          ]),
        ),
      ),
    );
    if (key != null && key != _draft.photoKey) _touch(() => _draft.photoKey = key);
  }

  Widget _multi(List<String> options, List<String> target, void Function(List<String>) set) =>
      FilterChipGroup<String>(
        options: options,
        selected: target.toSet(),
        labelOf: (s) => s,
        onChanged: (v) => _touch(() => set([for (final o in options) if (v.contains(o)) o])),
      );

  Widget _single(List<String> options, String value, void Function(String) set) => ChoiceChipGroup<String>(
    options: options,
    selected: value.isEmpty ? null : value,
    labelOf: (s) => s,
    onSelected: (v) => _touch(() => set(v)),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget label(String s) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 8), child: Text(s, style: t.labelLarge));
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await DiscardChangesDialog.show(context);
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: PawMateScaffold(
        title: 'Edit Profile',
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
            PawMatePersonAvatar(photoKey: _draft.photoKey, initials: _draft.initials, radius: 42),
            const SizedBox(height: 8),
            TextButton.icon(onPressed: _pickPhoto, icon: const Icon(Icons.photo_camera), label: const Text('Change photo')),
          ]),
          ProfileSectionCard(title: 'Personal information', children: [
            TextField(
              controller: _name,
              onChanged: (_) => _touch(),
              decoration: InputDecoration(labelText: 'Display name *', errorText: _errors['displayName']),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _age,
              onChanged: (_) => _touch(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Age · 18+', errorText: _errors['age']),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _city,
              onChanged: (_) => _touch(),
              decoration: const InputDecoration(labelText: 'City / Neighborhood'),
            ),
            label('Languages'),
            _multi(kLanguageOptions, _draft.languages, (v) => _draft.languages = v),
            const SizedBox(height: 16),
            CharacterCountField(
              controller: _bio,
              label: 'About me',
              maxLength: UserProfile.maxBio,
              errorText: _errors['bio'],
              onChanged: (_) => _touch(),
            ),
          ]),
          ProfileSectionCard(title: 'Walking preferences', children: [
            _multi(kWalkingPreferenceOptions, _draft.walkingPreferences, (v) => _draft.walkingPreferences = v),
          ]),
          ProfileSectionCard(title: 'Availability', children: [
            _multi(kAvailabilityOptions, _draft.availability, (v) => _draft.availability = v),
          ]),
          ProfileSectionCard(title: 'Dog experience', children: [
            _single(kDogExperienceOptions, _draft.dogExperience, (v) => _draft.dogExperience = v),
          ]),
          ProfileSectionCard(title: 'Preferred dog size', children: [
            _single(kDogSizeOptions, _draft.preferredDogSize, (v) => _draft.preferredDogSize = v),
          ]),
          ProfileSectionCard(title: 'Student PawSitter', children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available as Student PawSitter'),
              value: _draft.isSitterAvailable,
              onChanged: (v) => _touch(() => _draft.isSitterAvailable = v),
            ),
            TextField(
              controller: _sitterBio,
              onChanged: (_) => _touch(),
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(labelText: 'Sitter bio'),
            ),
          ]),
        ]),
      ),
    );
  }
}
