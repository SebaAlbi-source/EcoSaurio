import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/budgets/data/drift_budget_repository.dart';
import 'package:ecosaurio/features/budgets/presentation/budgets_page.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Pantallas de presupuestos (US-20). Hoy es el 9 de diciembre de 2026.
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

  Future<void> spend(int amount, String day, {String id = 'm1'}) =>
      DriftMovementRepository(db, clock: () => 3).save(
        Movement(
          id: id,
          kind: MovementKind.expense,
          amount: Money.clp(amount),
          date: LocalDate.parse(day),
          accountId: 'A',
          categoryId: 'base-ex-food',
        ),
      );

  Future<void> seedBudget({String from = '2026-11-01'}) =>
      DriftBudgetRepository(db, clock: () => 2).create(
        Budget(
          id: 'b1',
          categoryId: 'base-ex-food',
          limits: [
            BudgetLimit(
              id: 'l1',
              fromMonth: LocalDate.parse(from),
              amount: const Money.clp(200000),
            ),
          ],
        ),
      );

  Future<void> pump(WidgetTester tester) => pumpEcosaurio(
    tester,
    db,
    overrides: [clockProvider.overrideWithValue(() => now)],
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Las tarjetas del final de Inicio se construyen al desplazarse.
    await revealOnHome(tester, finder);
    final onHome = find.byKey(const Key('dashboard-list')).evaluate();
    if (onHome.isNotEmpty && finder.hitTestable().evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder.hitTestable(),
        300,
        scrollable: find.descendant(
          of: find.byKey(const Key('dashboard-list')),
          matching: find.byType(Scrollable),
        ),
      );
    }
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  // Lo visible primero; si no, lo que quedó fuera de la vista en Inicio.
  String text(WidgetTester tester, String key) {
    final onstage = find.byKey(Key(key));
    final finder = onstage.evaluate().isNotEmpty
        ? onstage
        : find.byKey(Key(key), skipOffstage: false);
    return tester.widget<Text>(finder).data!;
  }

  Future<void> openBudgets(WidgetTester tester) =>
      tap(tester, find.byKey(const Key('open-budgets')));

  testWidgets('sin presupuestos, invita a crear uno', (tester) async {
    await pump(tester);
    await openBudgets(tester);
    expect(find.text(BudgetsPage.emptyMessage), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA20.1: crear y ver 75 % con \$50.000 restantes', (
    tester,
  ) async {
    await onDb(tester, () => spend(150000, '2026-12-02'));
    await pump(tester);
    await openBudgets(tester);
    await tap(tester, find.byKey(const Key('add-budget')));
    await tap(tester, find.byKey(const Key('field-category')));
    await tap(tester, find.text('Alimentación').last);
    await tester.enterText(find.byKey(const Key('field-limit')), '200.000');
    await tap(tester, find.byKey(const Key('save-budget')));

    final id = (await onDb(
      tester,
      DriftBudgetRepository(db, clock: () => 0).getAll,
    )).single.id;
    expect(text(tester, 'budget-used-$id'), r'$150.000 de $200.000 · 75 %');
    expect(text(tester, 'budget-remaining-$id'), r'Te quedan $50.000');

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA20.2: excedido y cerca del límite', (tester) async {
    await onDb(tester, seedBudget);
    await onDb(tester, () => spend(230000, '2026-12-02'));
    await pump(tester);
    // Inicio también lo muestra, bajo «Ver más».
    await revealOnHome(tester, find.byKey(const Key('budget-remaining-b1')));
    expect(
      text(tester, 'budget-remaining-b1'),
      r'Superaste el límite por $30.000',
    );
    await openBudgets(tester);
    expect(text(tester, 'budget-used-b1'), r'$230.000 de $200.000 · 115 %');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('cerca del límite desde el 80 %', (tester) async {
    await onDb(tester, seedBudget);
    await onDb(tester, () => spend(170000, '2026-12-02'));
    await pump(tester);
    await openBudgets(tester);
    expect(
      text(tester, 'budget-remaining-b1'),
      r'Te quedan $30.000 · Cerca del límite',
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA20.3: cambiar el límite rige desde este mes', (tester) async {
    await onDb(tester, seedBudget);
    await onDb(tester, () => spend(100000, '2026-11-10', id: 'old'));
    await pump(tester);
    await openBudgets(tester);
    await tap(tester, find.byKey(const Key('budget-b1')));
    await tester.enterText(find.byKey(const Key('field-limit')), '250000');
    await tap(tester, find.byKey(const Key('save-budget')));
    expect(text(tester, 'budget-used-b1'), r'$0 de $250.000 · 0 %');

    await tap(tester, find.byKey(const Key('budgets-month-prev')));
    expect(text(tester, 'budget-used-b1'), r'$100.000 de $200.000 · 50 %');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA20.4: compromiso pendiente aparte', (tester) async {
    await onDb(tester, seedBudget);
    await onDb(
      tester,
      () => DriftCommitmentRepository(db, clock: () => 2).save(
        Commitment(
          id: 'super',
          kind: CommitmentKind.expense,
          name: 'Supermercado',
          categoryId: 'base-ex-food',
          estimatedAmount: const Money.clp(80000),
          schedule: Schedule(LocalDate(2026, 12, 20), Frequency.monthly),
          activeFrom: LocalDate(2026, 12, 1),
        ),
      ),
    );
    await pump(tester);
    await openBudgets(tester);
    expect(text(tester, 'budget-used-b1'), r'$0 de $200.000 · 0 %');
    expect(text(tester, 'budget-pending-b1'), r'y $80.000 en pagos pendientes');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('eliminar pide confirmación', (tester) async {
    await onDb(tester, seedBudget);
    await pump(tester);
    await openBudgets(tester);
    await tap(tester, find.byKey(const Key('budget-b1')));
    await tap(tester, find.byKey(const Key('delete-budget')));
    await tap(tester, find.byKey(const Key('confirm-delete-budget')));
    expect(find.text(BudgetsPage.emptyMessage), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });
}
