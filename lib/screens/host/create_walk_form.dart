import 'package:material_ui/material_ui.dart';

import '../../data/pawmate_repository.dart';
import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';

// ── Shared host-form parts (also used by the event and PawSit forms) ─────

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _two(int n) => n.toString().padLeft(2, '0');
String fmtTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';
String fmtDate(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
String fmtDateTime(DateTime d) => '${fmtDate(d)} · ${fmtTime(d)}';

/// Section title + child with consistent spacing.
class FormSection extends StatelessWidget {
  const FormSection(this.title, {super.key, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      child,
    ]),
  );
}

/// Red list of validation problems.
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.errors});
  final List<String> errors;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 16),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: PawMateColors.dangerSurface, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final e in errors)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.error_outline, size: 18, color: PawMateColors.dangerCrimson),
          const SizedBox(width: 6),
          Expanded(child: Text(e, style: const TextStyle(color: PawMateColors.dangerCrimson))),
        ]),
    ]),
  );
}

/// Public meeting spot dropdown + "Pick on Map".
class SpotPickerField extends StatelessWidget {
  const SpotPickerField({super.key, required this.spotId, required this.onChanged, this.errorText});
  final String? spotId;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(
      child: DropdownButtonFormField<String>(
        key: ValueKey(spotId),
        initialValue: spotId,
        isExpanded: true,
        hint: const Text('Choose a public spot'),
        decoration: InputDecoration(errorText: errorText),
        items: [
          for (final s in kAachenSpots.where((s) => s.isPublicMeetingPoint))
            DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: onChanged,
      ),
    ),
    const SizedBox(width: 8),
    IconButton.filledTonal(
      tooltip: 'Pick on Map',
      icon: const Icon(Icons.map_outlined),
      onPressed: () async {
        final id = await MapLocationPickerSheet.show(context, selectedSpotId: spotId, publicOnly: true);
        if (id != null) onChanged(id);
      },
    ),
  ]);
}

/// Date + 24h time pickers with quick future presets.
class DateTimeFields extends StatelessWidget {
  const DateTimeFields({super.key, required this.value, required this.onChanged});
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  DateTime _at(DateTime day, {TimeOfDay? time}) {
    final t = time ?? (value == null ? const TimeOfDay(hour: 16, minute: 0) : TimeOfDay.fromDateTime(value!));
    return DateTime(day.year, day.month, day.day, t.hour, t.minute);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final presets = <String, DateTime Function()>{
      'In 1 hour': () {
        final h = now.add(const Duration(hours: 1));
        return DateTime(h.year, h.month, h.day, h.hour, h.minute - h.minute % 5);
      },
      'Tomorrow': () => _at(now.add(const Duration(days: 1))),
      '+2 days': () => _at(now.add(const Duration(days: 2))),
      '+1 week': () => _at(now.add(const Duration(days: 7))),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today, size: 18),
          label: Text(value == null ? 'Date' : fmtDate(value!)),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: value ?? now,
              firstDate: DateTime(now.year, now.month, now.day),
              lastDate: now.add(const Duration(days: 90)),
            );
            if (d != null) onChanged(_at(d));
          },
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.schedule, size: 18),
          label: Text(value == null ? 'Time (24-hour)' : fmtTime(value!)),
          onPressed: () async {
            final t = await showTimePicker(
              context: context,
              initialTime: value == null ? const TimeOfDay(hour: 16, minute: 0) : TimeOfDay.fromDateTime(value!),
              builder: (context, child) =>
                  MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
            );
            if (t != null) onChanged(_at(value ?? now, time: t));
          },
        ),
      ]),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final p in presets.entries) ActionChip(label: Text(p.key), onPressed: () => onChanged(p.value())),
      ]),
    ]);
  }
}

/// Validation shared by all host forms.
List<String> whenWhereErrors(String? spotId, DateTime? start) => [
  if (spotId == null) 'Choose a public meeting location.',
  if (start == null || !start.isAfter(DateTime.now())) 'Pick a date and time in the future.',
];

void showStoreError(BuildContext context, PawMateException e) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));

/// Success card shown after publishing.
class PublishedCard extends StatelessWidget {
  const PublishedCard({super.key, required this.message, required this.onAnother, this.anotherLabel = 'Publish another'});
  final String message, anotherLabel;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    SuccessBanner(message: message),
    const SizedBox(height: 16),
    PrimaryButton(label: 'View in My Walks', onPressed: () => context.router.switchTab(PawMateTabs.myWalks)),
    const SizedBox(height: 8),
    SecondaryButton(label: anotherLabel, onPressed: onAnother),
  ]);
}

