import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../data/settings_repository_impl.dart';
import '../domain/settings_repository.dart';
import '../domain/settings_usecases.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(ref.watch(databaseProvider)),
);

final saveIssuerProvider = Provider(
  (ref) => SaveIssuerProfile(ref.watch(settingsRepositoryProvider)),
);
