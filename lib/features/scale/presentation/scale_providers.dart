import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/no_scale_gateway.dart';
import '../data/simulated_scale_gateway.dart';
import '../domain/scale_gateway.dart';
import '../domain/scale_models.dart';

/// Activa la báscula simulada (solo disponible en debug).
class SimulatedScaleNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final simulatedScaleEnabledProvider =
    NotifierProvider<SimulatedScaleNotifier, bool>(SimulatedScaleNotifier.new);

/// Aquí se enchufará el gateway Bluetooth real.
final scaleGatewayProvider = Provider<ScaleGateway>((ref) {
  final simulated = kDebugMode && ref.watch(simulatedScaleEnabledProvider);
  final ScaleGateway gateway = simulated
      ? SimulatedScaleGateway()
      : NoScaleGateway();
  ref.onDispose(gateway.disconnect);
  return gateway;
});

final scaleSnapshotProvider = StreamProvider<ScaleSnapshot>((ref) async* {
  final gateway = ref.watch(scaleGatewayProvider);
  yield gateway.current;
  yield* gateway.changes;
});
