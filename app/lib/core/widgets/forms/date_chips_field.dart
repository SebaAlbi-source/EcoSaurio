import 'package:finance_core/finance_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../formatting/date_format.dart';

/// Fecha con fichas rápidas «Hoy» y «Ayer» y calendario para otra fecha
/// (Sprint 8, T11). No permite fechas futuras (D1 del Sprint 2).
class DateChipsField extends StatelessWidget {
  const DateChipsField({
    super.key,
    required this.value,
    required this.today,
    required this.onChanged,
    this.label = 'Fecha',
  });

  final LocalDate value;
  final LocalDate today;
  final ValueChanged<LocalDate> onChanged;
  final String label;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: today.toDateTime(),
    );
    if (picked != null) onChanged(LocalDate.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) {
    final yesterday = today.addDays(-1);
    final other = value != today && value != yesterday;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              key: const Key('date-today'),
              label: const Text('Hoy'),
              selected: value == today,
              onSelected: (_) => onChanged(today),
            ),
            ChoiceChip(
              key: const Key('date-yesterday'),
              label: const Text('Ayer'),
              selected: value == yesterday,
              onSelected: (_) => onChanged(yesterday),
            ),
            ChoiceChip(
              key: const Key('date-other'),
              avatar: const Icon(Icons.event, size: 18),
              label: Text(other ? DateText.short(value) : 'Otra fecha'),
              selected: other,
              onSelected: (_) => _pick(context),
            ),
          ],
        ),
      ],
    );
  }
}
