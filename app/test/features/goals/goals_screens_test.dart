import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/goals/data/drift_goal_repository.dart';
import 'package:ecosaurio/features/goals/data/goal_celebration_repository.dart';
import 'package:ecosaurio/features/goals/presentation/goals_page.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/movements/presentation/movements_page.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Pantallas de metas de ahorro (US-21). Hoy es el 9 de diciembre de 2026.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 9, 12).toUtc().millisecondsSinceEpoch;

  Account account(String id, String name, int balance) => Account(
    id: id,
    name: name,
    type: AccountType.checking,
    initialBalance: Money.clp(balance),
    status: AccountStatus.active,
  );

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
    final accounts = DriftAccountRepository(db, clock: () => 1);
    await accounts.save(account('C', 'Cuenta corriente', 500000));
    await accounts.save(account('S', 'Ahorro', 0));
  });

  Future<void> seedGoal({String? accountId = 'S'}) =>
      DriftGoalRepository(db, clock: () => 2).save(
        Goal(
          id: 'g1',
          name: 'Viaje',
          targetAmount: const Money.clp(1000000),
          status: GoalStatus.active,
          targetDate: LocalDate(2027, 6, 30),
          accountId: accountId,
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

  Future<void> contribute(
    WidgetTester tester,
    String amount, {
    bool move = false,
  }) async {
    await tap(tester, find.byKey(const Key('goal-contribute')));
    await tester.enterText(find.byKey(const Key('field-amount')), amount);
    if (move) {
      await tap(tester, find.byKey(const Key('field-move')));
      await tap(tester, find.byKey(const Key('field-from')));
      await tap(tester, find.text('Cuenta corriente').last);
    }
    await tap(tester, find.byKey(const Key('save-contribution')));
  }

  testWidgets('crear una meta desde Inicio', (tester) async {
    await pump(tester);
    await tap(tester, find.byKey(const Key('open-goals')));
    expect(find.text(GoalsPage.emptyMessage), findsOneWidget);
    await tap(tester, find.byKey(const Key('add-goal')));
    await tester.enterText(find.byKey(const Key('field-name')), 'Bicicleta');
    await tester.enterText(find.byKey(const Key('field-target')), '300.000');
    await tap(tester, find.byKey(const Key('save-goal')));

    expect(find.text('Bicicleta'), findsOneWidget);
    expect(find.textContaining(r'$0 de $300.000 · 0 %'), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA21.1, CA21.6: aportar sin mover dinero', (tester) async {
    await onDb(tester, seedGoal);
    await pump(tester);
    expect(text(tester, 'available-total'), r'$500.000');
    await tap(tester, find.byKey(const Key('goal-g1')));
    await contribute(tester, '300000');

    expect(text(tester, 'goal-saved'), r'$300.000');
    expect(text(tester, 'goal-remaining'), r'Falta $700.000');
    expect(
      text(tester, 'goal-hint'),
      r'Para llegar al 30 jun 2027: $100.000 al mes',
    );
    expect(
      await onDb(tester, DriftMovementRepository(db, clock: () => 0).getAll),
      isEmpty,
    );

    await tap(tester, find.byKey(const Key('nav-home')));
    expect(text(tester, 'available-total'), r'$500.000');
    expect(
      text(tester, 'available-reserved'),
      r'De tus cuentas, $300.000 está apartado para metas.',
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA21.2: mover dinero crea una transferencia, no un gasto', (
    tester,
  ) async {
    await onDb(tester, seedGoal);
    await pump(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    await contribute(tester, '100000', move: true);
    expect(find.textContaining('Transferencia entre cuentas'), findsOneWidget);

    await tap(tester, find.byKey(const Key('nav-accounts')));
    expect(find.text(r'$400.000'), findsOneWidget);
    expect(find.text(r'$100.000'), findsOneWidget);
    await tap(tester, find.byKey(const Key('nav-home')));
    expect(text(tester, 'summary-expense'), r'$0');
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA21.3: retirar más de lo ahorrado se rechaza', (tester) async {
    await onDb(tester, seedGoal);
    await pump(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    await contribute(tester, '50000');
    await tap(tester, find.byKey(const Key('goal-withdraw')));
    await tester.enterText(find.byKey(const Key('field-amount')), '60000');
    await tap(tester, find.byKey(const Key('save-contribution')));
    expect(
      text(tester, 'form-error'),
      'No puedes retirar más de lo que llevas ahorrado.',
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA21.4: llegar, cumplir y reabrir', (tester) async {
    await onDb(tester, seedGoal);
    await pump(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    await contribute(tester, '1000000');
    expect(find.byKey(const Key('goal-reached')), findsOneWidget);
    await tap(tester, find.byKey(const Key('complete-goal')));
    expect(find.text('Meta cumplida'), findsOneWidget);
    await tap(tester, find.byKey(const Key('reopen-goal')));
    expect(find.byKey(const Key('goal-contribute')), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA21.5: eliminar un aporte con transferencia', (tester) async {
    await onDb(tester, seedGoal);
    await pump(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    await contribute(tester, '100000', move: true);
    final c = (await onDb(
      tester,
      DriftGoalRepository(db, clock: () => 0).getContributions,
    )).single;
    await tap(tester, find.byKey(Key('delete-contribution-${c.id}')));
    await tap(tester, find.byKey(const Key('confirm-delete-contribution')));
    expect(text(tester, 'goal-saved'), r'$0');
    expect(
      await onDb(tester, DriftMovementRepository(db, clock: () => 0).getAll),
      isEmpty,
    );
    await disposeEcosaurio(tester, db);
  });

  testWidgets('sin cuenta en la meta no se ofrece mover dinero', (
    tester,
  ) async {
    await onDb(tester, () => seedGoal(accountId: null));
    await pump(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    await tap(tester, find.byKey(const Key('goal-contribute')));
    expect(find.byKey(const Key('field-move')), findsNothing);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA9.11: la celebración aparece una sola vez', (tester) async {
    await onDb(tester, seedGoal);
    await pump(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    expect(find.byKey(const Key('goal-celebration')), findsNothing);
    await contribute(tester, '1000000');
    expect(find.byKey(const Key('goal-celebration')), findsOneWidget);
    expect(find.text('¡Dinoéxito! Cumpliste Viaje.'), findsOneWidget);
    expect(
      find.text(r'Juntaste $1.000.000. Lo calculé dos veces: es real.'),
      findsOneWidget,
    );
    expect(
      await onDb(tester, () => GoalCelebrationRepository(db).celebrated('g1')),
      isTrue,
    );

    // Se sale y se vuelve a entrar: ya no se repite.
    await tester.binding.handlePopRoute();
    await settle(tester);
    await tap(tester, find.byKey(const Key('goal-g1')));
    expect(find.byKey(const Key('goal-reached')), findsOneWidget);
    expect(find.byKey(const Key('goal-celebration')), findsNothing);
    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'CA9.12: Metas, Presupuestos y Movimientos vacíos con personaje',
    (tester) async {
      await pump(tester);
      await openSavings(tester);
      expect(find.byKey(const Key('empty-goals')), findsOneWidget);
      await openSavings(tester, budgets: true);
      expect(find.byKey(const Key('empty-budgets')), findsOneWidget);
      await tester.tap(find.byKey(const Key('nav-movements')));
      await settle(tester);
      expect(find.byKey(const Key('empty-movements')), findsOneWidget);
      expect(find.text(MovementsPage.emptyMessage), findsOneWidget);
      await disposeEcosaurio(tester, db);
    },
  );
}
