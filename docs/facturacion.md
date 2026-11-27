# Facturación electrónica

## Arquitectura
- `InvoiceProvider` (domain): contrato con el proveedor. Solo lanza `InvoiceException`.
- `SimulatedInvoiceProvider` (data): implementación de desarrollo, SIN validez fiscal.
- `IssueInvoice`: emite una factura; idempotente; marca error y permite reintentar.
- `CheckoutSale`: valida emisor e internet, guarda la venta y emite la factura.

## Reglas
- Toda venta se factura; sin cliente registrado: consumidor final (222222222222).
- Sin internet no se cobra. Si el proveedor falla tras guardar, la venta queda
  con factura en error y se reintenta desde el historial.
- La factura guarda una copia fija (JSON) del emisor, cliente, ítems y totales.

## Pasar a un proveedor real
1. Crear una clase que implemente `InvoiceProvider` (mapear errores HTTP a `InvoiceException`).
2. Guardar credenciales con flutter_secure_storage.
3. Cambiar `invoiceGatewayProvider`.
4. Verificar con el proveedor: documento para consumidor final, códigos de tipo de
   documento, envío de correo y numeración.
