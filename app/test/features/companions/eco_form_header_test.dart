import 'package:ecosaurio/core/companions/character_pose.dart';
import 'package:ecosaurio/core/companions/companion_header.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/core/widgets/sprite_animation.dart';
import 'package:ecosaurio/features/companions/application/dialogue_catalog.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Eco en los formularios (Sprint 7, D1).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = memoryDatabase();
    await WelcomeRepository(db).markSeen();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    Navigator.of(tester.element(find.byKey(const Key('eco-form-header'))))
        .pop();
    await settle(tester);
  }

  String line(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('companion-line'))).data!;

  Set<String> texts(CompanionSituation s) => {
    for (final l in DialogueCatalog.linesFor(s)) l.text,
  };

  Future<void> openNewExpense(WidgetTester tester) async {
    await tap(tester, find.byKey(const Key('nav-movements')));
    await tap(tester, find.byKey(const Key('add-movement')));
    await tap(tester, find.byKey(const Key('add-expense')));
  }

  testWidgets('CA7.1, CA7.2: Eco aparece y cambia de frase al reabrir', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    final seen = <String>[];
    for (var i = 0; i < 3; i++) {
      await openNewExpense(tester);
      expect(find.byKey(const Key('eco-form-header')), findsOneWidget);
      expect(texts(CompanionSituation.expenseNew), contains(line(tester)));
      seen.add(line(tester));
      await back(tester);
    }
    expect(seen[1], isNot(seen[0]));
    expect(seen[2], isNot(seen[1]));
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA7.1: cada formulario tiene a Eco con su frase', (
    tester,
  ) async {
    await pumpEcosaurio(tester, db);
    Future<void> check(List<String> keys, CompanionSituation situation) async {
      for (final key in keys) {
        await tap(tester, find.byKey(Key(key)));
      }
      expect(texts(situation), contains(line(tester)), reason: situation.id);
      await back(tester);
    }

    await check([
      'nav-movements',
      'add-movement',
      'add-income',
    ], CompanionSituation.incomeNew);
    await check([
      'add-movement',
      'add-transfer',
    ], CompanionSituation.transferNew);
    await tap(tester, find.byKey(const Key('tab-payments')));
    await check([
      'add-commitment',
      'add-commitment-expense',
    ], CompanionSituation.paymentNew);
    await check([
      'add-commitment',
      'add-commitment-income',
    ], CompanionSituation.expectedIncomeNew);
    await check(['nav-savings', 'add-goal'], CompanionSituation.goalNew);
    await tap(tester, find.byKey(const Key('tab-budgets')));
    await check(['add-budget'], CompanionSituation.budgetNew);
    await tap(tester, find.byKey(const Key('nav-accounts')));
    await tap(tester, find.text('Nueva cuenta'));
    expect(texts(CompanionSituation.accountNew), contains(line(tester)));
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA7.5: con el teclado abierto Eco se achica', (tester) async {
    await pumpEcosaurio(tester, db);
    await openNewExpense(tester);
    double spriteHeight() => tester
        .widget<SpriteAnimation>(
          find.descendant(
            of: find.byKey(const Key('eco-form-header')),
            matching: find.byType(SpriteAnimation),
          ),
        )
        .height;
    expect(spriteHeight(), CompanionHeader.fullHeight);

    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await settle(tester);
    expect(spriteHeight(), CompanionHeader.compactHeight);
    await disposeEcosaurio(tester, db);
  });

  testWidgets('CA7.6: con reducir movimiento, Eco no se anima', (tester) async {
    await pumpEcosaurio(tester, db);
    await openNewExpense(tester);
    final sprite = tester.widget<SpriteAnimation>(
      find.descendant(
        of: find.byKey(const Key('eco-form-header')),
        matching: find.byType(SpriteAnimation),
      ),
    );
    expect(sprite.animate, isFalse);
    expect(sprite.frames, CharacterPose.ecoNotebook.frames);
    await disposeEcosaurio(tester, db);
  });
}
