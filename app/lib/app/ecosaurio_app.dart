import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/persistence/database_key_store.dart';
import '../core/theme/eco_theme.dart';
import '../features/settings/application/privacy_providers.dart';
import '../features/settings/presentation/key_missing_page.dart';
import 'router.dart';
import 'startup.dart';

/// Raíz de la app: tema, idioma y navegación. No contiene lógica financiera.
class EcosaurioApp extends ConsumerWidget {
  const EcosaurioApp({super.key});

  static const _locale = Locale('es', 'CL');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(erasingDataProvider)) {
      return _simple(const Center(child: CircularProgressIndicator()));
    }
    final startup = ref.watch(startupProvider);
    // Al borrar todos los datos la base se vuelve a abrir: se muestra la
    // carga en vez de las pantallas que usaban la base anterior.
    return startup.when(
      skipLoadingOnRefresh: false,
      data: (_) => MaterialApp.router(
        title: 'Ecosaurio',
        theme: EcoTheme.light(),
        routerConfig: ref.watch(routerProvider),
        locale: _locale,
        supportedLocales: const [_locale],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
      ),
      loading: () => _simple(const Center(child: CircularProgressIndicator())),
      error: (error, _) => error is DatabaseKeyMissingError
          ? _simple(const KeyMissingPage())
          : _simple(
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No se pudieron abrir tus datos. No se borró nada. '
                    'Cierra y vuelve a abrir la app.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
    );
  }

  Widget _simple(Widget body) => MaterialApp(
    title: 'Ecosaurio',
    theme: EcoTheme.light(),
    locale: _locale,
    supportedLocales: const [_locale],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    debugShowCheckedModeBanner: false,
    home: body is Scaffold || body is KeyMissingPage
        ? body
        : Scaffold(body: body),
  );
}
