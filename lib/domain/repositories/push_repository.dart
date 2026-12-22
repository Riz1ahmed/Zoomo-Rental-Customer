import '../entities/push_message.dart';

abstract interface class PushRepository {
  Future<void> initialize({
    required void Function(PushMessage) onMessage,
    required void Function(Map<String, dynamic>) onTap,
    required void Function(String) onTokenRefresh,
  });
  Future<Map<String, dynamic>?> initialPayload();
  Future<bool> requestPermission();
  Future<bool> isPermissionGranted();
  Future<String?> getToken();
  Future<void> saveToken(
      String clientId, String token, bool Function() isCurrent);
  Future<void> disableDevice();
  Future<void> clearToken();
  Future<void> cancelAll();
  Future<void> show(PushMessage message);
}
