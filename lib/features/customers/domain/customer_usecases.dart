import '../../../core/errors/app_exception.dart';
import 'customer.dart';
import 'customer_repository.dart';

class SaveCustomer {
  const SaveCustomer(this._repository);
  final CustomerRepository _repository;

  Future<int> call(Customer c) {
    if (c.name.trim().isEmpty) {
      throw const ValidationException('El nombre es obligatorio');
    }
    final document = c.document.trim();
    if (document.isEmpty) {
      throw const ValidationException('El documento es obligatorio');
    }
    if (document == Customer.finalConsumerDocument) {
      throw const ValidationException(
        'Ese documento está reservado para consumidor final',
      );
    }
    final email = c.email.trim();
    if (email.isNotEmpty && !email.contains('@')) {
      throw const ValidationException('El correo no es válido');
    }
    return _repository.save(c);
  }
}

class ArchiveCustomer {
  const ArchiveCustomer(this._repository);
  final CustomerRepository _repository;

  Future<void> call(int id) => _repository.archive(id);
}