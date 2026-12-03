import 'package:champions_ring_app/core/navigation/app_router.dart';
import 'package:champions_ring_app/core/navigation/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appAuthRedirect', () {
    test(
      'redirects unauthenticated deep links to login and preserves path',
      () {
        final redirect = appAuthRedirect(
          isAuthenticated: false,
          location: Uri.parse('${AppRoutes.documents}?source=shared'),
        );

        expect(
          Uri.parse(redirect!).queryParameters['from'],
          '${AppRoutes.documents}?source=shared',
        );
      },
    );

    test('converts custom-scheme deep links to an internal return path', () {
      final redirect = appAuthRedirect(
        isAuthenticated: false,
        location: Uri.parse('championsring://app/perfil?tab=contacto'),
      );

      expect(
        Uri.parse(redirect!).queryParameters['from'],
        '${AppRoutes.profile}?tab=contacto',
      );
    });

    test('returns an authenticated user to the requested internal route', () {
      final redirect = appAuthRedirect(
        isAuthenticated: true,
        location: Uri.parse('${AppRoutes.login}?from=%2Fperfil'),
      );

      expect(redirect, AppRoutes.profile);
    });

    test('sends authenticated login visits to home by default', () {
      expect(
        appAuthRedirect(
          isAuthenticated: true,
          location: Uri.parse(AppRoutes.login),
        ),
        AppRoutes.home,
      );
    });

    test('keeps registration public', () {
      expect(
        appAuthRedirect(
          isAuthenticated: false,
          location: Uri.parse(AppRoutes.register),
        ),
        isNull,
      );
    });
  });

  group('safeInternalDestination', () {
    test('preserves known internal routes and query parameters', () {
      expect(
        safeInternalDestination('${AppRoutes.profile}?tab=contacto'),
        '${AppRoutes.profile}?tab=contacto',
      );
    });

    test('rejects external, protocol-relative, and unknown destinations', () {
      expect(safeInternalDestination('https://example.com'), isNull);
      expect(safeInternalDestination('//example.com/perfil'), isNull);
      expect(safeInternalDestination('/ruta-desconocida'), isNull);
      expect(safeInternalDestination(AppRoutes.login), isNull);
    });
  });
}
