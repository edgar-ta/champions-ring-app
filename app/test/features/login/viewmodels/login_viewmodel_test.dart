import 'package:champions_ring_app/features/login/models/login_credentials.dart';
import 'package:champions_ring_app/features/login/repositories/auth_gateway.dart';
import 'package:champions_ring_app/features/login/services/auth_service.dart';
import 'package:champions_ring_app/features/login/viewmodels/login_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthGateway implements AuthGateway {
  bool shouldThrowOnLogin = false;
  bool shouldThrowOnRecover = false;
  String? lastRecoveredEmail;
  LoginCredentials? lastLoginCredentials;

  @override
  Future<void> signIn(LoginCredentials credentials) async {
    lastLoginCredentials = credentials;
    if (shouldThrowOnLogin) {
      throw const AuthException('Correo o contraseña incorrectos.');
    }
  }

  @override
  Future<void> recoverPassword(String email) async {
    lastRecoveredEmail = email;
    if (shouldThrowOnRecover) {
      throw const AuthException('No se pudo enviar el correo.');
    }
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  group('LoginViewModel', () {
    test('togglePasswordVisibility alterna hidePassword y notifica', () {
      final vm = LoginViewModel(authGateway: _FakeAuthGateway());
      var notifications = 0;
      vm.addListener(() => notifications++);

      expect(vm.hidePassword, isTrue);
      vm.togglePasswordVisibility();
      expect(vm.hidePassword, isFalse);
      expect(notifications, 1);
    });

    test('logIn devuelve true cuando AuthGateway tiene éxito', () async {
      final fake = _FakeAuthGateway();
      final vm = LoginViewModel(authGateway: fake);

      final result = await vm.logIn(
        email: 'user@example.com',
        password: 'ValidPassword1!',
      );

      expect(result, isTrue);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, isNull);
      expect(fake.lastLoginCredentials?.email, 'user@example.com');
    });

    test('logIn captura AuthException y expone errorMessage', () async {
      final fake = _FakeAuthGateway()..shouldThrowOnLogin = true;
      final vm = LoginViewModel(authGateway: fake);

      final result = await vm.logIn(
        email: 'user@example.com',
        password: 'wrong-password',
      );

      expect(result, isFalse);
      expect(vm.isLoading, isFalse);
      expect(vm.errorMessage, 'Correo o contraseña incorrectos.');
      expect(fake.lastLoginCredentials?.email, 'user@example.com');
    });

    test('recoverPassword valida correo antes de llamar al servicio', () async {
      final fake = _FakeAuthGateway();
      final vm = LoginViewModel(authGateway: fake);

      final error = await vm.recoverPassword('correo-invalido');

      expect(
        error,
        'Escribe tu correo para enviarte el enlace de recuperación',
      );
      expect(fake.lastRecoveredEmail, isNull);
    });

    test('recoverPassword retorna null cuando tiene éxito', () async {
      final fake = _FakeAuthGateway();
      final vm = LoginViewModel(authGateway: fake);

      final error = await vm.recoverPassword('ana@example.com');

      expect(error, isNull);
      expect(fake.lastRecoveredEmail, 'ana@example.com');
    });
  });
}
