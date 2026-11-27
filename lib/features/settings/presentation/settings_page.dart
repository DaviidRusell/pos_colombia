import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/issuer_profile.dart';
import 'settings_providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _name = TextEditingController();
  final _nit = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _nit, _address, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final p = await ref.read(settingsRepositoryProvider).loadIssuer();
    if (!mounted) return;
    _name.text = p.name;
    _nit.text = p.nit;
    _address.text = p.address;
    _phone.text = p.phone;
    _email.text = p.email;
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(saveIssuerProvider)(
        IssuerProfile(
          name: _name.text,
          nit: _nit.text,
          address: _address.text,
          phone: _phone.text,
          email: _email.text,
        ),
      );
      messenger.showSnackBar(const SnackBar(content: Text('Datos guardados')));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Datos del emisor (aparecen en la factura)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Razón social o nombre', controller: _name),
          AppTextField(
            label: 'NIT con dígito de verificación',
            controller: _nit,
          ),
          AppTextField(label: 'Dirección', controller: _address),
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
          const SizedBox(height: 24),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Modo de facturación: SIMULADO. Las facturas generadas no '
                'tienen validez fiscal.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
