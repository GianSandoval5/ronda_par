import 'package:ronda_par/features/meetups/domain/meetup.dart';

Meetup sample({String id = 'm1', int rounds = 3}) => Meetup(
  id: id,
  title: 'Comunidad Piura',
  people: ['Alba', 'Bruno', 'Cielo', 'Dani', 'Eva', 'Félix'],
  rounds: rounds,
  minutes: 3,
);

class Memory implements MeetupRepository {
  Memory([this.items = const []]);
  List<Meetup> items;
  bool offline = false;
  void check() {
    if (offline) throw const Problem('Laboratorio detenido');
  }

  @override
  Future<List<Meetup>> all() async {
    check();
    return items;
  }

  @override
  Future<Meetup> save(Meetup m) async {
    check();
    items = [m, ...items.where((x) => x.id != m.id)];
    return m;
  }

  @override
  Future<void> remove(String id) async {
    check();
    items = items.where((m) => m.id != id).toList();
  }
}
