import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/feedback/presentation/feedback_page.dart';
import '../features/analysis/presentation/analysis_page.dart';
import '../features/accounts/presentation/account_detail_page.dart';
import '../features/accounts/presentation/account_form_page.dart';
import '../features/accounts/presentation/accounts_page.dart';
import '../features/budgets/presentation/budget_form_page.dart';
import '../features/categories/presentation/categories_page.dart';
import '../features/commitments/presentation/commitment_form_page.dart';
import '../features/commitments/presentation/payment_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/goals/presentation/contribution_page.dart';
import '../features/goals/presentation/goal_detail_page.dart';
import '../features/goals/presentation/goal_form_page.dart';
import '../features/goals/presentation/savings_page.dart';
import '../features/movements/presentation/movement_form_page.dart';
import '../features/movements/presentation/movements_hub_page.dart';
import '../features/movements/presentation/transfer_form_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/settings/presentation/erase_data_page.dart';
import '../features/settings/presentation/privacy_policy_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/welcome/presentation/welcome_page.dart';
import 'startup.dart';

/// Rutas de la app. Empieza en la bienvenida solo si no se ha visto.
///
/// La bienvenida lleva al onboarding con Eco (que se puede saltar). Luego hay
/// cuatro secciones con navegación inferior: Inicio, Cuentas, Movimientos
/// (con Registrados y Pagos pendientes) y Metas y ahorro (metas y
/// presupuestos).
final routerProvider = Provider<GoRouter>((ref) {
  final startup = ref.watch(startupProvider).requireValue;
  final router = GoRouter(
    initialLocation: startup.welcomeSeen ? '/home' : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(fromWelcome: true),
        routes: [
          GoRoute(
            path: 'steps',
            builder: (context, state) =>
                const OnboardingPage(fromWelcome: false),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardPage(),
                routes: [
                  GoRoute(
                    path: 'analysis',
                    builder: (context, state) => const AnalysisPage(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsPage(),
                    routes: [
                      GoRoute(
                        path: 'privacy',
                        builder: (context, state) => const PrivacyPolicyPage(),
                      ),
                      GoRoute(
                        path: 'feedback',
                        builder: (context, state) => const FeedbackPage(),
                      ),
                      GoRoute(
                        path: 'erase',
                        builder: (context, state) => const EraseDataPage(),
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
                builder: (context, state) => MovementsHubPage(
                  tab: state.uri.queryParameters['tab'] == 'payments'
                      ? MovementsTab.payments
                      : MovementsTab.registered,
                ),
                routes: [
                  GoRoute(
                    path: 'payments/new/:kind',
                    builder: (context, state) => CommitmentFormPage(
                      kind: state.pathParameters['kind'] == 'income'
                          ? CommitmentKind.income
                          : CommitmentKind.expense,
                    ),
                  ),
                  GoRoute(
                    path: 'payments/:id/edit',
                    builder: (context, state) => CommitmentFormPage(
                      commitmentId: state.pathParameters['id'],
                    ),
                  ),
                  GoRoute(
                    path: 'payments/:id/pay/:due',
                    builder: (context, state) => PaymentPage(
                      commitmentId: state.pathParameters['id']!,
                      dueDate: LocalDate.parse(state.pathParameters['due']!),
                    ),
                  ),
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/savings',
                builder: (context, state) => SavingsPage(
                  tab: state.uri.queryParameters['tab'] == 'budgets'
                      ? SavingsTab.budgets
                      : SavingsTab.goals,
                ),
                routes: [
                  GoRoute(
                    path: 'budgets',
                    redirect: (context, state) =>
                        state.uri.path == '/savings/budgets'
                        ? '/savings?tab=budgets'
                        : null,
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const BudgetFormPage(),
                      ),
                      GoRoute(
                        path: ':id/edit',
                        builder: (context, state) => BudgetFormPage(
                          budgetId: state.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'goals',
                    redirect: (context, state) =>
                        state.uri.path == '/savings/goals' ? '/savings' : null,
                    routes: [
                      GoRoute(
                        path: 'new',
                        builder: (context, state) => const GoalFormPage(),
                      ),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) =>
                            GoalDetailPage(goalId: state.pathParameters['id']!),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            builder: (context, state) => GoalFormPage(
                              goalId: state.pathParameters['id'],
                            ),
                          ),
                          GoRoute(
                            path: 'contribute',
                            builder: (context, state) => ContributionPage(
                              goalId: state.pathParameters['id']!,
                              withdraw: false,
                            ),
                          ),
                          GoRoute(
                            path: 'withdraw',
                            builder: (context, state) => ContributionPage(
                              goalId: state.pathParameters['id']!,
                              withdraw: true,
                            ),
                          ),
                        ],
                      ),
                    ],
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

  /// Atrás del sistema en otra pestaña vuelve a Inicio; solo en Inicio
  /// cierra la app.
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: shell.currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) shell.goBranch(0);
    },
    child: _scaffold(),
  );

  Widget _scaffold() => Scaffold(
    // Mensajero propio de las pestañas: los avisos se muestran en la
    // pantalla de cada pestaña, sobre su botón flotante, y no en este
    // Scaffold exterior, donde lo tapaban (validación del 2026-12-11).
    body: ScaffoldMessenger(child: shell),
    bottomNavigationBar: NavigationBar(
      selectedIndex: shell.currentIndex,
      onDestinationSelected: (i) =>
          shell.goBranch(i, initialLocation: i == shell.currentIndex),
      destinations: const [
        NavigationDestination(
          key: Key('nav-home'),
          icon: Icon(Icons.home_outlined),
          label: 'Inicio',
        ),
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
        NavigationDestination(
          key: Key('nav-savings'),
          icon: Icon(Icons.savings_outlined),
          label: 'Metas y ahorro',
        ),
      ],
    ),
  );
}
