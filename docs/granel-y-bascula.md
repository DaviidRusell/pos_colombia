# Productos a granel y báscula

## Modelo
- Cada producto tiene unidad: Unidad, Kilogramo o Libra. Precio, costo e IVA son por unidad.
- Las cantidades son enteros en la unidad mínima: 1 para unidades; milésimas para
  peso (1,25 kg = 1250). Valor de línea = precio × cantidad / 1000, redondeado al peso.
- La unidad no cambia si el producto tiene movimientos o ventas (y el CSV nunca la cambia).
- Facturas y tickets muestran cantidad con unidad; la factura guarda la unidad.
- "Más vendidos" se ordena por ingresos (no se suman unidades con kilos).

## Báscula
- ScaleGateway es el contrato. Hoy: NoScaleGateway (manual) y SimulatedScaleGateway (debug).
- WeightParser interpreta líneas de texto de básculas (ST/US, kg, g, lb, oz).
- Pendiente: gateway Bluetooth real según el modelo (BLE o Classic). No usar
  flutter_blue_plus en una app comercial sin licencia de pago.
- La báscula debe cumplir la normativa de metrología legal si se vende al público por peso.
