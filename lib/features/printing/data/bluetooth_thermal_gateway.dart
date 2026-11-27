import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../domain/printer_gateway.dart';

class BluetoothThermalGateway implements PrinterGateway {
  @override
  Future<bool> get hasPermission =>
      PrintBluetoothThermal.isPermissionBluetoothGranted;

  @override
  Future<bool> get isBluetoothEnabled => PrintBluetoothThermal.bluetoothEnabled;

  @override
  Future<List<PrinterDevice>> pairedDevices() async {
    final devices = await PrintBluetoothThermal.pairedBluetooths;
    return [
      for (final d in devices)
        PrinterDevice(name: d.name, address: d.macAdress),
    ];
  }

  @override
  Future<bool> get isConnected => PrintBluetoothThermal.connectionStatus;

  @override
  Future<bool> connect(String address) =>
      PrintBluetoothThermal.connect(macPrinterAddress: address);

  @override
  Future<bool> write(List<int> bytes) =>
      PrintBluetoothThermal.writeBytes(bytes);

  @override
  Future<void> disconnect() async {
    await PrintBluetoothThermal.disconnect;
  }
}
