import 'package:material_ui/material_ui.dart';

import '../data/pawmate_repository.dart';
import '../models/models.dart';
import '../screens/shell/pawmate_router.dart';
import '../theme/pawmate_assets.dart';
import '../theme/pawmate_theme.dart';

/// Text field with a live "n/max" counter and hard length limit.
class CharacterCountField extends StatelessWidget {
  const CharacterCountField({
    super.key,
    required this.controller,
    required this.label,
    required this.maxLength,
    this.hint,
    this.maxLines = 3,
    this.errorText,
    this.onChanged,
  });
  final TextEditingController controller;
  final String label;
  final int maxLength, maxLines;
  final String? hint, errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLength: maxLength,
    maxLines: maxLines,
    minLines: 1,
    onChanged: onChanged,
    decoration: InputDecoration(labelText: label, hintText: hint, errorText: errorText),
  );
}

/// Icon + title + message + optional action, centred.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message, this.icon = Icons.pets, this.action});
  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      CircleAvatar(
        radius: 32,
        backgroundColor: PawMateColors.skySoft,
        child: Icon(icon, size: 32, color: PawMateColors.oceanPrimary),
      ),
      const SizedBox(height: 12),
      Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
      if (message != null) ...[
        const SizedBox(height: 6),
        Text(message!, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
      ],
      if (action != null) ...[const SizedBox(height: 16), action!],
    ]),
  );
}

/// Empty state with the host-dog illustration.
class IllustratedEmptyState extends StatelessWidget {
  const IllustratedEmptyState({super.key, required this.title, this.message, this.action});
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const HostDogIllustration(height: 140),
      const SizedBox(height: 12),
      Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
      if (message != null) ...[
        const SizedBox(height: 6),
        Text(message!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
      ],
      if (action != null) ...[const SizedBox(height: 16), action!],
    ]),
  );
}

/// Yes/no dialog. Use [ConfirmationDialog.show] → true when confirmed.
class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Keep',
    this.destructive = false,
  });
  final String title, message, confirmLabel, cancelLabel;
  final bool destructive;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Keep',
    bool destructive = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => ConfirmationDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          destructive: destructive,
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PawMateTheme.cardRadius)),
    title: Text(title),
    content: Text(message),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: Text(cancelLabel)),
      FilledButton(
        style: destructive
            ? FilledButton.styleFrom(backgroundColor: PawMateColors.dangerCrimson, minimumSize: const Size(64, 44))
            : FilledButton.styleFrom(minimumSize: const Size(64, 44)),
        onPressed: () => Navigator.pop(context, true),
        child: Text(confirmLabel),
      ),
    ],
  );
}

/// "Discard changes?" guard for forms. [DiscardChangesDialog.show] → true to discard.
class DiscardChangesDialog extends StatelessWidget {
  const DiscardChangesDialog({super.key});

  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(context: context, builder: (_) => const DiscardChangesDialog()) ?? false;

  @override
  Widget build(BuildContext context) => const ConfirmationDialog(
    title: 'Discard changes?',
    message: 'Your edits have not been saved.',
    confirmLabel: 'Discard',
    cancelLabel: 'Keep editing',
    destructive: true,
  );
}

/// Meetup mini-chat: message list, quick status chips and a send field.
class MeetupChatSection extends StatefulWidget {
  const MeetupChatSection({super.key, required this.kind, required this.activityId});
  final MemoryTargetKind kind;
  final String activityId;

  @override
  State<MeetupChatSection> createState() => _MeetupChatSectionState();
}

class _MeetupChatSectionState extends State<MeetupChatSection> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send(PawMateRepository store, String text, {bool quick = false}) {
    try {
      store.addActivityMessage(widget.kind, widget.activityId, text, isQuickStatus: quick);
      if (!quick) _text.clear();
    } on PawMateException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final messages = store.messagesFor(widget.kind, widget.activityId);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Meetup chat', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (messages.isEmpty)
            Text('No messages yet — say hi!', style: Theme.of(context).textTheme.bodySmall)
          else
            for (final m in messages)
              Align(
                alignment: m.authorId == store.activeUserId ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: m.authorId == store.activeUserId ? PawMateColors.iceMintBg : Colors.white,
                    border: Border.all(color: PawMateColors.cardBorder),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text('${store.userById(m.authorId)?.displayName ?? ''}: ${m.text}'),
                ),
              ),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final s in kQuickMeetupStatuses)
              ActionChip(label: Text(s), onPressed: () => _send(store, s, quick: true)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _text,
                maxLength: 200,
                decoration: const InputDecoration(hintText: 'Message', counterText: ''),
                onSubmitted: (t) => _send(store, t),
              ),
            ),
            IconButton(
              tooltip: 'Send',
              icon: const Icon(Icons.send, color: PawMateColors.oceanPrimary),
              onPressed: () => _send(store, _text.text),
            ),
          ]),
        ]);
      },
    );
  }
}
