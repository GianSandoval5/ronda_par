import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../domain/meetup.dart';
import 'store.dart';

const ink = Color(0xff103838),
    teal = Color(0xff00665F),
    mist = Color(0xffDAF2E9),
    lime = Color(0xffD3F782),
    coral = Color(0xffFFAE86),
    paper = Color(0xffF4F8F5),
    muted = Color(0xff456561),
    line = Color(0xffD4E4DE);
const gap = SizedBox(height: 16);
const small = SizedBox(height: 8);
TextStyle face(
  double size, {
  Color color = ink,
  FontWeight weight = FontWeight.w700,
}) => TextStyle(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: 1.22,
  letterSpacing: size >= 25 ? -0.85 : 0,
);
Text label(String value, {Color color = teal}) =>
    Text(value, style: face(12, color: color).copyWith(letterSpacing: 1.25));
Text note(String value) => Text(
  value,
  style: face(15, color: muted, weight: FontWeight.w400).copyWith(height: 1.42),
);
Widget panel(Widget child, {Color color = Colors.white, double pad = 18}) =>
    Container(
      width: double.infinity,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: color == Colors.white ? Border.all(color: line) : null,
      ),
      child: child,
    );
Widget stack(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  children: children,
);

class Orbit extends CustomPainter {
  const Orbit(this.phase, this.count);
  final int phase, count;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide * .39, center = size.center(Offset.zero);
    final pen = Paint()
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..color = const Color(0xff579388);
    canvas.drawCircle(center, r, pen);
    Offset pt(int i) =>
        center + Offset.fromDirection(2 * math.pi * i / count - math.pi / 2, r);
    for (int i = 0; i < count ~/ 2; i++) {
      final a = pt(i + phase), b = pt(count - 1 - i + phase);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(center.dx, center.dy, b.dx, b.dy);
      canvas.drawPath(path, pen..color = i.isEven ? lime : coral);
    }
    pen.style = PaintingStyle.fill;
    for (int i = 0; i < count; i++) {
      final at = pt(i + phase);
      canvas.drawCircle(at, r * .205, pen..color = ink);
      canvas.drawCircle(
        at,
        r * .157,
        pen..color = i < count / 2 ? lime : coral,
      );
    }
  }

  @override
  bool shouldRepaint(Orbit old) => phase != old.phase || count != old.count;
}

Widget orbit({int phase = 0, int count = 6, double size = 88}) =>
    ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: Orbit(phase, count)),
    );

class Frame extends StatelessWidget {
  const Frame(
    this.store,
    this.title,
    this.content, {
    super.key,
    this.actions = const [],
    this.home = false,
  });
  final Workshop store;
  final String title;
  final List<Widget> Function(BuildContext) content;
  final List<Widget> actions;
  final bool home;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        leading: home
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 9, 0, 9),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: orbit(size: 28),
                  ),
                ),
              )
            : null,
        title: Text(title, style: face(21)),
        centerTitle: false,
        actions: actions,
        bottom: store.busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(semanticsLabel: 'Sincronizando'),
              )
            : null,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                if (store.error != null)
                  Container(
                    width: double.infinity,
                    color: const Color(0xffffe7df),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        store.error!,
                        style: face(14, color: const Color(0xff8d2817)),
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: content(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<T?> push<T>(BuildContext c, Widget child) =>
    Navigator.of(c).push<T>(MaterialPageRoute(builder: (_) => child));
Future<bool> confirm(
  BuildContext c,
  String title,
  String explanation,
  String action,
) async =>
    await showDialog<bool>(
      context: c,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(explanation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
Future<void> copyText(BuildContext c, String value) async {
  var message = 'Texto copiado';
  try {
    await Clipboard.setData(ClipboardData(text: value));
  } catch (_) {
    message = 'No se pudo copiar. Revisa el permiso del portapapeles.';
  }
  if (c.mounted) {
    ScaffoldMessenger.of(c)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class Pairs extends StatelessWidget {
  const Pairs(this.turn, {super.key});
  final Turn turn;
  @override
  Widget build(BuildContext context) => panel(
    stack([
      for (final (i, p) in turn.pairs.indexed) ...[
        if (i != 0) const Divider(height: 28, color: line),
        Semantics(
          label: 'Mesa ${i + 1}, ${p.a} con ${p.b}',
          excludeSemantics: true,
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i.isEven ? mist : const Color(0xffFFE9DC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${i + 1}'.padLeft(2, '0'), style: face(14)),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(p.a, style: face(17))),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.swap_horiz_rounded, color: teal),
              ),
              Expanded(
                child: Text(p.b, style: face(17), textAlign: TextAlign.end),
              ),
            ],
          ),
        ),
      ],
      if (turn.rest != null) ...[
        gap,
        panel(
          Text('Descansa esta ronda · ${turn.rest}', style: face(15)),
          color: mist,
          pad: 12,
        ),
      ],
    ]),
  );
}
