enum Person {
  maya('Maya', null, ''),
  lea('Lea', 'Milo', 'Gentle, curious. Loves stopping to sniff.'),
  jonas('Jonas', 'Nala', 'Playful and energetic. Likes a brisk pace.');

  const Person(this.label, this.dog, this.traits);
  final String label, traits;
  final String? dog;
  String get title => dog == null ? label : '$label & $dog';
}

const places = [
  'Westpark · Main entrance',
  'Lousberg · Belvedere',
  'Kurpark · Main entrance',
];

enum Reply { pending, confirmed, declined, withdrawn }

class Walk {
  Walk(
    this.id,
    this.host,
    this.place,
    this.start,
    this.minutes,
    this.playdate,
    this.note,
  );
  final int id, minutes;
  final Person host;
  final String place, note;
  final DateTime start;
  final bool playdate;
  bool _cancelled = false;
  bool get cancelled => _cancelled;
  final _requests = <Person, Reply>{};
  Reply? reply(Person p) => _requests[p];
  Person? get guest => _requests.keys
      .where((p) => [Reply.pending, Reply.confirmed].contains(reply(p)))
      .firstOrNull;
  bool get upcoming => start.isAfter(DateTime.now());
  bool get ended =>
      !start.add(Duration(minutes: minutes)).isAfter(DateTime.now());
  bool get open => upcoming && !cancelled && guest == null;
  String get type => playdate ? 'Bring your dog' : 'Come without a dog';
  bool canJoin(Person p) => open && host != p && (!playdate || p.dog != null);
  bool attended(Person p) =>
      !cancelled &&
      ended &&
      guest != null &&
      reply(guest!) == Reply.confirmed &&
      (p == host || p == guest);
}

abstract interface class WalkRepository {
  List<Walk> discover(Person p);
  List<Walk> mine(Person p);
  Walk publish(
    Person host,
    String place,
    DateTime start,
    int minutes,
    bool playdate,
    String note,
  );
  bool request(Walk w, Person p);
  bool review(Walk w, Person host, bool accept);
  bool withdraw(Walk w, Person p);
  bool cancel(Walk w, Person host);
  String? memory(Walk w, Person p);
  void save(Walk w, Person p, String note);
}

class LocalWalks implements WalkRepository {
  final _walks = <Walk>[];
  final _notes = <(int, Person), String>{};
  LocalWalks() {
    final now = DateTime.now();
    DateTime day(int offset, int hour) =>
        DateTime(now.year, now.month, now.day + offset, hour);
    publish(
      Person.lea,
      places[0],
      day(1, 16),
      25,
      false,
      'Quiet company welcome. I’ll be holding the lead throughout.',
    );
    publish(
      Person.jonas,
      places[1],
      day(1, 17),
      45,
      true,
      'Looking for another dog and owner for a lively walk.',
    );
    publish(
      Person.jonas,
      places[2],
      day(2, 11),
      45,
      false,
      'Come along for a long loop and a chat.',
    );
    final past = Walk(
      4,
      Person.lea,
      places[0],
      day(-1, 15),
      25,
      false,
      'A slow afternoon stroll.',
    );
    past._requests[Person.maya] = Reply.confirmed;
    _walks.add(past);
  }
  @override
  List<Walk> discover(Person p) =>
      _walks.where((w) => w.open && w.host != p).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  @override
  List<Walk> mine(Person p) =>
      _walks.where((w) => w.host == p || w.reply(p) != null).toList()
        ..sort((a, b) => b.start.compareTo(a.start));
  @override
  Walk publish(
    Person host,
    String place,
    DateTime start,
    int minutes,
    bool playdate,
    String note,
  ) {
    if (host.dog == null ||
        !places.contains(place) ||
        !start.isAfter(DateTime.now()) ||
        minutes <= 0) {
      throw ArgumentError(
        'Choose an owner, a meeting point and a future time.',
      );
    }
    final w = Walk(
      _walks.length + 1,
      host,
      place,
      start,
      minutes,
      playdate,
      note.trim(),
    );
    _walks.add(w);
    return w;
  }

  @override
  bool request(Walk w, Person p) {
    if (!w.canJoin(p)) return false;
    w._requests[p] = Reply.pending;
    return true;
  }

  @override
  bool review(Walk w, Person host, bool accept) {
    final g = w.guest;
    if (w.host != host ||
        w.cancelled ||
        !w.upcoming ||
        g == null ||
        w.reply(g) != Reply.pending) {
      return false;
    }
    w._requests[g] = accept ? Reply.confirmed : Reply.declined;
    return true;
  }

  @override
  bool withdraw(Walk w, Person p) {
    if (!w.upcoming || w.cancelled || w.guest != p) return false;
    w._requests[p] = Reply.withdrawn;
    return true;
  }

  @override
  bool cancel(Walk w, Person host) {
    if (w.host != host || !w.upcoming || w.cancelled) return false;
    w._cancelled = true;
    return true;
  }

  @override
  String? memory(Walk w, Person p) => _notes[(w.id, p)];
  @override
  void save(Walk w, Person p, String note) {
    if (!w.attended(p)) {
      throw StateError('Only participants can save memories.');
    }
    if (note.trim().isEmpty) {
      _notes.remove((w.id, p));
    } else {
      _notes[(w.id, p)] = note.trim();
    }
  }
}
