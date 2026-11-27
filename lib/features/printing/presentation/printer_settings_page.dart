import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../settings/domain/printer_config.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/printer_gateway.dart';
import 'printing_providers.dart';

class PrinterSettingsPage extends ConsumerStatefulWidget {
  const PrinterSettingsPage({super.key});

  @override
  ConsumerState<PrinterSettingsPage> createState() =>
      _PrinterSettingsPageState();
}

class _PrinterSettingsPageState extends ConsumerState<PrinterSettingsPage> {
  PrinterConfig _config = const PrinterConfig();
  String _savedMac = '';
  List<PrinterDevice> _devices = const [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await ref.read(settingsRepositoryProvider).loadPrinter();
    if (!mounted) return;
    setState(() {
      _config = config;
      _savedMac = config.macAddress;
    });
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _search() async {
    final gateway = ref.read(printerGatewayProvider);
    setState(() => _searching = true);
    try {
      if (!await gateway.hasPermission) {
        _message('Permite el acceso a Bluetooth para esta app en los ajustes.');
        return;
      }
      if (!await gateway.isBluetoothEnabled) {
        _message('Activa el Bluetooth del celular');
        return;
      }
      final devices = await gateway.pairedDevices();
      if (!mounted) return;
      setState(() => _devices = devices);
      if (devices.isEmpty) {
        _message(
          'No hay dispositivos emparejados. Empareja la impresora primero.',
        );
      }
    } catch (e) {
      _message('No se pudo buscar impresoras: $e');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _save() async {
    await ref.read(settingsRepositoryProvider).savePrinter(_config);
    // Si cambió de impresora, se corta la conexión anterior.
    if (_config.macAddress != _savedMac) {
      await ref.read(printerGatewayProvider).disconnect();
      _savedMac = _config.macAddress;
    }
    _message('Configuración guardada');
  }

  Future<void> _test() async {
    await _save();
    try {
      await ref.read(printReceiptProvider).test();
    } on AppException catch (e) {
      _message(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impresora Bluetooth')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.print),
            title: Text(
              _config.isConfigured
                  ? _config.name
                  : 'Sin impresora seleccionada',
            ),
            subtitle: Text(_config.macAddress),
          ),
          const Text(
            'Primero empareja la impresora en los ajustes de Bluetooth del celular.',
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: _searching ? null : _search,
            icon: const Icon(Icons.search),
            label: Text(
              _searching ? 'Buscando…' : 'Buscar impresoras emparejadas',
            ),
          ),
          for (final d in _devices)
            ListTile(
              title: Text(d.name),
              subtitle: Text(d.address),
              trailing: d.address == _config.macAddress
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
              onTap: () => setState(
                () => _config = _config.copyWith(
                  macAddress: d.address,
                  name: d.name,
                ),
              ),
            ),
          const Divider(height: 32),
          const Text('Ancho del papel'),
          const SizedBox(height: 8),
          SegmentedButton<PaperWidth>(
            showSelectedIcon: false,
            segments: [
              for (final p in PaperWidth.values)
                ButtonSegment(value: p, label: Text(p.label)),
            ],
            selected: {_config.paperWidth},
            onSelectionChanged: (s) =>
                setState(() => _config = _config.copyWith(paperWidth: s.first)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Imprimir automáticamente al cobrar'),
            value: _config.autoPrint,
            onChanged: (v) =>
                setState(() => _config = _config.copyWith(autoPrint: v)),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _save, child: const Text('Guardar')),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _config.isConfigured ? _test : null,
            child: const Text('Imprimir prueba'),
          ),
        ],
      ),
    );
  }
}
