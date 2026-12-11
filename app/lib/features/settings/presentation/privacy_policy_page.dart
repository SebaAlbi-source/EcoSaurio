import 'package:material_ui/material_ui.dart';

import '../application/privacy_policy.dart';

/// Política de privacidad (US-28).
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Política de privacidad')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(PrivacyPolicy.title, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Versión del ${PrivacyPolicy.version}',
            key: const Key('privacy-version'),
            style: text.bodySmall,
          ),
          for (final (heading, body) in PrivacyPolicy.sections) ...[
            const SizedBox(height: 20),
            Text(heading, style: text.titleMedium),
            const SizedBox(height: 6),
            Text(body),
          ],
        ],
      ),
    );
  }
}
