import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/accounts/presentation/account_detail_page.dart';
import '../features/accounts/presentation/account_form_page.dart';
import '../features/accounts/presentation/accounts_page.dart';
import '../features/budgets/presentation/budget_form_page.dart';
import '../features/budgets/presentation/budgets_page.dart';
import '../features/categories/presentation/categories_page.dart';
import '../features/commitments/presentation/commitment_form_page.dart';
import '../features/commitments/presentation/commitments_page.dart';
import '../features/commitments/presentation/payment_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/goals/presentation/contribution_page.dart';
import '../features/goals/presentation/goal_detail_page.dart';
import '../features/goals/presentation/goal_form_page.dart';
import '../features/goals/presentation/goals_page.dart';
import '../features/movements/presentation/movement_form_page.dart';
import '../features/movements/presentation/movements_page.dart';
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
/// cuatro secciones con navegación inferior: Inicio, Cuentas, Movimientos y
/// Compromisos.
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
                    path: 'settings',
                    builder: (context, state) => const SettingsPage(),
                    routes: [
                      GoRoute(
                        path: 'privacy',
                        builder: (context, state) => const PrivacyPolicyPage(),
                      ),
                      GoRoute(
                        path: 'erase',
                        builder: (context, state) => const EraseDataPage(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'budgets',
                    builder: (context, state) => const BudgetsPage(),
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
                    builder: (context, state) => const GoalsPage(),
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/commitments',
                builder: (context, state) => const CommitmentsPage(),
                routes: [
                  GoRoute(
                    path: 'new/:kind',
                    builder: (context, state) => CommitmentFormPage(
                      kind: state.pathParameters['kind'] == 'income'
                          ? CommitmentKind.income
                          : CommitmentKind.expense,
                    ),
                  ),
                  GoRoute(
                    path: ':id/edit',
                    builder: (context, state) => CommitmentFormPage(
                      commitmentId: state.pathParameters['id'],
                    ),
                  ),
                  GoRoute(
                    path: ':id/pay/:due',
                    builder: (context, state) => PaymentPage(
                      commitmentId: state.pathParameters['id']!,
                      dueDate: LocalDate.parse(state.pathParameters['due']!),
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
          key: Key('nav-commitments'),
          icon: Icon(Icons.event_repeat_outlined),
          label: 'Compromisos',
        ),
      ],
    ),
  );
}
