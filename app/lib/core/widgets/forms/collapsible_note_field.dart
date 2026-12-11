import 'package:material_ui/material_ui.dart';

/// Nota opcional plegada: «Agregar nota» la abre (Sprint 8, T11). Si ya
/// tiene texto, por ejemplo al editar, se muestra abierta.
class CollapsibleNoteField extends StatefulWidget {
  const CollapsibleNoteField({
    super.key,
    required this.controller,
    required this.fieldKey,
    this.label = 'Nota (opcional)',
    this.buttonLabel = 'Agregar nota',
    this.maxLength,
  });

  final TextEditingController controller;
  final Key fieldKey;
  final String label;
  final String buttonLabel;
  final int? maxLength;

  @override
  State<CollapsibleNoteField> createState() => _CollapsibleNoteFieldState();
}

class _CollapsibleNoteFieldState extends State<CollapsibleNoteField> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if (!_open && widget.controller.text.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: const Key('add-note'),
          icon: const Icon(Icons.add),
          label: Text(widget.buttonLabel),
          onPressed: () => setState(() => _open = true),
        ),
      );
    }
    return TextFormField(
      key: widget.fieldKey,
      controller: widget.controller,
      autofocus: _open && widget.controller.text.isEmpty,
      decoration: InputDecoration(labelText: widget.label),
      maxLength: widget.maxLength,
      textCapitalization: TextCapitalization.sentences,
    );
  }
}
