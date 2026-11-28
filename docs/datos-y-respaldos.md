# Datos y copias de seguridad

## CSV de productos
Columnas: codigo_barras; nombre; costo; precio; iva; stock; stock_minimo
Obligatorias: codigo_barras, nombre, precio.
- Exporta con ';' y UTF-8 con BOM (Excel en español). Importa ';' ',' o tabulación,
  en UTF-8 o ANSI.
- Montos en pesos enteros. Acepta 11900, 11.900 y 11900,00.
- Vista previa antes de aplicar; filas con error se omiten y se listan.
- El stock de productos existentes NO se modifica por CSV. Productos nuevos con stock
  generan una entrada "Importación inicial".
- Un código archivado se reactiva en lugar de fallar.
- Excel puede convertir códigos largos a notación científica: formatear la columna como texto.

## Copia de seguridad
- Se crea con VACUUM INTO (copia consistente) y se comparte como archivo .sqlite.
- Restaurar: se valida (cabecera SQLite, versión de esquema, tablas) y queda pendiente.
  Se aplica al abrir la app, antes de abrir la base. Se guarda <db>.before_restore y,
  si la verificación falla, se vuelve a los datos anteriores.
- Una copia de una versión de esquema más nueva se rechaza; una más vieja se migra al abrir.
- La copia contiene datos personales de clientes (Ley 1581 de 2012): mencionarlo en la
  política de privacidad.
- El CSV se exporta con o sin BOM según el destino; la importación tolera el BOM mal leído (ï»¿).
