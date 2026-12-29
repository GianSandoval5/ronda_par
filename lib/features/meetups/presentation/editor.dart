import 'package:material_ui/material_ui.dart';

import '../domain/meetup.dart';
import 'store.dart';
import 'ui.dart';

class Editor extends StatefulWidget {
  const Editor(this.store, {super.key, this.source, this.copy = false});
  final Workshop store;
  final Meetup? source;
  final bool copy;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  late final title = TextEditingController(
    text: widget.copy
        ? '${widget.source!.title} · copia'
        : widget.source?.title,
  );
  late final aliases = TextEditingController(
    text: widget.source?.people.join('\n'),
  );
  late final id = widget.copy
      ? widget.store.newId()
      : widget.source?.id ?? widget.store.newId();
  late int rounds = widget.source?.rounds ?? 3;
  late int minutes = widget.source?.minutes ?? 3;
  String? error;
  List<String> get people => aliases.text
      .split(RegExp('[,;\\n]'))
      .map(clean)
      .where((v) => v.isNotEmpty)
      .toList();
  @override
  void dispose() {
    title.dispose();
    aliases.dispose();
    super.dispose();
  }

  Future<void> save() async {
    try {
      final m = Meetup(
        id: id,
        title: title.text,
        people: people,
        rounds: rounds,
        minutes: minutes,
      );
      setState(() => error = null);
      final ok = await widget.store.configure(m);
      if (mounted && ok) Navigator.pop(context, id);
    } on Problem catch (e) {
      setState(() => error = e.message);
    }
  }

  Widget stepper(String name, int n, int limit, ValueChanged<int> change) =>
      panel(
        Row(
          children: [
            Expanded(child: Text(name, style: face(16))),
            IconButton(
              tooltip: 'Restar $name',
              onPressed: n <= 1 ? null : () => setState(() => change(n - 1)),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$n', style: face(20)),
            IconButton(
              tooltip: 'Sumar $name',
              onPressed: n >= limit
                  ? null
                  : () => setState(() => change(n + 1)),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        pad: 10,
      );
  @override
  Widget build(BuildContext context) => Frame(
    widget.store,
    widget.copy
        ? 'Duplicar sesión'
        : widget.source == null
        ? 'Nueva sesión'
        : 'Editar sesión',
    (ctx) {
      final limit = maximum(people.length).clamp(1, 19);
      return [
        label('01   /   GRUPO'),
        gap,
        TextField(
          controller: title,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 52,
          decoration: const InputDecoration(
            labelText: 'Nombre de la sesión',
            hintText: 'Ej. Café de ideas',
          ),
        ),
        small,
        TextField(
          controller: aliases,
          keyboardType: TextInputType.multiline,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Alias del grupo',
            alignLabelWithHint: true,
            hintText: 'Luz, Mar, Sol, Leo',
          ),
          onChanged: (_) => setState(() {
            error = null;
            if (people.length >= 3) {
              rounds = rounds.clamp(1, maximum(people.length));
            }
          }),
        ),
        small,
        note(
          '${people.length} personas · Usa entre 3 y 20 alias ficticios, separados por comas o saltos de línea.',
        ),
        if (people.isEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() {
                aliases.text = 'Alba, Bruno, Cielo, Dani, Eva, Félix';
                error = null;
              }),
              icon: const Icon(Icons.group_add_outlined),
              label: const Text('Cargar grupo de ejemplo'),
            ),
          ),
        gap,
        label('02   /   DINÁMICA'),
        gap,
        stepper(
          'Rondas',
          rounds,
          people.length < 3 ? 3 : limit,
          (v) => rounds = v,
        ),
        small,
        stepper('Minutos por ronda', minutes, 15, (v) => minutes = v),
        gap,
        note(
          '${rounds * minutes} minutos de conversación en total.${people.length >= 3 ? ' Máximo de $limit rondas sin repetir pareja.' : ''}${people.length.isOdd ? ' En cada ronda descansa una persona.' : ''}',
        ),
        if (error != null) ...[
          gap,
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: face(15, color: const Color(0xff9B3024)),
            ),
          ),
        ],
        gap,
        FilledButton(
          onPressed: widget.store.busy ? null : save,
          child: Text(
            widget.source != null && !widget.copy
                ? 'Guardar cambios'
                : 'Crear sesión',
          ),
        ),
      ];
    },
  );
}
