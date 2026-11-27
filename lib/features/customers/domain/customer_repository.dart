import 'customer.dart';

abstract interface class CustomerRepository {
  Stream<List<Customer>> watchAll({String query = ''});
  Future<int> save(Customer customer);
  Future<void> archive(int id);
}
