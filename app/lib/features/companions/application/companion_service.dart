import 'dart:math';

import '../data/companion_history_repository.dart';
import 'dialogue_bag.dart';
import 'dialogue_catalog.dart';

/// Elige la frase que dice Eco en cada situación, sin repetir.
class CompanionService {
  CompanionService(this._history, this._random);

  final CompanionHistoryRepository _history;
  final Random _random;

  Future<DialogueLine> nextLine(CompanionSituation situation) async {
    final lines = DialogueCatalog.linesFor(situation);
    final state = await _history.read(situation.id);
    final (id, next) = DialogueBag.draw(
      [for (final l in lines) l.id],
      state,
      _random,
    );
    await _history.write(situation.id, next);
    return lines.firstWhere((l) => l.id == id);
  }
}
