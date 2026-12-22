abstract interface class SessionRepository {
  String? get clientId;
  String? get lastUsername;
  bool get isLoggedIn;
  Future<void> init();
  Future<void> login(String id, {String? username});
  Future<void> logout({String? username});
  Future<void> rememberUsername(String username);
}
