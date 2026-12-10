import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/companion_header.dart';
import '../application/companion_providers.dart';
import '../application/dialogue_catalog.dart';

/// Eco arriba de un formulario, con una frase distinta cada vez que se abre.
///
/// La frase se elige una sola vez al abrir. Con el teclado abierto, Eco se
/// achica para no tapar los campos. Nunca bloquea el formulario: mientras se
/// elige la frase, el formulario ya se puede usar.
class EcoFormHeader extends ConsumerStatefulWidget {
  const EcoFormHeader({super.key, required this.situation, this.compact});

  final CompanionSituation situation;

  /// Fuerza el modo chico (por ejemplo, dentro de un diálogo). Nulo: chico
  /// solo con el teclado abierto.
  final bool? compact;

  @override
  ConsumerState<EcoFormHeader> createState() => _EcoFormHeaderState();
}

class _EcoFormHeaderState extends ConsumerState<EcoFormHeader>
    with WidgetsBindingObserver {
  String? _text;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(companionServiceProvider).nextLine(widget.situation).then(
      (line) {
        if (mounted) setState(() => _text = line.text);
      },
      // Si la base falla, el formulario sigue igual; Eco solo no habla.
      onError: (Object _) {},
    );
  }

  /// El teclado cambia los márgenes de la vista: se vuelve a dibujar.
  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // El Scaffold quita el teclado de los márgenes de su cuerpo; se mira la
    // vista completa (didChangeMetrics avisa cuando cambia).
    final keyboardOpen = View.of(context).viewInsets.bottom > 0;
    return CompanionHeader(
      key: const Key('eco-form-header'),
      pose: widget.situation.pose,
      text: _text,
      compact: widget.compact ?? keyboardOpen,
    );
  }
}
