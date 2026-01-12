import '../../core/utils/result.dart';
import '../repositories/pasture_repository.dart';

class DownloadPastureData {
  final PastureRepository repository;

  DownloadPastureData(this.repository);

  Future<Result<void>> call() async {
    return await repository.downloadPastureData();
  }
}

