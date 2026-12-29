import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'ui.dart';
import 'editor.dart';
import '../domain/meetup.dart';

class Schedule extends StatefulWidget {
  const Schedule(this.store, this.id, {super.key});
  final Workshop store;
  final String id;
  @override
  State<Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends State<Schedule> {
  Workshop get store => widget.store;
  late int index = (store.find(widget.id)?.completed ?? 0).clamp(
    0,
    (store.find(widget.id)?.rounds ?? 1) - 1,
  );
  Future<void> edit(Meetup m, bool copy) async {
    final id = await push<String>(
      context,
      Editor(store, source: m, copy: copy),
    );
    if (!mounted || id == null) return;
    if (copy) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => Schedule(store, id)),
      );
    } else {
      setState(() => index = 0);
    }
  }

  Future<void> remove(Meetup m) async {
    if (!await confirm(
      context,
      '¿Eliminar esta sesión?',
      'Se borrarán sus alias y su avance en MobileLab.',
      'Sí, eliminar',
    )) {
      return;
    }
    final deleted = await store.remove(m.id);
    if (deleted && mounted) Navigator.pop(context);
  }

  Future<void> live(Meetup m) async {
    await push<void>(context, Live(store, m.id));
    final updated = store.find(m.id);
    if (mounted && updated != null) {
      setState(() => index = updated.completed.clamp(0, updated.rounds - 1));
    }
  }

  @override
  Widget build(BuildContext context) => Frame(store, 'Programa', (ctx) {
    final m = store.find(widget.id);
    if (m == null) return [];
    final i = index.clamp(0, m.rounds - 1);
    return [
      label(
        m.finished
            ? 'SESIÓN CERRADA'
            : '${m.completed} DE ${m.rounds} RONDAS COMPLETADAS',
      ),
      small,
      Text(m.title, style: face(28)),
      small,
      note(
        '${m.people.length} personas · ${m.minutes} min por ronda · ${m.minutes * m.rounds} min en total',
      ),
      gap,
      if (!m.finished)
        FilledButton.icon(
          onPressed: store.busy ? null : () => live(m),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text('Abrir ronda ${m.completed + 1}'),
        ),
      if (m.finished)
        FilledButton(
          onPressed: () => push<void>(ctx, Results(m)),
          child: const Text('Ver resumen'),
        ),
      gap,
      Text('Explora las rondas', style: face(20)),
      small,
      Wrap(
        spacing: 8,
        children: [
          for (int k = 0; k < m.rounds; k++)
            Semantics(
              label: 'Ronda ${k + 1}${k < m.completed ? ', cerrada' : ''}',
              child: ChoiceChip(
                showCheckmark: false,
                selected: k == i,
                selectedColor: ink,
                label: Text(
                  '${k + 1}'.padLeft(2, '0'),
                  style: face(15, color: k == i ? Colors.white : teal),
                ),
                onSelected: (_) => setState(() => index = k),
              ),
            ),
        ],
      ),
      gap,
      panel(
        stack([
          label('RONDA ${i + 1}'),
          small,
          Text(prompts[i % prompts.length], style: face(19)),
        ]),
        color: mist,
      ),
      small,
      Pairs(m.turn(i)),
      small,
      OutlinedButton.icon(
        onPressed: () => copyText(ctx, m.describe(i)),
        label: const Text('Copiar ronda'),
        icon: const Icon(Icons.copy_rounded),
      ),
      if (!m.finished)
        TextButton(
          onPressed: () => push<void>(ctx, Results(m)),
          child: const Text('Ver resumen'),
        ),
      const Divider(color: line),
      if (m.editable)
        TextButton(
          onPressed: store.busy ? null : () => edit(m, false),
          child: const Text('Editar sesión'),
        ),
      TextButton(
        onPressed: store.busy ? null : () => edit(m, true),
        child: const Text('Duplicar sesión'),
      ),
      if (m.completed > 0 && !m.running && m.spent == 0)
        TextButton(
          onPressed: store.busy
              ? null
              : () async {
                  if (await confirm(
                    ctx,
                    '¿Reabrir la ronda ${m.completed}?',
                    'Se recuperarán las mismas parejas con el reloj restablecido.',
                    'Reabrir',
                  )) {
                    if (await store.update(m, (s) => s.undo()) && mounted) {
                      setState(() => index = m.completed - 1);
                    }
                  }
                },
          child: const Text('Deshacer último cierre'),
        ),
      TextButton(
        onPressed: store.busy ? null : () => remove(m),
        child: const Text(
          'Eliminar sesión',
          style: TextStyle(color: Color(0xffA53127)),
        ),
      ),
    ];
  });
}

