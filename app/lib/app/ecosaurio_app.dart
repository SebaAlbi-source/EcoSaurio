import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/eco_theme.dart';
import 'router.dart';

/// Raíz de la app: tema, idioma y navegación. No contiene lógica financiera.
class EcosaurioApp extends ConsumerWidget {
  const EcosaurioApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Ecosaurio',
      theme: EcoTheme.light(),
      routerConfig: ref.watch(routerProvider),
      locale: const Locale('es', 'CL'),
      supportedLocales: const [Locale('es', 'CL')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
    );
  }
}
