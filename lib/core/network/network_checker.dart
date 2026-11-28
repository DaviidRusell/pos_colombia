import 'package:connectivity_plus/connectivity_plus.dart';

abstract interface class NetworkChecker {
  Future<bool> get isOnline;
}

/// Indica si el equipo tiene alguna red. No garantiza que haya internet real:
/// si el proveedor no responde, la factura queda en error y se reintenta.
class ConnectivityNetworkChecker implements NetworkChecker {
  ConnectivityNetworkChecker([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();
  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async {
    final results = await _connectivity.checkConnectivity();
    return !results.contains(ConnectivityResult.none);
  }
}
