# Arquitectura y Módulos de la App (`app/`)

Versión 1.0.0

## 1. Stack Técnico

- **Framework:** Flutter (`channel stable`, Dart SDK `^3.13.3`).
- **Configuración Regional:** Español de México (`Locale('es', 'MX')`) en `app/lib/main.dart`.
- **Navegación:** `go_router` (`MaterialApp.router`).
- **Backend / Servicios:**
  - Firebase Core, Auth, Cloud Firestore (`databaseId: "default"`), Storage, Cloud Functions (`us-central1`), Crashlytics y Analytics.
  - Mercado Pago vía Cloud Functions (`MercadoPagoCheckoutService`) y navegador externo (`url_launcher` / `flutter_custom_tabs`).
- **Utilidades:** `image_picker` (captura/selección de documentos y foto de perfil) y `pdf` (generación de carta responsiva).

---

## 2. Arquitectura General: MVVM + Command/Query Ligero

La aplicación sigue una organización *feature-first* documentada en `docs/dev-team/manual-de-estructura-del-repositorio.md` (v2.1.0):

```text
app/lib/
├── main.dart
├── firebase_options.dart
├── core/          # Infraestructura transversal (Firebase, modelos base, router, utils)
├── shared/        # UI y modelos reutilizables entre varias features
└── features/      # Módulos funcionales independientes
```

Dentro de las features migradas (`login` y `home`), se aplica **MVVM**:
- **View (`screens/` y `widgets/`):** Renderiza el estado y delega eventos al ViewModel mediante `ListenableBuilder` o `StreamBuilder`. No llama directamente a `FirebaseAuth` ni `FirestoreInstance`.
- **ViewModel (`viewmodels/`):** Clases `ChangeNotifier` o coordinadores de streams que exponen estado (`loading`, `saving`, errores, datos) y ejecutan acciones.
- **Model y Data (`models/`, `repositories/`, `services/`):** Entidades de datos y repositorios con separación ligera **Query** (lecturas/streams) vs **Command** (escrituras/mutaciones).

---

## 3. Estado Actual por Módulo

| Módulo | Ubicación | Estado | Descripción |
| :--- | :--- | :--- | :--- |
| **Core** | `lib/core/` | Operativo | `FirestoreInstance` (`databaseId: "default"`), `BaseRepository`, `Result`, modelos `Core*`, navegación `GoRouter`, `MemberStorageService` y `MercadoPagoCheckoutService`. *(Nota: `MercadoPagoCheckoutService.open` tiene `membershipPlanId = 1` fijo).* |
| **Login** | `lib/features/login/` | **MVVM + SOLID** | `LoginScreen`, `LoginForm`, `LoginViewModel`, `AuthGateway` y `AuthService` (login y recuperación de contraseña). |
| **Home** | `lib/features/home/` | **MVVM + SOLID** | Shell responsiva (`HomeScreen`), dashboard de membresía (`MembershipStatusView`, `AutoRenewSection`, `PayButton`), `ProfileScreen` (consulta/edición de nombre y teléfono) y `DocumentsScreen` (INE, CURP, responsiva). |
| **Inscription** | `lib/features/inscription/` | Funcional (Pre-MVVM) | Wizard de 5 o 6 pasos (`InscriptionScreen`), `InscriptionService`, generación de PDF de responsiva (`liability_waiver_pdf.dart`) y pagos en efectivo, transferencia o Mercado Pago. |
| **Tienda y Compras** | `lib/core/navigation/app_router.dart` | Placeholder | Rutas `/tienda` y `/compras` renderizan `SectionPlaceholder`. |
| **Statistics / Validation** | `lib/features/statistics/`, `lib/features/validation/` | Parcial | Contienen únicamente validadores (`statistics_validator.dart`, `invalid_data_validator.dart`) sin pantallas. |

---

## 4. Verificación y Pruebas

Desde `app/`:

```bash
flutter pub get
flutter analyze
flutter test
```

Las pruebas unitarias y de widgets viven en `app/test/`, incluyendo pruebas para ViewModels (`test/features/login/viewmodels/`, `test/features/home/viewmodels/`), modelos, navegación (`test/core/navigation/`) y wizard de inscripción.
