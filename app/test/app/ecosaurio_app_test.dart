import 'package:ecosaurio/app/ecosaurio_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la app arranca y muestra el esqueleto', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: EcosaurioApp()));
    await tester.pumpAndSettle();
    expect(find.text('Ecosaurio'), findsOneWidget);
    expect(find.text('Esqueleto técnico · Sprint 0'), findsOneWidget);
  });
}
