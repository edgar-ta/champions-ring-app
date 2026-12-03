# Integración de GoRouter y deep links

## Alcance

La app usa `MaterialApp.router` y GoRouter para que las secciones del menú
lateral tengan rutas propias, se puedan abrir mediante un enlace y mantengan
el menú como parte de una misma shell. También se integró el flujo de registro
de miembros como una ruta pública.

## Dónde vive el código y cómo está estructurado

- `app/lib/main.dart` inicializa Firebase, crea el router con
  `createAppRouter()` y entrega su configuración a `MaterialApp.router`.
- `app/lib/core/navigation/app_routes.dart` centraliza los paths en
  `AppRoutes`. También contiene `safeInternalDestination`, que valida los
  destinos internos permitidos al volver del login.
- `app/lib/core/navigation/app_router.dart` construye el `GoRouter`: ubicación
  inicial, actualización al cambiar `FirebaseAuth`, redirecciones de
  autenticación, rutas públicas, shell privada y pantalla de error.
- Las rutas `/login` y `/registro` están fuera de la shell. Las secciones
  autenticadas están dentro de `ShellRoute`, cuya pantalla compartida es
  `HomeScreen`; la pantalla específica de cada sección se entrega como `child`.
- `app/lib/features/home/screens/home_screen.dart` muestra la shell, el menú
  lateral y el dashboard. Los elementos del menú y los accesos rápidos
  navegan usando los paths de `AppRoutes`.
- `app/lib/core/navigation/drawer_navigation.dart` cierra el drawer móvil y
  luego navega a la ruta elegida.

## Rutas

| Ruta | Pantalla | Acceso |
| --- | --- | --- |
| `/login` | Inicio de sesión | Público |
| `/registro` | Wizard de registro de miembros | Público |
| `/inicio` | Inicio / resumen | Requiere sesión |
| `/perfil` | Mi perfil | Requiere sesión |
| `/documentos` | Documentos oficiales | Requiere sesión |
| `/tienda` | Tienda y equipamiento | Requiere sesión |
| `/compras` | Mis compras | Requiere sesión |
| `/` | Redirección a inicio o login | Según sesión |

El menú lateral y los accesos rápidos usan las mismas rutas. Por ejemplo, al
seleccionar “Mi perfil”, la URL cambia a `/perfil` y se puede compartir o
abrir directamente.

Al seleccionar una opción desde el drawer móvil, `navigateFromDrawer` cierra
el `Scaffold` antes de cambiar la ruta. El callback recibe el contexto de la
opción dentro del drawer para localizar el `Scaffold` correcto.

## Autenticación y retorno

GoRouter consulta `FirebaseAuth.currentUser` y se refresca con
`FirebaseAuth.authStateChanges()`. Si se abre una ruta privada sin sesión, la
app dirige a `/login` y conserva el destino en el parámetro `from`. Después de
un inicio de sesión correcto, vuelve a esa ruta. Si no había destino, va a
`/inicio`.

El valor de retorno se valida: solo se aceptan rutas conocidas de la propia
app. Se rechazan URLs externas y rutas desconocidas, evitando redirecciones
abiertas. `/registro` no requiere iniciar sesión.

## Cómo añadir una ruta

1. **Declara el path** en `app/lib/core/navigation/app_routes.dart` como una
   constante de `AppRoutes`, por ejemplo `static const settings = '/ajustes';`.
2. **Clasifica el acceso** en `app/lib/core/navigation/app_router.dart`:
   - Para una pantalla pública, añade un `GoRoute` al nivel raíz, junto a
     `/login` y `/registro`.
   - Para una pantalla privada que comparte menú y layout, añade el path a
     `_protectedPaths` y agrega su `GoRoute` dentro de `ShellRoute.routes`.
   - Añade el path a `_knownPaths` en `app_routes.dart` si debe poder usarse
     como destino seguro al volver del login.
3. **Asocia la pantalla** en el `builder` de la ruta. Por ejemplo:

   ```dart
   GoRoute(
     path: AppRoutes.settings,
     builder: (context, state) => const SettingsScreen(),
   ),
   ```

4. **Si debe aparecer en el menú lateral**, añade su `_MenuOption` a la lista
   `_options` de `HomeScreen` y agrega `_buildMenuItem` en la sección visual
   correspondiente. Usa `AppRoutes.settings` como path. Ese handler ya cierra
   el drawer móvil antes de navegar.
5. **Si debe aparecer como acceso rápido**, agrega la acción correspondiente
   al grid de `_DashboardContent` y navega con `context.go(AppRoutes.settings)`.
6. **Prueba la ruta y su acceso** en `app/test/core/navigation/app_router_test.dart`.
   Si cambia la navegación del drawer, cubre también el cierre en
   `app/test/core/navigation/drawer_navigation_test.dart`.

Las rutas con parámetros, por ejemplo `/miembro/:id`, requieren además ampliar
`safeInternalDestination` para aceptar de forma segura ese patrón; actualmente
solo acepta los paths exactos incluidos en `_knownPaths`. Añade pruebas para
validar tanto el retorno autenticado como el rechazo de destinos externos.

## Deep links nativos provisionales

Como el dominio HTTPS de producción todavía está por definirse, se configuró
el esquema personalizado `championsring://app`. Ejemplos:

- `championsring://app/inicio`
- `championsring://app/perfil`
- `championsring://app/documentos`
- `championsring://app/tienda`
- `championsring://app/compras`
- `championsring://app/registro`

El filtro de Android está en
`app/android/app/src/main/AndroidManifest.xml`; el esquema de URL de iOS, en
`app/ios/Runner/Info.plist`. GoRouter recibe la ruta y aplica las mismas
reglas de autenticación, incluso al iniciar la app desde un enlace.

El esquema personalizado es provisional y no verifica la propiedad de la app.
Cuando se elija un dominio HTTPS, para habilitar Android App Links e iOS
Universal Links habrá que reemplazar o complementar el esquema y publicar
`assetlinks.json` y `apple-app-site-association` con el dominio y los
identificadores/firma definitivos de las plataformas. No se configuraron esos
archivos porque el dominio aún no está definido.

En Flutter Web, con la estrategia hash predeterminada, por ejemplo:
`https://<dominio>/#/perfil`. El hosting debe servir la aplicación Flutter
para la URL base.

## Archivos principales

- `app/lib/core/navigation/app_routes.dart`: nombres de rutas compartidos.
- `app/lib/core/navigation/app_router.dart`: tabla de rutas, shell y guardas
  de autenticación.
- `app/lib/core/navigation/drawer_navigation.dart`: cierre del drawer al
  navegar desde una opción.
- `app/lib/main.dart`: inicialización de `MaterialApp.router` después de
  Firebase.
- `app/lib/features/home/screens/home_screen.dart`: navegación del menú y
  contenido de la shell.
- `app/test/core/navigation/app_router_test.dart`: pruebas de guardas y
  validación de destinos.

## Verificación

Desde `app/`:

```shell
flutter test test/core/navigation/app_router_test.dart
flutter test test/core/navigation/drawer_navigation_test.dart
flutter analyze
```
