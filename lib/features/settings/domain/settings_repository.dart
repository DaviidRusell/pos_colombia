import 'issuer_profile.dart';

abstract interface class SettingsRepository {
  Future<IssuerProfile> loadIssuer();
  Future<void> saveIssuer(IssuerProfile profile);
}
