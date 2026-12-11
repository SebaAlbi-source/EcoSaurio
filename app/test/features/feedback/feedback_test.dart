import 'package:ecosaurio/core/app_info.dart';
import 'package:ecosaurio/core/persistence/app_database.dart';
import 'package:ecosaurio/features/feedback/application/feedback_message.dart';
import 'package:ecosaurio/features/welcome/data/welcome_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Comentarios por correo desde Ajustes.
void main() {
  group('FeedbackMessage', () {
    test('asunto con versión, tipo y el comienzo del mensaje', () {
      expect(
        FeedbackMessage.subject(FeedbackKind.bug, '  No guarda la cuenta\nmás'),
        '[Ecosaurio $appVersion] Error: No guarda la cuenta',
      );
      expect(
        FeedbackMessage.subject(FeedbackKind.idea, 'a' * 60),
        '[Ecosaurio $appVersion] Idea: ${'a' * 40}…',
      );
    });

    test('el correo lleva el texto, la versión y el sistema', () {
      final uri = FeedbackMessage.mailto(
        FeedbackKind.change,
        'Más colores & temas',
        system: 'android 14',
        to: 'pruebas@ejemplo.cl',
      );
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'pruebas@ejemplo.cl');
      final body = Uri.decodeComponent(
        uri.query
            .split('&')
            .firstWhere((p) => p.startsWith('body='))
            .substring(5),
      );
      expect(body, contains('Más colores & temas'));
      expect(body, contains('Tipo: Propuesta de cambio'));
      expect(body, contains('Versión de la app: $appVersion'));
      expect(body, contains('Sistema: android 14'));
      // Los espacios van como %20, no como «+».
      expect(uri.query, isNot(contains('+')));
    });
  });

  group('Pantalla', () {
    late AppDatabase db;
    setUp(() async {
      db = memoryDatabase();
      await WelcomeRepository(db).markSeen();
    });

    Future<void> openFeedback(
      WidgetTester tester,
      List<Uri> opened, {
      bool succeed = true,
    }) async {
      await pumpEcosaurio(
        tester,
        db,
        overrides: [
          openEmailProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return succeed;
          }),
          systemDescriptionProvider.overrideWithValue('android 14'),
        ],
      );
      await tester.tap(find.byKey(const Key('open-settings')));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('settings-feedback')));
      await tester.tap(find.byKey(const Key('settings-feedback')));
      await settle(tester);
    }

    testWidgets('sin texto no abre el correo; con texto sí', (tester) async {
      final opened = <Uri>[];
      await openFeedback(tester, opened);
      await tester.tap(find.byKey(const Key('feedback-send')));
      await settle(tester);
      expect(find.text('Escribe tu comentario.'), findsOneWidget);
      expect(opened, isEmpty);

      await tester.tap(find.byKey(const Key('feedback-kind-bug')));
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('feedback-text')),
        'Se cierra al exportar',
      );
      await tester.tap(find.byKey(const Key('feedback-send')));
      await settle(tester);
      expect(opened.single.path, feedbackEmail);
      expect(
        Uri.decodeComponent(opened.single.query),
        contains('Error: Se cierra al exportar'),
      );
      // Vuelve a Ajustes.
      expect(find.byKey(const Key('settings-feedback')), findsOneWidget);
      await disposeEcosaurio(tester, db);
    });

    testWidgets('sin app de correo, copia el mensaje y lo explica', (
      tester,
    ) async {
      final copied = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') copied.add(call.arguments);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final opened = <Uri>[];
      await openFeedback(tester, opened, succeed: false);
      await tester.enterText(find.byKey(const Key('feedback-text')), 'Hola');
      await tester.tap(find.byKey(const Key('feedback-send')));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
      expect(opened, hasLength(1));
      expect(copied, hasLength(1));
      expect(find.byKey(const Key('feedback-no-email')), findsOneWidget);
      await disposeEcosaurio(tester, db);
    });
  });
}
