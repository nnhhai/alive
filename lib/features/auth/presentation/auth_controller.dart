import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/services/firebase_auth_service.dart';

part 'auth_controller.freezed.dart';
part 'auth_controller.g.dart';

/// State cho authentication
@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _AuthState;
}

/// Controller quản lý authentication
@riverpod
class AuthController extends _$AuthController {
  @override
  AuthState build() {
    return const AuthState();
  }

  /// Đăng ký tài khoản mới
  Future<bool> register({
    required String email,
    required String password,
  }) async {
    state = const AuthState(isLoading: true);
    try {
      final authService = ref.read(firebaseAuthServiceProvider);
      await authService.registerWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = const AuthState(isLoading: false);
      return true;
    } catch (e) {
      state = AuthState(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Đăng nhập
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState(isLoading: true);
    try {
      final authService = ref.read(firebaseAuthServiceProvider);
      await authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = const AuthState(isLoading: false);
      return true;
    } catch (e) {
      state = AuthState(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Đăng xuất
  Future<void> logout() async {
    state = const AuthState(isLoading: true);
    try {
      final authService = ref.read(firebaseAuthServiceProvider);
      await authService.signOut();
      state = const AuthState(isLoading: false);
    } catch (e) {
      state = AuthState(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }
}
