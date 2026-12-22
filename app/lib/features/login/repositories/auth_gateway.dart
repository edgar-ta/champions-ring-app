import '../models/login_credentials.dart';

/// Abstracción de autenticación para desacoplar ViewModels de Firebase Auth.
abstract interface class AuthGateway {
  Future<void> signIn(LoginCredentials credentials);
  Future<void> recoverPassword(String email);
  Future<void> signOut();
}
