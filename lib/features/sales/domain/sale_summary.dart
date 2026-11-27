import 'payment_method.dart';

class SaleSummary {
  const SaleSummary({
    required this.id,
    required this.createdAt,
    required this.customerName,
    required this.total,
    required this.paymentMethod,
    required this.invoiceStatus,
  });

  final int id;
  final DateTime createdAt;
  final String customerName;
  final int total;
  final PaymentMethod paymentMethod;
  final String invoiceStatus;
}
