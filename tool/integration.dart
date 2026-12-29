import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:ronda_par/features/meetups/domain/meetup.dart';
import 'package:ronda_par/features/meetups/data/mobilelab.dart';

void ensure(bool ok, String name) {
  if (!ok) throw StateError(name);
}

Future<void> main(List<String> args) async {
  final client = http.Client();
  try {
    final repo = LabRepository(client, args.first);
    final all = await repo.all();
    ensure(
      all.any((s) => s.id == 'demo-1' && s.turn(0).pairs.length == 3),
      'Semillas',
    );
    const id = 'probe';
    final found = all.where((s) => s.id == id).firstOrNull;
    switch (args.last) {
      case 'write':
        ensure(found == null, 'Base aislada');
        final item = Meetup(
          id: id,
          title: 'Prueba efímera',
          people: const ['Ana', 'Beto', 'Inés', 'Julio', 'Maia'],
          rounds: 5,
          minutes: 3,
        );
        final response = await repo.save(item);
        ensure(
          response.title == item.title &&
              (await repo.all()).length == all.length + 1,
          'Alta',
        );
        final edited = item
            .advance()
            .toggle(1700000000000)
            .toggle(1700000015000);
        ensure((await repo.save(edited)).spent == 15, 'Avance');
      case 'read':
        ensure(
          found != null &&
              found.completed == 1 &&
              found.spent == 15 &&
              found.people[2] == 'Inés' &&
              found.turn(1).rest != null,
          'Persistencia de sesión',
        );
        await repo.remove(id);
        ensure(!(await repo.all()).any((s) => s.id == id), 'Eliminación');
      case 'deleted':
        ensure(found == null, 'Persistencia de borrado');
      default:
        throw ArgumentError(args.last);
    }
    stdout.writeln('OK · ${args.last}');
  } finally {
    client.close();
  }
}
