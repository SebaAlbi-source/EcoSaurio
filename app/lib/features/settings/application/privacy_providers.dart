import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/persistence/clock.dart';
import '../../../core/persistence/database_provider.dart';
import 'data_export.dart';

/// Abre la hoja de compartir del sistema con un archivo.
typedef ShareFile = Future<void> Function(File file);

/// Guarda el zip en una carpeta temporal, lo comparte y lo borra.
class ZipSharer {
  ZipSharer(this._directory, this._share);

  final Future<Directory> Function() _directory;
  final ShareFile _share;

  Future<void> call(Uint8List bytes, String fileName) async {
    final file = File(p.join((await _directory()).path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    try {
      await _share(file);
    } finally {
      // El archivo no está cifrado: no se deja en el teléfono.
      if (file.existsSync()) await file.delete();
    }
  }
}

/// Borra las copias de exportaciones que quedan en la carpeta temporal.
///
/// La hoja de compartir de Android (`share_plus`) copia el archivo a
/// `<temporal>/share_plus/` para que la app elegida lo lea, y esa copia no se
/// puede borrar al volver porque la otra app puede seguir leyéndola. Se borra
/// al abrir la app, antes de cada exportación y al borrar todos los datos.
class ExportLeftovers {
  ExportLeftovers(this._directory);

  final Future<Directory> Function() _directory;

  static final _pattern = RegExp(r'^ecosaurio-datos-.*\.zip$');

  Future<int> clean() async {
    final root = await _directory();
    var deleted = 0;
    for (final dir in [root, Directory(p.join(root.path, 'share_plus'))]) {
      if (!dir.existsSync()) continue;
      for (final entry in dir.listSync()) {
        if (entry is File && _pattern.hasMatch(p.basename(entry.path))) {
          await entry.delete();
          deleted++;
        }
      }
    }
    return deleted;
  }
}

final exportLeftoversProvider = Provider<ExportLeftovers>(
  (ref) => ExportLeftovers(getTemporaryDirectory),
);

/// Entrega el zip exportado a la persona. Se reemplaza en las pruebas.
typedef ExportSharer = Future<void> Function(Uint8List bytes, String fileName);

final exportSharerProvider = Provider<ExportSharer>(
  (ref) => ZipSharer(getTemporaryDirectory, (file) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/zip')],
        title: 'Mis datos de Ecosaurio',
      ),
    );
  }).call,
);

final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(ref),
);

/// Exporta todos los datos y abre la hoja de compartir (US-25).
class ExportService {
  ExportService(this._ref);

  final Ref _ref;

  /// Nombre del archivo para la fecha [now].
  static String fileName(DateTime now) =>
      'ecosaurio-datos-${now.toIso8601String().substring(0, 10)}.zip';

  Future<void> exportAndShare() async {
    await _ref.read(exportLeftoversProvider).clean();
    final db = await _ref.read(appDatabaseProvider.future);
    final clock = _ref.read(clockProvider);
    final now = DateTime.fromMillisecondsSinceEpoch(clock());
    final bundle = await DataExport(db, () => now).build();
    await _ref.read(exportSharerProvider)(bundle.zip(), fileName(now));
  }
}

final dataEraserProvider = Provider<DataEraser>((ref) => DataEraser(ref));

/// Espera al próximo cuadro dibujado. Se reemplaza en pruebas sin pantalla.
final nextFrameProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => SchedulerBinding.instance.endOfFrame,
);

/// Verdadero mientras se borran los datos: la app muestra solo la carga, así
/// ninguna pantalla sigue leyendo la base que se va a cerrar.
final erasingDataProvider = NotifierProvider<ErasingData, bool>(
  ErasingData.new,
);

class ErasingData extends Notifier<bool> {
  @override
  bool build() => false;

  void set({required bool erasing}) => state = erasing;
}

/// Borra todos los datos del teléfono: la base, sus archivos y su clave
/// (US-26). Después, la app abre una base nueva, vacía, y vuelve a la
/// bienvenida.
class DataEraser {
  DataEraser(this._ref);

  final Ref _ref;

  Future<void> eraseAll() async {
    // Si la base está abierta, se cierra antes de borrar el archivo. Con la
    // clave faltante (US-27) la base nunca llegó a abrirse.
    final erasing = _ref.read(erasingDataProvider.notifier)..set(erasing: true);
    // Se espera a que las pantallas que leen la base se desmonten.
    await _ref.read(nextFrameProvider)();
    final open = _ref.read(appDatabaseProvider).value;
    try {
      // Se cierra la conexión directamente: `close()` espera a que terminen
      // las consultas observadas, y Riverpod pausa las que no tienen
      // pantalla; la base nueva cierra lo demás al descartarse la anterior.
      if (open != null) await open.executor.close();
      await _ref.read(databaseFilesProvider).deleteAll();
      await _ref.read(databaseKeyStoreProvider).delete();
      await _ref.read(exportLeftoversProvider).clean();
    } finally {
      // Siempre se vuelve a abrir: si algo falló a medio camino, la app
      // muestra lo que quedó (o el aviso de clave faltante), nunca un éxito
      // falso.
      _ref.invalidate(appDatabaseProvider);
      erasing.set(erasing: false);
    }
  }
}
