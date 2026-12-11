import 'package:meta/meta.dart';

import '../money/money.dart';
import '../time/local_date.dart';
import 'movement_origin.dart';

/// Qué representa un movimiento sobre una cuenta.
enum MovementKind {
  income,
  expense,

  /// Lado de salida de una transferencia propia (RN-007).
  transferOut,

  /// Lado de entrada de una transferencia propia (RN-007).
  transferIn;

  bool get isTransfer => this == transferOut || this == transferIn;

  /// +1 si suma al saldo de su cuenta, -1 si resta.
  int get sign => switch (this) {
    income || transferIn => 1,
    expense || transferOut => -1,
  };
}

/// Solo los confirmados afectan saldos y estadísticas (RN-002, RN-003). Los
/// candidatos (detección automática, fuera del MVP) esperan confirmación.
enum MovementStatus { confirmed, candidate }

/// Un ingreso, un gasto o un lado de una transferencia.
///
/// [amount] siempre es positivo; [kind] da el signo.
@immutable
final class Movement {
  const Movement({
    required this.id,
    required this.kind,
    required this.amount,
    required this.date,
    required this.accountId,
    this.categoryId,
    this.description,
    this.transferId,
    this.origin = MovementOrigin.manual,
    this.status = MovementStatus.confirmed,
    this.recordedAt = 0,
  });

  final String id;
  final MovementKind kind;
  final Money amount;
  final LocalDate date;
  final String accountId;

  /// Obligatoria en ingresos y gastos; nula en transferencias.
  final String? categoryId;
  final String? description;

  /// Une los dos lados de una transferencia.
  final String? transferId;
  final MovementOrigin origin;
  final MovementStatus status;

  /// Momento en que se registró (ms UTC). Desempata el orden a igual fecha.
  final int recordedAt;

  bool get isConfirmed => status == MovementStatus.confirmed;

  /// Efecto sobre el saldo de [accountId].
  Money get signedAmount => kind.sign > 0 ? amount : -amount;

  Movement copyWith({
    Money? amount,
    LocalDate? date,
    String? accountId,
    String? categoryId,
    String? description,
    bool clearDescription = false,
    int? recordedAt,
  }) => Movement(
    id: id,
    kind: kind,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    accountId: accountId ?? this.accountId,
    categoryId: categoryId ?? this.categoryId,
    description: clearDescription ? null : (description ?? this.description),
    transferId: transferId,
    origin: origin,
    status: status,
    recordedAt: recordedAt ?? this.recordedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Movement &&
      other.id == id &&
      other.kind == kind &&
      other.amount == amount &&
      other.date == date &&
      other.accountId == accountId &&
      other.categoryId == categoryId &&
      other.description == description &&
      other.transferId == transferId &&
      other.origin == origin &&
      other.status == status &&
      other.recordedAt == recordedAt;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    amount,
    date,
    accountId,
    categoryId,
    description,
    transferId,
    origin,
    status,
    recordedAt,
  );
}

/// Una transferencia propia: dos movimientos unidos por [id].
@immutable
final class Transfer {
  const Transfer({required this.id, required this.out, required this.into});

  final String id;
  final Movement out;
  final Movement into;

  /// Arma los dos lados con el mismo monto y fecha.
  factory Transfer.create({
    required String id,
    required String outId,
    required String inId,
    required String fromAccountId,
    required String toAccountId,
    required Money amount,
    required LocalDate date,
    String? description,
    int recordedAt = 0,
  }) => Transfer(
    id: id,
    out: Movement(
      id: outId,
      kind: MovementKind.transferOut,
      amount: amount,
      date: date,
      accountId: fromAccountId,
      description: description,
      transferId: id,
      recordedAt: recordedAt,
    ),
    into: Movement(
      id: inId,
      kind: MovementKind.transferIn,
      amount: amount,
      date: date,
      accountId: toAccountId,
      description: description,
      transferId: id,
      recordedAt: recordedAt,
    ),
  );

  Money get amount => out.amount;
  LocalDate get date => out.date;
  String get fromAccountId => out.accountId;
  String get toAccountId => into.accountId;
  String? get description => out.description;
}
