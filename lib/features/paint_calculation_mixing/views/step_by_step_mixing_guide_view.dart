import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../controllers/paint_calculation_mixing_controller.dart';
import '../services/paint_calculation_mixing_service.dart';

class StepByStepMixingGuideView extends StatelessWidget {
  const StepByStepMixingGuideView({super.key});

  String _n(double v) => PaintCalculationMixingService.format(v);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<PaintCalculationMixingController>();

    if (!c.canStartGuide) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mixing Guide')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('No active mixing session. Choose a formula and calculate a batch first.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => context.go('/home'), child: const Text('Back to dashboard')),
            ]),
          ),
        ),
      );
    }

    final step = c.currentStep;
    return Scaffold(
      appBar: AppBar(title: const Text('Mixing Guide')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        LinearProgressIndicator(value: c.confirmed / c.steps.length),
        const SizedBox(height: 8),
        Text('${c.confirmed} of ${c.steps.length} steps confirmed'),
        const SizedBox(height: 16),
        if (step != null)
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Step ${c.confirmed + 1}: add ${step.name}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Add ${_n(step.amount)} ${step.unit}',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('Scale should now read ${_n(step.cumulative)} ${step.unit}',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                const Text('Tare the scale with your empty container before step 1.',
                    style: TextStyle(fontSize: 12)),
              ]),
            ),
          )
        else
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('All steps confirmed. Review and save your session.'),
            ),
          ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton(
              onPressed: step == null ? null : c.confirmStep,
              child: const Text('Mark step complete'),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: c.confirmed == 0 ? null : c.undoStep,
            child: const Text('Undo last step'),
          ),
        ]),
        if (c.allConfirmed) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('Review and save'),
            onPressed: () => context.push('/mixing-review'),
          ),
        ],
        const Divider(height: 32),
        for (var i = 0; i < c.steps.length; i++)
          ListTile(
            dense: true,
            leading: Icon(i < c.confirmed ? Icons.check_circle : Icons.radio_button_unchecked,
                color: i < c.confirmed ? Colors.green : null),
            title: Text(c.steps[i].name),
            subtitle: Text('Target ${_n(c.steps[i].cumulative)} ${c.steps[i].unit}'),
            trailing: Text('${_n(c.steps[i].amount)} ${c.steps[i].unit}'),
          ),
      ]),
    );
  }
}