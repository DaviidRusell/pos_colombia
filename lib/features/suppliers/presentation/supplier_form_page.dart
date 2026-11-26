import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/supplier.dart';
import 'supplier_providers.dart';

class SupplierFormPage extends ConsumerStatefulWidget {
  const SupplierFormPage({super.key, this.supplier});
  final Supplier? supplier;

  @override
  ConsumerState<SupplierFormPage> createState() => _SupplierFormPageState();
}

class _SupplierFormPageState extends ConsumerState<SupplierFormPage> {
  late final _name = TextEditingController(text: widget.supplier?.name);
  late final _document = TextEditingController(text: widget.supplier?.document);
  late final _phone = TextEditingController(text: widget.supplier?.phone);
  late final _email = TextEditingController(text: widget.supplier?.email);

  @override
  void dispose() {
    for (final c in [_name, _document, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(saveSupplierProvider)(
        Supplier(
          id: widget.supplier?.id,
          name: _name.text,
          document: _document.text,
          phone: _phone.text,
          email: _email.text,
        ),
      );
      navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _archive() async {
    final navigator = Navigator.of(context);
    await ref.read(archiveSupplierProvider)(widget.supplier!.id!);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.supplier != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar proveedor' : 'Nuevo proveedor'),
        actions: [
          if (editing)
            IconButton(icon: const Icon(Icons.archive), onPressed: _archive),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Nombre', controller: _name),
          AppTextField(label: 'NIT / Documento', controller: _document),
          AppTextField(
            label: 'Teléfono',
            controller: _phone,
            keyboardType: TextInputType.phone,
          ),
          AppTextField(
            label: 'Correo',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}
