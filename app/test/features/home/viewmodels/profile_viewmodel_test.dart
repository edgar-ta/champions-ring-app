import 'package:champions_ring_app/features/home/models/profile_data.dart';
import 'package:champions_ring_app/features/home/repositories/profile_repository.dart';
import 'package:champions_ring_app/features/home/viewmodels/profile_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeProfileRepository implements ProfileRepository {
  ProfileData? profileToReturn;
  Object? errorOnFetch;
  Object? errorOnUpdate;
  ProfileUpdateCommand? lastUpdateCommand;

  @override
  Future<ProfileData?> fetchProfile(String uid) async {
    if (errorOnFetch != null) throw errorOnFetch!;
    return profileToReturn;
  }

  @override
  Future<void> updateProfile(String uid, ProfileUpdateCommand command) async {
    lastUpdateCommand = command;
    if (errorOnUpdate != null) throw errorOnUpdate!;
  }
}

void main() {
  group('ProfileViewModel', () {
    test('loadProfile reporta error si no hay sesión iniciada', () async {
      final repo = _FakeProfileRepository();
      final vm = ProfileViewModel(
        repository: repo,
        currentUidProvider: () => null,
      );

      await vm.loadProfile();

      expect(vm.loading, isFalse);
      expect(vm.initialized, isFalse);
      expect(vm.loadError, 'No hay una sesión iniciada.');
    });

    test('loadProfile carga datos cuando el repositorio responde', () async {
      final repo = _FakeProfileRepository()
        ..profileToReturn = ProfileData(
          name: 'Ana',
          lastName: 'López',
          email: 'ana@example.com',
          birthDate: DateTime(2000, 5, 10),
          phone: '+525551234567',
          photoUrl: null,
          inscriptionPaid: true,
        );
      final vm = ProfileViewModel(
        repository: repo,
        currentUidProvider: () => 'uid-1',
      );

      await vm.loadProfile();

      expect(vm.loading, isFalse);
      expect(vm.initialized, isTrue);
      expect(vm.loadError, isNull);
      expect(vm.profile?.name, 'Ana');
    });

    test('saveChanges ejecuta comando y actualiza el estado en memoria', () async {
      final repo = _FakeProfileRepository()
        ..profileToReturn = const ProfileData(
          name: 'Ana',
          lastName: 'López',
          email: 'ana@example.com',
          birthDate: null,
          phone: '+525551234567',
          photoUrl: null,
          inscriptionPaid: false,
        );
      final vm = ProfileViewModel(
        repository: repo,
        currentUidProvider: () => 'uid-1',
      );
      await vm.loadProfile();

      final outcome = await vm.saveChanges(
        const ProfileUpdateCommand(
          name: ' Ana María ',
          lastName: ' López ',
          phone: ' +525550000000 ',
        ),
      );

      expect(outcome.success, isTrue);
      expect(repo.lastUpdateCommand?.name, ' Ana María ');
      expect(vm.profile?.name, 'Ana María');
      expect(vm.profile?.phone, '+525550000000');
      expect(vm.saving, isFalse);
    });
  });
}
