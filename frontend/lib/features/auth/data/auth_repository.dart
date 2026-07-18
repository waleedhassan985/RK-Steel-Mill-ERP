import 'auth_models.dart';

abstract class AuthRepository {
  Future<AuthSession> login({required String username, required String password});
  Future<void> logout({required String accessToken});
}
