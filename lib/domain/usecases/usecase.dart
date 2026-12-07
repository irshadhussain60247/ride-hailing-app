import '../../core/errors/failures.dart';

/// Base UseCase contract for Clean Architecture.
abstract class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

class NoParams {
  const NoParams();
}
