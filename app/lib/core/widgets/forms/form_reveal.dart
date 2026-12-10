import 'package:material_ui/material_ui.dart';

/// Valida [form] y, si hay errores, desplaza la pantalla hasta el primer
/// campo con error (Sprint 8, T16). Devuelve si el formulario es válido.
bool validateAndReveal(FormState form) {
  final invalid = form.validateGranularly();
  if (invalid.isEmpty) return true;
  final first = invalid.first.context;
  if (first.mounted) {
    Scrollable.ensureVisible(
      first,
      alignment: 0.1,
      duration: MediaQuery.of(first).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 250),
    );
  }
  return false;
}
