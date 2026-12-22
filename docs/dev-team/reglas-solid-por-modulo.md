# Reglas SOLID por Módulo (`app/`)

Versión 1.0.0

Este documento define cómo se aplican los cinco principios **SOLID** en cada módulo de `app/lib/` y qué reglas deben cumplir los nuevos cambios o Pull Requests.

---

## 1. Principios Generales

- **S — Single Responsibility (SRP):** Una pantalla (`Screen`) solo orquesta UI; los widgets complejos van en `widgets/`, el estado de vista en `viewmodels/` y el acceso a datos en `repositories/`.
- **O — Open/Closed (OCP):** Extender comportamientos mediante nuevas implementaciones de interfaces (`repositories/`), evitando `switch` rígidos en servicios o ViewModels.
- **L — Liskov Substitution (LSP):** Los contratos abstractos deben usar modelos de dominio o `void` en lugar de tipos concretos de SDKs externos (como `firebase_auth.User`) para que los *fakes* y otras implementaciones sean 100% sustituibles.
- **I — Interface Segregation (ISP):** Preferir interfaces pequeñas y específicas por caso de uso (lectura de dashboard, lectura de documentos, sesión) antes que un repositorio gigante.
- **D — Dependency Inversion (DIP):** Los ViewModels y servicios deben depender de abstracciones (`abstract interface class` / `abstract class`) inyectables por constructor, nunca de `FirebaseFirestore.instance` o `FirebaseAuth.instance` directamente.

---

## 2. Reglas y Estado por Módulo

### `core/` (`app/lib/core/`)
- **Regla:** Proveer infraestructura reutilizable (`Result`, `BaseRepository`, `FirestoreInstance`, `AppRoutes`, `AppRouter`) sin lógica de negocio específica de una feature.
- **Estado SOLID:**
  - `BaseRepository` y `FirestoreEntity` cumplen **OCP/SRP** para CRUD uniforme.
  - **Deuda técnica:** `MercadoPagoCheckoutService` usa métodos `static` acoplados a `FirebaseFunctions.instanceFor(...)` y `url_launcher`, y `open()` fija `membershipPlanId = 1`. Migrar a una interfaz inyectable para cumplir **DIP** y **OCP**.

### `login/` (`app/lib/features/login/`)
- **Regla:** Ninguna vista (`LoginScreen`, `LoginForm`) puede importar `firebase_auth` ni instanciar `AuthService` como dependencia obligatoria en su lógica de negocio.
- **Estado SOLID (Cumple):**
  - **SRP:** `LoginScreen` (layout y navegación), `LoginForm` (inputs y validación visual), `LoginViewModel` (estado y comandos), `AuthService` (adaptador Firebase).
  - **DIP + LSP:** `LoginViewModel` depende de `AuthGateway` (`lib/features/login/repositories/auth_gateway.dart`), cuyos métodos retornan `Future<void>`.
  - **Testing:** `test/features/login/viewmodels/login_viewmodel_test.dart` usa `_FakeAuthGateway` sin depender de Firebase.

### `home/` (`app/lib/features/home/`)
- **Regla:** Las pantallas (`HomeScreen`, `ProfileScreen`, `DocumentsScreen`) no importan `cloud_firestore` ni `firebase_auth` ni `FirestoreInstance`.
- **Estado SOLID (Cumple en shell, perfil y documentos):**
  - **ISP + DIP:** `HomeRepository` implementa tres interfaces segregadas (`HomeDashboardRepository`, `DocumentsRepository`, `SessionRepository`) en `lib/features/home/repositories/home_repository.dart`:
    - `HomeViewModel` consume `HomeDashboardRepository` y `SessionRepository`.
    - `DocumentsViewModel` consume `DocumentsRepository` y `SessionRepository`.
    - `ProfileViewModel` consume `ProfileRepository` (`FirebaseProfileRepository`) y un proveedor de UID.
  - **SRP:** `ProfileScreen` delega la UI en `InscriptionStatusBanner` (`widgets/inscription_status_banner.dart`) y `ProfileFormCard` (`widgets/profile_form_card.dart`).
  - **Deuda técnica:** `MembershipService`, `PayButton` y `AutoRenewSection` aún interactúan con servicios concretos o `MercadoPagoCheckoutService` estático.

### `inscription/` (`app/lib/features/inscription/`)
- **Regla objetivo para nuevos cambios:** Separar el wizard en ViewModel de pasos, estrategia de pago por método y repositorios inyectables.
- **Deuda técnica actual:**
  - `InscriptionService.signIn` viola **SRP**, **OCP** y **DIP**: valida datos, crea usuario en `FirebaseAuth.instance`, sube 4 archivos, escribe en 4 colecciones instanciando repositorios concretos dentro del método y resuelve métodos de pago con un `switch`.
  - Al refactorizar esta feature, extraer interfaces por paso/estrategia de pago para que `signIn` sea testeable sin Firebase real.

### `shared/` (`app/lib/shared/`)
- **Regla:** Solo widgets de presentación puros (`RedButton`, `PhoneNumberInput`, `ProfilePhotoInput`), paletas/estilos (`ui/`) y modelos compartidos sin dependencias de Firebase ni lógica de negocio de una sola feature.
