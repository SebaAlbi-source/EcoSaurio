import 'package:material_ui/material_ui.dart';

/// Pantalla temporal del esqueleto técnico (Sprint 0).
///
/// Se reemplaza por la bienvenida en el sprint de Onboarding. No representa
/// ninguna funcionalidad del producto.
class SkeletonHomePage extends StatelessWidget {
  const SkeletonHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Ecosaurio', style: textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Esqueleto técnico · Sprint 0',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
