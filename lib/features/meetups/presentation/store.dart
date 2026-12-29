import 'package:flutter/foundation.dart';

import '../domain/meetup.dart';

class Workshop extends ChangeNotifier {
  Workshop(this.repository, {int Function()? clock})
    : now = clock ?? (() => DateTime.now().millisecondsSinceEpoch);
  final MeetupRepository repository;
  final int Function() now;
  List<Meetup> _items = const [];
  List<Meetup> get items => _items;
  bool busy = false;
  String? error;
  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Meetup? find(String id) => _items.where((m) => m.id == id).firstOrNull;
  String newId() {
    final base = 'meet-${now()}';
    var key = base;
    for (int i = 1; find(key) != null; i++) {
      key = '$base-$i';
    }
    return key;
  }

  Future<bool> _run(Future<List<Meetup>> Function() action) async {
    if (busy || _disposed) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final next = await action();
      _items = List.unmodifiable(next);
      return true;
    } on Problem catch (e) {
      error = e.message;
    } catch (_) {
      error = 'No se pudo completar la operación.';
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
    return false;
  }

  Future<bool> load() => _run(repository.all);
  Future<List<Meetup>> _write(Meetup item) async => [
    await repository.save(item),
    ..._items.where((x) => x.id != item.id),
  ];
  Future<bool> configure(Meetup item) => _run(() async {
    if (!(find(item.id)?.editable ?? true) || !item.editable) {
      throw const Problem('Duplica la sesión para cambiar el grupo.');
    }
    return _write(item);
  });
  Future<bool> update(Meetup original, Meetup Function(Meetup) change) =>
      _run(() async {
        if (!identical(find(original.id), original)) {
          throw const Problem('Esta sesión cambió. Revisa la última versión.');
        }
        return _write(change(original));
      });
  Future<bool> remove(String id) => _run(() async {
    await repository.remove(id);
    return _items.where((x) => x.id != id).toList();
  });
}
