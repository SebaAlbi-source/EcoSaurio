import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../commitments/presentation/commitments_page.dart';
import 'movements_page.dart';

enum MovementsTab { registered, payments }

/// Pestaña Movimientos: lo que ya pasó (Registrados) y lo que todavía hay
/// que pagar o recibir (Pagos pendientes).
class MovementsHubPage extends StatefulWidget {
  const MovementsHubPage({super.key, this.tab = MovementsTab.registered});

  final MovementsTab tab;

  @override
  State<MovementsHubPage> createState() => _MovementsHubPageState();
}

class _MovementsHubPageState extends State<MovementsHubPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: MovementsTab.values.length,
    vsync: this,
    initialIndex: widget.tab.index,
  )..addListener(_onTab);

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() {});
  }

  @override
  void didUpdateWidget(MovementsHubPage old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) _tabs.animateTo(widget.tab.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onPayments = _tabs.index == MovementsTab.payments.index;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos'),
        actions: [
          if (onPayments)
            TextButton.icon(
              key: const Key('open-onboarding'),
              icon: const Icon(Icons.auto_awesome_outlined),
              label: const Text('Con Eco'),
              onPressed: () => context.push('/onboarding/steps'),
            )
          else
            IconButton(
              key: const Key('open-categories'),
              tooltip: 'Categorías',
              icon: const Icon(Icons.label_outline),
              onPressed: () => context.push('/movements/categories'),
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(key: Key('tab-registered'), text: 'Registrados'),
            Tab(key: Key('tab-payments'), text: 'Pagos pendientes'),
          ],
        ),
      ),
      // Sin deslizar entre pestañas: IndexedStack conserva el estado de
      // ambas y no agrega un desplazamiento horizontal.
      body: IndexedStack(
        index: _tabs.index,
        children: const [MovementsPage(), CommitmentsPage()],
      ),
    );
  }
}
