import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_instance.dart';
import '../models/profile_data.dart';

/// Contrato de acceso a datos del perfil (Query + Command).
abstract class ProfileRepository {
  /// Query: obtiene los datos combinados de `clients/{uid}` y `members/{uid}`.
  Future<ProfileData?> fetchProfile(String uid);

  /// Command: actualiza nombre, apellidos y teléfono del perfil.
  Future<void> updateProfile(String uid, ProfileUpdateCommand command);
}

class FirebaseProfileRepository implements ProfileRepository {
  final FirebaseFirestore _db;

  FirebaseProfileRepository({FirebaseFirestore? db})
    : _db = db ?? FirestoreInstance.instance;

  @override
  Future<ProfileData?> fetchProfile(String uid) async {
    final snapshots = await Future.wait([
      _db.collection('clients').doc(uid).get(),
      _db.collection('members').doc(uid).get(),
    ]);
    final clientData = snapshots[0].data();
    final memberData = snapshots[1].data();

    if (clientData == null || memberData == null) {
      return null;
    }

    return ProfileData.fromFirestore(
      clientData: clientData,
      memberData: memberData,
    );
  }

  @override
  Future<void> updateProfile(String uid, ProfileUpdateCommand command) async {
    final batch = _db.batch()
      ..update(_db.collection('clients').doc(uid), {
        'name': command.name.trim(),
        'lastName': command.lastName.trim(),
      })
      ..update(_db.collection('members').doc(uid), {
        'phone': command.phone.trim(),
      });
    await batch.commit();
  }
}
