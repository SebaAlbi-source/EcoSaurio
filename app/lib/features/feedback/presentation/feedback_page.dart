import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import '../../../core/widgets/forms/sticky_save_bar.dart';
import '../application/feedback_message.dart';

/// Ideas, propuestas de cambio y errores: se envían por correo desde el
/// teléfono de la persona, solo cuando ella toca Enviar.
class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  static const intro =
      'Cuéntanos qué te gustaría, qué cambiarías o qué falló. Se abrirá tu '
      'correo con el mensaje listo; tú decides si lo envías. No incluimos '
      'tus datos financieros.';
  static const noEmailApp =
      'No encontramos una app de correo. Copia el mensaje y envíalo a '
      '$feedbackEmail.';

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  FeedbackKind _kind = FeedbackKind.idea;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final system = ref.read(systemDescriptionProvider);
    final uri = FeedbackMessage.mailto(_kind, _text.text, system: system);
    final opened = await ref.read(openEmailProvider)(uri);
    if (!mounted) return;
    if (opened) {
      context.pop();
      return;
    }
    await Clipboard.setData(
      ClipboardData(
        text: FeedbackMessage.body(_kind, _text.text, system: system),
      ),
    );
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        key: const Key('feedback-no-email'),
        title: const Text('Mensaje copiado'),
        content: const Text(FeedbackPage.noEmailApp),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enviar comentarios')),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(FeedbackPage.intro),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final kind in FeedbackKind.values)
                          ChoiceChip(
                            key: Key('feedback-kind-${kind.name}'),
                            label: Text(kind.label),
                            selected: _kind == kind,
                            onSelected: (_) => setState(() => _kind = kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('feedback-text'),
                      controller: _text,
                      minLines: 5,
                      maxLines: 12,
                      maxLength: FeedbackMessage.maxLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: switch (_kind) {
                          FeedbackKind.idea => 'Tu idea',
                          FeedbackKind.change => '¿Qué cambiarías?',
                          FeedbackKind.bug =>
                            '¿Qué pasó y qué estabas haciendo?',
                        },
                        alignLabelWithHint: true,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? 'Escribe tu comentario.'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            StickySaveBar(
              buttonKey: const Key('feedback-send'),
              label: 'Enviar',
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
