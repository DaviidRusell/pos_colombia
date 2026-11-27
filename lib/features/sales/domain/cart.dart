import '../../customers/domain/customer.dart';
import '../../products/domain/product.dart';
import 'payment_method.dart';
import 'tax_calculator.dart';

class CartLine {
  const CartLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  /// Total de la línea con IVA incluido.
  int get total => product.price * quantity;
  int get tax => TaxCalculator.includedTax(total, product.taxPercent);
  int get base => total - tax;

  CartLine copyWith({int? quantity}) =>
      CartLine(product: product, quantity: quantity ?? this.quantity);
}

class Cart {
  const Cart({
    this.lines = const [],
    this.customer = Customer.finalConsumer,
    this.paymentMethod = PaymentMethod.cash,
  });

  final List<CartLine> lines;
  final Customer customer;
  final PaymentMethod paymentMethod;

  bool get isEmpty => lines.isEmpty;
  int get subtotal => lines.fold(0, (sum, l) => sum + l.base);
  int get taxTotal => lines.fold(0, (sum, l) => sum + l.tax);
  int get total => lines.fold(0, (sum, l) => sum + l.total);
  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  Cart copyWith({
    List<CartLine>? lines,
    Customer? customer,
    PaymentMethod? paymentMethod,
  }) => Cart(
    lines: lines ?? this.lines,
    customer: customer ?? this.customer,
    paymentMethod: paymentMethod ?? this.paymentMethod,
  );
}
