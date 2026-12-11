import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_info.dart';

/// Qué quiere contar la persona.
enum FeedbackKind {
  idea('Idea'),
  change('Propuesta de cambio'),
  bug('Error');

  const FeedbackKind(this.label);

  final String label;
}

/// Arma el correo de un comentario. Lleva el tipo, el texto de la persona,
/// la versión de la app y el sistema; nunca datos financieros.
abstract final class FeedbackMessage {
  static const maxLength = 2000;
  static const _subjectPreview = 40;

  static String subject(FeedbackKind kind, String text) {
    final firstLine = text.trim().split('\n').first.trim();
    final preview = firstLine.length > _subjectPreview
        ? '${firstLine.substring(0, _subjectPreview)}…'
        : firstLine;
    return '[Ecosaurio $appVersion] ${kind.label}: $preview';
  }

  static String body(
    FeedbackKind kind,
    String text, {
    required String system,
  }) =>
      '${text.trim()}\n\n'
      '---\n'
      'Tipo: ${kind.label}\n'
      'Versión de la app: $appVersion\n'
      'Sistema: $system\n';

  static Uri mailto(
    FeedbackKind kind,
    String text, {
    required String system,
    String to = feedbackEmail,
  }) => Uri(
    scheme: 'mailto',
    path: to,
    // `query` y no `queryParameters`: los clientes de correo no entienden
    // los espacios como «+».
    query: [
      'subject=${Uri.encodeComponent(subject(kind, text))}',
      'body=${Uri.encodeComponent(body(kind, text, system: system))}',
    ].join('&'),
  );
}

/// Sistema del teléfono para el reporte, sin identificar a la persona.
final systemDescriptionProvider = Provider<String>(
  (ref) => '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
);

/// Abre el correo del teléfono. Devuelve false si no hay app de correo. Se
/// reemplaza en las pruebas.
typedef OpenEmail = Future<bool> Function(Uri uri);

final openEmailProvider = Provider<OpenEmail>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  },
);
