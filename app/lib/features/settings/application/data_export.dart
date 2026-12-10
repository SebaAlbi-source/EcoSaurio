import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../../../core/persistence/app_database.dart';

/// Contenido de una exportación de datos (US-25).
class ExportBundle {
  const ExportBundle({
    required this.json,
    required this.csv,
    required this.readme,
  });

  final String json;
  final String csv;
  final String readme;

  static const jsonName = 'ecosaurio.json';
  static const csvName = 'movimientos.csv';
  static const readmeName = 'LEEME.txt';

  /// Los tres archivos en un zip.
  Uint8List zip() {
    final archive = Archive()
      ..addFile(ArchiveFile.string(jsonName, json))
      ..addFile(ArchiveFile.bytes(csvName, utf8.encode(csv)))
      ..addFile(ArchiveFile.string(readmeName, readme));
    return ZipEncoder().encodeBytes(archive);
  }
}

/// Arma la exportación con todos los datos de negocio de la base.
///
/// No incluye la clave de la base (vive solo en el almacén seguro) ni el
/// historial técnico `change_log`. Los montos van como enteros en pesos.
class DataExport {
  DataExport(this._db, this._now);

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Versión del formato del archivo exportado.
  static const formatVersion = 1;

  /// Tablas exportadas, en el orden en que se leen sus relaciones.
  static const tables = [
    'accounts',
    'categories',
    'transfers',
    'movements',
    'commitments',
    'commitment_resolutions',
    'budgets',
    'budget_limits',
    'goals',
    'goal_contributions',
  ];

  Future<ExportBundle> build() async {
    final data = <String, List<Map<String, Object?>>>{};
    for (final table in tables) {
      final rows = await _db
          .customSelect('SELECT * FROM $table ORDER BY created_at, id')
          .get();
      data[table] = [for (final row in rows) row.data];
    }
    final exportedAt = _now();
    final json = const JsonEncoder.withIndent('  ').convert({
      'format': 'ecosaurio-export',
      'formatVersion': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': exportedAt.toUtc().toIso8601String(),
      'currency': 'CLP',
      'notes':
          'Montos en pesos enteros. Las fechas de negocio son YYYY-MM-DD; '
          'created_at, updated_at y deleted_at son milisegundos UTC. '
          'Un registro con deleted_at fue eliminado en la app.',
      'tables': data,
    });
    return ExportBundle(
      json: json,
      csv: _movementsCsv(data),
      readme: _readme(data, exportedAt),
    );
  }

  static const _kindLabels = {
    'income': 'Ingreso',
    'expense': 'Gasto',
    'transferOut': 'Transferencia (sale)',
    'transferIn': 'Transferencia (entra)',
  };

  /// Movimientos confirmados y no eliminados, para abrir en Excel: `;` como
  /// separador y BOM para que reconozca UTF-8.
  String _movementsCsv(Map<String, List<Map<String, Object?>>> data) {
    String nameOf(String table, Object? id) {
      if (id == null) return '';
      for (final row in data[table]!) {
        if (row['id'] == id) return '${row['name'] ?? ''}';
      }
      return '';
    }

    final movements = [
      for (final m in data['movements']!)
        if (m['deleted_at'] == null && m['status'] == 'confirmed') m,
    ]..sort((a, b) => '${a['date']}'.compareTo('${b['date']}'));

    final lines = [
      _csvLine([
        'Fecha',
        'Tipo',
        'Monto',
        'Cuenta',
        'Categoría',
        'Descripción',
      ]),
      for (final m in movements)
        _csvLine([
          '${m['date']}',
          _kindLabels[m['kind']] ?? '${m['kind']}',
          '${m['amount']}',
          nameOf('accounts', m['account_id']),
          nameOf('categories', m['category_id']),
          '${m['description'] ?? ''}',
        ]),
    ];
    return '﻿${lines.join('\r\n')}\r\n';
  }

  static String _csvLine(List<String> fields) => fields
      .map((f) {
        final needsQuotes =
            f.contains(';') ||
            f.contains('"') ||
            f.contains('\n') ||
            f.contains('\r');
        return needsQuotes ? '"${f.replaceAll('"', '""')}"' : f;
      })
      .join(';');

  static const _tableLabels = {
    'accounts': 'Cuentas',
    'categories': 'Categorías',
    'transfers': 'Transferencias',
    'movements': 'Movimientos',
    'commitments': 'Pagos pendientes',
    'commitment_resolutions': 'Vencimientos resueltos',
    'budgets': 'Presupuestos',
    'budget_limits': 'Límites de presupuestos',
    'goals': 'Metas',
    'goal_contributions': 'Aportes a metas',
  };

  String _readme(
    Map<String, List<Map<String, Object?>>> data,
    DateTime exportedAt,
  ) {
    final userRows = data.entries
        .where((e) => e.key != 'categories')
        .fold<int>(0, (sum, e) => sum + e.value.length);
    final counts = [
      for (final table in tables)
        '- ${_tableLabels[table]}: ${data[table]!.length}',
    ].join('\n');
    final date = exportedAt.toIso8601String().substring(0, 10);
    return '''
Tus datos de Ecosaurio
Exportados el $date.

Este archivo no está protegido con contraseña. Guárdalo en un lugar seguro.

Qué contiene:
- ecosaurio.json: todos tus datos (cuentas, categorías, movimientos,
  transferencias, pagos pendientes, presupuestos y metas). Sirve como respaldo y
  para llevar tus datos a otra app.
- movimientos.csv: tus ingresos, gastos y transferencias confirmados, para
  abrir en Excel u otra planilla.
- LEEME.txt: este archivo.

Montos en pesos chilenos, sin decimales.
${userRows == 0 ? '\nAún no tenías datos propios registrados: solo se exportan las categorías base.\n' : ''}
Registros por tipo:
$counts
''';
  }
}
