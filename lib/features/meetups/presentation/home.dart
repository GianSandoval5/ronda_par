import 'package:material_ui/material_ui.dart';

import '../domain/meetup.dart';
import 'store.dart';
import 'ui.dart';
import 'editor.dart';
import 'session.dart';

class Home extends StatefulWidget {
  const Home(this.store, {super.key});
  final Workshop store;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Workshop get store => widget.store;
  bool past = false;
  @override
  void initState() {
    super.initState();
    store.load();
  }

  Future<void> create() async {
    final id = await push<String>(context, Editor(store));
    if (id != null && mounted) {
      setState(() => past = false);
      await push<void>(context, Schedule(store, id));
    }
  }

  @override
  Widget build(BuildContext context) => Frame(store, 'Ronda Par', (ctx) {
    final active = store.items.where((e) => !e.finished).length;
    final list = store.items.where((e) => e.finished == past);
    return [
      panel(
        stack([
          Row(
            children: [
              Expanded(
                child: stack([
                  label('TU COMUNIDAD', color: lime),
                  small,
                  Text(
                    'Conecta al grupo',
                    style: face(29, color: Colors.white),
                  ),
                ]),
              ),
              const SizedBox(width: 6),
              orbit(),
            ],
          ),
          gap,
          FilledButton.icon(
            onPressed: store.busy ? null : create,
            style: FilledButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: ink,
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Nueva sesión'),
          ),
        ]),
        color: ink,
        pad: 21,
      ),
      gap,
      Row(
        children: [
          Expanded(child: Text('Mis sesiones', style: face(22))),
          IconButton(
            tooltip: 'Actualizar',
            onPressed: store.busy ? null : store.load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      small,
      Wrap(
        spacing: 10,
        children: [
          for (final v in [false, true])
            ChoiceChip(
              selected: past == v,
              showCheckmark: false,
              selectedColor: mist,
              side: BorderSide(color: past == v ? teal : line),
              label: Text(
                v
                    ? 'Cerradas · ${store.items.length - active}'
                    : 'Activas · $active',
                style: face(14),
              ),
              onSelected: (_) => setState(() => past = v),
            ),
        ],
      ),
      gap,
      if (store.error != null) ...[
        OutlinedButton(
          onPressed: store.busy ? null : store.load,
          child: const Text('Reintentar'),
        ),
        gap,
      ],
      if (store.busy && store.items.isEmpty)
        const Center(child: CircularProgressIndicator()),
      if (!store.busy && store.error == null && list.isEmpty)
        panel(
          stack([
            Text(
              past ? 'Aún no hay cierres' : 'Sin sesiones activas',
              style: face(19),
            ),
            small,
            note(
              past
                  ? 'Aquí aparecerán las dinámicas terminadas.'
                  : 'Crea una sesión con tres o más alias para empezar.',
            ),
          ]),
        ),
      for (final m in list) ...[_card(m), const SizedBox(height: 12)],
      gap,
      Center(child: note('Demo sintética · MobileLab local')),
    ];
  }, home: true);
  Widget _card(Meetup m) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: store.busy
          ? null
          : () => push<void>(context, Schedule(store, m.id)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: stack([
          Row(
            children: [
              Expanded(
                child: label(
                  m.finished
                      ? 'CERRADA'
                      : m.running
                      ? 'RELOJ ACTIVO'
                      : m.editable
                      ? 'PREPARADA'
                      : 'EN CURSO',
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: teal),
            ],
          ),
          Text(m.title, style: face(21)),
          small,
          note(
            '${m.people.length} personas  ·  ${m.rounds} rondas  ·  ${m.minutes} min/ronda',
          ),
          gap,
          LinearProgressIndicator(
            value: m.completed / m.rounds,
            backgroundColor: mist,
            minHeight: 7,
            borderRadius: BorderRadius.circular(6),
            semanticsLabel: 'Rondas completadas',
          ),
          small,
          Text(
            '${m.completed} de ${m.rounds} rondas completadas',
            style: face(14, color: muted),
          ),
        ]),
      ),
    ),
  );
}
