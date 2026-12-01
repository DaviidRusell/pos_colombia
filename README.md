# POS Colombia

App móvil (Flutter) de ventas, inventario y facturación para pequeños negocios en Colombia.
Funciona sin cuentas ni servidores propios: los datos viven en el dispositivo.

## Qué hace
- Ventas con escáner de códigos de barras, clientes (consumidor final por defecto), IVA y medios de pago.
- Inventario con entradas, bajas, devoluciones y conteo con cámara.
- Productos a granel por kilo o libra, con peso manual.
- Proveedores, clientes y resumen de ventas.
- Factura con QR, PDF, compartir e impresión Bluetooth térmica.
- Importar y exportar productos (CSV) y copias de seguridad.

## Cómo arrancarlo
    flutter pub get
    dart run build_runner build
    flutter run

El código generado de Drift no se sube al repositorio: se regenera con `build_runner`.

## Estructura
    lib/core/       errores, unidades, CSV, archivos, base de datos, utilidades
    lib/features/   products, inventory, sales, customers, suppliers, invoicing,
                    printing, scale, dashboard, backup, settings, about
    docs/           reglas de negocio, facturación, copias de seguridad, pendientes

Cada feature se divide en data, domain y presentation.

## Limitaciones conocidas
- La facturación electrónica es **simulada**: sin validez fiscal hasta integrar un proveedor autorizado por la DIAN.
- La báscula admite peso manual y una báscula simulada en debug; la conexión Bluetooth real está pendiente.
- La impresión térmica aún no se ha probado con una impresora real.
- Los anuncios (AdMob) están pendientes hasta publicar en las tiendas.
- Solo se ha ejecutado en Android.

## Licencias
Las dependencias se listan en `pubspec.yaml`. Revisa sus licencias antes de publicar.
