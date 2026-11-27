import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network_checker.dart';

final networkCheckerProvider = Provider<NetworkChecker>(
  (ref) => ConnectivityNetworkChecker(),
);
