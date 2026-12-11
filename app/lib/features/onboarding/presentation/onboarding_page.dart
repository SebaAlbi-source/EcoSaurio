import 'package:finance_core/finance_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/companions/character_pose.dart';
import '../../../core/companions/companion_header.dart';
import '../../../core/formatting/date_format.dart';
import '../../../core/formatting/money_format.dart';
import '../../../core/formatting/money_input.dart';
import '../../../core/widgets/forms/form_reveal.dart';
import '../../../core/widgets/forms/sticky_save_bar.dart';
import '../../../core/widgets/sprite_animation.dart';
import '../../categories/application/categories_providers.dart';
import '../../commitments/application/commitments_providers.dart';
import '../../commitments/presentation/commitment_labels.dart';
import '../../commitments/presentation/commitments_page.dart';
import '../application/onboarding_providers.dart';
import 'onboarding_labels.dart';

/// Onboarding financiero con Eco y Saurio (US-12, US-13; Sprint 9: US-33,
/// US-34). Tres pasos: ingreso mensual (obligatorio, acepta 0), gastos
/// habituales (opcional) y resumen. Nada cambia saldos.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key, this.fromWelcome = false});

  /// Llega desde la bienvenida (muestra la invitación inicial).
  final bool fromWelcome;

  static const intro =
      '¡Vamos paso a paso! No necesitas saber de finanzas para empezar. Son '
      'tres pasos cortos.';
  static const incomeQuestion =
      '¿Cuánto te llega al mes, dinoamigo? Anota lo líquido, lo que llega a '
      'tu cuenta. Si hoy no tienes ingresos, pon 0.';
  static const expensesQuestion =
      '¿Qué pagas todos los meses? Marca lo que aplique y anota cuánto. '
      'También puedes omitirlo.';
  static const summaryText =
      '¡Listo! Esto es lo que anotamos. Son estimaciones: tus saldos solo '
      'cambian cuando confirmas un pago.';
  static const summarySaurio = '¡Con esto ya puedo empezar mi dinoanálisis!';

  /// Pasos con número: ingreso, gastos, resumen.
  static const stepCount = 3;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  /// -1 = invitación inicial; 0 ingreso; 1 gastos; 2 resumen.
  late int _index = widget.fromWelcome ? -1 : 0;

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
    final (String title, Widget body) = switch (_index) {
      < 0 => (
        'Con Eco',
        _Intro(
          animate: animate,
          onStart: () => setState(() => _index = 0),
          onSkip: _finish,
        ),
      ),
      0 => (
        'Ingreso mensual (1 de ${OnboardingPage.stepCount})',
        _IncomeStep(animate: animate, onNext: () => setState(() => _index = 1)),
      ),
      1 => (
        'Gastos habituales (2 de ${OnboardingPage.stepCount})',
        _ExpensesStep(
          animate: animate,
          onNext: () => setState(() => _index = 2),
        ),
      ),
      _ => (
        'Resumen (3 de ${OnboardingPage.stepCount})',
        _Summary(onDone: _finish),
      ),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: !widget.fromWelcome,
      ),
      body: SafeArea(child: body),
    );
  }
}

class _EcoSays extends StatelessWidget {
  const _EcoSays({
    required this.text,
    required this.animate,
    this.pose = CharacterPose.ecoNotebook,
  });

