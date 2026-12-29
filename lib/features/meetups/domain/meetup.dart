typedef Pair = ({String a, String b});

class Problem implements Exception {
  const Problem(this.message);
  final String message;
  @override
  String toString() => message;
}

const prompts = [
  '¿Qué estás aprendiendo últimamente?',
  '¿En qué te vendría bien una mano?',
  '¿Qué podrías enseñar en cinco minutos?',
  '¿Qué idea te gustaría probar en equipo?',
  '¿Qué cambió tu forma de trabajar?',
  '¿Qué recurso recomendarías a alguien que empieza?',
];

String clean(String input) => input.trim().replaceAll(RegExp(r'\s+'), ' ');
int maximum(int count) => count.isEven ? count - 1 : count;
String checkedId(String id) {
  if (!RegExp(r'^[a-zA-Z0-9_-]{1,64}$').hasMatch(id)) {
    throw const Problem('Identificador no válido.');
  }
  return id;
}

class Turn {
  const Turn(this.pairs, this.rest);
  final List<Pair> pairs;
  final String? rest;
  String? partner(String name) {
    for (final p in pairs) {
      if (p.a == name) return p.b;
      if (p.b == name) return p.a;
    }
    return null;
  }
}

class Meetup {
  Meetup({
    required String id,
    required String title,
    required Iterable<String> people,
    required this.rounds,
    required this.minutes,
    this.completed = 0,
    this.spent = 0,
    this.startedAt,
  }) : id = checkedId(id),
       title = clean(title),
       people = List.unmodifiable(people.map(clean)) {
    if (this.title.length < 3 || this.title.length > 52) {
      throw const Problem('Usa un título de 3 a 52 caracteres.');
    }
    if (this.people.length < 3 || this.people.length > 20) {
      throw const Problem('Añade entre 3 y 20 alias.');
    }
    if (this.people.any((n) => n.isEmpty || n.length > 22)) {
      throw const Problem('Cada alias debe tener de 1 a 22 caracteres.');
    }
    if (this.people.map((s) => s.toLowerCase()).toSet().length !=
        this.people.length) {
      throw const Problem(
        'Hay alias repetidos. Diferéncialos con una inicial.',
      );
    }
    if (rounds < 1 || rounds > maximum(this.people.length)) {
      throw const Problem('Demasiadas rondas para este grupo.');
    }
    if (minutes < 1 || minutes > 15) {
      throw const Problem('Usa entre 1 y 15 minutos.');
    }
    if (completed < 0 ||
        completed > rounds ||
        spent < 0 ||
        spent > duration ||
        (finished && (spent != 0 || running)) ||
        (running && (spent == duration || startedAt! < 0))) {
      throw const Problem('El avance de la sesión es incoherente.');
    }
  }
  final String id, title;
  final List<String> people;
  final int minutes, rounds, completed, spent;
  final int? startedAt;
  bool get running => startedAt != null;
  bool get finished => completed == rounds;
  bool get editable => completed == 0 && !running && spent == 0;
  int get duration => minutes * 60;
  int get conversations => completed * (people.length ~/ 2);
  int remaining(int nowMs) {
    if (finished) return 0;
    final elapsed = running
        ? ((nowMs - startedAt!) ~/ 1000).clamp(0, duration)
        : 0;
    return (duration - spent - elapsed).clamp(0, duration);
  }

  // Un puesto fijo y un anillo de tamaño impar. Los índices opuestos
  // producen parejas únicas. El puesto vacío representa un descanso.
  Turn turn(int index) {
    if (index < 0 || index >= rounds) {
      throw const Problem('Ronda fuera del programa.');
    }
    final ring = <String?>[...people, if (people.length.isOdd) null];
    final size = ring.length - 1;
    final pairs = <Pair>[];
    String? rest;
    for (int i = 0; i < ring.length ~/ 2; i++) {
      final a = i == 0 ? ring.first : ring[1 + (index + i - 1) % size];
      final b = ring[1 + (index - i - 1) % size];
      if (a == null || b == null) {
        rest = a ?? b;
      } else {
        pairs.add((a: a, b: b));
      }
    }
    return Turn(List.unmodifiable(pairs), rest);
  }

  Meetup _update(int done, int seconds, int? start) => Meetup(
    id: id,
    title: title,
    people: people,
    minutes: minutes,
    rounds: rounds,
    completed: done,
    spent: seconds,
    startedAt: start,
  );
  Meetup toggle(int nowMs) {
    if (finished) throw const Problem('La dinámica ya terminó.');
    if (running) return _update(completed, duration - remaining(nowMs), null);
    return _update(completed, spent == duration ? 0 : spent, nowMs);
  }

  Meetup reset() => _update(completed, 0, null);
  Meetup advance() {
    if (finished) throw const Problem('Ya cerraste todas las rondas.');
    return _update(completed + 1, 0, null);
  }

  Meetup undo() {
    if (completed == 0 || running || spent != 0) {
      throw const Problem('Restablece el reloj antes de volver.');
    }
    return _update(completed - 1, 0, null);
  }

  String describe(int i) {
    final t = turn(i);
    return [
      title,
      'Ronda ${i + 1} de $rounds · $minutes min',
      prompts[i % prompts.length],
      for (final (n, p) in t.pairs.indexed) 'Mesa ${n + 1} · ${p.a} + ${p.b}',
      if (t.rest != null) 'Descansa · ${t.rest}',
    ].join('\n');
  }
}

abstract interface class MeetupRepository {
  Future<List<Meetup>> all();
  Future<Meetup> save(Meetup item);
  Future<void> remove(String id);
}
