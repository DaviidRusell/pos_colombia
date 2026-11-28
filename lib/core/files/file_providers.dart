import 'package:flutter_riverpod/flutter_riverpod.dart';


import 'file_gateway.dart';
import 'system_file_gateway.dart';

final fileGatewayProvider = Provider<FileGateway>((ref) => SystemFileGateway());
