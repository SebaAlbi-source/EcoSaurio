import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import 'privacy_dialogs.dart';

/// Ajustes: tus datos, privacidad, comentarios y versión.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          const _Header('Tus datos'),
          ListTile(
            key: const Key('settings-export'),
            leading: const Icon(Icons.download_outlined),
            title: const Text('Exportar mis datos'),
            subtitle: const Text('Un archivo con todo lo que registraste'),
            onTap: () => exportWithWarning(context, ref),
          ),
          ListTile(
            key: const Key('settings-erase'),
            leading: Icon(Icons.delete_forever_outlined, color: error),
            title: Text(
              'Borrar todos mis datos',
              style: TextStyle(color: error),
            ),
            subtitle: const Text('Deja la app como recién instalada'),
            onTap: () async {
              if (await confirmEraseIntent(context) && context.mounted) {
                await context.push('/home/settings/erase');
              }
            },
          ),
          const _Header('Privacidad'),
          ListTile(
            key: const Key('settings-privacy'),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Política de privacidad'),
            onTap: () => context.push('/home/settings/privacy'),
          ),
          const _Header('Ayúdanos a mejorar'),
          ListTile(
            key: const Key('settings-feedback'),
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('Enviar comentarios'),
            subtitle: const Text('Ideas, propuestas de cambio o errores'),
            onTap: () => context.push('/home/settings/feedback'),
          ),
          const _Header('Acerca de'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Versión'),
            trailing: Text(appVersion, key: Key('settings-version')),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}
