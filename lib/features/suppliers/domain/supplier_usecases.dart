import '../../../core/errors/app_exception.dart';
import 'supplier.dart';
import 'supplier_repository.dart';

class SaveSupplier {
  const SaveSupplier(this._repository);
  final SupplierRepository _repository;

  Future<int> call(Supplier s) {
    if (s.name.trim().isEmpty) {
      throw const ValidationException('El nombre es obligatorio');
    }
    final email = s.email.trim();
    if (email.isNotEmpty && !email.contains('@')) {
      throw const ValidationException('El correo no es válido');
    }
    return _repository.save(s);
  }
}

class ArchiveSupplier {
  const ArchiveSupplier(this._repository);
  final SupplierRepository _repository;

  Future<void> call(int id) => _repository.archive(id);
}