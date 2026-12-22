import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/profile_data.dart';
import '../repositories/profile_repository.dart';

/// Resultado de ejecutar un comando de guardado de perfil.
class ProfileSaveOutcome {
  final bool success;
  final String message;

  const ProfileSaveOutcome({required this.success, required this.message});
}

/// ViewModel de `ProfileScreen`: mantiene el estado de carga, guardado,
/// errores y datos del perfil fuera de la vista.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required ProfileRepository repository,
    required String? Function() currentUidProvider,
  }) : _repository = repository,
       _currentUidProvider = currentUidProvider;

  final ProfileRepository _repository;
  final String? Function() _currentUidProvider;

  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  ProfileData? _profile;

  bool get loading => _loading;
  bool get saving => _saving;
  String? get loadError => _loadError;
  ProfileData? get profile => _profile;
  bool get initialized => _profile != null;
  String? get currentUid => _currentUidProvider();

  /// Query: carga el perfil del usuario actual desde el repositorio.
  Future<void> loadProfile() async {
    final uid = _currentUidProvider();
    if (uid == null) {
      _profile = null;
      _loading = false;
      _loadError = 'No hay una sesión iniciada.';
      notifyListeners();
      return;
    }

    _loading = true;
    _loadError = null;
    notifyListeners();

    try {
      final fetched = await _repository.fetchProfile(uid);
      if (fetched == null) {
        _profile = null;
        _loadError =
            'No se encontraron los documentos clients/$uid y members/$uid '
            'necesarios para el perfil.';
      } else {
        _profile = fetched;
      }
    } on FirebaseException catch (error) {
      _profile = null;
      _loadError = error.code == 'permission-denied'
          ? 'No tienes permisos para consultar el perfil en Firebase.'
          : 'No se pudo consultar el perfil. Error: ${error.code}';
    } catch (error) {
      _profile = null;
      _loadError = 'Ocurrió un error al cargar el perfil: $error';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Command: guarda cambios de nombre, apellidos y teléfono.
  Future<ProfileSaveOutcome> saveChanges(ProfileUpdateCommand command) async {
    final uid = _currentUidProvider();
    if (uid == null) {
      return const ProfileSaveOutcome(
        success: false,
        message: 'No hay una sesión iniciada.',
      );
    }

    _saving = true;
    notifyListeners();

    try {
      await _repository.updateProfile(uid, command);
      if (_profile != null) {
        _profile = ProfileData(
          name: command.name.trim(),
          lastName: command.lastName.trim(),
          email: _profile!.email,
          birthDate: _profile!.birthDate,
          phone: command.phone.trim(),
          photoUrl: _profile!.photoUrl,
          inscriptionPaid: _profile!.inscriptionPaid,
        );
      }
      return const ProfileSaveOutcome(
        success: true,
        message: 'Tus datos se actualizaron correctamente.',
      );
    } on FirebaseException catch (error) {
      return ProfileSaveOutcome(
        success: false,
        message: error.code == 'permission-denied'
            ? 'No tienes permiso para actualizar tus datos.'
            : 'No se pudieron guardar los cambios. Error: ${error.code}',
      );
    } catch (error) {
      return ProfileSaveOutcome(
        success: false,
        message: 'Ocurrió un error al guardar los cambios: $error',
      );
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
