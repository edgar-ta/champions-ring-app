import 'package:champions_ring_app/core/navigation/drawer_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('closes the drawer before navigating to the selected route', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/inicio',
      routes: [
        ShellRoute(
          builder: (context, state, child) => Scaffold(
            drawer: Drawer(
              child: Builder(
                builder: (drawerContext) => ListTile(
                  title: const Text('Ir al perfil'),
                  onTap: () => navigateFromDrawer(drawerContext, '/perfil'),
                ),
              ),
            ),
            body: Row(
              children: [
                Builder(
                  builder: (context) => IconButton(
                    tooltip: 'Abrir menú',
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
          routes: [
            GoRoute(
              path: '/inicio',
              builder: (context, state) => const Text('Inicio'),
            ),
            GoRoute(
              path: '/perfil',
              builder: (context, state) => const Text('Perfil'),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.byTooltip('Abrir menú'));
    await tester.pumpAndSettle();

    final scaffold = tester.state<ScaffoldState>(find.byType(Scaffold));
    expect(scaffold.isDrawerOpen, isTrue);

    await tester.tap(find.text('Ir al perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Perfil'), findsOneWidget);
    expect(scaffold.isDrawerOpen, isFalse);
  });
}
