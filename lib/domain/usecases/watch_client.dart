import '../entities/client_model.dart';
import '../repositories/customer_repository.dart';

class WatchClient {
  final ClientRepository repository;
  const WatchClient(this.repository);
  Stream<ClientModel?> call(String id) => repository.watchClient(id);
}