  final String text;
  final bool animate;
  final CharacterPose pose;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      SpriteAnimation.pose(pose, height: 72, animate: animate),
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
      _EcoSays(
        text: OnboardingPage.intro,
        animate: animate,
        pose: CharacterPose.ecoWave,
      ),
      const SizedBox(height: 32),
      FilledButton(
        key: const Key('onboarding-start'),
        onPressed: onStart,
        child: const Text('Empezar'),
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

/// Día del mes, de 1 a 31.
String? _dayError(String? v) {
  final n = int.tryParse((v ?? '').trim());
  return n == null || n < 1 || n > 31 ? 'Un día de 1 a 31.' : null;
}

class _DayField extends StatelessWidget {
  const _DayField({
    required this.fieldKey,
    required this.controller,
    this.label = 'Día',
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => TextFormField(
    key: fieldKey,
    controller: controller,
    decoration: InputDecoration(labelText: label),
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(2),
    ],
    validator: _dayError,
  );
}

class _Part {
  _Part({String name = '', String amount = ''})
    : name = TextEditingController(text: name),
      amount = TextEditingController(text: amount);

  final TextEditingController name;
  final TextEditingController amount;

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

/// Paso 1: ingreso mensual (RN-002b, D1, D2).
class _IncomeStep extends ConsumerStatefulWidget {
  const _IncomeStep({required this.animate, required this.onNext});

  final bool animate;
  final VoidCallback onNext;

  @override
  ConsumerState<_IncomeStep> createState() => _IncomeStepState();
}

class _IncomeStepState extends ConsumerState<_IncomeStep> {
  final _formKey = GlobalKey<FormState>();
  final _total = TextEditingController();
  final _day = TextEditingController(
    text: '${MonthlyIncomePlan.defaultPayDay}',
  );
  final _parts = <_Part>[];
  bool _saving = false;
  String? _error;

  bool get _breakdown => _parts.isNotEmpty;

  @override
  void dispose() {
    _total.dispose();
    _day.dispose();
    for (final p in _parts) {
      p.dispose();
    }
    super.dispose();
  }

  MonthlyIncomePlan _plan() {
    final day = int.tryParse(_day.text.trim()) ?? 0;
    if (!_breakdown) {
      return MonthlyIncomePlan.total(
        Money.clp(MoneyInput.parseClp(_total.text) ?? 0),
        payDay: day,
      );
    }
    return MonthlyIncomePlan.breakdown([
      for (final p in _parts)
        IncomePart(
          p.name.text,
          Money.clp(MoneyInput.parseClp(p.amount.text) ?? 0),
        ),
    ], payDay: day);
  }

  void _startBreakdown() => setState(() {
    _parts
      ..add(_Part(name: 'Sueldo', amount: _total.text))
      ..add(_Part());
  });

  void _stopBreakdown() => setState(() {
    _total.text = MoneyInputFormatter.format(_plan().total.minorUnits);
    for (final p in _parts) {
      p.dispose();
    }
    _parts.clear();
  });

  Future<void> _next() async {
    setState(() => _error = null);
    if (!validateAndReveal(_formKey.currentState!)) return;
    setState(() => _saving = true);
    final violation = await ref
        .read(onboardingServiceProvider)
        .saveIncome(_plan());
    if (!mounted) return;
    setState(() => _saving = false);
    if (violation == null) {
      widget.onNext();
    } else {
      setState(() => _error = OnboardingLabels.violation(violation));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _EcoSays(
                    text: OnboardingPage.incomeQuestion,
                    animate: widget.animate,
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        key: const Key('form-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (!_breakdown) ...[
                    TextFormField(
                      key: const Key('income-total'),
                      controller: _total,
                      decoration: const InputDecoration(
                        labelText: 'Ingreso del mes',
                        prefixText: r'$ ',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [MoneyInputFormatter()],
                      validator: (v) => MoneyInput.parseClp(v ?? '') == null
                          ? 'Escribe un monto; puede ser 0.'
                          : null,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('income-breakdown'),
                        icon: const Icon(Icons.call_split),
                        label: const Text('Desglosar por partes'),
                        onPressed: _startBreakdown,
                      ),
                    ),
                  ] else ...[
                    for (final (i, part) in _parts.indexed)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              key: Key('income-part-name-$i'),
                              controller: part.name,
                              decoration: const InputDecoration(
                                labelText: 'De dónde',
                              ),
                              textCapitalization: TextCapitalization.sentences,
                              maxLength: CommitmentRules.maxNameLength,
                              validator: (v) => (v ?? '').trim().isEmpty
                                  ? 'Escribe un nombre.'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              key: Key('income-part-amount-$i'),
                              controller: part.amount,
                              decoration: const InputDecoration(
                                labelText: 'Monto',
                                prefixText: r'$ ',
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [MoneyInputFormatter()],
                              onChanged: (_) => setState(() {}),
                              validator: (v) {
                                final value = MoneyInput.parseClp(v ?? '');
                                return value == null || value <= 0
                                    ? 'Mayor que 0.'
                                    : null;
                              },
                            ),
                          ),
                          if (_parts.length > 1)
                            IconButton(
                              key: Key('income-part-remove-$i'),
                              tooltip: 'Quitar',
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  setState(() => _parts.removeAt(i).dispose()),
                            ),
                        ],
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        key: const Key('income-add-part'),
                        icon: const Icon(Icons.add),
                        label: const Text('Agregar otra parte'),
                        onPressed: () => setState(() => _parts.add(_Part())),
                      ),
                    ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Total del mes',
                                style: textTheme.titleSmall,
                              ),
                            ),
                            Text(
                              MoneyFormat.format(_plan().total),
                              key: const Key('income-total-sum'),
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        key: const Key('income-no-breakdown'),
                        onPressed: _stopBreakdown,
                        child: const Text('Sin desglose'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _DayField(
                    fieldKey: const Key('income-day'),
                    controller: _day,
                    label: 'Día del mes en que llega',
                  ),
                ],
              ),
            ),
          ),
          StickySaveBar(
            buttonKey: const Key('onboarding-next'),
            label: 'Siguiente',
            onPressed: _saving ? null : _next,
          ),
        ],
      ),
    );
  }
}

