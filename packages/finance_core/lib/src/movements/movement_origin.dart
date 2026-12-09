/// De dónde viene un movimiento.
///
/// Se define desde el MVP 1 para que la detección automática (posterior al
/// MVP) se agregue sin migrar datos: todo movimiento guarda su origen, y los
/// que no nacen de una acción directa del usuario requieren su confirmación.
enum MovementOrigin {
  /// Registrado a mano por el usuario.
  manual(requiresUserConfirmation: false),

  /// Generado al confirmar el pago de un compromiso recurrente.
  recurrence(requiresUserConfirmation: false),

  /// Detectado automáticamente (notificación, atajo o correo). Fuera del MVP.
  detected(requiresUserConfirmation: true);

  const MovementOrigin({required this.requiresUserConfirmation});

  /// Si el movimiento debe quedar como candidato hasta que el usuario lo
  /// confirme. Un candidato nunca afecta saldos ni estadísticas.
  final bool requiresUserConfirmation;
}
