import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/features/products/domain/product.dart';
import 'package:pos_colombia/features/products/domain/product_csv.dart';
import 'package:pos_colombia/features/products/domain/product_import.dart';
import 'package:pos_colombia/core/units/units.dart';

void main() {
    test('productos a granel: unidad y decimales', () {
    final parse = ProductCsv.parse(
      'codigo_barras;nombre;precio;stock;unidad\n9;Arroz a granel;3200;12,5;kg',
    );
    expect(parse.issues, isEmpty);
    final p = parse.rows.single.product;
    expect(p.unit, UnitType.kg);
    expect(p.stock, 12500);
  });

  test('exporta el stock a granel con decimales y la unidad', () {
    final csv = ProductCsv.encode(
      const [
        Product(
          barcode: '9',
          name: 'Arroz',
          price: 3200,
          unit: UnitType.kg,
          stock: 12500,
        ),
      ],
      bom: false,
    );
    expect(csv, contains(';12,5;'));
    expect(csv, contains(';kg'));
  });

  test('la importación no cambia la unidad de un producto existente', () {
    const existing = [
      Product(id: 1, barcode: '1', name: 'Arroz', price: 3000),
    ];
    final parse = ProductCsv.parse(
      'codigo_barras;nombre;precio;unidad\n1;Arroz;3000;kg',
    );
    final plan = buildImportPlan(parse, existing, updateExisting: true);
    expect(plan.toUpdate, isEmpty);
    expect(plan.issues, hasLength(1));
  });
  test('importa un archivo cuyo encabezado trae el BOM mal leído', () {
    final parse = ProductCsv.parse(
      '\u00EF\u00BB\u00BFcodigo_barras;nombre;precio\n1;Arroz;3000',
    );
    expect(parse.issues, isEmpty);
    expect(parse.rows, hasLength(1));
  });
  test('lee punto y coma, miles con punto y encabezados con tilde', () {
    final parse = ProductCsv.parse(
      'Código;Nombre;Precio;IVA\n7701;Arroz;11.900;19\n7702;Aceite;5000,00;0',
    );
    expect(parse.issues, isEmpty);
    expect(parse.rows.first.product.price, 11900);
    expect(parse.rows.first.product.taxPercent, 19);
    expect(parse.rows.last.product.price, 5000);
  });

  test('exige las columnas obligatorias', () {
    expect(
      () => ProductCsv.parse('codigo_barras;nombre\n1;Arroz'),
      throwsA(isA<ValidationException>()),
    );
  });

  test('reporta filas con problemas con su número', () {
    final parse = ProductCsv.parse(
      'codigo_barras;nombre;precio\n'
      '1;Arroz;3000\n'
      '2;Sin precio;\n'
      '1;Repetido;3000\n'
      '7.70E+12;Excel;3000',
    );
    expect(parse.rows, hasLength(1));
    expect(parse.issues.map((i) => i.line), [3, 4, 5]);
  });

  test('exportar y volver a importar conserva los datos', () {
    const products = [
      Product(
        barcode: '1',
        name: 'Arroz; "premium"',
        price: 3200,
        cost: 2500,
        taxPercent: 5,
        stock: 7,
        minStock: 2,
      ),
    ];
    final parse = ProductCsv.parse(ProductCsv.encode(products));
    final back = parse.rows.single.product;
    expect(back.name, 'Arroz; "premium"');
    expect(back.price, 3200);
    expect(back.stock, 7);
  });

  group('plan de importación', () {
    const existing = [
      Product(
        id: 10,
        barcode: '1',
        name: 'Arroz',
        price: 3000,
        cost: 2000,
        taxPercent: 19,
        stock: 50,
        minStock: 5,
      ),
    ];

    test('crea, actualiza y conserva el stock existente', () {
      final parse = ProductCsv.parse(
        'codigo_barras;nombre;precio;stock\n1;Arroz Premium;3500;999\n2;Nuevo;1000;4',
      );
      final plan = buildImportPlan(parse, existing, updateExisting: true);
      expect(plan.toCreate.single.stock, 4);
      expect(plan.toUpdate.single.name, 'Arroz Premium');
      expect(plan.toUpdate.single.stock, 50);
    });

    test('las columnas ausentes no pisan costo ni IVA', () {
      final parse = ProductCsv.parse(
        'codigo_barras;nombre;precio\n1;Arroz;3500',
      );
      final plan = buildImportPlan(parse, existing, updateExisting: true);
      expect(plan.toUpdate.single.cost, 2000);
      expect(plan.toUpdate.single.taxPercent, 19);
    });

    test('cuenta sin cambios y omitidos', () {
      final parse = ProductCsv.parse(
        'codigo_barras;nombre;precio;costo;iva;stock_minimo\n1;Arroz;3000;2000;19;5',
      );
      expect(
        buildImportPlan(parse, existing, updateExisting: true).unchanged,
        1,
      );
      expect(
        buildImportPlan(parse, existing, updateExisting: false).skipped,
        1,
      );
    });
  });
}
