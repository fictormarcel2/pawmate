import 'package:material_ui/material_ui.dart';

import 'walks.dart';

void main() => runApp(PawMate(data: LocalWalks()));
const ink = Color(0xff163d34),
    paper = Color(0xfffffaf1),
    mint = Color(0xffdef2e5),
    peach = Color(0xffffe2bf);
const gap = SizedBox(height: 12);
const heading = TextStyle(
  color: ink,
  fontSize: 26,
  fontWeight: FontWeight.w800,
  letterSpacing: -.8,
);
const strong = TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.bold);

class PawMate extends StatelessWidget {
  const PawMate({super.key, required this.data});
  final WalkRepository data;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PawMate',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: ink,
        primary: ink,
        surface: paper,
      ),
      scaffoldBackgroundColor: paper,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(100, 48)),
      ),
    ),
    home: Home(data: data),
  );
}

class Home extends StatefulWidget {
  const Home({super.key, required this.data});
  final WalkRepository data;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  WalkRepository get db => widget.data;
  Person me = Person.maya;
  int tab = 0;
  bool? dog;
  bool short = false;
  void change(bool ok) {
    setState(() {
      if (ok) tab = 2;
    });
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This walk is no longer available.')),
      );
    }
  }

  String date(DateTime t) {
    final m = MaterialLocalizations.of(context);
    return '${m.formatMediumDate(t)} · ${m.formatTimeOfDay(TimeOfDay.fromDateTime(t), alwaysUse24HourFormat: true)}';
  }

  Widget panel(List<Widget> children, {Color color = Colors.white}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ink.withAlpha(25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
  Widget summary(Walk w) => Row(
    children: [
      CircleAvatar(
        radius: 27,
        backgroundColor: w.playdate ? peach : mint,
        child: const Icon(Icons.pets, color: ink),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${w.host.dog} with ${w.host.label}', style: strong),
            Text(w.type),
          ],
        ),
      ),
    ],
  );
  List<Widget> info(Walk w) => [
    summary(w),
    gap,
    Text(
      '${date(w.start)} · ${w.minutes} min',
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    Text(w.place),
    gap,
  ];
  void details(Walk w) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...info(w),
              Text(w.host.traits, style: strong),
              gap,
              Text(w.note),
              gap,
              Text(
                w.playdate
                    ? 'Both owners come with their dogs.'
                    : 'Join on your own. The owner stays with the dog.',
              ),
              gap,
              if (w.canJoin(me))
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    change(db.request(w, me));
                  },
                  child: Text(
                    w.playdate ? 'Request with ${me.dog}' : 'Request to join',
                  ),
                )
              else
                const Text(
                  'A dog profile is needed for this playdate.',
                  style: strong,
                ),
              gap,
              const Text(
                'One guest per walk. Wait for confirmation before attending.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> discover() {
    final walks = db
        .discover(me)
        .where(
          (w) =>
              (dog == null || w.playdate == dog) && (!short || w.minutes <= 30),
        );
    return [
      panel([
        const Text('Who’s up for a walk?', style: heading),
        gap,
        const Text(
          'Aachen   /   Join a local owner for a stroll or bring your dog for a playdate.',
        ),
      ], color: peach),
      Wrap(
        spacing: 8,
        children: [
          for (final choice in [false, true])
            FilterChip(
              label: Text(choice ? 'Bring your dog' : 'Come without a dog'),
              selected: dog == choice,
              onSelected: (v) => setState(() => dog = v ? choice : null),
            ),
          FilterChip(
            label: const Text('30 min or less'),
            selected: short,
            onSelected: (v) => setState(() => short = v),
          ),
        ],
      ),
      gap,
      if (walks.isEmpty)
        panel([
          const Text('No open walks match these filters.'),
          TextButton(
            onPressed: () => setState(() {
              dog = null;
              short = false;
            }),
            child: const Text('Clear filters'),
          ),
        ]),
      for (final w in walks)
        panel([
          ...info(w),
          FilledButton(
            onPressed: () => details(w),
            child: const Text('View walk'),
          ),
        ]),
    ];
  }

  Future<void> reflect(Walk w) async {
    String value = db.memory(w, me) ?? '';
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('What stayed with you?'),
        content: SingleChildScrollView(
          child: TextFormField(
            initialValue: value,
            maxLines: 3,
            maxLength: 160,
            onChanged: (s) => value = s,
            decoration: const InputDecoration(
              hintText: 'Milo found the biggest stick.',
              helperText: 'Private to this demo profile',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Skip'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value),
            child: const Text('Save memory'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      db.save(w, me, result);
      tab = 3;
    });
  }

  Widget plan(Walk w) {
    final host = w.host == me;
    final g = w.guest;
    final reply = host ? (g == null ? null : w.reply(g)) : w.reply(me);
    final active = w.upcoming && !w.cancelled;
    final status = w.cancelled
        ? 'Cancelled'
        : reply == Reply.withdrawn
        ? 'Withdrawn'
        : reply == Reply.declined
        ? 'Declined'
        : w.attended(me)
        ? 'Completed'
        : !w.upcoming
        ? (reply == Reply.confirmed ? 'In progress' : 'Expired')
        : reply == Reply.confirmed
        ? 'Confirmed'
        : reply == Reply.pending
        ? 'Pending'
        : 'Open';
    return panel([
      Text(status, style: strong),
      gap,
      ...info(w),
      if (host && g != null)
        Text(w.playdate ? '${g.title} · ${g.traits}' : 'Guest · ${g.label}'),
      if (active && host && reply == Reply.pending)
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: () => change(db.review(w, me, true)),
              child: const Text('Accept'),
            ),
            TextButton(
              onPressed: () => change(db.review(w, me, false)),
              child: const Text('Decline'),
            ),
          ],
        ),
      if (active && host)
        TextButton(
          onPressed: () => change(db.cancel(w, me)),
          child: const Text('Cancel walk'),
        ),
      if (active && !host && g == me)
        TextButton(
          onPressed: () => change(db.withdraw(w, me)),
          child: Text(
            reply == Reply.pending ? 'Withdraw request' : 'Leave walk',
          ),
        ),
      if (w.attended(me))
        OutlinedButton(
          onPressed: () => reflect(w),
          child: Text(db.memory(w, me) == null ? 'Add memory' : 'Edit memory'),
        ),
    ]);
  }

  List<Widget> mine() {
    final walks = db.mine(me);
    return [
      const Text('My walks', style: heading),
      gap,
      if (walks.isEmpty)
        const Text('Join or host your first walk to see it here.'),
      for (final w in walks) plan(w),
    ];
  }

  List<Widget> memories() {
    final items = db.mine(me).where((w) => db.memory(w, me) != null);
    return [
      const Text('Little moments', style: heading),
      gap,
      const Text('Only visible to your current demo profile.'),
      gap,
      if (items.isEmpty)
        panel([
          const Text(
            'After a walk, open My walks and tap Add memory to keep a moment here.',
          ),
        ], color: mint),
      for (final w in items)
        panel([
          ...info(w),
          Text(db.memory(w, me)!, style: strong),
          TextButton(
            onPressed: () => reflect(w),
            child: const Text('Edit memory'),
          ),
        ], color: mint),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('PawMate', style: heading),
      actions: [
        DropdownButton<Person>(
          value: me,
          underline: const SizedBox(),
          items: [
            for (final p in Person.values)
              DropdownMenuItem(value: p, child: Text('Demo · ${p.label}')),
          ],
          onChanged: (v) => setState(() {
            me = v!;
            dog = null;
            short = false;
          }),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            key: ValueKey((tab, me)),
            padding: const EdgeInsets.all(18),
            children: switch (tab) {
              0 => discover(),
              1 => [
                if (me.dog == null)
                  panel([
                    const Text('Host a walk', style: heading),
                    gap,
                    const Text(
                      'Choose Lea or Jonas from the demo menu to host with a dog.',
                    ),
                  ], color: mint)
                else
                  HostForm(host: me, data: db, onDone: () => change(true)),
              ],
              2 => mine(),
              _ => memories(),
            },
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (i) => setState(() => tab = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          label: 'Discover',
        ),
        NavigationDestination(
          icon: Icon(Icons.add_circle_outline),
          label: 'Host',
        ),
        NavigationDestination(
          icon: Icon(Icons.event_outlined),
          label: 'My walks',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          label: 'Memories',
        ),
      ],
    ),
  );
}