String clockText(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

class Live extends StatelessWidget {
  const Live(this.store, this.id, {super.key});
  final Workshop store;
  final String id;
  Future<void> finish(BuildContext c, Meetup m) async {
    final last = m.completed + 1 == m.rounds;
    if (!await confirm(
      c,
      last ? '¿Cerrar la sesión?' : '¿Cerrar esta ronda?',
      last
          ? 'Se registrará la última ronda y verás un resumen.'
          : 'Al cerrar se mostrarán las parejas de la siguiente ronda.',
      'Confirmar cierre',
    )) {
      return;
    }
    final ok = await store.update(m, (s) => s.advance());
    if (ok && c.mounted) {
      if (last) {
        Navigator.pushReplacement(
          c,
          MaterialPageRoute(builder: (_) => Results(store.find(id)!)),
        );
      } else {
        final scroll = PrimaryScrollController.maybeOf(c);
        if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Frame(store, 'En vivo', (ctx) {
    final m = store.find(id);
    if (m == null || m.finished) return [];
    final i = m.completed;
    return [
      label('RONDA ${i + 1} DE ${m.rounds}  ·  ${m.people.length} PERSONAS'),
      small,
      Text(m.title, style: face(25)),
      gap,
      TimerCard(m, store),
      gap,
      Text(prompts[i % prompts.length], style: face(21)),
      gap,
      Row(
        children: [
          Expanded(child: Text('Mesas', style: face(19))),
          IconButton(
            tooltip: 'Copiar parejas',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () => copyText(ctx, m.describe(i)),
          ),
        ],
      ),
      Pairs(m.turn(i)),
      gap,
      FilledButton.icon(
        onPressed: store.busy ? null : () => finish(ctx, m),
        icon: const Icon(Icons.check_circle_outline),
        label: Text(i + 1 == m.rounds ? 'Cerrar sesión' : 'Cerrar ronda'),
      ),
      small,
      note('El cierre es manual. Puedes terminar antes o dar más tiempo.'),
    ];
  });
}

class TimerCard extends StatefulWidget {
  const TimerCard(this.item, this.store, {super.key});
  final Meetup item;
  final Workshop store;
  @override
  State<TimerCard> createState() => _TimerState();
}

class _TimerState extends State<TimerCard> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (widget.item.running &&
          widget.item.remaining(widget.store.now()) != previous) {
        setState(() {});
      }
    });
  }

  int? previous;
  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.item, s = widget.store;
    final seconds = m.remaining(s.now());
    previous = seconds;
    return panel(
      stack([
        Row(
          children: [
            Expanded(
              child: stack([
                label(
                  seconds == 0
                      ? 'TIEMPO CUMPLIDO'
                      : m.running
                      ? 'EN MARCHA'
                      : m.spent > 0
                      ? 'EN PAUSA'
                      : 'TEMPORIZADOR',
                  color: lime,
                ),
                small,
                Semantics(
                  liveRegion: seconds == 0,
                  excludeSemantics: true,
                  label: '${seconds ~/ 60} minutos y ${seconds % 60} segundos',
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      clockText(seconds),
                      style: face(54, color: Colors.white).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ]),
            ),
            orbit(
              phase: m.completed,
              count: m.people.length + (m.people.length % 2),
              size: 76,
            ),
          ],
        ),
        gap,
        LinearProgressIndicator(
          value: seconds / m.duration,
          color: lime,
          backgroundColor: muted,
          minHeight: 6,
          borderRadius: BorderRadius.circular(5),
        ),
        gap,
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: s.busy
                    ? null
                    : () => s.update(
                        m,
                        (item) => seconds == 0
                            ? item.reset().toggle(s.now())
                            : item.toggle(s.now()),
                      ),
                style: FilledButton.styleFrom(
                  backgroundColor: lime,
                  foregroundColor: ink,
                ),
                icon: Icon(
                  m.running && seconds > 0
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                ),
                label: Text(
                  seconds == 0
                      ? 'Repetir'
                      : m.running
                      ? 'Pausar'
                      : m.spent > 0
                      ? 'Reanudar'
                      : 'Iniciar',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Restablecer reloj',
              onPressed: s.busy
                  ? null
                  : () => s.update(m, (item) => item.reset()),
              icon: const Icon(Icons.replay_rounded, color: Colors.white),
            ),
          ],
        ),
      ]),
      color: ink,
      pad: 20,
    );
  }
}

class Results extends StatelessWidget {
  const Results(this.item, {super.key});
  final Meetup item;
  @override
  Widget build(BuildContext context) {
    final m = item;
    final rows = [
      for (final name in m.people)
        (
          name: name,
          partners: [
            for (int i = 0; i < m.completed; i++)
              if (m.turn(i).partner(name) case final String other) other,
          ],
        ),
    ];
    final text = [
      m.title,
      '${m.completed}/${m.rounds} rondas · ${m.conversations} conversaciones',
      for (final r in rows)
        '${r.name}: ${r.partners.isEmpty ? 'Sin encuentros' : r.partners.join(', ')}',
    ].join('\n');
    return Scaffold(
      appBar: AppBar(
        title: Text('Resumen', style: face(21)),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: [
                panel(
                  stack([
                    label(
                      m.finished ? 'SESIÓN CERRADA' : 'AVANCE',
                      color: lime,
                    ),
                    small,
                    Text(m.title, style: face(24, color: Colors.white)),
                    gap,
                    Text('${m.conversations}', style: face(44, color: lime)),
                    Text(
                      'Conversaciones sin repetir',
                      style: face(17, color: Colors.white),
                    ),
                    small,
                    Text(
                      '${m.completed} de ${m.rounds} rondas cerradas',
                      style: face(15, color: Colors.white),
                    ),
                  ]),
                  color: ink,
                ),
                gap,
                OutlinedButton.icon(
                  onPressed: () => copyText(context, text),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copiar resumen'),
                ),
                gap,
                Text('Encuentros por persona', style: face(21)),
                small,
                note(
                  'El recuento usa las parejas asignadas en rondas cerradas. No verifica asistencia.',
                ),
                gap,
                if (m.completed == 0)
                  panel(
                    note('Cierra la primera ronda para ver los encuentros.'),
                  )
                else
                  for (final r in rows) ...[
                    panel(
                      stack([
                        Text(
                          '${r.name} · ${r.partners.length}',
                          style: face(18),
                        ),
                        small,
                        note(
                          r.partners.isEmpty
                              ? 'Sin encuentros'
                              : r.partners.join('  ·  '),
                        ),
                        if (r.partners.length < m.completed) ...[
                          small,
                          label('1 DESCANSO'),
                        ],
                      ]),
                    ),
                    small,
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
