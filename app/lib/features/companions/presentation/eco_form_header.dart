import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_header.dart';
import '../application/companion_providers.dart';
import '../application/dialogue_catalog.dart';

/// Eco arriba de un formulario, con una frase distinta cada vez que se abre.
///
/// La frase se elige una sola vez al abrir. Con el teclado abierto, Eco se
/// achica para no tapar los campos. Nunca bloquea el formulario: mientras se
/// elige la frase, el formulario ya se puede usar.
class EcoFormHeader extends ConsumerStatefulWidget {
  const EcoFormHeader({
    super.key,
    required this.situation,
    this.compact,
    this.errorCount = 0,
  });

  final CompanionSituation situation;

  /// Veces que el usuario intentó guardar con errores. Cuando sube, Eco pasa
  /// a la pose de duda con una frase tranquila (Sprint 8, T16).
  final int errorCount;

  /// Fuerza el modo chico (por ejemplo, dentro de un diálogo). Nulo: chico
  /// solo con el teclado abierto.
  final bool? compact;

  @override
  ConsumerState<EcoFormHeader> createState() => _EcoFormHeaderState();
}

class _EcoFormHeaderState extends ConsumerState<EcoFormHeader>
    with WidgetsBindingObserver {
  String? _text;
  late CharacterPose _pose = widget.situation.pose;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _say(widget.situation);
    // Un aviso de «guardado» anterior no debe tapar el botón Guardar fijo de
    // este formulario.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    });
  }

  void _say(CompanionSituation situation) {
    ref.read(companionServiceProvider).nextLine(situation).then(
      (line) {
        if (mounted) {
          setState(() {
            _text = line.text;
            _pose = line.pose;
          });
        }
      },
      // Si la base falla, el formulario sigue igual; Eco solo no habla.
      onError: (Object _) {},
    );
  }

  @override
  void didUpdateWidget(EcoFormHeader old) {
    super.didUpdateWidget(old);
    if (widget.errorCount > old.errorCount) {
      _say(CompanionSituation.formError);
    }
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
      pose: _pose,
      text: _text,
      compact: widget.compact ?? keyboardOpen,
    );
  }
}
