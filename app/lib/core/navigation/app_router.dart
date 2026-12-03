import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/screens/documents_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/profile_screen.dart';
import '../../features/inscription/screens/inscription_screen.dart';
import '../../features/login/screens/login_screen.dart';
import 'app_routes.dart';

const _protectedPaths = {
  AppRoutes.home,
  AppRoutes.profile,
  AppRoutes.documents,
  AppRoutes.store,
  AppRoutes.purchases,
};

String? appAuthRedirect({
  required bool isAuthenticated,
  required Uri location,
}) {
  if (location.path == AppRoutes.root) {
    return isAuthenticated ? AppRoutes.home : AppRoutes.login;
  }

  if (!isAuthenticated && _protectedPaths.contains(location.path)) {
    final destination = Uri(
      path: location.path,
      query: location.hasQuery ? location.query : null,
      fragment: location.hasFragment ? location.fragment : null,
    ).toString();
    return '${AppRoutes.login}?from=${Uri.encodeQueryComponent(destination)}';
  }

  if (isAuthenticated && location.path == AppRoutes.login) {
    return safeInternalDestination(location.queryParameters['from']) ??
        AppRoutes.home;
  }

  return null;
}

GoRouter createAppRouter({FirebaseAuth? auth}) {
  final firebaseAuth = auth ?? FirebaseAuth.instance;
  final authRefresh = _AuthRefreshListenable(firebaseAuth);

  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: authRefresh,
    redirect: (context, state) => appAuthRedirect(
      isAuthenticated: firebaseAuth.currentUser != null,
      location: state.uri,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const InscriptionScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppRoutes.documents,
            builder: (context, state) => const DocumentsScreen(),
          ),
          GoRoute(
            path: AppRoutes.store,
            builder: (context, state) => const SectionPlaceholder(
              title: 'Tienda y equipamiento',
              description: 'Aquí podrás consultar los artículos disponibles del gimnasio.',
              icon: Icons.shopping_bag_outlined,
            ),
          ),
          GoRoute(
            path: AppRoutes.purchases,
            builder: (context, state) => const SectionPlaceholder(
              title: 'Mis compras',
              description: 'Aquí podrás consultar el estado y el historial de tus pedidos.',
              icon: Icons.receipt_long_outlined,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('No encontramos la página ${state.uri.path}.')),
    ),
  );
}

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(FirebaseAuth auth) {
    auth.authStateChanges().listen((_) => notifyListeners());
  }
}
