import '../../../core/errors/app_exception.dart';
import 'product.dart';
import 'product_repository.dart';

class SaveProduct {
  const SaveProduct(this._repository);
  final ProductRepository _repository;

  Future<int> call(Product p) {
    if (p.barcode.trim().isEmpty) {
      throw const ValidationException('El código es obligatorio');
    }
    if (p.name.trim().isEmpty) {
      throw const ValidationException('El nombre es obligatorio');
    }
    if (p.price < 0 || p.cost < 0) {
      throw const ValidationException('Los valores no pueden ser negativos');
    }
    if (p.taxPercent < 0 || p.taxPercent > 100) {
      throw const ValidationException('El IVA debe estar entre 0 y 100');
    }
    return _repository.save(p);
  }
}

class ArchiveProduct {
  const ArchiveProduct(this._repository);
  final ProductRepository _repository;

  Future<void> call(int id) => _repository.archive(id);
}
