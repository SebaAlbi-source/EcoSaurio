import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/onboarding/data/onboarding_repository.dart';
import 'package:ecosaurio/features/onboarding/presentation/onboarding_page.dart';
import 'package:finance_core/finance_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Onboarding financiero con Eco (US-12, US-13).
void main() {
  late AppDatabase db;
  final now = DateTime(2026, 12, 9, 12).toUtc().millisecondsSinceEpoch;

  setUp(() => db = memoryDatabase());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> startFromWelcome(WidgetTester tester) async {
    await pumpEcosaurio(
      tester,
      db,
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    await tap(tester, find.text('Comenzar'));
    expect(find.text(OnboardingPage.intro), findsOneWidget);
    await tap(tester, find.byKey(const Key('onboarding-start')));
  }

  Future<List<Commitment>> saved(WidgetTester tester) =>
      onDb(tester, DriftCommitmentRepository(db, clock: () => 1).getAll);

  String keyText(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(Key(key))).data!;

  testWidgets(
    'CA9.2, CA9.3, CA9.4: ingreso desglosado y gastos habituales en 3 pasos',
    (tester) async {
      await startFromWelcome(tester);
      expect(find.text('Ingreso mensual (1 de 3)'), findsOneWidget);

      // Obligatorio: sin monto no avanza.
      await tap(tester, find.byKey(const Key('onboarding-next')));
      expect(find.text('Escribe un monto; puede ser 0.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('income-total')), '800000');
      await tap(tester, find.byKey(const Key('income-breakdown')));
      await tester.enterText(
        find.byKey(const Key('income-part-name-1')),
        'Arriendo',
      );
      await tester.enterText(
        find.byKey(const Key('income-part-amount-1')),
        '250000',
      );
      await settle(tester);
      // El total es la suma de las partes.
      expect(keyText(tester, 'income-total-sum'), r'$1.050.000');
      await tap(tester, find.byKey(const Key('onboarding-next')));

      expect(find.text('Gastos habituales (2 de 3)'), findsOneWidget);
      await tap(tester, find.byKey(const Key('usual-base-ex-housing')));
      await tester.enterText(
        find.byKey(const Key('usual-amount-base-ex-housing')),
        '400000',
      );
      await tester.enterText(
        find.byKey(const Key('usual-day-base-ex-housing')),
        '15',
      );
      await tap(tester, find.byKey(const Key('onboarding-next')));

      expect(find.text('Resumen (3 de 3)'), findsOneWidget);
      expect(find.byKey(const Key('onboarding-scene')), findsOneWidget);
      expect(find.text(OnboardingPage.summarySaurio), findsOneWidget);
      expect(keyText(tester, 'estimate-income'), r'$1.050.000');
      expect(keyText(tester, 'estimate-commitments'), r'$400.000');
      await tap(tester, find.byKey(const Key('onboarding-done')));
      expect(find.byKey(const Key('month-label')), findsOneWidget);

      final all = await saved(tester);
      expect(
        [for (final c in all) (c.name, c.kind, c.estimatedAmount.minorUnits)],
        unorderedEquals([
          ('Sueldo', CommitmentKind.income, 800000),
          ('Arriendo', CommitmentKind.income, 250000),
          ('Vivienda', CommitmentKind.expense, 400000),
        ]),
      );
      expect(
        all.every((c) => c.schedule.frequency == Frequency.monthly),
        isTrue,
      );
      expect(
        all.firstWhere((c) => c.name == 'Sueldo').schedule.firstDue,
        LocalDate(2026, 12, 30),
      );
      expect(
        await onDb(tester, DriftMovementRepository(db, clock: () => 1).getAll),
        isEmpty,
        reason: 'CA13.2: el onboarding no crea movimientos',
      );
      expect(
        await onDb(tester, OnboardingRepository(db).incomeAnswered),
        isTrue,
      );
      await disposeEcosaurio(tester, db);
    },
  );

  testWidgets('CA9.2: ingreso 0 se acepta y no crea nada', (tester) async {
    await startFromWelcome(tester);
    await tester.enterText(find.byKey(const Key('income-total')), '0');
    await tap(tester, find.byKey(const Key('onboarding-next')));
    expect(find.text('Omitir'), findsOneWidget);
    await tap(tester, find.byKey(const Key('onboarding-next')));
    await tap(tester, find.byKey(const Key('onboarding-done')));

    expect(await saved(tester), isEmpty);
    expect(await onDb(tester, OnboardingRepository(db).incomeAnswered), isTrue);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA9.6: se puede retomar desde Pagos pendientes', (tester) async {
    await startFromWelcome(tester);
    await tester.enterText(find.byKey(const Key('income-total')), '0');
    await tap(tester, find.byKey(const Key('onboarding-next')));
    await tap(tester, find.byKey(const Key('onboarding-next')));
    await tap(tester, find.byKey(const Key('onboarding-done')));

    await openPayments(tester);
    await tap(tester, find.byKey(const Key('open-onboarding')));
    expect(find.text('Ingreso mensual (1 de 3)'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('income-total')), '900000');
    await tap(tester, find.byKey(const Key('onboarding-next')));
    await tap(tester, find.byKey(const Key('onboarding-next')));
    await tap(tester, find.byKey(const Key('onboarding-done')));

    expect(find.byKey(const Key('open-onboarding')), findsOneWidget);
    expect(find.text(MonthlyIncomePlan.singleSourceName), findsWidgets);
    await disposeEcosaurio(tester, db);
  });
}
