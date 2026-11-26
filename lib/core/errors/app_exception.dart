/// Error de negocio con mensaje apto para mostrar al usuario.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class DuplicateBarcodeException extends AppException {
  const DuplicateBarcodeException()
    : super('Ya existe un producto con ese código de barras');
}

class InsufficientStockException extends AppException {
  InsufficientStockException(int available)
    : super('Stock insuficiente. Disponible: $available');
}
