/// Datos de quien factura (el dueño del negocio).
class IssuerProfile {
  const IssuerProfile({
    this.name = '',
    this.nit = '',
    this.address = '',
    this.phone = '',
    this.email = '',
  });

  final String name;
  final String nit;
  final String address;
  final String phone;
  final String email;

  bool get isComplete => name.trim().isNotEmpty && nit.trim().isNotEmpty;

  Map<String, Object?> toJson() => {
    'name': name,
    'nit': nit,
    'address': address,
    'phone': phone,
    'email': email,
  };

  factory IssuerProfile.fromJson(Map<String, dynamic> json) => IssuerProfile(
    name: json['name'] as String? ?? '',
    nit: json['nit'] as String? ?? '',
    address: json['address'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    email: json['email'] as String? ?? '',
  );
}
