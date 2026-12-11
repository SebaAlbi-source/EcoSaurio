import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/privacy_providers.dart';

/// Diálogo simple de dos botones. Devuelve true si se confirmó.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required Key actionKey,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            key: actionKey,
            style: destructive
                ? TextButton.styleFrom(
                    foregroundColor: Theme.of(dialog).colorScheme.error,
                  )
                : null,
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Primer paso del borrado (US-26, US-27): explica qué se borra.
Future<bool> confirmEraseIntent(BuildContext context) => confirmDialog(
  context,
  title: '¿Borrar todos tus datos?',
  body:
      'Se borrarán de este teléfono tus cuentas, movimientos, pagos pendientes, '
      'presupuestos y metas, junto con la clave que los protege. No se puede '
      'deshacer.',
  action: 'Continuar',
  actionKey: const Key('erase-continue'),
  destructive: true,
);

/// Avisa que el archivo no va protegido, exporta y abre la hoja de
/// compartir (US-25).
Future<void> exportWithWarning(BuildContext context, WidgetRef ref) async {
  final ok = await confirmDialog(
    context,
    title: 'Exportar mis datos',
    body:
        'Se creará un archivo con todos tus datos para que lo guardes o lo '
        'envíes. Este archivo no está protegido con contraseña: guárdalo en '
        'un lugar seguro.',
    action: 'Exportar',
    actionKey: const Key('confirm-export'),
  );
  if (!ok || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref.read(exportServiceProvider).exportAndShare();
    messenger.showSnackBar(
      const SnackBar(content: Text('Tus datos están listos para guardar.')),
    );
  } on Object {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('No se pudo exportar. Tus datos siguen intactos.'),
      ),
    );
  }
}
