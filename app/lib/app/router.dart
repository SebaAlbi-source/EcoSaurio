import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/accounts/presentation/account_form_page.dart';
import '../features/accounts/presentation/accounts_page.dart';
import '../features/welcome/presentation/welcome_page.dart';
import 'startup.dart';

/// Rutas de la app. Empieza en la bienvenida solo si no se ha visto.
final routerProvider = Provider<GoRouter>((ref) {
  final startup = ref.watch(startupProvider).requireValue;
  final router = GoRouter(
    initialLocation: startup.welcomeSeen ? '/accounts' : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const AccountsPage(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => const AccountFormPage(),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) =>
                AccountFormPage(accountId: state.pathParameters['id']),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
