import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../customers/domain/customer.dart';
import '../../products/domain/product.dart';
import '../domain/cart.dart';
import '../domain/payment_method.dart';

/// Carrito de la venta en curso. Vive mientras la app esté abierta, aunque
/// el usuario cambie de pestaña.
class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() => const Cart();

  /// Suma una unidad. Lanza [InsufficientStockException] si no hay stock.
  void add(Product product) {
    final lines = [...state.lines];
    final index = lines.indexWhere((l) => l.product.id == product.id);
    final current = index == -1 ? 0 : lines[index].quantity;
    if (current + 1 > product.stock) {
      throw InsufficientStockException(
        product.stock,
        productName: product.name,
      );
    }
    if (index == -1) {
      lines.add(CartLine(product: product, quantity: 1));
    } else {
      lines[index] = lines[index].copyWith(quantity: current + 1);
    }
    state = state.copyWith(lines: lines);
  }

  void decrease(int productId) {
    final lines = [...state.lines];
    final index = lines.indexWhere((l) => l.product.id == productId);
    if (index == -1) return;
    if (lines[index].quantity <= 1) {
      lines.removeAt(index);
    } else {
      lines[index] = lines[index].copyWith(quantity: lines[index].quantity - 1);
    }
    state = state.copyWith(lines: lines);
  }

  void remove(int productId) {
    state = state.copyWith(
      lines: state.lines.where((l) => l.product.id != productId).toList(),
    );
  }

  void setCustomer(Customer customer) =>
      state = state.copyWith(customer: customer);

  void setPaymentMethod(PaymentMethod method) =>
      state = state.copyWith(paymentMethod: method);

  void clear() => state = const Cart();
}
