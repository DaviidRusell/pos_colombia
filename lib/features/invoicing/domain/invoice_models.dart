import '../../customers/domain/customer.dart';
import '../../sales/domain/payment_method.dart';
import '../../settings/domain/issuer_profile.dart';
import '../../../core/units/units.dart';
import '../../../core/utils/money.dart';

class InvoiceLine {
  const InvoiceLine({
    required this.name,
    required this.barcode,
    required this.quantity,
    required this.unitPrice,
    required this.taxPercent,
    required this.taxAmount,
    required this.lineTotal,
    this.unit = UnitType.unit,
  });

  final String name;
  final String barcode;

  /// En la unidad mínima de [unit] (1250 = 1,25 kg).
  final int quantity;
  final int unitPrice;
  final int taxPercent;
  final int taxAmount;
  final int lineTotal;
  final UnitType unit;

  String get quantityLabel => formatQuantityWithUnit(quantity, unit);
  String get priceLabel => unit.isWeight
      ? '${formatCop(unitPrice)}/${unit.symbol}'
      : formatCop(unitPrice);

  Map<String, Object?> toJson() => {
    'name': name,
    'barcode': barcode,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'taxPercent': taxPercent,
    'taxAmount': taxAmount,
    'lineTotal': lineTotal,
    'unit': unit.name,
  };

  factory InvoiceLine.fromJson(Map<String, dynamic> json) => InvoiceLine(
    name: json['name'] as String,
    barcode: json['barcode'] as String,
    quantity: json['quantity'] as int,
    unitPrice: json['unitPrice'] as int,
    taxPercent: json['taxPercent'] as int,
    taxAmount: json['taxAmount'] as int,
    lineTotal: json['lineTotal'] as int,
    unit: UnitType.values.asNameMap()[json['unit']] ?? UnitType.unit,
  );
}

/// Todo lo que se factura, como foto fija al momento de emitir.
class InvoiceRequest {
  const InvoiceRequest({
    required this.saleId,
    required this.issuedAt,
    required this.issuer,
    required this.customer,
    required this.paymentMethod,
    required this.lines,
    required this.subtotal,
    required this.taxTotal,
    required this.total,
  });

  final int saleId;
  final DateTime issuedAt;
  final IssuerProfile issuer;
  final Customer customer;
  final PaymentMethod paymentMethod;
  final List<InvoiceLine> lines;
  final int subtotal;
  final int taxTotal;
  final int total;

  Map<String, Object?> toJson() => {
    'saleId': saleId,
    'issuedAt': issuedAt.toIso8601String(),
    'issuer': issuer.toJson(),
    'customer': {
      'name': customer.name,
      'documentType': customer.documentType.name,
      'document': customer.document,
      'email': customer.email,
      'phone': customer.phone,
      'address': customer.address,
    },
    'paymentMethod': paymentMethod.name,
    'lines': lines.map((l) => l.toJson()).toList(),
    'subtotal': subtotal,
    'taxTotal': taxTotal,
    'total': total,
  };

  factory InvoiceRequest.fromJson(Map<String, dynamic> json) {
    final c = json['customer'] as Map<String, dynamic>;
    return InvoiceRequest(
      saleId: json['saleId'] as int,
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      issuer: IssuerProfile.fromJson(json['issuer'] as Map<String, dynamic>),
      customer: Customer(
        name: c['name'] as String,
        documentType: DocumentType.values.byName(c['documentType'] as String),
        document: c['document'] as String,
        email: c['email'] as String,
        phone: c['phone'] as String,
        address: c['address'] as String,
      ),
      paymentMethod: PaymentMethod.values.byName(
        json['paymentMethod'] as String,
      ),
      lines: (json['lines'] as List<dynamic>)
          .map((l) => InvoiceLine.fromJson(l as Map<String, dynamic>))
          .toList(),
      subtotal: json['subtotal'] as int,
      taxTotal: json['taxTotal'] as int,
      total: json['total'] as int,
    );
  }
}

/// Lo que devuelve el proveedor tras emitir.
class InvoiceResult {
  const InvoiceResult({
    required this.number,
    required this.cufe,
    required this.qrData,
    this.pdfUrl,
    this.emailSentTo,
    this.isSimulated = false,
  });

  final String number;
  final String cufe;
  final String qrData;
  final String? pdfUrl;
  final String? emailSentTo;
  final bool isSimulated;
}

class InvoiceDocument {
  const InvoiceDocument({required this.request, required this.result});
  final InvoiceRequest request;
  final InvoiceResult result;
}
