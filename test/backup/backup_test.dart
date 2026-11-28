import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_colombia/core/database/app_database.dart';
import 'package:pos_colombia/core/errors/app_exception.dart';
import 'package:pos_colombia/features/backup/data/backup_repository_impl.dart';
import 'package:pos_colombia/features/backup/data/pending_restore.dart';
import 'package:pos_colombia/features/backup/domain/backup_validator.dart';
import 'package:pos_colombia/features/products/data/product_repository_impl.dart';
import 'package:pos_colombia/features/products/domain/product.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('backup_test');
  });
  tearDown(() => dir.delete(recursive: true));

  Future<File> databaseWith(String fileName, String productName) async {
    final file = File('${dir.path}/$fileName');
    final db = AppDatabase(NativeDatabase(file));
    await ProductRepositoryImpl(db)
        .save(Product(barcode: '1', name: productName, price: 1000));
    await db.close();
    return file;
  }

  Future<List<String>> productNames(File file) async {
    final db = AppDatabase(NativeDatabase(file));
    try {
      return (await ProductRepositoryImpl(
        db,
      ).watchAll().first).map((p) => p.name).toList();
    } finally {
      await db.close();
    }
  }

  Future<void> verify(File file) async {
    final db = AppDatabase(NativeDatabase(file));
    try {
      await db.select(db.products).get();
    } finally {
      await db.close();
    }
  }

  test('una copia creada con VACUUM INTO es válida', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await ProductRepositoryImpl(db)
        .save(const Product(barcode: '1', name: 'Arroz', price: 1000));
    final repo = BackupRepositoryImpl(
      db,
      tempDirectory: () async => dir,
      databaseFile: () async => File('${dir.path}/pos.sqlite'),
    );

    final bytes = await repo.createBackup();

    expect(
      BackupValidator.validate(bytes, currentSchemaVersion: kSchemaVersion),
      kSchemaVersion,
    );
  });

  test('rechaza archivos que no son copias de la app', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = BackupRepositoryImpl(
      db,
      tempDirectory: () async => dir,
      databaseFile: () async => File('${dir.path}/pos.sqlite'),
    );
    await expectLater(
      repo.scheduleRestore(List.filled(500, 7)),
      throwsA(isA<ValidationException>()),
    );
  });

  test('la restauración pendiente reemplaza los datos', () async {
    final dbFile = await databaseWith('pos.sqlite', 'Actual');
    final backup = await databaseWith('copia.sqlite', 'Copia');
    await File('${dbFile.path}.restore')
        .writeAsBytes(await backup.readAsBytes());

    final message = await PendingRestore(
      dbFile,
      schemaVersion: kSchemaVersion,
      verify: () => verify(dbFile),
    ).run();

    expect(message, contains('restaurada'));
    expect(await productNames(dbFile), ['Copia']);
  });

  test('si la copia está dañada se conservan los datos actuales', () async {
    final dbFile = await databaseWith('pos.sqlite', 'Actual');
    await File('${dbFile.path}.restore').writeAsBytes(List.filled(500, 7));

    final message = await PendingRestore(
      dbFile,
      schemaVersion: kSchemaVersion,
      verify: () => verify(dbFile),
    ).run();

    expect(message, contains('No se pudo'));
    expect(await productNames(dbFile), ['Actual']);
  });
}
