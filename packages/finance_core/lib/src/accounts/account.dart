import 'package:meta/meta.dart';

import '../money/currency.dart';
import '../money/money.dart';

/// Tipos de cuenta del MVP 1. Las tarjetas de crédito están fuera del MVP.
enum AccountType { checking, demand, savings, cash, other }

enum AccountStatus { active, inactive }

/// Una cuenta propia del usuario (banco, efectivo, ahorro…).
///
/// Guarda el **saldo inicial**, que ingresa el usuario. El saldo actual nunca
/// se guarda: lo calcula [AccountBalances].
@immutable
final class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.status,
  });

  final String id;
  final String name;
  final AccountType type;
  final Money initialBalance;
  final AccountStatus status;

  Currency get currency => initialBalance.currency;
  bool get isActive => status == AccountStatus.active;

  Account copyWith({
    String? name,
    AccountType? type,
    Money? initialBalance,
    AccountStatus? status,
  }) => Account(
    id: id,
    name: name ?? this.name,
    type: type ?? this.type,
    initialBalance: initialBalance ?? this.initialBalance,
    status: status ?? this.status,
  );

  @override
  bool operator ==(Object other) =>
      other is Account &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      other.initialBalance == initialBalance &&
      other.status == status;

  @override
  int get hashCode => Object.hash(id, name, type, initialBalance, status);
}
