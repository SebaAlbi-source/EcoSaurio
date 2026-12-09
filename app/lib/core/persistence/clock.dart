import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hora actual en milisegundos UTC. Se inyecta para poder probar.
typedef Clock = int Function();

final clockProvider = Provider<Clock>(
  (ref) =>
      () => DateTime.now().toUtc().millisecondsSinceEpoch,
);
