import 'dart:math';

import 'package:ecosaurio/features/companions/application/companion_service.dart';
import 'package:ecosaurio/features/companions/application/dialogue_bag.dart';
import 'package:ecosaurio/features/companions/application/dialogue_catalog.dart';
import 'package:ecosaurio/features/companions/data/companion_history_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  group('Catálogo de frases (CA7.4)', () {
    for (final situation in CompanionSituation.values) {
      test('${situation.id}: al menos 6 frases válidas', () {
        final lines = DialogueCatalog.linesFor(situation);
        expect(
          lines.length,
          greaterThanOrEqualTo(DialogueCatalog.minLinesPerSituation),
        );
        expect(lines.map((l) => l.id).toSet(), hasLength(lines.length));
        for (final line in lines) {
          expect(
            line.text.toLowerCase(),
            contains('dino'),
            reason: '${line.id} sin palabra dino',
          );
          expect(
            RegExp(r'[0-9$]').hasMatch(line.text),
            isFalse,
            reason: '${line.id} con montos o números (R-06)',
          );
          expect(
            line.text.length,
            lessThanOrEqualTo(DialogueCatalog.maxLength),
            reason: '${line.id} demasiado larga',
          );
          expect(line.pose.character.displayName, 'Eco');
        }
      });
    }

    test('los ids no se repiten entre situaciones', () {
      final ids = [
        for (final s in CompanionSituation.values)
          for (final l in DialogueCatalog.linesFor(s)) l.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
      expect(DialogueCatalog.byId(ids.first)?.id, ids.first);
      expect(DialogueCatalog.byId('no.existe'), isNull);
    });
  });

  group('Bolsa de frases (CA7.2, CA7.3)', () {
    const all = ['a', 'b', 'c', 'd', 'e', 'f'];

    test('no repite ninguna hasta usarlas todas', () {
      final random = Random(1);
      DialogueBag? bag;
      final seen = <String>[];
      for (var i = 0; i < all.length; i++) {
        final (id, next) = DialogueBag.draw(all, bag, random);
        seen.add(id);
        bag = next;
      }
      expect(seen.toSet(), all.toSet());
      expect(bag!.remaining, isEmpty);
    });

    test('nunca la misma dos veces seguidas, tampoco al rellenar', () {
      for (var seed = 0; seed < 50; seed++) {
        final random = Random(seed);
        DialogueBag? bag;
        String? previous;
        for (var i = 0; i < 40; i++) {
          final (id, next) = DialogueBag.draw(all, bag, random);
          expect(id, isNot(previous));
          previous = id;
          bag = next;
        }
      }
    });

    test('ignora frases que ya no están en el catálogo', () {
      const state = DialogueBag(remaining: ['vieja'], last: 'a');
      final (id, next) = DialogueBag.draw(['a', 'b'], state, Random(3));
      expect(id, 'b');
      expect(next.remaining, ['a']);
    });

    test('con una sola frase, la repite', () {
      final (id, _) = DialogueBag.draw(
        ['a'],
        const DialogueBag(remaining: [], last: 'a'),
        Random(1),
      );
      expect(id, 'a');
    });
  });

  test('el servicio guarda la bolsa y no repite al reabrir la app', () async {
    final db = memoryDatabase();
    final situation = CompanionSituation.expenseNew;
    final total = DialogueCatalog.linesFor(situation).length;
    final seen = <String>[];
    // Cada vuelta usa un servicio nuevo, como si se cerrara y abriera la app.
    for (var i = 0; i < total; i++) {
      final service = CompanionService(
        CompanionHistoryRepository(db),
        Random(i),
      );
      seen.add((await service.nextLine(situation)).id);
    }
    expect(seen.toSet(), hasLength(total));
    final next = await CompanionService(
      CompanionHistoryRepository(db),
      Random(99),
    ).nextLine(situation);
    expect(next.id, isNot(seen.last));
    await db.close();
  });
}
