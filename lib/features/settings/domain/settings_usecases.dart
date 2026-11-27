import '../../../core/errors/app_exception.dart';
import 'issuer_profile.dart';
import 'settings_repository.dart';

class SaveIssuerProfile {
  const SaveIssuerProfile(this._repository);
  final SettingsRepository _repository;

  Future<void> call(IssuerProfile p) {
    if (p.name.trim().isEmpty) {
      throw const ValidationException('La razón social es obligatoria');
    }
    if (!RegExp(r'^\d{5,15}(-\d)?$').hasMatch(p.nit.trim())) {
      throw const ValidationException(
        'El NIT no es válido. Ejemplo: 900123456-7',
      );
    }
    final email = p.email.trim();
    if (email.isNotEmpty && !email.contains('@')) {
      throw const ValidationException('El correo no es válido');
    }
    return _repository.saveIssuer(p);
  }
}
