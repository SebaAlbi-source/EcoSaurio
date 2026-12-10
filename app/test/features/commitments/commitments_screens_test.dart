import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/commitments/presentation/commitments_page.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Pantallas de compromisos y confirmación de pago (US-14, US-15, US-16).
/// Hoy es el 9 de diciembre de 2026.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 9, 12).toUtc().millisecondsSinceEpoch;

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
    await DriftAccountRepository(db, clock: () => 1).save(
      const Account(
        id: 'A',
        name: 'Banco',
        type: AccountType.checking,
        initialBalance: Money.clp(500000),
        status: AccountStatus.active,
      ),
    );
  });

  Future<void> seedRent({String firstDue = '2026-12-05'}) =>
      DriftCommitmentRepository(db, clock: () => 2).save(
        Commitment(
          id: 'rent',
          kind: CommitmentKind.expense,
          name: 'Arriendo',
          estimatedAmount: const Money.clp(300000),
          categoryId: 'base-ex-housing',
          schedule: Schedule(LocalDate.parse(firstDue), Frequency.monthly),
          accountId: 'A',
          status: CommitmentStatus.active,
          activeFrom: LocalDate(2026, 11, 1),
        ),
      );

  Future<void> pump(WidgetTester tester) => pumpEcosaurio(
    tester,
    db,
    overrides: [clockProvider.overrideWithValue(() => now)],
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> choose(WidgetTester tester, String field, String option) async {
    await tap(tester, find.byKey(Key(field)));
    await tap(tester, find.text(option).last);
  }

  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  Future<void> goTo(WidgetTester tester, String nav) =>
      tap(tester, find.byKey(Key(nav)));

  Future<List<Movement>> movements(WidgetTester tester) =>
      onDb(tester, DriftMovementRepository(db, clock: () => 3).getAll);

  testWidgets('sin compromisos, Eco invita y la estimación es \$0', (
    tester,
  ) async {
    await pump(tester);
    await openPayments(tester);

    expect(find.text(CommitmentsPage.emptyMessage), findsOneWidget);
    expect(text(tester, 'estimate-commitments'), r'$0');
    expect(text(tester, 'estimate-income'), r'$0');

    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'US-15, CA13.2: crear un compromiso lo muestra y no cambia el saldo',
    (tester) async {
      await pump(tester);
      await openPayments(tester);
      await tap(tester, find.byKey(const Key('add-commitment')));
      await tap(tester, find.byKey(const Key('add-commitment-expense')));

      await tester.enterText(find.byKey(const Key('field-name')), 'Internet');
      await tester.enterText(find.byKey(const Key('field-amount')), '25.990');
      await choose(tester, 'field-category', 'Servicios básicos');
      await tap(tester, find.byKey(const Key('save-commitment')));

      expect(find.text('Internet'), findsWidgets);
      expect(text(tester, 'estimate-commitments'), r'$25.990');
      expect(await movements(tester), isEmpty);

      await goTo(tester, 'nav-accounts');
      expect(find.text(r'$500.000'), findsWidgets);

      await disposeEcosaurio(tester, db);
    },
  );

  testWidgets('crear valida nombre, monto y categoría', (tester) async {
    await pump(tester);
    await openPayments(tester);
    await tap(tester, find.byKey(const Key('add-commitment')));
    await tap(tester, find.byKey(const Key('add-commitment-income')));
    await tap(tester, find.byKey(const Key('save-commitment')));

    expect(find.text('Escribe un nombre.'), findsOneWidget);
    expect(find.text('Elige una categoría.'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'CA16.1: confirmar un pago atrasado crea el gasto con el monto real',
    (tester) async {
      await onDb(tester, seedRent);
      await pump(tester);
      await openPayments(tester);

      expect(find.text('Atrasados'), findsOneWidget);
      await tap(tester, find.byKey(const Key('occurrence-rent-2026-12-05')));
      expect(find.textContaining('Venció el 5 dic 2026'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('field-amount')), '310000');
      await tap(tester, find.byKey(const Key('confirm-payment')));

      // La tarjeta queda como «Pagado», sin botón (CA8.8).
      expect(find.text('Atrasados'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('due-label-rent-2026-12-05')),
          matching: find.text('Pagado'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('pay-rent-2026-12-05')), findsNothing);
      final saved = await movements(tester);
      expect(saved, hasLength(1));
      expect(saved.single.amount, const Money.clp(310000));
      expect(saved.single.origin, MovementOrigin.recurrence);
      expect(saved.single.date, LocalDate(2026, 12, 5));

      await goTo(tester, 'nav-accounts');
      expect(find.text(r'$190.000'), findsWidgets);

      await disposeEcosaurio(tester, db);
    },
  );

  String dueLabel(WidgetTester tester, String id) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(Key('due-label-$id')),
          matching: find.byType(Text),
        ),
      )
      .data!;

  testWidgets('CA8.7: tarjetas con estado según la fecha', (tester) async {
    for (final (due, label) in [
      ('2026-12-05', 'Atrasado'),
      ('2026-12-09', 'Vence hoy'),
      ('2026-12-10', 'Vence mañana'),
      ('2026-12-12', 'Vence en 3 días'),
    ]) {
      await onDb(tester, () => seedRent(firstDue: due));
      await pump(tester);
      await openPayments(tester);
      expect(dueLabel(tester, 'rent-$due'), label, reason: due);
      await disposeEcosaurio(tester, db);
      db = memoryDatabase();
      await onDb(tester, () => WelcomeRepository(db).markSeen());
      await onDb(
        tester,
        () => DriftAccountRepository(db, clock: () => 1).save(
          const Account(
            id: 'A',
            name: 'Banco',
            type: AccountType.checking,
            initialBalance: Money.clp(500000),
            status: AccountStatus.active,
          ),
        ),
      );
    }
  });

  testWidgets('CA8.8: «Ya lo pagué» trae el monto puesto y confirma', (
    tester,
  ) async {
    await onDb(tester, seedRent);
    await pump(tester);
    await openPayments(tester);

    await tap(tester, find.byKey(const Key('pay-rent-2026-12-05')));
    final amount = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('field-amount')),
        matching: find.byType(EditableText),
      ),
    );
    expect(amount.controller.text, '300.000');
    await tap(tester, find.byKey(const Key('confirm-payment')));

    expect(dueLabel(tester, 'rent-2026-12-05'), 'Pagado');
    expect(find.byKey(const Key('save-confirmation')), findsOneWidget);
    expect(await movements(tester), hasLength(1));
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA16.2: asociar un gasto ya anotado no lo duplica', (
    tester,
  ) async {
    await onDb(tester, seedRent);
    await onDb(
      tester,
      () => DriftMovementRepository(db, clock: () => 3).save(
        Movement(
          id: 'm1',
          kind: MovementKind.expense,
          amount: const Money.clp(300000),
          date: LocalDate(2026, 12, 4),
          accountId: 'A',
          categoryId: 'base-ex-housing',
        ),
      ),
    );
    await pump(tester);
    await openPayments(tester);
    await tap(tester, find.byKey(const Key('occurrence-rent-2026-12-05')));

    expect(find.byKey(const Key('candidate-m1')), findsOneWidget);
    await tap(tester, find.byKey(const Key('associate-m1')));

    expect(find.text('Atrasados'), findsNothing);
    expect(find.byKey(const Key('pay-rent-2026-12-05')), findsNothing);
    expect(await movements(tester), hasLength(1));

    // El historial muestra a qué pago pendiente quedó enlazado.
    await goTo(tester, 'tab-registered');
    expect(find.textContaining('Pago pendiente: Arriendo'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA16.5: omitir un vencimiento no crea movimientos', (
    tester,
  ) async {
    await onDb(tester, seedRent);
    await pump(tester);
    await openPayments(tester);
    await tap(tester, find.byKey(const Key('occurrence-rent-2026-12-05')));

    expect(find.byKey(const Key('no-candidates')), findsOneWidget);
    await tap(tester, find.byKey(const Key('skip-occurrence')));

    expect(find.byKey(const Key('occurrence-rent-2026-12-05')), findsNothing);
    expect(await movements(tester), isEmpty);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA15.2: pausar quita los vencimientos y reanudar los devuelve', (
    tester,
  ) async {
    await onDb(tester, () => seedRent(firstDue: '2026-12-20'));
    await pump(tester);
    await openPayments(tester);
    expect(find.byKey(const Key('occurrence-rent-2026-12-20')), findsOneWidget);

    await tap(tester, find.byKey(const Key('commitment-rent')));
    await tap(tester, find.byKey(const Key('pause-commitment')));
    expect(find.byKey(const Key('occurrence-rent-2026-12-20')), findsNothing);
    expect(text(tester, 'estimate-commitments'), r'$0');

    await tap(tester, find.byKey(const Key('commitment-rent')));
    await tap(tester, find.byKey(const Key('resume-commitment')));
    expect(find.byKey(const Key('occurrence-rent-2026-12-20')), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('finalizar pide confirmación', (tester) async {
    await onDb(tester, () => seedRent(firstDue: '2026-12-20'));
    await pump(tester);
    await openPayments(tester);

    await tap(tester, find.byKey(const Key('commitment-rent')));
    await tap(tester, find.byKey(const Key('end-commitment')));
    await tap(tester, find.text('Cancelar'));
    expect(find.text('Estado: Activo'), findsOneWidget);

    await tap(tester, find.byKey(const Key('end-commitment')));
    await tap(tester, find.byKey(const Key('confirm-end')));
    expect(find.byKey(const Key('occurrence-rent-2026-12-20')), findsNothing);
    expect(find.textContaining('Finalizado'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });
}
