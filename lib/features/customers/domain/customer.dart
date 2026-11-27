/// Tipos de documento. [dianCode] es el código de la DIAN; verifícalo
/// contra la tabla de tu proveedor antes de facturar.
enum DocumentType {
  cc('13', 'Cédula de ciudadanía'),
  nit('31', 'NIT'),
  ce('22', 'Cédula de extranjería'),
  passport('41', 'Pasaporte'),
  foreignId('42', 'Documento de identificación extranjero');

  const DocumentType(this.dianCode, this.label);
  final String dianCode;
  final String label;
}

class Customer {
  const Customer({
    this.id,
    required this.name,
    required this.document,
    this.documentType = DocumentType.cc,
    this.email = '',
    this.phone = '',
    this.address = '',
  });

  static const finalConsumerDocument = '222222222222';

  /// Cliente por defecto cuando no se registra a nadie.
  static const finalConsumer = Customer(
    name: 'Consumidor final',
    document: finalConsumerDocument,
  );

  final int? id;
  final String name;
  final String document;
  final DocumentType documentType;
  final String email;
  final String phone;
  final String address;

  bool get isFinalConsumer => document == finalConsumerDocument;
}
