import 'dart:math';

/// Bolsa de frases de una situación (CHARACTER_VOICE §8.2).
///
/// Las frases salen en orden aleatorio y ninguna se repite hasta usar todas.
/// Nunca sale la misma dos veces seguidas, tampoco al rellenar la bolsa.
class DialogueBag {
  const DialogueBag({required this.remaining, this.last});

  /// Ids que todavía no salen en esta vuelta.
  final List<String> remaining;

  /// Última frase mostrada.
  final String? last;

  /// Saca una frase de [all] según [state] (nulo la primera vez). Devuelve
  /// el id elegido y la bolsa que queda. Ignora ids que ya no existen.
  static (String, DialogueBag) draw(
    List<String> all,
    DialogueBag? state,
    Random random,
  ) {
    if (all.isEmpty) throw ArgumentError.value(all, 'all', 'sin frases');
    var pool = [
      for (final id in state?.remaining ?? const <String>[])
        if (all.contains(id)) id,
    ];
    if (pool.isEmpty) pool = [...all];
    final last = state?.last;
    final candidates = pool.length > 1
        ? pool.where((id) => id != last).toList()
        : pool;
    final pick = candidates[random.nextInt(candidates.length)];
    pool.remove(pick);
    return (pick, DialogueBag(remaining: pool, last: pick));
  }
}
