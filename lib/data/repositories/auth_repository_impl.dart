import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../datasources/local/auth_local_data_source.dart';
import '../datasources/remote/auth_remote_data_source.dart';
import '../mappers/user_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    final cached = _local.getCachedUser();
    if (cached != null) {
      return Success(cached.toEntity());
    }
    return ensureSession();
  }

  @override
  Future<Result<UserEntity>> ensureSession() async {
    try {
      final existingToken = await _local.getToken();
      if (existingToken == null || existingToken.isEmpty) {
        await _local.saveToken('rf_mock_jwt_token_2026');
      }
      final userModel = await _remote.fetchCurrentUser();
      await _local.saveUser(userModel);
      return Success(userModel.toEntity());
    } on AppException catch (e) {
      final cached = _local.getCachedUser();
      if (cached != null) {
        return Success(cached.toEntity());
      }
      return ErrorResult(_mapException(e));
    } catch (e) {
      return ErrorResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _local.clearToken();
      await _local.clearUser();
      return const Success(null);
    } catch (e) {
      return const ErrorResult(CacheFailure());
    }
  }

  Failure _mapException(AppException e) {
    return switch (e) {
      NetworkException() => NetworkFailure(e.message),
      TimeoutException() => TimeoutFailure(e.message),
      UnauthorizedException() => UnauthorizedFailure(e.message),
      UnexpectedResponseException() => UnexpectedResponseFailure(e.message),
      InvalidRideStateException() => InvalidStateFailure(e.message),
      CacheException() => CacheFailure(e.message),
      ServerException() => ServerFailure(e.message, code: e.statusCode),
    };
  }
}
