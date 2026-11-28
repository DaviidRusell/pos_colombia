import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../products/domain/product_import.dart';
import '../../products/presentation/product_import_providers.dart';

class ProductImportPage extends ConsumerStatefulWidget {
  const ProductImportPage({
    super.key,
    required this.csv,
    required this.fileName,
  });

  final String csv;
  final String fileName;

  @override
  ConsumerState<ProductImportPage> createState() => _ProductImportPageState();
}

class _ProductImportPageState extends ConsumerState<ProductImportPage> {
  bool _updateExisting = true;
  bool _applying = false;
  ImportPlan? _plan;
  String? _error;

  @override
  void initState() {
    super.initState();
    _buildPlan();
  }

  Future<void> _buildPlan() async {
    try {
      final plan = await ref.read(planProductImportProvider)(
        widget.csv,
        updateExisting: _updateExisting,
      );
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _error = null;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _plan = null;
        _error = e.message;
      });
    }
  }

  Future<void> _apply(ImportPlan plan) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _applying = true);
    try {
      await ref.read(applyProductImportProvider)(plan);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Importación lista: ${plan.toCreate.length} nuevos, '
            '${plan.toUpdate.length} actualizados',
          ),
        ),
      );
      navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    return Scaffold(
      appBar: AppBar(title: const Text('Importar productos')),
      body: _error != null
          ? Padding(padding: const EdgeInsets.all(16), child: Text(_error!))
          : plan == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  widget.fileName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                _CountTile('Productos nuevos', plan.toCreate.length),
                _CountTile('Se actualizarán', plan.toUpdate.length),
                _CountTile('Sin cambios', plan.unchanged),
                if (plan.skipped > 0) _CountTile('Omitidos', plan.skipped),
                _CountTile('Filas con problemas', plan.issues.length),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Actualizar productos existentes'),
                  subtitle: const Text(
                    'El stock de los existentes nunca cambia por CSV. '
                    'Usa Inventario para ajustarlo.',
                  ),
                  value: _updateExisting,
                  onChanged: (v) {
                    setState(() => _updateExisting = v);
                    _buildPlan();
                  },
                ),
                if (plan.issues.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Estas filas se omitirán:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  for (final issue in plan.issues.take(20))
                    Text('• Fila ${issue.line}: ${issue.message}'),
                  if (plan.issues.length > 20)
                    Text('y ${plan.issues.length - 20} más…'),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: plan.hasChanges && !_applying
                      ? () => _apply(plan)
                      : null,
                  child: Text(_applying ? 'Importando…' : 'Importar'),
                ),
              ],
            ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile(this.label, this.count);
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text('$count'),
  );
}
