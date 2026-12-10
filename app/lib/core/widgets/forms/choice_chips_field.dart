import 'package:material_ui/material_ui.dart';

/// Una opción de [ChoiceChipsField].
class ChipOption<T> {
  const ChipOption(this.value, this.label);

  final T value;
  final String label;
}

/// Campo de formulario que se elige con fichas en lugar de una lista
/// desplegable (Sprint 8, T11).
///
/// Con [maxVisible], muestra solo las primeras opciones (el llamador las
/// ordena, por ejemplo por uso) y una ficha «Más» que abre la lista completa.
/// La opción elegida siempre se ve, aunque no esté entre las primeras.
///
/// Cada ficha tiene la llave `chip-<chipKeyPrefix>-<id>`.
class ChoiceChipsField<T> extends StatelessWidget {
  const ChoiceChipsField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    required this.chipKeyPrefix,
    this.idOf,
    this.validator,
    this.maxVisible,
    this.help,
  });

  final String label;
  final List<ChipOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String chipKeyPrefix;

  /// Texto para la llave de cada ficha. Por defecto, `toString()`.
  final String Function(T value)? idOf;

  /// Recibe el valor actual, no el del estado interno del campo.
  final String? Function(T? value)? validator;
  final int? maxVisible;

  /// Botón de ayuda junto a la etiqueta (por ejemplo, [FieldHelpButton]).
  final Widget? help;

  String _id(T v) => idOf?.call(v) ?? v.toString();

  List<ChipOption<T>> get _visible {
    final max = maxVisible;
    if (max == null || options.length <= max) return options;
    final visible = options.take(max).toList();
    if (value != null && !visible.any((o) => o.value == value)) {
      final selected = options.where((o) => o.value == value);
      if (selected.isNotEmpty) visible[max - 1] = selected.first;
    }
    return visible;
  }

  bool get _hasMore => maxVisible != null && options.length > maxVisible!;

  Future<void> _openAll(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.7,
          ),
          child: ListView(
            key: Key('chips-sheet-$chipKeyPrefix'),
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  label,
                  style: Theme.of(sheet).textTheme.titleMedium,
                ),
              ),
              for (final o in options)
                ListTile(
                  key: Key('sheet-$chipKeyPrefix-${_id(o.value)}'),
                  title: Text(o.label),
                  trailing: o.value == value ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(sheet).pop(o.value),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FormField<T>(
      // El valor vive en el formulario padre; el campo solo valida.
      validator: (_) => validator?.call(value),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.labelLarge)),
              ?help,
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final o in _visible)
                ChoiceChip(
                  key: Key('chip-$chipKeyPrefix-${_id(o.value)}'),
                  label: Text(o.label),
                  selected: o.value == value,
                  onSelected: (_) {
                    onChanged(o.value);
                    field.didChange(o.value);
                  },
                ),
              if (_hasMore)
                ActionChip(
                  key: Key('chip-$chipKeyPrefix-more'),
                  avatar: const Icon(Icons.expand_more, size: 18),
                  label: const Text('Más'),
                  onPressed: () async {
                    await _openAll(context);
                    field.didChange(value);
                  },
                ),
            ],
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 12),
              child: Text(
                field.errorText!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
