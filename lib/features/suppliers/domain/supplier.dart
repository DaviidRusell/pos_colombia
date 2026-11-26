class Supplier {
  const Supplier({
    this.id,
    required this.name,
    this.document = '',
    this.phone = '',
    this.email = '',
  });

  final int? id;
  final String name;
  final String document;
  final String phone;
  final String email;
}
