import 'issuer_profile.dart';
import 'printer_config.dart';

abstract interface class SettingsRepository {
  Future<IssuerProfile> loadIssuer();
  Future<void> saveIssuer(IssuerProfile profile);
  Future<PrinterConfig> loadPrinter();
  Future<void> savePrinter(PrinterConfig config);
}
