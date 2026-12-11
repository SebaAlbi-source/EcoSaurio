import 'package:finance_core/finance_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';

/// Campo de fecha. Por defecto no permite fechas futuras (D1 del Sprint 2);
/// los vencimientos de compromisos sí ([allowFuture]).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.today,
    required this.onChanged,
    this.label = 'Fecha',
    this.allowFuture = false,
    this.notBefore,
  });

  final LocalDate value;
  final LocalDate today;
  final ValueChanged<LocalDate> onChanged;
  final String label;
  final bool allowFuture;

  /// Primera fecha que se puede elegir (por ejemplo, hoy para una meta).
  final LocalDate? notBefore;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value.toDateTime(),
          firstDate: notBefore?.toDateTime() ?? DateTime(2000),
          lastDate: allowFuture ? DateTime(2100) : today.toDateTime(),
        );
        if (picked != null) onChanged(LocalDate.fromDateTime(picked));
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.event),
        ),
        child: Text(
          value == today
              ? 'Hoy, ${DateText.short(value)}'
              : DateText.short(value),
        ),
      ),
    );
  }
}

/// Pide confirmación antes de eliminar. Sin humor ni personajes.
Future<bool> confirmDelete(BuildContext context, String what) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('¿Eliminar $what?'),
        content: const Text('Dejará de contar en tus saldos y totales.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    ) ??
    false;
