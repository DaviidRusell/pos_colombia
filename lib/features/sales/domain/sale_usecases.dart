import '../../../core/errors/app_exception.dart';
import 'cart.dart';
import 'sale_repository.dart';

class CompleteSale {
  const CompleteSale(this._repository);
  final SaleRepository _repository;

  Future<int> call(Cart cart) {
    if (cart.isEmpty) {
      throw const ValidationException('El carrito está vacío');
    }
    return _repository.create(cart);
  }
}
