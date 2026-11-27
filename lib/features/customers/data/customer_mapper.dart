import '../../../core/database/app_database.dart';
import '../domain/customer.dart';

extension CustomerRowMapper on CustomerRow {
  Customer toEntity() => Customer(
    id: id,
    name: name,
    document: document,
    documentType: DocumentType.values.byName(documentType),
    email: email,
    phone: phone,
    address: address,
  );
}
