import '../../../core/errors/app_exception.dart';
import '../domain/scale_gateway.dart';
import '../domain/scale_models.dart';

/// Sin báscula: el peso se escribe a mano.
class NoScaleGateway implements ScaleGateway {
  @override
  String get name => 'Báscula Bluetooth (sin configurar)';

  @override
  ScaleSnapshot get current => const ScaleSnapshot();

  @override
  Stream<ScaleSnapshot> get changes => const Stream.empty();

  @override
  Future<void> connect() async {
    throw const AppException(
      'La conexión Bluetooth de la báscula aún no está configurada. '
      'Por ahora escribe el peso a mano.',
    );
  }

  @override
  Future<void> disconnect() async {}
}
