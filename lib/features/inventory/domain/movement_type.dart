/// Tipos de movimiento de inventario.
/// [manual] indica si el usuario lo elige desde el menú de movimientos.
/// Las ventas se agregan en pasos posteriores.
enum MovementType {
  entry(
    'Entrada de mercancía',
    increasesStock: true,
    requiresReason: false,
    manual: true,
  ),
  writeOff(
    'Baja (daño, vencido, pérdida)',
    increasesStock: false,
    requiresReason: true,
    manual: true,
  ),
  supplierReturn(
    'Devolución a proveedor',
    increasesStock: false,
    requiresReason: true,
    manual: true,
  ),
  customerReturn(
    'Devolución de cliente',
    increasesStock: true,
    requiresReason: true,
    manual: true,
  ),
  sale('Venta', increasesStock: false, requiresReason: false, manual: false),
  count(
    'Conteo con cámara',
    increasesStock: true,
    requiresReason: false,
    manual: false,
  );

  const MovementType(
    this.label, {
    required this.increasesStock,
    required this.requiresReason,
    required this.manual,
  });

  final String label;
  final bool increasesStock;
  final bool requiresReason;
  final bool manual;

  /// Solo estos tipos se vinculan con un proveedor.
  bool get usesSupplier => this == entry || this == supplierReturn;
}
