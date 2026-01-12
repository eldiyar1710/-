import '../../core/utils/result.dart';
import '../repositories/pasture_repository.dart';

class CheckOfflineData {
  final PastureRepository repository;

  CheckOfflineData(this.repository);

  Future<Result<bool>> call() async {
    return await repository.checkOfflineData();
  }
}

