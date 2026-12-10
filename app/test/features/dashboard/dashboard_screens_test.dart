import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/accounts/data/drift_account_repository.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/dashboard/presentation/home_alert_labels.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/onboarding/data/onboarding_repository.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Inicio (US-17, US-18, US-19). Hoy es el 9 de diciembre de 2026.
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 9, 12).toUtc().millisecondsSinceEpoch;

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
  });

  Future<void> seedAccount(int balance) =>
      DriftAccountRepository(db, clock: () => 1).save(
        Account(
          id: 'A',
          name: 'Banco',
          type: AccountType.checking,
          initialBalance: Money.clp(balance),
          status: AccountStatus.active,
        ),
      );

  Future<void> seedCommitments() async {
    final repo = DriftCommitmentRepository(db, clock: () => 2);
    await repo.save(
      Commitment(
        id: 'sueldo',
        kind: CommitmentKind.income,
        name: 'Sueldo',
        estimatedAmount: const Money.clp(900000),
        categoryId: 'base-in-salary',
        schedule: Schedule(LocalDate(2026, 11, 30), Frequency.monthly),
        status: CommitmentStatus.active,
        activeFrom: LocalDate(2026, 11, 1),
      ),
    );
    await repo.save(
      Commitment(
        id: 'rent',
        kind: CommitmentKind.expense,
        name: 'Arriendo',
        estimatedAmount: const Money.clp(300000),
        categoryId: 'base-ex-housing',
        schedule: Schedule(LocalDate(2026, 12, 5), Frequency.monthly),
        accountId: 'A',
        status: CommitmentStatus.active,
        activeFrom: LocalDate(2026, 11, 1),
      ),
    );
  }

  Future<void> seedMovement(
    String id,
    MovementKind kind,
    int amount,
    String day,
    String category,
  ) => DriftMovementRepository(db, clock: () => 3).save(
    Movement(
      id: id,
      kind: kind,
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
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  // Sin omitir lo que quedó fuera de la vista tras desplazarse.
  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key), skipOffstage: false)).data!;

  testWidgets('la app abre en Inicio; sin datos todo es \$0', (tester) async {
    await pump(tester);

    expect(text(tester, 'month-label'), 'Diciembre 2026');
    expect(text(tester, 'available-total'), r'$0');
    expect(text(tester, 'summary-balance'), r'$0');
    await revealOnHome(tester, find.byKey(const Key('category-empty')));
    expect(find.byKey(const Key('category-empty')), findsOneWidget);
    expect(find.bySemanticsLabel('Saurio'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA18.1: disponible = saldo + sueldo por llegar − atrasado', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(500000));
    await onDb(tester, seedCommitments);
    await pump(tester);

    expect(text(tester, 'available-balance'), r'$500.000');
    expect(text(tester, 'available-income'), r'$900.000');
    expect(text(tester, 'available-commitments'), r'$300.000');
    expect(text(tester, 'available-total'), r'$1.100.000');
    expect(find.byKey(const Key('available-short')), findsNothing);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA18.2: confirmar el arriendo por más actualiza el disponible', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(500000));
    await onDb(tester, seedCommitments);
    await pump(tester);

    await openPayments(tester);
    await tap(tester, find.byKey(const Key('occurrence-rent-2026-12-05')));
    await tester.enterText(find.byKey(const Key('field-amount')), '310000');
    await tap(tester, find.byKey(const Key('confirm-payment')));
    await tap(tester, find.byKey(const Key('nav-home')));

    expect(text(tester, 'available-total'), r'$1.090.000');
    expect(text(tester, 'summary-fixed'), r'$310.000');

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA18.4: negativo con texto neutro', (tester) async {
    await onDb(tester, () => seedAccount(100000));
    await onDb(
      tester,
      () => DriftCommitmentRepository(db, clock: () => 2).save(
        Commitment(
          id: 'rent',
          kind: CommitmentKind.expense,
          name: 'Arriendo',
          estimatedAmount: const Money.clp(300000),
          categoryId: 'base-ex-housing',
          schedule: Schedule(LocalDate(2026, 12, 20), Frequency.monthly),
          status: CommitmentStatus.active,
          activeFrom: LocalDate(2026, 12, 1),
        ),
      ),
    );
    await pump(tester);

    expect(text(tester, 'available-total'), r'-$200.000');
    expect(
      text(tester, 'available-short'),
      r'Te faltarían $200.000 para cubrir los pagos pendientes del mes.',
    );

    await disposeEcosaurio(tester, db);
  });

  testWidgets('un gasto parecido sin asociar sugiere asociarlo', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(500000));
    await onDb(tester, seedCommitments);
    await onDb(
      tester,
      () => seedMovement(
        'm1',
        MovementKind.expense,
        300000,
        '2026-12-04',
        'base-ex-housing',
      ),
    );
    await pump(tester);

    expect(text(tester, 'available-total'), r'$800.000');
    await tap(tester, find.byKey(const Key('hint-rent-2026-12-05')));
    await tap(tester, find.byKey(const Key('associate-m1')));
    await tap(tester, find.byKey(const Key('nav-home')));

    expect(find.byKey(const Key('hint-rent-2026-12-05')), findsNothing);
    expect(text(tester, 'available-total'), r'$1.100.000');

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA17.1, CA19.1: resumen y categorías con su explicación', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(0));
    await onDb(
      tester,
      () => seedMovement(
        'i1',
        MovementKind.income,
        800000,
        '2026-12-01',
        'base-in-salary',
      ),
    );
    await onDb(
      tester,
      () => seedMovement(
        'e1',
        MovementKind.expense,
        200000,
        '2026-12-02',
        'base-ex-housing',
      ),
    );
    await onDb(
      tester,
      () => seedMovement(
        'e2',
        MovementKind.expense,
        100000,
        '2026-12-03',
        'base-ex-food',
      ),
    );
    await pump(tester);

    expect(text(tester, 'summary-income'), r'$800.000');
    expect(text(tester, 'summary-expense'), r'$300.000');
    expect(text(tester, 'summary-variable'), r'$300.000');
    expect(text(tester, 'summary-balance'), r'$500.000');
    await revealOnHome(tester, find.byKey(const Key('category-explanation')));
    expect(
      text(tester, 'category-explanation'),
      r'Tu mayor gasto de diciembre fue Vivienda: $200.000, el 67 % de lo '
      'que gastaste.',
    );
    expect(find.text(r'$100.000 · 33 %'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA17.2: el mes anterior muestra solo lo suyo y sin disponible', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(0));
    await onDb(
      tester,
      () => seedMovement(
        'old',
        MovementKind.expense,
        45000,
        '2026-11-15',
        'base-ex-food',
      ),
    );
    await pump(tester);
    expect(text(tester, 'summary-expense'), r'$0');

    await tap(tester, find.byKey(const Key('month-prev')));
    expect(text(tester, 'month-label'), 'Noviembre 2026');
    expect(text(tester, 'summary-expense'), r'$45.000');
    expect(find.byKey(const Key('available-total')), findsNothing);

    await tap(tester, find.byKey(const Key('month-next')));
    expect(text(tester, 'month-label'), 'Diciembre 2026');
    expect(find.byKey(const Key('available-total')), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  // Sprint 9 -------------------------------------------------------------

  String saurio(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.byKey(const Key('saurio-home')),
          matching: find.byKey(const Key('companion-line')),
        ),
      )
      .data!;

  double top(WidgetTester tester, String key) =>
      tester.getTopLeft(find.byKey(Key(key))).dy;

  testWidgets('CA9.7, CA9.8: disponible, pagos con «Ya lo pagué» y Ver más', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(500000));
    await onDb(tester, seedCommitments);
    await pump(tester);

    // Orden: disponible, Saurio, pagos, resumen.
    expect(
      top(tester, 'available-total'),
      lessThan(top(tester, 'saurio-home')),
    );
    expect(top(tester, 'saurio-home'), lessThan(top(tester, 'home-payments')));
    expect(
      top(tester, 'home-payments'),
      lessThan(top(tester, 'summary-balance')),
    );
    final cards = find.descendant(
      of: find.byKey(const Key('home-payments')),
      matching: find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('occurrence-'),
      ),
    );
    expect(cards.evaluate().length, inInclusiveRange(1, 3));
    // Los atrasados van primero, el más antiguo arriba, cada uno con su
    // botón.
    expect(
      find.descendant(of: cards.first, matching: find.text('Sueldo')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('pay-rent-2026-12-05')), findsOneWidget);

    // Categorías, presupuestos y metas solo con «Ver más».
    expect(find.byKey(const Key('category-empty')), findsNothing);
    expect(find.byKey(const Key('open-budgets')), findsNothing);
    expect(find.byKey(const Key('open-goals')), findsNothing);
    await tap(tester, find.byKey(const Key('dashboard-more')));
    expect(find.byKey(const Key('category-empty')), findsOneWidget);
    expect(find.byKey(const Key('open-budgets')), findsOneWidget);
    expect(find.byKey(const Key('open-goals')), findsOneWidget);
    expect(find.text('Ver menos'), findsOneWidget);

    // «Ya lo pagué» desde Inicio.
    await tap(tester, find.byKey(const Key('pay-rent-2026-12-05')));
    await tap(tester, find.byKey(const Key('confirm-payment')));
    await tap(tester, find.byKey(const Key('nav-home')));
    expect(find.byKey(const Key('pay-rent-2026-12-05')), findsNothing);
    expect(text(tester, 'available-total'), r'$1.100.000');

    await disposeEcosaurio(tester, db);
  });

  testWidgets(
    'CA9.9, CA9.10: Saurio dice una sola cosa y cambia con los datos',
    (tester) async {
      await pump(tester);
      // Sin cuentas.
      expect(find.byKey(const Key('saurio-home')), findsOneWidget);
      expect(saurio(tester), HomeAlertLabels.missingAccounts);

      // Con cuenta pero sin ingreso respondido.
      await onDb(tester, () => seedAccount(500000));
      await settle(tester);
      expect(saurio(tester), HomeAlertLabels.missingIncome);

      // Con vencimientos atrasados: nombre y fecha vienen de los datos.
      await onDb(tester, seedCommitments);
      await settle(tester);
      expect(find.byKey(const Key('saurio-home')), findsOneWidget);
      expect(
        saurio(tester),
        'Tienes 2 vencimientos atrasados; el más antiguo es Sueldo, del '
        '30 nov 2026.',
      );

      await disposeEcosaurio(tester, db);
    },
  );

  Future<void> saveGym(CommitmentStatus status, int clock) =>
      DriftCommitmentRepository(db, clock: () => clock).save(
        Commitment(
          id: 'gym',
          kind: CommitmentKind.expense,
          name: 'Gimnasio',
          estimatedAmount: const Money.clp(25000),
          categoryId: 'base-ex-health',
          schedule: Schedule(LocalDate(2026, 12, 11), Frequency.monthly),
          status: status,
          activeFrom: LocalDate(2026, 12, 1),
        ),
      );

  testWidgets('Saurio: vence pronto, sin movimientos y «vas bien»', (
    tester,
  ) async {
    await onDb(tester, () => seedAccount(500000));
    await onDb(tester, () => OnboardingRepository(db).markIncomeAnswered());
    await onDb(tester, () => saveGym(CommitmentStatus.active, 2));
    await pump(tester);
    expect(saurio(tester), r'Gimnasio ($25.000 estimado) vence en 2 días.');

    // Pausado, ya no vence.
    await onDb(tester, () => saveGym(CommitmentStatus.paused, 3));
    await settle(tester);
    expect(saurio(tester), HomeAlertLabels.missingMovements);

    await onDb(
      tester,
      () => seedMovement(
        'e1',
        MovementKind.expense,
        10000,
        '2026-12-02',
        'base-ex-food',
      ),
    );
    await settle(tester);
    expect(saurio(tester), HomeAlertLabels.onTrack);

    await disposeEcosaurio(tester, db);
  });
}
