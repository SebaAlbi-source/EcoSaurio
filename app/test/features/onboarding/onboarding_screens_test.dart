import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/persistence/clock.dart';
import 'package:ecosaurio/features/commitments/data/drift_commitment_repository.dart';
import 'package:ecosaurio/features/movements/data/drift_movement_repository.dart';
import 'package:ecosaurio/features/onboarding/presentation/onboarding_page.dart';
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

  Future<void> add(WidgetTester tester, String name, String amount) async {
    await tester.enterText(find.byKey(const Key('onboarding-name')), name);
    await tester.enterText(find.byKey(const Key('onboarding-amount')), amount);
    await tap(tester, find.byKey(const Key('onboarding-add')));
  }

  testWidgets(
    'CA12.1, CA14.1: anota ingreso y gasto, omite el resto y resume',
    (tester) async {
      await startFromWelcome(tester);
      expect(find.text('Ingresos (1 de 10)'), findsOneWidget);

      await add(tester, 'Sueldo', '1.200.000');
      expect(find.text(r'Sueldo · $1.200.000'), findsOneWidget);
      await tap(tester, find.byKey(const Key('onboarding-next')));

      expect(find.text('Vivienda (2 de 10)'), findsOneWidget);
      await add(tester, 'Arriendo', '400000');
      await tap(tester, find.byKey(const Key('onboarding-finish-now')));

      expect(find.text(OnboardingPage.summaryText), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('estimate-income'))).data,
        r'$1.200.000',
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('estimate-commitments'))).data,
        r'$400.000',
      );
      await tap(tester, find.byKey(const Key('onboarding-done')));
      expect(find.byKey(const Key('month-label')), findsOneWidget);

      final saved = await onDb(
        tester,
        DriftCommitmentRepository(db, clock: () => 1).getAll,
      );
      expect(saved.map((c) => c.categoryId), [
        'base-in-salary',
        'base-ex-housing',
      ]);
      expect(
        await onDb(tester, DriftMovementRepository(db, clock: () => 1).getAll),
        isEmpty,
        reason: 'CA13.2: el onboarding no crea movimientos',
      );

      await disposeEcosaurio(tester, db);
    },
  );

  testWidgets('CA13.1: se pueden omitir todos los pasos y no se crea nada', (
    tester,
  ) async {
    await startFromWelcome(tester);
    for (var i = 0; i < OnboardingPage.steps.length; i++) {
      await tap(tester, find.byKey(const Key('onboarding-next')));
    }
    expect(find.text(OnboardingPage.summaryText), findsOneWidget);
    await tap(tester, find.byKey(const Key('onboarding-done')));
    expect(find.byKey(const Key('month-label')), findsOneWidget);
    expect(
      await onDb(tester, DriftCommitmentRepository(db, clock: () => 1).getAll),
      isEmpty,
    );

    await disposeEcosaurio(tester, db);
  });

  testWidgets('valida nombre y monto antes de agregar', (tester) async {
    await startFromWelcome(tester);
    await tap(tester, find.byKey(const Key('onboarding-add')));
    expect(find.text('Escribe un nombre.'), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('se puede retomar desde Compromisos', (tester) async {
    await startFromWelcome(tester);
    await tap(tester, find.byKey(const Key('onboarding-finish-now')));
    await tap(tester, find.byKey(const Key('onboarding-done')));

    await tap(tester, find.byKey(const Key('nav-commitments')));
    await tap(tester, find.byKey(const Key('open-onboarding')));
    expect(find.text('Ingresos (1 de 10)'), findsOneWidget);
    await add(tester, 'Sueldo', '900000');
    await tap(tester, find.byKey(const Key('onboarding-finish-now')));
    await tap(tester, find.byKey(const Key('onboarding-done')));

    expect(find.text('Compromisos'), findsWidgets);
    expect(find.text('Sueldo'), findsWidgets);

    await disposeEcosaurio(tester, db);
  });
}