class HostForm extends StatefulWidget {
  const HostForm({
    super.key,
    required this.host,
    required this.data,
    required this.onDone,
  });
  final Person host;
  final WalkRepository data;
  final VoidCallback onDone;
  @override
  State<HostForm> createState() => _HostFormState();
}

class _HostFormState extends State<HostForm> {
  String place = places.first, note = '';
  bool dog = false;
  int minutes = 25;
  DateTime day = DateTime.now().add(const Duration(days: 1));
  TimeOfDay time = const TimeOfDay(hour: 16, minute: 0);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Host with ${widget.host.dog}', style: heading),
      gap,
      Text(widget.host.traits),
      gap,
      Wrap(
        spacing: 8,
        children: [
          for (final d in [false, true])
            ChoiceChip(
              label: Text(d ? 'Bring your dog' : 'Come without a dog'),
              selected: dog == d,
              onSelected: (_) => setState(() => dog = d),
            ),
        ],
      ),
      gap,
      DropdownButtonFormField<String>(
        initialValue: place,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Public meeting point'),
        items: [
          for (final p in places) DropdownMenuItem(value: p, child: Text(p)),
        ],
        onChanged: (v) => setState(() => place = v!),
      ),
      gap,
      OutlinedButton(
        onPressed: () async {
          final now = DateTime.now();
          final value = await showDatePicker(
            context: context,
            initialDate: day,
            firstDate: now,
            lastDate: now.add(const Duration(days: 60)),
          );
          if (mounted && value != null) setState(() => day = value);
        },
        child: Text(MaterialLocalizations.of(context).formatFullDate(day)),
      ),
      OutlinedButton(
        onPressed: () async {
          final value = await showTimePicker(
            context: context,
            initialTime: time,
          );
          if (mounted && value != null) setState(() => time = value);
        },
        child: Text(time.format(context)),
      ),
      gap,
      Wrap(
        spacing: 8,
        children: [
          for (final m in [15, 25, 45])
            ChoiceChip(
              label: Text('$m min'),
              selected: m == minutes,
              onSelected: (_) => setState(() => minutes = m),
            ),
        ],
      ),
      gap,
      TextField(
        maxLength: 120,
        onChanged: (v) => note = v,
        decoration: const InputDecoration(
          labelText: 'Owner note (optional)',
          hintText: 'Quiet stroll or a chat?',
        ),
      ),
      gap,
      FilledButton(
        onPressed: () {
          final start = DateTime(
            day.year,
            day.month,
            day.day,
            time.hour,
            time.minute,
          );
          if (!start.isAfter(DateTime.now())) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Choose a future time.')),
            );
            return;
          }
          widget.data.publish(widget.host, place, start, minutes, dog, note);
          widget.onDone();
        },
        child: const Text('Publish walk'),
      ),
    ],
  );
}
