import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../models/user_model.dart';

class AuthLocalDataSource {
  final LocalStorageService _storage;

  AuthLocalDataSource(this._storage);

  Future<void> saveToken(String token) => _storage.saveAuthToken(token);

  Future<String?> getToken() => _storage.getAuthToken();

  Future<void> clearToken() => _storage.clearAuthToken();

  Future<void> saveUser(UserModel user) =>
      _storage.saveJson(AppConstants.userSessionKey, user.toJson());

  UserModel? getCachedUser() {
    final json = _storage.getJson(AppConstants.userSessionKey);
    if (json == null) return null;
    try {
      return UserModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearUser() => _storage.remove(AppConstants.userSessionKey);
}
