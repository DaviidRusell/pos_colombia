import '../../../core/csv/csv_codec.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/text.dart';
import 'product.dart';
import 'product_import.dart';

/// Formato CSV de productos: exportación, plantilla e importación.
abstract final class ProductCsv {
  static const headers = [
    'codigo_barras',
    'nombre',
    'costo',
    'precio',
    'iva',
    'stock',
    'stock_minimo',
  ];

  static const _required = ['codigo_barras', 'nombre', 'precio'];

  static const _aliases = {
    'codigo': 'codigo_barras',
    'codigo_de_barras': 'codigo_barras',
    'producto': 'nombre',
    'precio_de_venta': 'precio',
    'minimo': 'stock_minimo',
  };

  static final _scientific = RegExp(r'^\d+([.,]\d+)?[eE]\+?\d+$');

  static String encode(Iterable<Product> products, {bool bom = true}) =>
      CsvCodec.encode([
        headers,
        for (final p in products)
          [
            p.barcode,
            p.name,
            '${p.cost}',
            '${p.price}',
            '${p.taxPercent}',
            '${p.stock}',
            '${p.minStock}',
          ],
      ], bom: bom);

  static String template({bool bom = true}) => CsvCodec.encode([
    headers,
    ['7701234567890', 'Arroz 500 g', '2500', '3200', '0', '20', '5'],
  ], bom: bom);

  static ProductImportParse parse(String csv) {
    final rows = CsvCodec.decode(csv);
    if (rows.isEmpty) throw const ValidationException('El archivo está vacío');

    final header = rows.first.map(_normalize).toList();
    final missing = _required.where((h) => !header.contains(h)).toList();
    if (missing.isNotEmpty) {
      throw ValidationException(
        'Faltan columnas obligatorias: ${missing.join(', ')}',
      );
    }

    final parsed = <ParsedRow>[];
    final issues = <ImportIssue>[];
    final seen = <String, int>{};

    for (var i = 1; i < rows.length; i++) {
      final r = rows[i];
      if (r.every((c) => c.trim().isEmpty)) continue;
      final line = i + 1;

      String cell(String name) {
        final index = header.indexOf(name);
        return index == -1 || index >= r.length ? '' : r[index].trim();
      }

      try {
        final barcode = cell('codigo_barras');
        if (barcode.isEmpty) {
          throw const FormatException('Falta el código de barras');
        }
        if (_scientific.hasMatch(barcode)) {
          throw const FormatException(
            'El código está en notación científica (Excel). '
            'Formatea esa columna como texto.',
          );
        }
        final name = cell('nombre');
        if (name.isEmpty) throw const FormatException('Falta el nombre');
        if (name.length > 120) {
          throw const FormatException('El nombre supera 120 caracteres');
        }
        final price = _whole(cell('precio'), 'precio', required: true)!;
        final cost = _whole(cell('costo'), 'costo') ?? 0;
        final tax = _whole(cell('iva'), 'iva') ?? 0;
        final stock = _whole(cell('stock'), 'stock') ?? 0;
        final minStock = _whole(cell('stock_minimo'), 'stock_minimo') ?? 0;
        if (tax > 100) {
          throw const FormatException('El IVA debe estar entre 0 y 100');
        }
        final first = seen[barcode];
        if (first != null) {
          throw FormatException(
            'Código repetido (ya aparece en la fila $first)',
          );
        }
        seen[barcode] = line;

        parsed.add(
          ParsedRow(
            line,
            Product(
              barcode: barcode,
              name: name,
              price: price,
              cost: cost,
              taxPercent: tax,
              stock: stock,
              minStock: minStock,
            ),
          ),
        );
      } on FormatException catch (e) {
        issues.add(ImportIssue(line, e.message));
      }
    }

    return ProductImportParse(
      rows: parsed,
      issues: issues,
      columns: header.toSet(),
    );
  }

  static String _normalize(String raw) {
    final key = toPrintable(raw)
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[\s\-]+'), '_');
    return _aliases[key] ?? key;
  }

  /// Pesos enteros: acepta 11900, 11.900, 11,900 y 11900,00.
  static int? _whole(String raw, String field, {bool required = false}) {
    final value = raw.replaceAll(RegExp(r'[\s$]'), '');
    if (value.isEmpty) {
      if (required) throw FormatException('Falta el $field');
      return null;
    }
    if (RegExp(r'^\d+$').hasMatch(value)) return int.parse(value);
    if (RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(value)) {
      return int.parse(value.replaceAll(RegExp(r'[.,]'), ''));
    }
    final zeros = RegExp(r'^(\d+)[.,]0+$').firstMatch(value);
    if (zeros != null) return int.parse(zeros.group(1)!);
    throw FormatException('Valor no válido en $field: "$raw"');
  }
}
