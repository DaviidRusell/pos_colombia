import 'scale_models.dart';

/// Contrato con una báscula. La implementación Bluetooth real se agrega
/// después, sin tocar el resto de la app.
abstract interface class ScaleGateway {
  String get name;
  ScaleSnapshot get current;
  Stream<ScaleSnapshot> get changes;
  Future<void> connect();
  Future<void> disconnect();
}