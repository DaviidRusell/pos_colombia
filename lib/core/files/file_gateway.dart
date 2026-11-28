import 'dart:typed_data';

class PickedFile {
  const PickedFile({required this.name, required this.bytes});
  final String name;
  final Uint8List bytes;
}

/// Seleccionar y compartir archivos. Se separa para poder probar sin plugins.
abstract interface class FileGateway {
  Future<PickedFile?> pick();
  Future<void> share({required String fileName, required List<int> bytes});
}
