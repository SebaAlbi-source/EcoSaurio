import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'clock.dart';

/// Fecha local de hoy, derivada del reloj inyectable.
final todayProvider = Provider<LocalDate Function()>((ref) {
  final clock = ref.watch(clockProvider);
  return () => LocalDate.fromDateTime(
    DateTime.fromMillisecondsSinceEpoch(clock()).toLocal(),
  );
});
