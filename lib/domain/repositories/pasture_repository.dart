import '../../core/utils/result.dart';
import '../entities/pasture.dart';

abstract class PastureRepository {
  Future<Result<List<Pasture>>> getPastures();
  Future<Result<void>> downloadPastureData();
  Future<Result<bool>> checkOfflineData();
}

