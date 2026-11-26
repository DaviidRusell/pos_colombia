import 'supplier.dart';

abstract interface class SupplierRepository {
  Stream<List<Supplier>> watchAll();
  Future<int> save(Supplier supplier);
  Future<void> archive(int id);
}
