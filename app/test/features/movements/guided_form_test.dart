import 'package:ecosaurio/core/companions/character_pose.dart';
import 'package:ecosaurio/core/companions/companion_header.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/companions/application/dialogue_catalog.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/movements/presentation/movement_labels.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Formularios guiados del Sprint 8 (CA8.1 a CA8.6, CA8.11, CA8.12), sobre el
/// formulario de gasto.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
    await DriftAccountRepository(db, clock: () => 1).save(
      const Account(
        id: 'acc0',
        name: 'Banco',
        type: AccountType.demand,
        initialBalance: Money.clp(100000),
        status: AccountStatus.active,
      ),
    );
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openNewExpense(WidgetTester tester) async {
    await pumpEcosaurio(tester, db);
    await tap(tester, find.byKey(const Key('nav-movements')));
    await tap(tester, find.byKey(const Key('add-movement')));
    await tap(tester, find.byKey(const Key('add-expense')));
  }

  Finder chipsOf(String field) => find.descendant(
    of: find.byKey(Key(field)),
    matching: find.byType(ChoiceChip),
  );

  bool selected(WidgetTester tester, String key) =>
      tester.widget<ChoiceChip>(find.byKey(Key(key))).selected;

  testWidgets('CA8.1, CA8.2: 6 categorías por uso y «Más» con todas', (
    tester,
  ) async {
    await onDb(tester, () async {
      final repo = DriftMovementRepository(db, clock: () => 2);
      for (final id in ['m1', 'm2']) {
        await repo.save(
          Movement(
            id: id,
            kind: MovementKind.expense,
            amount: const Money.clp(1000),
            date: LocalDate(2026, 12, 1),
            accountId: 'acc0',
            categoryId: 'base-ex-health',
          ),
        );
      }
    });
    await openNewExpense(tester);

    final chips = chipsOf('field-category');
    expect(chips, findsNWidgets(6));
    // La más usada va primero.
    expect(
      tester.widget<ChoiceChip>(chips.first).key,
      const Key('chip-category-base-ex-health'),
    );
    expect(find.byKey(const Key('chip-category-base-ex-pets')), findsNothing);

    await tap(tester, find.byKey(const Key('chip-category-more')));
    await tap(tester, find.byKey(const Key('sheet-category-base-ex-pets')));
    // La elegida desde «Más» queda a la vista y marcada.
    expect(selected(tester, 'chip-category-base-ex-pets'), isTrue);
    expect(chipsOf('field-category'), findsNWidgets(6));

    // La cuenta también se elige con fichas.
    await tap(tester, find.byKey(const Key('chip-account-acc0')));
    expect(selected(tester, 'chip-account-acc0'), isTrue);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA8.3: Hoy por defecto; Ayer cambia la fecha', (tester) async {
    await openNewExpense(tester);
    expect(selected(tester, 'date-today'), isTrue);
    await tap(tester, find.byKey(const Key('date-yesterday')));
    expect(selected(tester, 'date-yesterday'), isTrue);
    expect(selected(tester, 'date-today'), isFalse);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA8.4: la nota parte plegada y se abre a pedido', (
    tester,
  ) async {
    await openNewExpense(tester);
    expect(find.byKey(const Key('field-description')), findsNothing);
    await tap(tester, find.byKey(const Key('add-note')));
    expect(find.byKey(const Key('field-description')), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA8.5: Guardar queda fuera de la lista desplazable', (
    tester,
  ) async {
    await openNewExpense(tester);
    final save = find.byKey(const Key('save-movement'));
    expect(
      find.ancestor(of: save, matching: find.byType(Scrollable)),
      findsNothing,
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA8.11: con errores, Eco duda y dice qué falta', (tester) async {
    await openNewExpense(tester);
    CharacterPose pose() =>
        tester.widget<CompanionHeader>(find.byType(CompanionHeader)).pose;
    expect(pose(), CompanionSituation.expenseNew.pose);

    await tap(tester, find.byKey(const Key('save-movement')));
    expect(pose(), CharacterPose.ecoDoubt);
    final line = tester
        .widget<Text>(find.byKey(const Key('companion-line')))
        .data!;
    expect(
      DialogueCatalog.linesFor(CompanionSituation.formError).map((l) => l.text),
      contains(line),
    );
    expect(find.text(MovementLabels.invalidAmount), findsOneWidget);
    expect(find.text('Elige una categoría.'), findsOneWidget);
    expect(find.text('Elige una cuenta.'), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA8.12: el «?» del monto muestra la ayuda de Eco', (
    tester,
  ) async {
    await openNewExpense(tester);
    await tap(tester, find.byKey(const Key('help-amount')));
    expect(
      find.text(DialogueCatalog.help(FieldHelpTopic.amount)),
      findsOneWidget,
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA8.6: al guardar aparece la confirmación con Eco', (
    tester,
  ) async {
    await openNewExpense(tester);
    await tester.enterText(find.byKey(const Key('field-amount')), '5000');
    await pickChip(tester, 'field-category', 'Alimentación');
    await pickChip(tester, 'field-account', 'Banco');
    await tap(tester, find.byKey(const Key('save-movement')));

    expect(find.text('Nuevo gasto'), findsNothing);
    expect(find.byKey(const Key('save-confirmation')), findsOneWidget);
    final line = tester
        .widget<Text>(find.byKey(const Key('save-confirmation-text')))
        .data!;
    expect(
      DialogueCatalog.linesFor(CompanionSituation.saved).map((l) => l.text),
      contains(line),
    );
    // Se va sola.
    await tester.pump(const Duration(seconds: 4));
    await settle(tester);
    expect(find.byKey(const Key('save-confirmation')), findsNothing);
    await disposeEcosaurio(tester, db);
  });
}
