class PrinterDevice {
  const PrinterDevice({required this.name, required this.address});
  final String name;
  final String address;
}

/// Acceso a la impresora Bluetooth. Se separa para poder probar sin hardware.
abstract interface class PrinterGateway {
  Future<bool> get hasPermission;
  Future<bool> get isBluetoothEnabled;
  Future<List<PrinterDevice>> pairedDevices();
  Future<bool> get isConnected;
  Future<bool> connect(String address);
  Future<bool> write(List<int> bytes);
  Future<void> disconnect();
}
