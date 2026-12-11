/// Dominio financiero de Ecosaurio.
///
/// Este paquete es Dart puro: no importa Flutter, la base de datos ni nada de
/// la interfaz. Toda regla o cálculo financiero vive aquí y se prueba aquí.
library;

export 'src/accounts/account.dart';
export 'src/accounts/account_balances.dart';
export 'src/accounts/account_repository.dart';
export 'src/accounts/account_rules.dart';
export 'src/analysis/month_analysis.dart';
export 'src/analysis/treat_money.dart';
export 'src/budgets/budget.dart';
export 'src/categories/category.dart';
export 'src/categories/category_rules.dart';
export 'src/commitments/commitment.dart';
export 'src/commitments/commitment_agenda.dart';
export 'src/commitments/commitment_repository.dart';
export 'src/commitments/commitment_rules.dart';
export 'src/commitments/monthly_income.dart';
export 'src/dashboard/available_money.dart';
export 'src/dashboard/category_breakdown.dart';
export 'src/dashboard/home_alert.dart';
export 'src/dashboard/month_summary.dart';
export 'src/goals/goal.dart';
export 'src/money/currency.dart';
export 'src/money/money.dart';
export 'src/movements/movement.dart';
export 'src/movements/movement_origin.dart';
export 'src/movements/movement_query.dart';
export 'src/movements/movement_repository.dart';
export 'src/movements/movement_rules.dart';
export 'src/text/text_key.dart';
export 'src/time/local_date.dart';
