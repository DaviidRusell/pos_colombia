import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/customer.dart';
import 'customer_providers.dart';

class CustomerFormPage extends ConsumerStatefulWidget {
  const CustomerFormPage({super.key, this.customer});
  final Customer? customer;

  @override
  ConsumerState<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends ConsumerState<CustomerFormPage> {
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _document = TextEditingController(text: widget.customer?.document);
  late final _email = TextEditingController(text: widget.customer?.email);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _address = TextEditingController(text: widget.customer?.address);
  late DocumentType _type = widget.customer?.documentType ?? DocumentType.cc;

  @override
  void dispose() {
    for (final c in [_name, _document, _email, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(saveCustomerProvider)(
        Customer(
          id: widget.customer?.id,
          name: _name.text,
          document: _document.text,
          documentType: _type,
          email: _email.text,
          phone: _phone.text,
          address: _address.text,
        ),
      );
      navigator.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _archive() async {
    final navigator = Navigator.of(context);
    await ref.read(archiveCustomerProvider)(widget.customer!.id!);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.customer != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Editar cliente' : 'Nuevo cliente'),
        actions: [
          if (editing)
            IconButton(icon: const Icon(Icons.archive), onPressed: _archive),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownMenu<DocumentType>(
            expandedInsets: EdgeInsets.zero,
            label: const Text('Tipo de documento'),
            initialSelection: _type,
            dropdownMenuEntries: [
              for (final t in DocumentType.values)
                DropdownMenuEntry(value: t, label: t.label),
            ],
            onSelected: (v) {
              if (v != null) _type = v;
            },
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Número de documento', controller: _document),
          AppTextField(label: 'Nombre o razón social', controller: _name),
          AppTextField(
            label: 'Correo (para enviar la factura)',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
          ),
          AppTextField(
            label: 'Teléfono',
            controller: _phone,
            keyboardType: TextInputType.phone,
          ),
          AppTextField(label: 'Dirección', controller: _address),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}
