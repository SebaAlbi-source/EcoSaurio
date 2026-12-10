import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/persistence/database_provider.dart';
import 'erase_data_page.dart';
import 'privacy_dialogs.dart';

/// Hay una base en el teléfono pero falta su clave (US-27, ADR 0004).
///
/// Nunca borra nada por sí sola: "Empezar de cero" pide la misma
/// confirmación doble que borrar todos los datos.
class KeyMissingPage extends ConsumerWidget {
  const KeyMissingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'No pudimos abrir tus datos',
              key: const Key('key-missing-title'),
              style: text.headlineSmall,
            ),
            const SizedBox(height: 16),
            const Text(
              'Tus datos siguen en este teléfono, pero están protegidos con '
              'una clave que ya no está disponible. Puede pasar, por ejemplo, '
              'al restaurar un respaldo en otro teléfono. No borramos nada.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Si exportaste tus datos antes, guarda ese archivo. La '
              'importación llegará en una próxima versión.',
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('key-missing-retry'),
              onPressed: () => ref.invalidate(appDatabaseProvider),
              child: const Text('Reintentar'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key('key-missing-reset'),
              onPressed: () async {
                if (await confirmEraseIntent(context) && context.mounted) {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const EraseDataPage(offerExport: false),
                    ),
                  );
                }
              },
              child: const Text('Empezar de cero'),
            ),
          ],
        ),
      ),
    );
  }
}
