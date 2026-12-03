abstract final class AppRoutes {
  static const root = '/';
  static const login = '/login';
  static const register = '/registro';
  static const home = '/inicio';
  static const profile = '/perfil';
  static const documents = '/documentos';
  static const store = '/tienda';
  static const purchases = '/compras';
}

const _knownPaths = {
  AppRoutes.register,
  AppRoutes.home,
  AppRoutes.profile,
  AppRoutes.documents,
  AppRoutes.store,
  AppRoutes.purchases,
};

String? safeInternalDestination(String? destination) {
  if (destination == null) return null;

  final uri = Uri.tryParse(destination);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      !uri.path.startsWith('/') ||
      !_knownPaths.contains(uri.path)) {
    return null;
  }

  return uri.toString();
}
