import 'product.dart';

class ImportIssue {
  const ImportIssue(this.line, this.message);
  final int line;
  final String message;
}

class ParsedRow {
  const ParsedRow(this.line, this.product);
  final int line;
  final Product product;
}

class ProductImportParse {
  const ProductImportParse({
    required this.rows,
    required this.issues,
    required this.columns,
  });

  final List<ParsedRow> rows;
  final List<ImportIssue> issues;

  /// Columnas presentes en el archivo (ya normalizadas).
  final Set<String> columns;

  bool hasColumn(String name) => columns.contains(name);
}

class ImportPlan {
  const ImportPlan({
    required this.toCreate,
    required this.toUpdate,
    required this.unchanged,
    required this.skipped,
    required this.issues,
  });

  /// Productos nuevos. [Product.stock] es el stock inicial a registrar.
  final List<Product> toCreate;

  /// Productos existentes con cambios. Conservan su id y su stock actual.
  final List<Product> toUpdate;
  final int unchanged;

  /// Existentes omitidos porque el usuario eligió no actualizar.
  final int skipped;
  final List<ImportIssue> issues;

  bool get hasChanges => toCreate.isNotEmpty || toUpdate.isNotEmpty;
}

/// Decide qué crear y qué actualizar. Las columnas ausentes en el archivo
/// no pisan los valores actuales del producto.
ImportPlan buildImportPlan(
  ProductImportParse parse,
  List<Product> existing, {
  required bool updateExisting,
}) {
  final byBarcode = {for (final p in existing) p.barcode: p};
  final toCreate = <Product>[];
  final toUpdate = <Product>[];
  var unchanged = 0;
  var skipped = 0;

  for (final row in parse.rows) {
    final incoming = row.product;
    final current = byBarcode[incoming.barcode];
    if (current == null) {
      toCreate.add(incoming);
      continue;
    }
    if (!updateExisting) {
      skipped++;
      continue;
    }
    final merged = Product(
      id: current.id,
      barcode: current.barcode,
      name: incoming.name,
      price: incoming.price,
      cost: parse.hasColumn('costo') ? incoming.cost : current.cost,
      taxPercent: parse.hasColumn('iva')
          ? incoming.taxPercent
          : current.taxPercent,
      minStock: parse.hasColumn('stock_minimo')
          ? incoming.minStock
          : current.minStock,
      stock: current.stock,
    );
    final same =
        merged.name == current.name &&
        merged.price == current.price &&
        merged.cost == current.cost &&
        merged.taxPercent == current.taxPercent &&
        merged.minStock == current.minStock;
    if (same) {
      unchanged++;
    } else {
      toUpdate.add(merged);
    }
  }

  return ImportPlan(
    toCreate: toCreate,
    toUpdate: toUpdate,
    unchanged: unchanged,
    skipped: skipped,
    issues: parse.issues,
  );
}
