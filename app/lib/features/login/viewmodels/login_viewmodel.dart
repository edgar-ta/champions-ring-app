import 'package:flutter/foundation.dart';

import '../models/login_credentials.dart';
import '../repositories/auth_gateway.dart';
import '../services/auth_service.dart';

/// ViewModel de inicio de sesión y recuperación de contraseña.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({AuthGateway? authGateway})
    : _authGateway = authGateway ?? AuthService();

  final AuthGateway _authGateway;

  bool _isLoading = false;
  bool _hidePassword = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get hidePassword => _hidePassword;
  String? get errorMessage => _errorMessage;

  void togglePasswordVisibility() {
    _hidePassword = !_hidePassword;
    notifyListeners();
  }

  /// Ejecuta el comando de inicio de sesión. Devuelve `true` si tuvo éxito.
  Future<bool> logIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authGateway.signIn(
        LoginCredentials(email: email, password: password),
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.mensaje;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Ejecuta el comando de recuperación de contraseña.
  /// Devuelve un mensaje de error si falla, o `null` si el correo fue enviado.
  Future<String?> recoverPassword(String email) async {
    final validationError = LoginCredentials.validateEmail(email);
    if (validationError != null) {
      return 'Escribe tu correo para enviarte el enlace de recuperación';
    }

    try {
      await _authGateway.recoverPassword(email);
      return null;
    } on AuthException catch (e) {
      return e.mensaje;
    }
  }
}
