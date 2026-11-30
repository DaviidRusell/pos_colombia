import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/scale_models.dart';
import 'scale_providers.dart';

class ScalePage extends ConsumerWidget {
  const ScalePage({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gateway = ref.watch(scaleGatewayProvider);
    final snapshot =
        ref.watch(scaleSnapshotProvider).value ?? const ScaleSnapshot();
    final connected = snapshot.isConnected;
    final reading = snapshot.reading;

    return Scaffold(
      appBar: AppBar(title: const Text('Báscula')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.scale),
            title: Text(gateway.name),
            subtitle: Text(connected ? 'Conectada' : 'No conectada'),
          ),
          if (reading != null)
            Text(
              'Lectura: ${(reading.grams / 1000).toStringAsFixed(3)} kg'
              '${reading.stable ? '' : ' (estabilizando)'}',
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () =>
                _run(context, connected ? gateway.disconnect : gateway.connect),
            child: Text(connected ? 'Desconectar' : 'Conectar'),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Sin báscula conectada, el peso se escribe a mano al vender, '
                'contar o dar entrada a productos a granel.',
              ),
            ),
          ),
          if (kDebugMode)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Báscula simulada (solo pruebas)'),
              value: ref.watch(simulatedScaleEnabledProvider),
              onChanged: (v) =>
                  ref.read(simulatedScaleEnabledProvider.notifier).set(v),
            ),
        ],
      ),
    );
  }
}
