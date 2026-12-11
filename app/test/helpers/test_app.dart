import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ecosaurio/app/ecosaurio_app.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/database_provider.dart';
import 'package:ecosaurio/features/settings/application/privacy_providers.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        ActionChip,
        ChoiceChip,
        CircularProgressIndicator,
        Key,
        ListTile,
        Size,
        SizedBox;

/// Base en memoria para pruebas de widgets. El cifrado se prueba aparte, con
/// archivos reales (test/core/persistence).
AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Sin carpeta temporal real: no hay copias de exportaciones que borrar.
final noExportLeftovers = exportLeftoversProvider.overrideWithValue(
  ExportLeftovers(() async => Directory('/no-existe/ecosaurio-pruebas')),
);

/// Monta la app completa sobre [db], con las animaciones desactivadas para
/// que `pumpAndSettle` termine. [overrides] permite fijar, por ejemplo, el
/// reloj. [reopen] entrega la base que se abre si la app vuelve a abrirla
/// (tras borrar todos los datos); sin él, se entrega otra vez [db].
Future<void> pumpEcosaurio(
  WidgetTester tester,
  AppDatabase db, {
  List<Override> overrides = const [],
  AppDatabase Function()? reopen,
}) async {
  // Pantalla de teléfono: 412 × 915 puntos.
  tester.view.physicalSize = const Size(1236, 2745);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  var opened = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async {
          final next = opened++ == 0 ? db : (reopen?.call() ?? db);
          return next;
        }),
        noExportLeftovers,
        ...overrides,
      ],
      child: const EcosaurioApp(),
    ),
  );
  await settle(tester);
}

/// Abre la pestaña Cuentas (la app parte en Inicio desde el Sprint 4).
Future<void> openAccounts(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('nav-accounts')));
  await settle(tester);
}

/// Como `pumpAndSettle`, pero ignora el indicador de carga infinito y
/// avanza el reloj simulado en pasos cortos para que las consultas a la base
/// terminen.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 200; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    final loading = find
        .byType(CircularProgressIndicator)
        .evaluate()
        .isNotEmpty;
    if (!loading && !tester.binding.hasScheduledFrame) return;
  }
  throw StateError('La pantalla no terminó de cargar.');
}

/// Ejecuta una operación de base de datos desde el cuerpo de una prueba de
/// widgets, avanzando el reloj simulado hasta que termine.
Future<T> onDb<T>(WidgetTester tester, Future<T> Function() action) async {
  var done = false;
  late T result;
  Object? error;
  action().then(
    (value) {
      result = value;
      done = true;
    },
    onError: (Object e) {
      error = e;
      done = true;
    },
  );
  for (var i = 0; i < 500 && !done; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  if (error != null) throw error!;
  if (!done) throw StateError('La operación de base de datos no terminó.');
  return result;
}

/// Desmonta la app y cierra la base, para no dejar consultas pendientes.
Future<void> disposeEcosaurio(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await onDb(tester, db.close);
}

class FakeAccessibilityFeatures implements AccessibilityFeatures {
  const FakeAccessibilityFeatures({this.disableAnimations = false});

  @override
  final bool disableAnimations;
  @override
  bool get accessibleNavigation => false;
  @override
  bool get boldText => false;
  @override
  bool get highContrast => false;
  @override
  bool get invertColors => false;
  @override
  bool get onOffSwitchLabels => false;
  @override
  bool get reduceMotion => disableAnimations;
  @override
  bool get supportsAnnounce => false;
  @override
  bool get autoPlayAnimatedImages => !disableAnimations;
  @override
  bool get autoPlayVideos => !disableAnimations;
  @override
  bool get deterministicCursor => false;
}

/// Abre Movimientos › Pagos pendientes (desde el Sprint 7 ya no es pestaña
/// propia).
Future<void> openPayments(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('nav-movements')));
  await settle(tester);
  await tester.tap(find.byKey(const Key('tab-payments')));
  await settle(tester);
}

/// Abre la pestaña Metas y ahorro, en Metas o en Presupuestos.
Future<void> openSavings(WidgetTester tester, {bool budgets = false}) async {
  await tester.tap(find.byKey(const Key('nav-savings')));
  await settle(tester);
  if (budgets) {
    await tester.tap(find.byKey(const Key('tab-budgets')));
    await settle(tester);
  }
}

/// Elige [option] en un campo de fichas (Sprint 8): toca la ficha si está a
/// la vista o la busca en «Más».
Future<void> pickChip(WidgetTester tester, String field, String option) async {
  final fieldFinder = find.byKey(Key(field));
  final chip = find.descendant(
    of: fieldFinder,
    matching: find.widgetWithText(ChoiceChip, option),
  );
  if (chip.evaluate().isEmpty) {
    final more = find.descendant(
      of: fieldFinder,
      matching: find.widgetWithText(ActionChip, 'Más'),
    );
    await tester.ensureVisible(more);
    await tester.tap(more);
    await settle(tester);
    final row = find.widgetWithText(ListTile, option).last;
    await tester.ensureVisible(row);
    await tester.tap(row);
  } else {
    await tester.ensureVisible(chip);
    await tester.tap(chip);
  }
  await settle(tester);
}

/// Abre la nota plegada (Sprint 8) y escribe [text] en ella.
Future<void> enterNote(
  WidgetTester tester,
  String fieldKey,
  String text,
) async {
  if (find.byKey(Key(fieldKey)).evaluate().isEmpty) {
    await tester.ensureVisible(find.byKey(const Key('add-note')));
    await tester.tap(find.byKey(const Key('add-note')));
    await settle(tester);
  }
  await tester.enterText(find.byKey(Key(fieldKey)), text);
}

/// Categorías, presupuestos y metas de Inicio están bajo «Ver más»
/// (Sprint 9, D4). Si [finder] no está y «Ver más» está cerrado, lo abre.
Future<void> revealOnHome(WidgetTester tester, Finder finder) async {
  final more = find.byKey(const Key('dashboard-more'));
  if (finder.evaluate().isNotEmpty || more.evaluate().isEmpty) return;
  if (find.text('Ver más').evaluate().isEmpty) return;
  await tester.ensureVisible(more);
  await settle(tester);
  await tester.tap(more);
  await settle(tester);
}
