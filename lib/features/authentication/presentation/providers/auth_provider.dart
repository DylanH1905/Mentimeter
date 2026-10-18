import 'package:mentimeter/core/storage/token_storage_provider.dart';
import 'package:mentimeter/features/authentication/data/api/auth_api.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';
import 'package:mentimeter/features/authentication/domain/entities/auth_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthState build() => const AuthState();

  Future<void> restoreSession() async {
    try {
      final storage = ref.read(tokenStorageProvider);
      final token = await storage.getToken();
      final expiresAt = await storage.getExpiresAt();

      if (token == null ||
          token.isEmpty ||
          expiresAt == null ||
          !expiresAt.isAfter(DateTime.now().toUtc())) {
        await storage.clearSession();
        state = const AuthState(isAuthenticated: false, isLoading: false);
        return;
      }

      try {
        final userJson = await AuthApi().getCurrentUser(token);

        // Kiểm tra token vẫn còn hạn sau khi gọi API.
        if (!expiresAt.isAfter(DateTime.now().toUtc())) {
          await storage.clearSession();
          state = const AuthState(isAuthenticated: false, isLoading: false);
          return;
        }

        final auth = AuthModel.fromJson({
          'token': token,
          'expiresAt': expiresAt.toUtc().toIso8601String(),
          'user': userJson,
        });

        state = AuthState(user: auth, isAuthenticated: true, isLoading: false);
      } catch (_) {
        await storage.clearSession();

        state = const AuthState(isAuthenticated: false, isLoading: false);
      }
    } catch (_) {
      state = const AuthState(isAuthenticated: false, isLoading: false);
    }
  }

  Future<void> loginSuccess(AuthModel auth) async {
    await ref
        .read(tokenStorageProvider)
        .saveSession(
          token: auth.token,
          expiresAt:
              auth.tokenExpiration ??
              DateTime.now().toUtc().add(const Duration(hours: 1)),
        );

    state = AuthState(user: auth, isAuthenticated: true, isLoading: false);
  }

  Future<void> logout() async {
    await ref.read(tokenStorageProvider).clearSession();

    state = const AuthState(isAuthenticated: false, isLoading: false);
  }
}
