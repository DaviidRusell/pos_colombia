enum PaperWidth {
  mm58('58 mm'),
  mm80('80 mm');

  const PaperWidth(this.label);
  final String label;
}

class PrinterConfig {
  const PrinterConfig({
    this.macAddress = '',
    this.name = '',
    this.paperWidth = PaperWidth.mm58,
    this.autoPrint = false,
  });

  final String macAddress;
  final String name;
  final PaperWidth paperWidth;
  final bool autoPrint;

  bool get isConfigured => macAddress.isNotEmpty;

  PrinterConfig copyWith({
    String? macAddress,
    String? name,
    PaperWidth? paperWidth,
    bool? autoPrint,
  }) => PrinterConfig(
    macAddress: macAddress ?? this.macAddress,
    name: name ?? this.name,
    paperWidth: paperWidth ?? this.paperWidth,
    autoPrint: autoPrint ?? this.autoPrint,
  );
}
