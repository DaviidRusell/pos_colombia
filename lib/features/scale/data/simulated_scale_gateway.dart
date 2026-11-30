import 'dart:async';

import '../domain/scale_gateway.dart';
import '../domain/scale_models.dart';

/// Báscula de mentira para probar la app sin hardware. Solo en debug.
class SimulatedScaleGateway implements ScaleGateway {
  final _controller = StreamController<ScaleSnapshot>.broadcast();
  ScaleSnapshot _current = const ScaleSnapshot();
  Timer? _timer;
  int _tick = 0;

  @override
  String get name => 'Báscula simulada';

  @override
  ScaleSnapshot get current => _current;

  @override
  Stream<ScaleSnapshot> get changes => _controller.stream;

  @override
  Future<void> connect() async {
    _tick = 0;
    _emit(const ScaleSnapshot(connection: ScaleConnection.connected));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) => _step());
  }

  @override
  Future<void> disconnect() async {
    _timer?.cancel();
    _timer = null;
    _emit(const ScaleSnapshot());
  }

  void _step() {
    final phase = _tick++ % 20;
    final ScaleReading reading;
    if (phase < 4) {
      reading = const ScaleReading(grams: 0, stable: true);
    } else if (phase < 9) {
      reading = ScaleReading(grams: 300 * (phase - 3), stable: false);
    } else if (phase < 16) {
      reading = const ScaleReading(grams: 1250, stable: true);
    } else {
      reading = ScaleReading(grams: 1250 - 300 * (phase - 15), stable: false);
    }
    _emit(
      ScaleSnapshot(connection: ScaleConnection.connected, reading: reading),
    );
  }

  void _emit(ScaleSnapshot snapshot) {
    _current = snapshot;
    if (!_controller.isClosed) _controller.add(snapshot);
  }
}
