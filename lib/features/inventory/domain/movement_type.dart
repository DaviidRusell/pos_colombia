/// Tipos de movimiento manual de inventario.
/// Las ventas y el conteo se agregan en pasos posteriores.
enum MovementType {
  entry('Entrada de mercancía', increasesStock: true, requiresReason: false),
  writeOff(
    'Baja (daño, vencido, pérdida)',
    increasesStock: false,
    requiresReason: true,
  ),
  supplierReturn(
    'Devolución a proveedor',
    increasesStock: false,
    requiresReason: true,
  ),
  customerReturn(
    'Devolución de cliente',
    increasesStock: true,
    requiresReason: true,
  );

  const MovementType(
    this.label, {
    required this.increasesStock,
    required this.requiresReason,
  });

  final String label;
  final bool increasesStock;
  final bool requiresReason;

  /// Solo estos tipos se vinculan con un proveedor.
  bool get usesSupplier => this == entry || this == supplierReturn;
}
