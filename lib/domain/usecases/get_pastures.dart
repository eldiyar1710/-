import '../../core/utils/result.dart';
import '../entities/pasture.dart';
import '../repositories/pasture_repository.dart';

class GetPastures {
  final PastureRepository repository;

  GetPastures(this.repository);

  Future<Result<List<Pasture>>> call() async {
    return await repository.getPastures();
  }
}

