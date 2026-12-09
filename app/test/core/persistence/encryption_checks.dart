import 'dart:convert';
import 'dart:io';

/// Claves de prueba (64 caracteres hexadecimales).
const keyA = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';
const keyB = 'ffeeddccbbaa99887766554433221100ffeeddccbbaa99887766554433221100';

/// Un archivo SQLite sin cifrar empieza con "SQLite format 3".
bool fileLooksEncrypted(File file) {
  final header = file.readAsBytesSync().take(15).toList();
  return ascii.decode(header, allowInvalid: true) != 'SQLite format 3';
}

bool fileContains(File file, String text) =>
    latin1.decode(file.readAsBytesSync()).contains(text);
