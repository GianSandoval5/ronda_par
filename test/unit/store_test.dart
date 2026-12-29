import 'package:flutter_test/flutter_test.dart';
import 'package:ronda_par/features/meetups/presentation/store.dart';

import '../helpers.dart';

void main() {
  test('bloquea doble envío y preserva la última lectura al fallar', () async {
    final db = Memory([sample()]);
    final store = Workshop(db);
    final flags = <bool>[];
    store.addListener(() => flags.add(store.busy));
    final request = store.load();
    expect(await store.remove('m1'), isFalse);
    expect(await request, isTrue);
    expect(flags, [true, false]);
    db.offline = true;
    final first = store.items.single;
    expect(await store.update(first, (x) => x.advance()), isFalse);
    expect(store.error, 'Laboratorio detenido');
    expect(store.items.single.completed, 0);
    db.offline = false;
    expect(await store.update(first, (x) => x.advance()), isTrue);
    expect(store.error, isNull);
    expect(await store.update(first, (x) => x.advance()), isFalse);
    expect(store.items.single.completed, 1);
    expect(await store.configure(sample()), isFalse);
    expect(await store.remove('m1'), isTrue);
    expect(store.items, isEmpty);
  });
  test('evita colisiones y restaura el tiempo al recargar', () async {
    final db = Memory();
    var ms = 1000;
    final store = Workshop(db, clock: () => ms);
    final id = store.newId();
    await store.configure(sample(id: id));
    expect(store.newId(), isNot(id));
    await store.update(store.items.first, (m) => m.toggle(ms));
    ms += 60000;
    final other = Workshop(db, clock: () => ms);
    await other.load();
    expect(other.find(id)!.remaining(other.now()), 120);
  });
}
