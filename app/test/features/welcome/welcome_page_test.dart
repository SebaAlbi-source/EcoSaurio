import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/features/onboarding/presentation/onboarding_page.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:ecosaurio/features/welcome/presentation/welcome_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDatabase());

  testWidgets('la primera vez muestra la bienvenida con Eco y Saurio', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);

    expect(find.text('Bienvenido a Ecosaurio'), findsOneWidget);
    expect(find.text(WelcomePage.ecoIntro), findsOneWidget);
    expect(find.text(WelcomePage.saurioIntro), findsOneWidget);
    expect(find.bySemanticsLabel('Eco'), findsOneWidget);
    expect(find.bySemanticsLabel('Saurio'), findsOneWidget);
    expect(find.textContaining('correo'), findsNothing);
    expect(find.textContaining('contraseña'), findsNothing);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('Comenzar guarda la bandera, pasa por Eco y se puede omitir', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    await tester.tap(find.text('Comenzar'));
    await settle(tester);

    expect(find.text(OnboardingPage.intro), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await settle(tester);

    expect(find.byKey(const Key('month-label')), findsOneWidget);
    expect(await onDb(tester, WelcomeRepository(db).isSeen), isTrue);

    await disposeEcosaurio(tester, db);
  });

  testWidgets('si ya se vio, la app abre directo en Inicio', (tester) async {
    await onDb(tester, WelcomeRepository(db).markSeen);
    await pumpEcosaurio(tester, db);

    expect(find.text('Bienvenido a Ecosaurio'), findsNothing);
    expect(find.byKey(const Key('month-label')), findsOneWidget);

    await disposeEcosaurio(tester, db);
  });
}
