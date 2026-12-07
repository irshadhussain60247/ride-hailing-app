import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/auth/get_current_user_usecase.dart';
import '../../domain/usecases/usecase.dart';
import '../states/auth_state.dart';

class AuthViewModel extends StateNotifier<AuthState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  AuthViewModel(this._getCurrentUserUseCase) : super(const AuthState());

  Future<bool> initializeSession() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getCurrentUserUseCase(const NoParams());
    return result.fold(
      onFailure: (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
        return false;
      },
      onSuccess: (user) {
        state = state.copyWith(
          isLoading: false,
          user: user,
          clearError: true,
        );
        return true;
      },
    );
  }
}
