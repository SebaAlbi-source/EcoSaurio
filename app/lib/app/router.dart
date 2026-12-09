import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/accounts/presentation/account_detail_page.dart';
import '../features/accounts/presentation/account_form_page.dart';
import '../features/accounts/presentation/accounts_page.dart';
import '../features/categories/presentation/categories_page.dart';
import '../features/movements/presentation/movement_form_page.dart';
import '../features/movements/presentation/movements_page.dart';
import '../features/movements/presentation/transfer_form_page.dart';
import '../features/welcome/presentation/welcome_page.dart';
import 'startup.dart';

/// Rutas de la app. Empieza en la bienvenida solo si no se ha visto.
///
/// Después de la bienvenida hay dos secciones con navegación inferior:
/// Cuentas y Movimientos.
final routerProvider = Provider<GoRouter>((ref) {
  final startup = ref.watch(startupProvider).requireValue;
  final router = GoRouter(
    initialLocation: startup.welcomeSeen ? '/accounts' : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accounts',
                builder: (context, state) => const AccountsPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) => const AccountFormPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => AccountDetailPage(
                      accountId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => AccountFormPage(
                          accountId: state.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/movements',
                builder: (context, state) => const MovementsPage(),
                routes: [
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) => const CategoriesPage(),
                  ),
                  GoRoute(
                    path: 'new/:kind',
                    builder: (context, state) => MovementFormPage(
                      kind: state.pathParameters['kind'] == 'income'
                          ? MovementKind.income
                          : MovementKind.expense,
                    ),
                  ),
                  GoRoute(
                    path: 'transfer/new',
                    builder: (context, state) => const TransferFormPage(),
                  ),
                  GoRoute(
                    path: 'transfer/:id',
                    builder: (context, state) => TransferFormPage(
                      transferId: state.pathParameters['id'],
                    ),
                  ),
                  GoRoute(
                    path: ':id/edit',
                    builder: (context, state) => MovementFormPage(
                      movementId: state.pathParameters['id'],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (i) =>
          shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: const [
        NavigationDestination(
          key: Key('nav-accounts'),
          icon: Icon(Icons.account_balance_wallet_outlined),
          label: 'Cuentas',
        ),
        NavigationDestination(
          key: Key('nav-movements'),
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Movimientos',
        ),
      ],
    ),
  );
}
