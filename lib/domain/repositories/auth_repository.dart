import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';

/// Repository contract for authentication and rider session management.
abstract class AuthRepository {
  Future<Result<UserEntity>> getCurrentUser();
  Future<Result<UserEntity>> ensureSession();
  Future<Result<void>> logout();
}
