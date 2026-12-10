import 'package:material_ui/material_ui.dart';

/// Botón Guardar fijo abajo del formulario (Sprint 8, T11). Va fuera de la
/// lista desplazable, así que queda sobre el teclado cuando este se abre.
class StickySaveBar extends StatelessWidget {
  const StickySaveBar({
    super.key,
    required this.buttonKey,
    required this.onPressed,
    this.label = 'Guardar',
  });

  final Key buttonKey;
  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: buttonKey,
              onPressed: onPressed,
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
