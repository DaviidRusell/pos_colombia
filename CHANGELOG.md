# Changelog
## [Sin publicar]
### Agregado
- Estructura base del proyecto.

### Agregado
- Proveedores (CRUD con archivado).
- Movimientos de inventario: entrada, baja, devolución a proveedor y de cliente.
- Navegación inferior. Migración de base de datos a versión 2.

### Agregado
- Conteo de inventario con cámara (suma al stock) y búsqueda manual.
- Widget reutilizable de escáner de códigos de barras.

### Agregado
- Clientes con tipo de documento; consumidor final por defecto.
- Ventas: carrito, escáner, búsqueda, IVA incluido, medio de pago e historial.
- Libro de stock compartido (StockLedger). Migración de base de datos a v3.

### Agregado
- Facturación electrónica detrás de `InvoiceProvider` (proveedor simulado).
- Configuración de datos del emisor. Pestaña "Más". Migración de base de datos a v4.
- Factura con QR y CUFE; reintento de facturas pendientes.

### Agregado
- Facturación electrónica detrás de `InvoiceProvider` (proveedor simulado).
- Configuración de datos del emisor. Pestaña "Más". Migración de base de datos a v4.
- Factura con QR y CUFE; reintento de facturas pendientes.

### Agregado
- Impresión Bluetooth térmica (58/80 mm) con QR, e impresión automática opcional.
- PDF de la factura, compartir e impresión del sistema (AirPrint).
- Configuración de impresora.

### Agregado
- Dashboard: ventas, ticket promedio, ganancia estimada, gráfica, más vendidos,
  stock bajo y facturas pendientes.
- Costo guardado en cada ítem de venta. Migración de base de datos a v5.

### Agregado
- Exportar e importar productos en CSV con vista previa y plantilla.
- Copia de seguridad completa y restauración segura al reabrir la app.

### Corregido
- Un producto archivado ya no bloquea su código de barras: se reactiva al crearlo de nuevo.

### Agregado
- Productos a granel (kilo o libra) con cantidades decimales en venta, inventario,
  conteo, facturas, ticket, PDF, resumen y CSV (columna unidad).
- Diálogo de peso con báscula (simulada) o entrada manual. Migración de base de datos a v6.
