enum ScaleConnection { disconnected, connecting, connected }

/// Peso leído, siempre en gramos (entero). [stable] indica que ya no oscila.
class ScaleReading {
  const ScaleReading({required this.grams, required this.stable});
  final int grams;
  final bool stable;
}

class ScaleSnapshot {
  const ScaleSnapshot({
    this.connection = ScaleConnection.disconnected,
    this.reading,
  });

  final ScaleConnection connection;
  final ScaleReading? reading;

  bool get isConnected => connection == ScaleConnection.connected;
}