/// Dropdown when several dogs, otherwise a summary card with an owner pill.
class ActiveDogSelector extends StatelessWidget {
  const ActiveDogSelector({super.key, required this.dogs, required this.dogId, required this.onChanged});
  final List<DogProfile> dogs;
  final String? dogId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final dog = dogs.where((d) => d.id == dogId).firstOrNull ?? dogs.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (dogs.length > 1)
            DropdownButton<String>(
              value: dog.id,
              isExpanded: true,
              items: [for (final d in dogs) DropdownMenuItem(value: d.id, child: Text(d.name))],
              onChanged: (id) {
                if (id != null) onChanged(id);
              },
            ),
          DogSummary(dog: dog.snapshot(), compact: true),
          const SizedBox(height: 8),
          const Align(alignment: Alignment.centerLeft, child: StatusPill('Your dog', tone: PillTone.success)),
        ]),
      ),
    );
  }
}

// ── Screen 05 · Host - Create Walk ───────────────────────────────────────

class CreateWalkForm extends StatefulWidget {
  const CreateWalkForm({super.key});

  @override
  State<CreateWalkForm> createState() => _CreateWalkFormState();
}

class _CreateWalkFormState extends State<CreateWalkForm> {
  final _note = TextEditingController();
  String? _dogId, _spotId;
  DateTime? _start;
  var _type = InvitationType.sharedWalk;
  var _duration = 25;
  var _vibe = FeelingVibe.freshAir;
  var _submitted = false;
  WalkActivity? _published;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _note.clear();
    _spotId = null;
    _start = null;
    _submitted = false;
    _published = null;
  });

  void _publish(PawMateRepository store, String dogId) {
    setState(() => _submitted = true);
    if (whenWhereErrors(_spotId, _start).isNotEmpty) return;
    try {
      final w = store.publishWalk(
        spotId: _spotId!,
        startTime: _start!,
        durationMinutes: _duration,
        type: _type,
        vibe: _vibe,
        note: _note.text,
        dogId: dogId,
      );
      setState(() => _published = w);
    } on PawMateException catch (e) {
      showStoreError(context, e);
    }
  }

  Widget _typeCard(InvitationType t, String subtitle) => Card(
    color: _type == t ? PawMateColors.skySoft : null,
    child: InkWell(
      borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
      onTap: () => setState(() => _type = t),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Icon(_type == t ? Icons.radio_button_checked : Icons.radio_button_off, color: PawMateColors.oceanPrimary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t == InvitationType.sharedWalk ? 'Come without a dog' : 'Bring your dog',
                  style: Theme.of(context).textTheme.titleSmall),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ]),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final t = Theme.of(context).textTheme;
    if (_published != null) {
      return PublishedCard(
        message: 'Walk published for ${fmtDateTime(_published!.startTime)} at ${spotById(_published!.spotId).shortName}!',
        onAnother: _reset,
      );
    }
    final dogs = store.activeUserDogs;
    final dog = dogs.where((d) => d.id == _dogId).firstOrNull ?? dogs.first;
    final errors = _submitted ? whenWhereErrors(_spotId, _start) : const <String>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Host a walk', style: t.headlineSmall),
      const SizedBox(height: 4),
      Text("Turn your daily walk into someone's favorite part of the day.", style: t.bodyMedium),
      FormSection(
        'Your dog',
        child: ActiveDogSelector(dogs: dogs, dogId: dog.id, onChanged: (id) => setState(() => _dogId = id)),
      ),
      FormSection(
        'Who can join?',
        child: Column(children: [
          _typeCard(InvitationType.sharedWalk, 'Students without a dog walk alongside you.'),
          _typeCard(InvitationType.dogPlaydate, 'Another owner brings their dog for a playdate.'),
        ]),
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
          options: const [15, 25, 45],
          selected: _duration,
          labelOf: (m) => '$m min',
          onSelected: (m) => setState(() => _duration = m),
        ),
      ),
      FormSection(
        'Vibe',
        child: ChoiceChipGroup<FeelingVibe>(
          options: FeelingVibe.values,
          selected: _vibe,
          labelOf: (v) => '${v.emoji} ${v.label}',
          onSelected: (v) => setState(() => _vibe = v),
        ),
      ),
      FormSection(
        'Owner note · optional',
        child: CharacterCountField(
          controller: _note,
          label: 'Note for walkers',
          maxLength: WalkActivity.maxNote,
          hint: 'e.g. Milo loves belly rubs',
          onChanged: (_) => setState(() {}),
        ),
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PawMateColors.lavenderBg,
          borderRadius: BorderRadius.circular(PawMateTheme.cardRadius),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: PawMateColors.lavenderInk),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Walk summary', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            Text('${dog.name} · ${_type.label}'),
            Text(_spotId == null ? 'Location not chosen yet' : spotById(_spotId!).name),
            Text(_start == null ? 'Time not chosen yet' : fmtDateTime(_start!)),
            Text('$_duration min · ${_vibe.emoji} ${_vibe.label}'),
            if (_note.text.trim().isNotEmpty) Text('“${_note.text.trim()}”'),
          ]),
        ),
      ),
      if (errors.isNotEmpty) FormErrorBanner(errors: errors),
      const SizedBox(height: 16),
      PrimaryButton(label: 'Publish walk', icon: Icons.pets, onPressed: () => _publish(store, dog.id)),
    ]);
  }
}
