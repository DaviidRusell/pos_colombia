# Reglas de negocio
- Cliente no registrado = consumidor final, NIT 222222222222.
- La factura electrónica requiere internet.
- Venta y descuento de stock en una sola transacción.
- Anuncios intersticiales: nunca en carrito, registro de venta ni conteo.

## Inventario
- Todo cambio de stock se hace mediante un movimiento (historial auditable).
- Movimiento y actualización de stock ocurren en una sola transacción.
- No se permite stock negativo.
- Baja y devoluciones exigen motivo. El proveedor es opcional.
- Una entrada con costo unitario actualiza el costo al último pagado.
- Las devoluciones de cliente facturadas requerirán nota crédito (módulo de facturación).
