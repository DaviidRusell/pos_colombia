import '../../../core/errors/app_exception.dart';
import 'inventory_repository.dart';
import 'stock_movement.dart';

class RegisterMovement {
  const RegisterMovement(this._repository);
  final InventoryRepository _repository;

  Future<void> call(StockMovement m) {
    if (m.quantity <= 0) {
      throw const ValidationException('La cantidad debe ser mayor a cero');
    }
    if (m.type.requiresReason && m.reason.trim().isEmpty) {
      throw const ValidationException('El motivo es obligatorio');
    }
    if (m.unitCost != null && m.unitCost! < 0) {
      throw const ValidationException('El costo no puede ser negativo');
    }
    return _repository.register(m);
  }
}
