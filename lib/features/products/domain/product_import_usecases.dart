import '../../../core/errors/app_exception.dart';
import 'product_csv.dart';
import 'product_import.dart';
import 'product_import_repository.dart';
import 'product_repository.dart';

class ExportProductsCsv {
  const ExportProductsCsv(this._repository);
  final ProductRepository _repository;

  Future<String> call({bool bom = true}) async =>
      ProductCsv.encode(await _repository.listAll(), bom: bom);
}

class PlanProductImport {
  const PlanProductImport(this._repository);
  final ProductRepository _repository;

  Future<ImportPlan> call(String csv, {required bool updateExisting}) async {
    final parse = ProductCsv.parse(csv);
    final existing = await _repository.listAll();
    return buildImportPlan(parse, existing, updateExisting: updateExisting);
  }
}

class ApplyProductImport {
  const ApplyProductImport(this._repository);
  final ProductImportRepository _repository;

  Future<void> call(ImportPlan plan) {
    if (!plan.hasChanges) {
      throw const ValidationException('No hay cambios para importar');
    }
    return _repository.apply(plan);
  }
}