class _Expense {
  final amount = TextEditingController();
  final day = TextEditingController(text: '5');

  void dispose() {
    amount.dispose();
    day.dispose();
  }
}

/// Paso 2: gastos habituales en una sola pantalla (D3).
class _ExpensesStep extends ConsumerStatefulWidget {
  const _ExpensesStep({required this.animate, required this.onNext});

  final bool animate;
  final VoidCallback onNext;

  @override
  ConsumerState<_ExpensesStep> createState() => _ExpensesStepState();
}

class _ExpensesStepState extends ConsumerState<_ExpensesStep> {
  final _formKey = GlobalKey<FormState>();

  /// Categorías marcadas, en el orden en que se marcaron.
  final _selected = <String, _Expense>{};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final e in _selected.values) {
      e.dispose();
    }
    super.dispose();
  }

  Future<void> _next(Map<String, String> names) async {
    setState(() => _error = null);
    if (!validateAndReveal(_formKey.currentState!)) return;
    setState(() => _saving = true);
    final violation = await ref.read(onboardingServiceProvider).saveExpenses([
      for (final MapEntry(key: id, value: e) in _selected.entries)
        UsualExpense(
          categoryId: id,
          name: names[id] ?? '',
          amount: Money.clp(MoneyInput.parseClp(e.amount.text)!),
          day: int.parse(e.day.text.trim()),
        ),
    ]);
    if (!mounted) return;
    setState(() => _saving = false);
    if (violation == null) {
      widget.onNext();
    } else {
      setState(() => _error = OnboardingLabels.violation(violation));
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      for (final Category c
          in ref.watch(categoriesStreamProvider).value ?? const <Category>[])
        if (c.kind == CategoryKind.expense && !c.archived) c,
    ];
    final names = {for (final c in categories) c.id: c.name};
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _EcoSays(
                    text: OnboardingPage.expensesQuestion,
                    animate: widget.animate,
                    pose: CharacterPose.ecoPoint,
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Text(
                      _error!,
                      key: const Key('form-error'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final c in categories)
                        FilterChip(
                          key: Key('usual-${c.id}'),
                          label: Text(c.name),
                          selected: _selected.containsKey(c.id),
                          onSelected: (on) => setState(() {
                            if (on) {
                              _selected[c.id] = _Expense();
                            } else {
                              _selected.remove(c.id)?.dispose();
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final MapEntry(key: id, value: e) in _selected.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(names[id] ?? ''),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: TextFormField(
                              key: Key('usual-amount-$id'),
                              controller: e.amount,
                              decoration: const InputDecoration(
                                labelText: 'Monto',
                                prefixText: r'$ ',
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [MoneyInputFormatter()],
                              validator: (v) {
                                final value = MoneyInput.parseClp(v ?? '');
                                return value == null || value <= 0
                                    ? 'Mayor que 0.'
                                    : null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 64,
                            child: _DayField(
                              fieldKey: Key('usual-day-$id'),
                              controller: e.day,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          StickySaveBar(
            buttonKey: const Key('onboarding-next'),
            label: _selected.isEmpty ? 'Omitir' : 'Siguiente',
            onPressed: _saving ? null : () => _next(names),
          ),
        ],
      ),
    );
  }
}

/// Paso 3: resumen con Eco y Saurio juntos (CA9.5).
class _Summary extends ConsumerWidget {
  const _Summary({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(commitmentsViewProvider);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: CompanionScene(
                    key: Key('onboarding-scene'),
                    ecoPose: CharacterPose.ecoHappy,
                    saurioPose: CharacterPose.saurioSparkle,
                    ecoText: OnboardingPage.summaryText,
                    saurioText: OnboardingPage.summarySaurio,
                    height: 96,
                  ),
                ),
                const SizedBox(height: 8),
                ...view.when(
                  loading: () => [
                    const Center(child: CircularProgressIndicator()),
                  ],
                  error: (_, _) => [
                    const Text('No se pudo cargar el resumen.'),
                  ],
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
                        subtitle: Text(
                          '${CommitmentLabels.frequency(o.commitment.schedule.frequency)}'
                          ' · ${DateText.short(o.dueDate)}',
                        ),
                        trailing: Text(
                          MoneyFormat.format(o.commitment.estimatedAmount),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        StickySaveBar(
          buttonKey: const Key('onboarding-done'),
          onPressed: onDone,
          label: 'Listo',
        ),
      ],
    );
  }
}
