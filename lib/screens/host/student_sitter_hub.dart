import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../widgets/primitives.dart';
import '../shell/pawmate_router.dart';
import 'create_walk_form.dart';

const kSitterSlotOptions = [
  'Weekday mornings',
  'Weekday afternoons',
  'Weekday evenings',
  'Saturdays',
  'Sunday mornings',
];

/// Availability switch + editable sitter card (bio, slots).
class SitterProfileEditor extends StatefulWidget {
  const SitterProfileEditor({super.key});

  @override
  State<SitterProfileEditor> createState() => _SitterProfileEditorState();
}

class _SitterProfileEditorState extends State<SitterProfileEditor> {
  final _bio = TextEditingController();
  var _slots = <String>{};
  var _saved = false, _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final me = context.store.activeUser;
    _bio.text = me.sitterBio;
    _slots = {...me.sitterSlots};
  }

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final me = store.activeUser;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Available for Student PawSits'),
        subtitle: const Text('Owners can see your sitter card.'),
        value: me.isSitterAvailable,
        onChanged: (v) => store.updateSitterProfile(isSitterAvailable: v),
      ),
      if (me.isSitterAvailable) ...[
        const SizedBox(height: 8),
        CharacterCountField(
          controller: _bio,
          label: 'Sitter bio',
          maxLength: 160,
          onChanged: (_) => setState(() => _saved = false),
        ),
        FormSection(
          'When can you sit?',
          child: FilterChipGroup<String>(
            options: {...kSitterSlotOptions, ..._slots}.toList(),
            selected: _slots,
            labelOf: (s) => s,
            onChanged: (s) => setState(() {
              _slots = s;
              _saved = false;
            }),
          ),
        ),
        const SizedBox(height: 12),
        if (_saved) ...[
          SuccessBanner(message: 'Sitter card saved!', onClose: () => setState(() => _saved = false)),
          const SizedBox(height: 8),
        ],
        SecondaryButton(
          label: 'Save sitter card',
          icon: Icons.save_outlined,
          onPressed: () {
            store.updateSitterProfile(sitterBio: _bio.text.trim(), sitterSlots: _slots.toList());
            setState(() => _saved = true);
          },
        ),
      ],
    ]);
  }
}

/// Trusted Student PawSitter Hub, for students without a dog.
class StudentSitterHub extends StatelessWidget {
  const StudentSitterHub({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final me = store.activeUser;
    final t = Theme.of(context).textTheme;
    final sits = store.openBabysits;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Trusted Student PawSitter Hub', style: t.headlineSmall),
      const SizedBox(height: 4),
      Text('No dog? Help a neighbour and get your dose of puppy time.', style: t.bodyMedium),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              ProfileAvatar(user: me, radius: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${me.displayName}, ${me.age}', style: t.titleMedium),
                  Text('${me.completedSits} PawSits completed', style: t.bodySmall),
                ]),
              ),
              me.isSitterAvailable
                  ? const StatusPill('Available', tone: PillTone.success)
                  : const StatusPill('Hidden', tone: PillTone.peach),
            ]),
            if (me.sitterBio.isNotEmpty) ...[const SizedBox(height: 8), Text(me.sitterBio)],
            if (me.sitterSlots.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final s in me.sitterSlots) TraitChip(s)]),
            ],
            if (me.trustBadges.isNotEmpty) ...[const SizedBox(height: 8), PawTrustBadgeRow(badges: me.trustBadges)],
          ]),
        ),
      ),
      const SizedBox(height: 8),
      const SitterProfileEditor(),
      FormSection(
        'Open PawSits near you',
        child: sits.isEmpty
            ? const EmptyState(icon: Icons.home, title: 'No open PawSits right now', message: 'Check back soon!')
            : Column(children: [
                for (final s in sits)
                  Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: PawMateDogImage(photoKey: s.dogSnapshot.photoKey, width: 48, height: 48),
                      ),
                      title: Text(s.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        '${s.careType.emoji} ${s.careType.label} · ${fmtDateTime(s.startTime)} · ${spotById(s.spotId).shortName}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.router.openBabysitDetails(context, s.id),
                    ),
                  ),
              ]),
      ),
    ]);
  }
}
