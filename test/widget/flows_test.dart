import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ronda_par/main.dart';
import 'package:ronda_par/features/meetups/presentation/store.dart';

import '../helpers.dart';

void main() {
  Future<void> start(
    WidgetTester t,
    Memory db, {
    double width = 412,
    int Function()? clock,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 900);
    addTearDown(t.view.reset);
    await t.pumpWidget(RondaPar(Workshop(db, clock: clock)));
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, String title) async {
    final f = title == '02'
        ? find.widgetWithText(ChoiceChip, title)
        : find.text(title);
    await t.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets('vacío, formulario, corrección y alta en pantalla estrecha', (
    t,
  ) async {
    final db = Memory();
    await start(t, db, width: 320);
    expect(find.text('Sin sesiones activas'), findsOneWidget);
    await press(t, 'Nueva sesión');
    await t.enterText(find.byType(TextField).first, 'Café con código');
    await t.enterText(find.byType(TextField).last, 'Ari, Sol, ari');
    await press(t, 'Crear sesión');
    expect(find.textContaining('Hay alias repetidos'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, 'Ari, Sol, Leo');
    await press(t, 'Crear sesión');
    expect(find.text('Programa'), findsOneWidget);
    expect(find.text('Descansa esta ronda · Ari'), findsOneWidget);
    expect(db.items.single.people, ['Ari', 'Sol', 'Leo']);
    await press(t, '02');
    expect(find.text('Descansa esta ronda · Ari'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('pausar, reanudar, cerrar y reabrir una ronda', (t) async {
    var now = 1000;
    final db = Memory([sample(rounds: 1)]);
    await start(t, db, clock: () => now);
    await press(t, 'Comunidad Piura');
    await press(t, 'Abrir ronda 1');
    await press(t, 'Iniciar');
    now += 61000;
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('01:59'), findsOneWidget);
    await press(t, 'Pausar');
    expect(db.items.single.spent, 61);
    now += 15000;
    await t.pump(const Duration(seconds: 1));
    expect(find.text('01:59'), findsOneWidget);
    await press(t, 'Reanudar');
    now += 119000;
    await t.pump(const Duration(seconds: 1));
    expect(find.text('TIEMPO CUMPLIDO'), findsOneWidget);
    expect(db.items.single.finished, isFalse);
    await press(t, 'Cerrar sesión');
    await t.tap(find.text('Confirmar cierre'));
    await t.pumpAndSettle();
    expect(find.text('Conversaciones sin repetir'), findsOneWidget);
    expect(db.items.single.conversations, 3);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press(t, 'Deshacer último cierre');
    await t.tap(find.text('Reabrir'));
    await t.pumpAndSettle();
    expect(db.items.single.completed, 0);
  });
  testWidgets('reintentar, duplicar, cancelar y confirmar una eliminación', (
    t,
  ) async {
    final db = Memory([sample()])..offline = true;
    await start(t, db, width: 820);
    expect(find.text('Laboratorio detenido'), findsOneWidget);
    db.offline = false;
    await press(t, 'Reintentar');
    await press(t, 'Comunidad Piura');
    await press(t, 'Duplicar sesión');
    await press(t, 'Crear sesión');
    expect(db.items.length, 2);
    await press(t, 'Eliminar sesión');
    await t.tap(find.text('Cancelar'));
    await t.pumpAndSettle();
    expect(db.items.length, 2);
    await press(t, 'Eliminar sesión');
    await t.tap(find.text('Sí, eliminar'));
    await t.pumpAndSettle();
    expect(db.items.single.id, 'm1');
  });
  testWidgets('varias rondas, edición y vista del historial', (t) async {
    final db = Memory([sample(rounds: 2)]);
    await start(t, db);
    await press(t, 'Comunidad Piura');
    await press(t, 'Editar sesión');
    await t.enterText(find.byType(TextField).first, 'Taller abierto');
    await press(t, 'Guardar cambios');
    await press(t, 'Abrir ronda 1');
    await press(t, 'Cerrar ronda');
    await t.tap(find.text('Confirmar cierre'));
    await t.pumpAndSettle();
    expect(find.textContaining('RONDA 2 DE 2'), findsOneWidget);
    await press(t, 'Cerrar sesión');
    await t.tap(find.text('Confirmar cierre'));
    await t.pumpAndSettle();
    expect(db.items.single.conversations, 6);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await press(t, 'Cerradas · 1');
    expect(find.text('Taller abierto'), findsOneWidget);
  });
}
