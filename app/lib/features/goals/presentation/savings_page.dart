import 'package:material_ui/material_ui.dart';

import '../../budgets/presentation/budgets_page.dart';
import 'goals_page.dart';

enum SavingsTab { goals, budgets }

/// Pestaña Metas y ahorro: metas de ahorro y presupuestos del mes.
class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key, this.tab = SavingsTab.goals});

  final SavingsTab tab;

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: SavingsTab.values.length,
    vsync: this,
    initialIndex: widget.tab.index,
  )..addListener(_onTab);

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() {});
  }

  @override
  void didUpdateWidget(SavingsPage old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) _tabs.animateTo(widget.tab.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Metas y ahorro'),
      bottom: TabBar(
        controller: _tabs,
        tabs: const [
          Tab(key: Key('tab-goals'), text: 'Metas'),
          Tab(key: Key('tab-budgets'), text: 'Presupuestos'),
        ],
      ),
    ),
    // Sin deslizar entre pestañas: IndexedStack conserva el estado de
    // ambas y no agrega un desplazamiento horizontal.
    body: IndexedStack(
      index: _tabs.index,
      children: const [GoalsPage(), BudgetsPage()],
    ),
  );
}
