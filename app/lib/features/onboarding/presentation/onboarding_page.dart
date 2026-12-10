import 'package:finance_core/finance_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../../core/formatting/money_input.dart';
import '../../../core/persistence/today.dart';
import '../../../core/companions/character_pose.dart';
import '../../../core/widgets/sprite_animation.dart';
import '../../accounts/application/accounts_providers.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../commitments/application/commitments_service.dart';
import '../../commitments/presentation/commitment_labels.dart';
import '../../commitments/presentation/commitments_page.dart';
import '../../movements/presentation/date_field.dart';
import '../../movements/presentation/movement_labels.dart';

/// Un paso del onboarding: ingresos o un grupo de gastos de RF-002.
class OnboardingStep {
  const OnboardingStep({
    required this.title,
    required this.question,
    required this.kind,
    required this.categoryId,
  });

  final String title;
  final String question;
  final CommitmentKind kind;
  final String categoryId;
}

/// Onboarding financiero con Eco (US-12, US-13, US-14). Cada paso se puede
/// omitir; lo que se anota queda como ingreso esperado o compromiso, nunca
/// como movimiento.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, required this.fromWelcome});

  /// Llega desde la bienvenida (muestra la invitación inicial).
  final bool fromWelcome;

  static const intro =
      'Soy Eco. ¿Anotamos tus ingresos y gastos habituales? Así verás tus '
      'próximos vencimientos. Puedes omitir cualquier paso.';
  static const summaryText =
      '¡Listo! Esto es lo que anotamos. Son estimaciones: tus saldos solo '
      'cambian cuando confirmas un pago.';

  static const steps = [
    OnboardingStep(
      title: 'Ingresos',
      question:
          '¿Qué ingresos recibes habitualmente? Anota tu sueldo líquido, lo '
          'que llega a tu cuenta.',
      kind: CommitmentKind.income,
      categoryId: 'base-in-salary',
    ),
    OnboardingStep(
      title: 'Vivienda',
      question: '¿Pagas arriendo, dividendo o gastos comunes?',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-housing',
    ),
    OnboardingStep(
      title: 'Servicios básicos',
      question: '¿Qué servicios pagas? Luz, agua, gas, internet, teléfono.',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-utilities',
    ),
    OnboardingStep(
      title: 'Alimentación',
      question: '¿Cuánto destinas al supermercado o la feria?',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-food',
    ),
    OnboardingStep(
      title: 'Transporte',
      question: '¿Tienes gastos fijos de transporte? Pasajes, bencina, TAG.',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-transport',
    ),
    OnboardingStep(
      title: 'Suscripciones',
      question: '¿Pagas suscripciones? Streaming, música, apps.',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-subscriptions',
    ),
    OnboardingStep(
      title: 'Mascotas',
      question: '¿Tienes gastos habituales de tus mascotas?',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-pets',
    ),
    OnboardingStep(
      title: 'Salud',
      question: '¿Pagas plan de salud, seguros o remedios cada mes?',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-health',
    ),
    OnboardingStep(
      title: 'Finanzas',
      question: '¿Tienes créditos, cuotas de un préstamo o ahorro automático?',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-finance',
    ),
    OnboardingStep(
      title: 'Otros gastos',
      question: '¿Algún otro gasto habitual que no calce arriba?',
      kind: CommitmentKind.expense,
      categoryId: 'base-ex-other',
    ),
  ];

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  /// -1 = invitación inicial; steps.length = resumen.
  late int _index = widget.fromWelcome ? -1 : 0;
  final _added = <int, List<String>>{};

  void _finish() {
    if (widget.fromWelcome) {
      context.go('/home');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.of(context).disableAnimations;
    final total = OnboardingPage.steps.length;
    final Widget body;
    final String title;
    if (_index < 0) {
      title = 'Con Eco';
      body = _Intro(
        animate: animate,
        onStart: () => setState(() => _index = 0),
        onSkip: _finish,
      );
    } else if (_index >= total) {
      title = 'Resumen';
      body = _Summary(onDone: _finish);
    } else {
      final step = OnboardingPage.steps[_index];
      title = '${step.title} (${_index + 1} de $total)';
      body = _StepView(
        key: ValueKey(_index),
        step: step,
        animate: animate,
        added: _added[_index] ?? const [],
        onAdded: (name) => setState(() => (_added[_index] ??= []).add(name)),
        onNext: () => setState(() => _index++),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: !widget.fromWelcome,
        actions: [
          if (_index >= 0 && _index < total)
            TextButton(
              key: const Key('onboarding-finish-now'),
              onPressed: () => setState(() => _index = total),
              child: const Text('Terminar'),
            ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _EcoSays extends StatelessWidget {
  const _EcoSays({required this.text, required this.animate});

  final String text;
  final bool animate;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SpriteAnimation(
        frames: CharacterPose.ecoCoins.frames,
        semanticLabel: 'Eco',
        height: 72,
        animate: animate,
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    ],
  );
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.animate,
    required this.onStart,
    required this.onSkip,
  });

  final bool animate;
  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      _EcoSays(text: OnboardingPage.intro, animate: animate),
      const SizedBox(height: 32),
      FilledButton(
        key: const Key('onboarding-start'),
        onPressed: onStart,
        child: const Text('Contarle a Eco'),
      ),
      const SizedBox(height: 8),
      TextButton(
        key: const Key('onboarding-skip'),
        onPressed: onSkip,
        child: const Text('Omitir por ahora'),
      ),
    ],
  );
}

class _StepView extends ConsumerStatefulWidget {
  const _StepView({
    super.key,
    required this.step,
    required this.animate,
    required this.added,
    required this.onAdded,
    required this.onNext,
  });

  final OnboardingStep step;
  final bool animate;
  final List<String> added;
  final ValueChanged<String> onAdded;
  final VoidCallback onNext;

  @override
  ConsumerState<_StepView> createState() => _StepViewState();
}

class _StepViewState extends ConsumerState<_StepView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  Frequency _frequency = Frequency.monthly;
  late LocalDate _firstDue = ref.read(todayProvider)();
  String? _accountId;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    final result = await ref
        .read(commitmentsServiceProvider)
        .create(
          kind: widget.step.kind,
          name: _name.text,
          amount: Money.clp(MoneyInput.parseClp(_amount.text)!),
          categoryId: widget.step.categoryId,
          schedule: Schedule(_firstDue, _frequency),
          accountId: _accountId,
        );
    if (!mounted) return;
    switch (result) {
      case CommitmentDone():
        widget.onAdded(
          '${_name.text.trim()} · ${MoneyFormat.format(Money.clp(MoneyInput.parseClp(_amount.text)!))}',
        );
        _name.clear();
        _amount.clear();
      case CommitmentRejected(:final violation):
        setState(() => _error = CommitmentLabels.violation(violation));
      case PaymentRejected() || CommitmentNotFound():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsStreamProvider).value ?? const [];
    final today = ref.watch(todayProvider)();
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _EcoSays(text: widget.step.question, animate: widget.animate),
          const SizedBox(height: 16),
          for (final item in widget.added)
            ListTile(
              dense: true,
              leading: const Icon(Icons.check),
              title: Text(item),
            ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          TextFormField(
            key: const Key('onboarding-name'),
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            textCapitalization: TextCapitalization.sentences,
            maxLength: CommitmentRules.maxNameLength,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Escribe un nombre.' : null,
          ),
          TextFormField(
            key: const Key('onboarding-amount'),
            controller: _amount,
            decoration: const InputDecoration(
              labelText: 'Monto estimado',
              prefixText: r'$ ',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [MoneyInputFormatter()],
            validator: (v) {
              final value = MoneyInput.parseClp(v ?? '');
              return value == null || value <= 0
                  ? MovementLabels.invalidAmount
                  : null;
            },
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<Frequency>(
            key: const Key('onboarding-frequency'),
            initialValue: _frequency,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Frecuencia'),
            items: [
              for (final f in Frequency.values)
                if (f != Frequency.custom)
                  DropdownMenuItem(
                    value: f,
                    child: Text(CommitmentLabels.frequency(f)),
                  ),
            ],
            onChanged: (f) => setState(() => _frequency = f!),
          ),
          const SizedBox(height: 8),
          DateField(
            key: const Key('onboarding-first-due'),
            label: 'Próximo vencimiento',
            value: _firstDue,
            today: today,
            allowFuture: true,
            onChanged: (d) => setState(() => _firstDue = d),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            key: const Key('onboarding-account'),
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Cuenta prevista (opcional)',
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('Sin cuenta')),
              for (final a in accounts)
                if (a.isActive)
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (id) => setState(() => _accountId = id),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            key: const Key('onboarding-add'),
            onPressed: _add,
            child: const Text('Agregar'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('onboarding-next'),
            onPressed: widget.onNext,
            child: Text(widget.added.isEmpty ? 'Omitir' : 'Siguiente'),
          ),
        ],
      ),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(commitmentsViewProvider);
    final animate = !MediaQuery.of(context).disableAnimations;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _EcoSays(text: OnboardingPage.summaryText, animate: animate),
        ),
        ...view.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (_, _) => [const Text('No se pudo cargar el resumen.')],
          data: (data) => [
            MonthEstimateCard(estimate: data.month),
            if (data.upcoming.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'Próximos vencimientos',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            for (final o in data.upcoming.take(10))
              ListTile(
                title: Text(o.commitment.name),
                subtitle: Text(DateText.short(o.dueDate)),
                trailing: Text(
                  MoneyFormat.format(o.commitment.estimatedAmount),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            key: const Key('onboarding-done'),
            onPressed: onDone,
            child: const Text('Listo'),
          ),
        ),
      ],
    );
  }
}
