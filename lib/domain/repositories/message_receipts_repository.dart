abstract interface class MessageReceiptsRepository {
  Future<Set<String>> load(String clientId);
  Future<void> save(String clientId, Set<String> ids);
}
