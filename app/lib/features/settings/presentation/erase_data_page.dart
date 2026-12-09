import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/privacy_providers.dart';
import 'privacy_dialogs.dart';

/// Segundo paso del borrado: escribir BORRAR habilita el botón (US-26).
///
/// También se usa para "Empezar de cero" cuando falta la clave (US-27); ahí
/// no se ofrece exportar porque la base no se puede leer.
class EraseDataPage extends ConsumerStatefulWidget {
  const EraseDataPage({super.key, this.offerExport = true});

  final bool offerExport;

  /// Palabra que hay que escribir para confirmar.
  static const confirmWord = 'BORRAR';

  @override
  ConsumerState<EraseDataPage> createState() => _EraseDataPageState();
}

class _EraseDataPageState extends ConsumerState<EraseDataPage> {
  final _controller = TextEditingController();
  var _erasing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _confirmed =>
      _controller.text.trim().toUpperCase() == EraseDataPage.confirmWord;

  Future<void> _erase() async {
    setState(() => _erasing = true);
    // Al terminar, la app vuelve a abrir una base nueva y muestra la
    // bienvenida; esta pantalla desaparece.
    await ref.read(dataEraserProvider).eraseAll();
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Borrar todos mis datos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Esto borra de este teléfono todo lo que registraste en '
            'Ecosaurio y la clave que lo protege. La app quedará como recién '
            'instalada. No se puede deshacer.',
          ),
          if (widget.offerExport) ...[
            const SizedBox(height: 16),
            const Text('Si quieres conservar una copia, exporta antes.'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('erase-export-first'),
              onPressed: _erasing
                  ? null
                  : () => exportWithWarning(context, ref),
              icon: const Icon(Icons.download_outlined),
              label: const Text('Exportar antes'),
            ),
          ],
          const SizedBox(height: 24),
          TextField(
            key: const Key('erase-confirm-field'),
            controller: _controller,
            enabled: !_erasing,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Escribe ${EraseDataPage.confirmWord} para confirmar',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('erase-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: _confirmed && !_erasing ? _erase : null,
            child: Text(_erasing ? 'Borrando…' : 'Borrar todo'),
          ),
        ],
      ),
    );
  }
}
