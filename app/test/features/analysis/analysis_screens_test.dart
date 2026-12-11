import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/analysis/presentation/analysis_labels.dart';
import 'package:ecosaurio/features/budgets/data/drift_budget_repository.dart';
import 'package:ecosaurio/features/goals/data/drift_goal_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Dinoanálisis de Saurio (US-23, US-37). Hoy es el 9 de diciembre de 2026.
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
        initialBalance: Money.clp(1000000),
        status: AccountStatus.active,
      ),
    );
  });

  Future<void> seed(String id, int amount, String day, String category) =>
      DriftMovementRepository(db, clock: () => 2).save(
        Movement(
          id: id,
          kind: MovementKind.expense,
          amount: Money.clp(amount),
          date: LocalDate.parse(day),
          accountId: 'A',
          categoryId: category,
        ),
      );

  Future<void> pump(WidgetTester tester) => pumpEcosaurio(
    tester,
    db,
    overrides: [clockProvider.overrideWithValue(() => now)],
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await revealOnHome(tester, finder);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  String tileText(WidgetTester tester, String key) => tester
      .widgetList<Text>(
        find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)),
      )
      .map((t) => t.data)
      .join(' | ');

  testWidgets('CA10.4, CA10.7: sin historia, Saurio lo dice y no compara', (
    tester,
  ) async {
    await onDb(tester, () => seed('e1', 20000, '2026-12-02', 'base-ex-food'));
    await pump(tester);
    await tap(tester, find.byKey(const Key('open-analysis')));

    expect(find.text(AnalysisLabels.missingHistory), findsOneWidget);
    expect(find.byKey(const Key('analysis-top')), findsOneWidget);
    expect(find.text('Respecto del mes pasado'), findsNothing);
    expect(find.byKey(const Key('analysis-idea')), findsNothing);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA10.1, CA10.2, CA10.3, CA10.5: mayor gasto, cambios e idea', (
    tester,
  ) async {
    await onDb(tester, () async {
      await seed('h', 50000, '2026-10-20', 'base-ex-food');
      // Mes pasado: comida 60.000 hasta el 9 y 40.000 después (no se
      // compara); transporte 20.000.
      await seed('n1', 60000, '2026-11-05', 'base-ex-food');
      await seed('n2', 40000, '2026-11-20', 'base-ex-food');
      await seed('n3', 20000, '2026-11-03', 'base-ex-transport');
      // Este mes: comida 20.000 y transporte 50.000.
      await seed('d1', 20000, '2026-12-02', 'base-ex-food');
      await seed('d2', 50000, '2026-12-05', 'base-ex-transport');
    });
    await pump(tester);
    await tap(tester, find.byKey(const Key('open-analysis')));

    expect(find.text(AnalysisLabels.intro), findsOneWidget);
    expect(
      tileText(tester, 'analysis-top'),
      'Tu categoría con más gasto este mes fue Transporte. Solo para que '
      r'lo tengas a la vista. | $50.000 · 71 % de lo que gastaste · Dato',
    );
    // Comida: 60.000 → 20.000 (bajó 40.000); transporte: 20.000 → 50.000.
    expect(
      tileText(tester, 'analysis-change-base-ex-food'),
      r'En Alimentación gastaste $40.000 menos que el mes pasado. '
      r'Dinoahorro conseguido. | $60.000 → $20.000 · −66 % · Dato',
    );
    expect(
      tileText(tester, 'analysis-change-base-ex-transport'),
      contains(r'Transporte subió $30.000 respecto del mes pasado'),
    );
    // Idea: comida tuvo 100.000 el mes pasado completo → 10.000.
    expect(
      tileText(tester, 'analysis-idea'),
      r'Si bajas Alimentación un 10 %, serían $10.000 al mes. Es una idea, '
      r'no una tarea. | Estimado sobre $100.000 gastados el mes pasado. · '
      'Estimado',
    );

    // El detalle abre Movimientos filtrado por la categoría.
    await tap(tester, find.byKey(const Key('analysis-change-base-ex-food')));
    expect(find.byKey(const Key('movement-d1')), findsOneWidget);
    expect(find.byKey(const Key('movement-d2')), findsNothing);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA10.7: también se abre desde «Ver más»', (tester) async {
    await pump(tester);
    await tap(tester, find.byKey(const Key('open-analysis-more')));
    expect(find.byKey(const Key('analysis-top-empty')), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  // Sprint 11: dinolujos (RN-015).

  Future<void> seedGoal(int saved) async {
    final repo = DriftGoalRepository(db, clock: () => 3);
    await repo.save(
      Goal(
        id: 'g1',
        name: 'Viaje',
        targetAmount: const Money.clp(2000000),
        status: GoalStatus.active,
        targetDate: LocalDate(2027, 6, 30),
        accountId: 'A',
      ),
    );
    await repo.addContribution(
      GoalContribution(
        id: 'c1',
        goalId: 'g1',
        amount: Money.clp(saved),
        date: LocalDate(2026, 12, 1),
      ),
    );
  }

  Future<void> seedBudget() => DriftBudgetRepository(db, clock: () => 4).create(
    Budget(
      id: 'b1',
      categoryId: 'base-ex-food',
      limits: [
        BudgetLimit(
          id: 'l1',
          fromMonth: LocalDate(2026, 12, 1),
          amount: const Money.clp(200000),
        ),
      ],
    ),
  );

  testWidgets('CA11.1, CA11.4: dinolujos con su cálculo', (tester) async {
    await onDb(tester, () async {
      await seedGoal(100000);
      await seedBudget();
      await seed('d1', 50000, '2026-12-02', 'base-ex-food');
    });
    await pump(tester);
    await tap(tester, find.byKey(const Key('open-analysis')));

    // 1.000.000 − 50.000 = 950.000 disponible; − 100.000 en la meta;
    // − 150.000 por gastar en Alimentación = 700.000.
    expect(
      tileText(tester, 'treat'),
      r'Con tus compromisos y metas cubiertos, te quedan $700.000 para '
      'dinolujos este mes. | Estimado',
    );
    await tap(tester, find.byKey(const Key('treat-how')));
    String value(String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
    expect(value('treat-available'), r'$950.000');
    expect(value('treat-goals'), r'$100.000');
    expect(value('treat-budgets'), r'$150.000');
    expect(value('treat-total'), r'$700.000');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA11.3: sin dinolujos no hay cifra negativa', (tester) async {
    await onDb(tester, () => seedGoal(1200000));
    await pump(tester);
    await tap(tester, find.byKey(const Key('open-analysis')));

    expect(tileText(tester, 'treat'), '${AnalysisLabels.noTreats} | Estimado');
    await tap(tester, find.byKey(const Key('treat-how')));
    expect(
      tester.widget<Text>(find.byKey(const Key('treat-total'))).data,
      'No alcanza este mes',
    );
    expect(find.textContaining(r'-$'), findsNothing);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA11.5: un mes cerrado no muestra dinolujos', (tester) async {
    await pump(tester);
    await tap(tester, find.byKey(const Key('month-prev')));
    await tap(tester, find.byKey(const Key('open-analysis-more')));
    expect(find.text('Dinolujos'), findsNothing);
    expect(find.byKey(const Key('treat')), findsNothing);
    await disposeEcosaurio(tester, db);
  });
}
