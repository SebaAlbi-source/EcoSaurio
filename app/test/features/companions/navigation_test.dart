import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/features/goals/presentation/goals_page.dart';
import 'package:ecosaurio/features/budgets/presentation/budgets_page.dart';
import 'package:ecosaurio/features/commitments/presentation/commitments_page.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Navegación del Sprint 7 (D6): 4 pestañas, Pagos pendientes dentro de
/// Movimientos y Metas y ahorro con metas y presupuestos.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  void noCompromiso() =>
      expect(find.textContaining(RegExp('[Cc]ompromiso')), findsNothing);

  testWidgets('CA7.8, CA7.11, CA7.12: pestañas nuevas sin "Compromiso"', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    noCompromiso();

    await tap(tester, find.byKey(const Key('nav-movements')));
    expect(find.text('Registrados'), findsOneWidget);
    expect(find.text('Pagos pendientes'), findsWidgets);
    noCompromiso();
    await tap(tester, find.byKey(const Key('tab-payments')));
    expect(find.text(CommitmentsPage.emptyMessage), findsOneWidget);
    noCompromiso();
    await tap(tester, find.byKey(const Key('add-commitment')));
    expect(find.text('Pago pendiente (gasto habitual)'), findsOneWidget);
    await tap(tester, find.byKey(const Key('add-commitment-expense')));
    expect(find.text('Nuevo pago pendiente'), findsOneWidget);
    noCompromiso();
    Navigator.of(tester.element(find.text('Nuevo pago pendiente'))).pop();
    await settle(tester);

    await tap(tester, find.byKey(const Key('nav-savings')));
    expect(find.text('Metas y ahorro'), findsWidgets);
    expect(find.text(GoalsPage.emptyMessage), findsOneWidget);
    await tap(tester, find.byKey(const Key('tab-budgets')));
    expect(find.text(BudgetsPage.emptyMessage), findsOneWidget);
    noCompromiso();
    await disposeEcosaurio(tester, db);
  });

  testWidgets('los enlaces abren la pestaña interna correcta', (tester) async {
    await pumpEcosaurio(tester, db);
    GoRouter router() =>
        GoRouter.of(tester.element(find.byType(NavigationBar)));
    router().go('/savings?tab=budgets');
    await settle(tester);
    expect(find.text(BudgetsPage.emptyMessage), findsOneWidget);
    router().go('/movements?tab=payments');
    await settle(tester);
    expect(find.text(CommitmentsPage.emptyMessage), findsOneWidget);
    router().go('/savings/goals');
    await settle(tester);
    expect(find.text(GoalsPage.emptyMessage), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('Atrás del sistema en otra pestaña vuelve a Inicio', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    GoRouter router() =>
        GoRouter.of(tester.element(find.byType(NavigationBar)));
    NavigationBar bar() =>
        tester.widget<NavigationBar>(find.byType(NavigationBar));
    for (final location in [
      '/savings?tab=budgets',
      '/movements',
      '/accounts',
    ]) {
      router().go(location);
      await settle(tester);
      expect(bar().selectedIndex, isNot(0));
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(bar().selectedIndex, 0, reason: location);
    }
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA7.9: el saldo inicial parte vacío y vacío vale 0', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    await openAccounts(tester);
    await tap(tester, find.text('Nueva cuenta'));
    final field = find.byKey(const Key('field-balance'));
    expect(tester.widget<TextFormField>(field).controller!.text, isEmpty);
    await tester.enterText(field, '1500000');
    expect(tester.widget<TextFormField>(field).controller!.text, '1.500.000');
    await tester.enterText(field, '');
    await tester.enterText(find.byKey(const Key('field-name')), 'Billetera');
    await tap(tester, find.byKey(const Key('save-account')));
    expect(find.text('Billetera'), findsOneWidget);
    await disposeEcosaurio(tester, db);
  });
}
