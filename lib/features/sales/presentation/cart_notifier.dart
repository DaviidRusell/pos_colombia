import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/units/units.dart';
import '../../customers/domain/customer.dart';
import '../../products/domain/product.dart';
import '../domain/cart.dart';
import '../domain/payment_method.dart';

/// Carrito de la venta en curso. Vive mientras la app esté abierta.
class CartNotifier extends Notifier<Cart> {
  @override
  Cart build() => const Cart();

  /// Suma una unidad (productos por unidad).
  void add(Product product) => addQuantity(product, 1);

  /// Suma [quantity] a la línea del producto. Lanza [InsufficientStockException]
  /// si supera el stock.
  void addQuantity(Product product, int quantity) {
    if (quantity <= 0) return;
    final lines = [...state.lines];
    final index = lines.indexWhere((l) => l.product.id == product.id);
    final current = index == -1 ? 0 : lines[index].quantity;
    _checkStock(product, current + quantity);
    if (index == -1) {
      lines.add(CartLine(product: product, quantity: quantity));
    } else {
      lines[index] = lines[index].copyWith(quantity: current + quantity);
    }
    state = state.copyWith(lines: lines);
  }

  /// Fija la cantidad de la línea (por ejemplo, al corregir un peso).
  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      remove(product.id!);
      return;
    }
    _checkStock(product, quantity);
    final lines = [...state.lines];
    final index = lines.indexWhere((l) => l.product.id == product.id);
    if (index == -1) {
      lines.add(CartLine(product: product, quantity: quantity));
    } else {
      lines[index] = lines[index].copyWith(quantity: quantity);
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

  void _checkStock(Product product, int wanted) {
    if (wanted > product.stock) {
      throw InsufficientStockException(
        product.stock,
        productName: product.name,
        availableText: formatQuantityWithUnit(product.stock, product.unit),
      );
    }
  }
}
