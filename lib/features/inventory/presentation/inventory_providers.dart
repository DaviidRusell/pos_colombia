import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/inventory_repository_impl.dart';
import '../domain/inventory_repository.dart';
import '../domain/inventory_usecases.dart';
import '../domain/stock_movement.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepositoryImpl(ref.watch(databaseProvider)),
);

final registerMovementProvider = Provider(
  (ref) => RegisterMovement(ref.watch(inventoryRepositoryProvider)),
);

final movementsProvider = StreamProvider<List<StockMovement>>(
  (ref) => ref.watch(inventoryRepositoryProvider).watchHistory(),
);
