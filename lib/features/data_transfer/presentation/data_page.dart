import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/files/file_providers.dart';
import '../../../core/files/text_decoding.dart';
import '../../backup/domain/backup_repository.dart';
import '../../backup/presentation/backup_providers.dart';
import '../../products/domain/product_csv.dart';
import '../../products/presentation/product_import_providers.dart';
import 'product_import_page.dart';

class DataPage extends ConsumerWidget {
  const DataPage({super.key});

  String get _stamp => DateFormat('yyyyMMdd').format(DateTime.now());

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Ocurrió un error: $e')));
    }
  }

   Future<void> _exportProducts(WidgetRef ref, {required bool bom}) async {
    final csv = await ref.read(exportProductsCsvProvider)(bom: bom);
    await ref.read(fileGatewayProvider).share(
          fileName: 'productos_$_stamp.csv',
          bytes: utf8.encode(csv),
        );
  }

  Future<void> _shareTemplate(WidgetRef ref, {required bool bom}) =>
      ref.read(fileGatewayProvider).share(
            fileName: 'plantilla_productos.csv',
            bytes: utf8.encode(ProductCsv.template(bom: bom)),
          );

  Future<void> _importProducts(BuildContext context, WidgetRef ref) async {
    final file = await ref.read(fileGatewayProvider).pick();
    if (file == null || !context.mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            ProductImportPage(csv: decodeText(file.bytes), fileName: file.name),
      ),
    );
  }

  Future<void> _createBackup(WidgetRef ref) async {
    final bytes = await ref.read(backupRepositoryProvider).createBackup();
    await ref
        .read(fileGatewayProvider)
        .share(fileName: backupFileName(DateTime.now()), bytes: bytes);
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar copia de seguridad'),
        content: const Text(
          'Los datos actuales serán reemplazados por los de la copia cuando '
          'vuelvas a abrir la app. Antes se guarda una copia automática de '
          'tus datos actuales por si algo falla.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Elegir archivo'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final file = await ref.read(fileGatewayProvider).pick();
    if (file == null || !context.mounted) return;
    await ref.read(backupRepositoryProvider).scheduleRestore(file.bytes);
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Copia lista para restaurar'),
        content: const Text(
          'Cierra la app por completo y ábrela de nuevo para aplicar la '
          'restauración.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendido'),
          ),
          FilledButton(
            onPressed: SystemNavigator.pop,
            child: const Text('Cerrar app'),
          ),
        ],
      ),
    );
  }
  /// true = con BOM (Excel de PC), false = sin BOM (celular y otras apps).
  Future<bool?> _chooseFormat(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.computer),
              title: const Text('Para Excel en computador'),
              subtitle: const Text('Las tildes se ven bien en Excel de PC'),
              onTap: () => Navigator.of(ctx).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.smartphone),
              title: const Text('Para celular u otras apps'),
              subtitle: const Text('Evita caracteres raros al inicio'),
              onTap: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final headerStyle = Theme.of(context).textTheme.titleSmall;
    return Scaffold(
      appBar: AppBar(title: const Text('Datos y copias de seguridad')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Productos (CSV / Excel)', style: headerStyle),
          ),
                    ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text('Exportar productos'),
            subtitle: const Text('Archivo CSV que abre Excel'),
            onTap: () async {
              final bom = await _chooseFormat(context);
              if (bom == null || !context.mounted) return;
              await _run(context, () => _exportProducts(ref, bom: bom));
            },
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Importar productos'),
            subtitle: const Text('Verás una vista previa antes de aplicar'),
            onTap: () => _run(context, () => _importProducts(context, ref)),
          ),
                    ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Plantilla de ejemplo'),
            onTap: () async {
              final bom = await _chooseFormat(context);
              if (bom == null || !context.mounted) return;
              await _run(context, () => _shareTemplate(ref, bom: bom));
            },
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text('Copia de seguridad completa', style: headerStyle),
          ),
          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Crear copia de seguridad'),
            subtitle: const Text(
              'Guárdala en Drive, correo u otro lugar seguro',
            ),
            onTap: () => _run(context, () => _createBackup(ref)),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restaurar copia de seguridad'),
            onTap: () => _run(context, () => _restore(context, ref)),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'La copia incluye datos de tus clientes. Guárdala solo en lugares '
              'seguros. Si compartes por WhatsApp y no acepta el archivo, usa '
              'Drive o el correo.',
            ),
          ),
        ],
      ),
    );
  }
}
