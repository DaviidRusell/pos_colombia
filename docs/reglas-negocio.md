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

## Conteo con cámara
- Escanear un producto existente pide la cantidad y la SUMA al stock actual.
- Producto no registrado: se ofrece crearlo y luego se pide la cantidad.
- Cada conteo queda como movimiento "count" en el historial.
- Mientras hay un diálogo abierto, el escáner ignora nuevas lecturas.
- Esta pantalla nunca muestra anuncios.

## Clientes y ventas
- Cliente por defecto: consumidor final, documento 222222222222 (tipo 13).
- Ese documento está reservado y no se puede asignar a un cliente registrado.
- El precio de venta incluye IVA; el IVA de cada línea se calcula hacia atrás
  y se redondea al peso (TaxCalculator).
- Una venta guarda venta, ítems y descuento de stock en una sola transacción.
  Si un ítem no tiene stock, no se guarda nada.
- Los ítems copian nombre, código y precio al momento de vender.
- La pantalla de venta nunca muestra anuncios.
- Estado de factura: "pending" hasta el módulo de facturación (Paso 6).

## Impresión
- Solo se imprime una factura ya emitida, usando su copia fija.
- La impresora (MAC, nombre, ancho 58/80 mm, auto-impresión) se guarda en configuración.
- Si la impresión automática falla, la venta no se cancela.
- El ticket se imprime en ASCII para compatibilidad con impresoras económicas.
- En iOS los dispositivos Bluetooth clásico no aparecen: usar PDF o AirPrint.

## Dashboard
- Períodos: hoy, últimos 7 días (hoy incluido) y mes calendario en curso.
- Ventas = total cobrado con IVA. IVA se muestra aparte.
- Ganancia estimada = ventas sin IVA - costo de lo vendido. El costo se copia al
  ítem de venta (sale_items.unit_cost) al momento de vender.
- Ventas anteriores a la v5 tienen costo 0: la ganancia puede estar sobreestimada.
- Stock bajo: productos con stock <= stock mínimo.
- Se actualiza automáticamente cuando cambian las ventas.
- Anuncios: banner permitido; intersticial solo al abrir y con intervalo mínimo.

## Importar y exportar
- Todo cambio de stock sigue pasando por un movimiento; el CSV no modifica el stock existente.
- La importación se aplica en una sola transacción (todo o nada).
