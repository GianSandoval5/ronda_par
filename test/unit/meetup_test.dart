import 'package:flutter_test/flutter_test.dart';
import 'package:ronda_par/features/meetups/domain/meetup.dart';

import '../helpers.dart';

void main() {
  for (int n = 3; n <= 20; n++) {
    test('$n personas: cobertura completa, disjunta y descansos justos', () {
      final people = List.generate(n, (i) => 'A$i');
      final total = n.isEven ? n - 1 : n;
      final m = Meetup(
        id: 'm',
        title: 'Grupo',
        people: people,
        rounds: total,
        minutes: 1,
      );
      final pairings = <String>{}, rests = <String>{};
      for (int i = 0; i < total; i++) {
        final turn = m.turn(i);
        final seen = <String>{};
        expect(turn.pairs.length, n ~/ 2);
        for (final p in turn.pairs) {
          expect(seen.add(p.a) && seen.add(p.b), isTrue);
          expect(pairings.add(([p.a, p.b]..sort()).join('/')), isTrue);
          expect(turn.partner(p.a), p.b);
          expect(turn.partner(p.b), p.a);
        }
        if (n.isOdd) {
          expect(rests.add(turn.rest!), isTrue);
          expect(seen.add(turn.rest!), isTrue);
          expect(turn.partner(turn.rest!), isNull);
        } else {
          expect(turn.rest, isNull);
        }
        expect(seen, unorderedEquals(people));
      }
      expect(pairings.length, n * (n - 1) ~/ 2);
      expect(rests.length, n.isOdd ? n : 0);
    });
  }
  test('una ronda corta conserva el orden anunciado', () {
    final m = sample();
    expect(m.turn(0).pairs.first, (a: 'Alba', b: 'Félix'));
    expect(m.describe(0), contains('Mesa 2 · Bruno + Eva'));
    expect(() => m.turn(3), throwsA(isA<Problem>()));
    expect(() => m.turn(-1), throwsA(isA<Problem>()));
  });
  test('nombres normalizados y copia inmutable', () {
    final names = [' Sol ', 'Luz  A', 'Leo'];
    final m = Meetup(
      id: 'm',
      title: '  Día  uno ',
      people: names,
      rounds: 2,
      minutes: 1,
    );
    names.clear();
    expect(m.people, ['Sol', 'Luz A', 'Leo']);
    expect(m.title, 'Día uno');
    expect(m.describe(0), contains('Descansa · Sol'));
    expect(() => m.people.clear(), throwsUnsupportedError);
  });
  test('rechaza tamaño, repeticiones y valores fuera del rango', () {
    void invalid({
      String id = 'm',
      String title = 'Grupo',
      List<String> names = const ['A', 'B', 'C'],
      int mins = 1,
      int rounds = 3,
      int done = 0,
      int spent = 0,
      int? stamp,
    }) {
      expect(
        () => Meetup(
          id: id,
          title: title,
          people: names,
          rounds: rounds,
          minutes: mins,
          completed: done,
          spent: spent,
          startedAt: stamp,
        ),
        throwsA(isA<Problem>()),
      );
    }

    invalid(id: '../a');
    invalid(title: ' a ');
    invalid(names: ['x', 'y']);
    invalid(names: List.generate(21, (i) => '$i'));
    invalid(names: ['a', ' A', 'B']);
    invalid(names: ['A', 'B', '   ']);
    invalid(names: ['A', 'B', 'x' * 23]);
    invalid(rounds: 0);
    invalid(rounds: 4);
    invalid(mins: 0);
    invalid(mins: 16);
    invalid(done: 4);
    invalid(done: 3, stamp: 12);
    invalid(spent: -1);
    invalid(spent: 61);
    invalid(stamp: -2);
  });
  test(
    'reloj con pausa, reanudación, desfase y límite sin cierre automático',
    () {
      final m = sample().toggle(2000);
      expect(m.remaining(0), 180);
      expect(m.remaining(40500), 142);
      final paused = m.toggle(40500);
      expect(paused.running, isFalse);
      expect(paused.remaining(98000), 142);
      final again = paused.toggle(100000);
      expect(again.remaining(900000), 0);
      expect(again.completed, 0);
      expect(again.reset().remaining(1000000), 180);
      expect(() => again.undo(), throwsA(isA<Problem>()));
    },
  );
  test('cierre, reapertura y conteo de conversaciones', () {
    final m = sample(rounds: 1).advance();
    expect(m.finished, isTrue);
    expect(m.remaining(0), 0);
    expect(m.conversations, 3);
    expect(() => m.advance(), throwsA(isA<Problem>()));
    expect(() => m.toggle(0), throwsA(isA<Problem>()));
    expect(m.undo().editable, isTrue);
  });
}
