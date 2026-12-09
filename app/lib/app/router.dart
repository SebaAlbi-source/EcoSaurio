import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'skeleton_home_page.dart';

/// Rutas de la app. Cada módulo del MVP agregará las suyas en su sprint.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SkeletonHomePage()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
