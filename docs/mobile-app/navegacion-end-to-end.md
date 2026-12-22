# Navegación End-to-End de la App (`app/`)

Versión 1.0.0

Este documento describe el flujo completo de navegación de la aplicación Flutter usando `GoRouter` (`app/lib/core/navigation/`), incluyendo guardas de autenticación, shell compartida, navegación móvil/escritorio y deep links.

---

## 1. Mapa de Rutas

Definidas en `app/lib/core/navigation/app_routes.dart` (`AppRoutes`) y configuradas en `app/lib/core/navigation/app_router.dart` (`createAppRouter`):

| Ruta | Constante | Pantalla | Acceso | Shell (`HomeScreen`) |
| :--- | :--- | :--- | :--- | :--- |
| `/` | `AppRoutes.root` | Redirección automática | Según sesión | No |
| `/login` | `AppRoutes.login` | `LoginScreen` | Público | No |
| `/registro` | `AppRoutes.register` | `InscriptionScreen` | Público | No |
| `/inicio` | `AppRoutes.home` | Dashboard dentro de `HomeScreen` | Requiere sesión | Sí |
| `/perfil` | `AppRoutes.profile` | `ProfileScreen` | Requiere sesión | Sí |
| `/documentos` | `AppRoutes.documents` | `DocumentsScreen` | Requiere sesión | Sí |
| `/tienda` | `AppRoutes.store` | `SectionPlaceholder` | Requiere sesión | Sí |
| `/compras` | `AppRoutes.purchases` | `SectionPlaceholder` | Requiere sesión | Sí |

---

## 2. Diagrama de Flujo End-to-End

```mermaid
flowchart TD
    Start(["Inicio de la App / Deep Link"]) --> AuthCheck{"¿Usuario autenticado?<br/>(FirebaseAuth.currentUser != null)"}

    AuthCheck -->|"No y ruta = /"| Login["/login"]
    AuthCheck -->|"No y ruta protegida"| LoginFrom["/login?from=<ruta_original>"]
    AuthCheck -->|"No y ruta = /registro"| Register["/registro (Wizard)"]

    AuthCheck -->|"Sí y ruta = / o /login"| SafeDest{"¿Parámetro 'from' válido<br/>en _knownPaths?"}
    SafeDest -->|"Sí"| TargetRoute["Navega a destino 'from'"]
    SafeDest -->|"No"| Home["/inicio (Shell HomeScreen)"]

    Login -->|"Login exitoso"| SafeDest
    Login -->|"Tap en 'Regístrate'"| Register
    Register -->|"Volver / Finalizar"| Login

    subgraph Shell["ShellRoute (HomeScreen)"]
        Home
        Profile["/perfil (ProfileScreen)"]
        Documents["/documentos (DocumentsScreen)"]
        Store["/tienda (Placeholder)"]
        Purchases["/compras (Placeholder)"]
    end

    TargetRoute --> Shell
    Shell -->|"Cerrar sesión (signOut)"| Login
```

---

## 3. Reglas de Redirección y Seguridad (`appAuthRedirect`)

1. **Refresco reactivo:** `createAppRouter()` escucha `FirebaseAuth.authStateChanges()` mediante `_AuthRefreshListenable`. Al iniciar o cerrar sesión, el router reevalúa automáticamente la ruta actual.
2. **Ruta raíz (`/`):** Redirige a `/inicio` si hay sesión activa, o a `/login` si no la hay.
3. **Protección de rutas privadas (`_protectedPaths`):** Si un usuario sin sesión intenta abrir `/inicio`, `/perfil`, `/documentos`, `/tienda` o `/compras` (por URL o deep link), se redirige a `/login?from=<destino_codificado>`.
4. **Prevención de Open Redirect (`safeInternalDestination`):** Al volver del login, `safeInternalDestination()` rechaza URLs con esquema (`https://`), autoridad/host o rutas fuera de `_knownPaths`. Si no es válida, cae por defecto en `/inicio`.
5. **Rutas inexistentes (404):** `errorBuilder` muestra el mensaje `"No encontramos la página <path>."`.

---

## 4. Navegación dentro de `HomeScreen` (Desktop vs Móvil)

- **Desktop (`width >= 800px`):** Muestra la barra lateral fija (`width: 265`) con acceso directo a todas las secciones y el botón de cerrar sesión.
- **Móvil (`width < 800px`):** Oculta la barra lateral fija, muestra `AppBar` con icono de menú y abre un `Drawer`. Al tocar una opción, `navigateFromDrawer(context, path)` (`app/lib/core/navigation/drawer_navigation.dart`) cierra el `Drawer` si está abierto y ejecuta `context.go(path)`.
- **Cierre de sesión:** `HomeViewModel.signOut()` delega en `SessionRepository.signOut()` y navega a `/login`.

---

## 5. Deep Links y Web

- **Móvil (provisional):** Esquema personalizado `championsring://app/<ruta>` configurado en `AndroidManifest.xml` (Android) e `Info.plist` (iOS). Ejemplos: `championsring://app/perfil`, `championsring://app/registro`.
- **Web:** Estrategia hash predeterminada de Flutter Web (ej. `https://<dominio>/#/perfil`).
- **Referencia técnica:** Para detalles sobre cómo agregar nuevas rutas, consulta `docs/dev-team/integracion-go-router-deep-links.md`.
