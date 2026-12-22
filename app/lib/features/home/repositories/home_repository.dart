import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/firebase/firestore_instance.dart';
import '../models/home_dashboard_data.dart';
import '../models/official_document.dart';

/// Query: lectura en tiempo real del dashboard y foto de perfil.
abstract interface class HomeDashboardRepository {
  Stream<String?> watchProfilePhotoUrl(String uid);
  Stream<HomeDashboardData?> watchDashboard(String uid);
}

/// Query: lectura en tiempo real de documentos oficiales del miembro.
abstract interface class DocumentsRepository {
  Stream<List<OfficialDocument>?> watchMemberDocuments(String uid);
}

/// Sesión actual y cierre de sesión (Query + Command).
abstract interface class SessionRepository {
  String? get currentUid;
  String? get currentEmail;
  Future<void> signOut();
}

class HomeRepository
    implements
        HomeDashboardRepository,
        DocumentsRepository,
        SessionRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth? _auth;

  HomeRepository({FirebaseFirestore? db, FirebaseAuth? auth})
    : _db = db ?? FirestoreInstance.instance,
      _auth = auth;

  FirebaseAuth get _resolvedAuth => _auth ?? FirebaseAuth.instance;

  @override
  String? get currentUid => _resolvedAuth.currentUser?.uid;

  @override
  String? get currentEmail => _resolvedAuth.currentUser?.email;

  /// Query: observa la URL de foto de perfil del miembro.
  @override
  Stream<String?> watchProfilePhotoUrl(String uid) {
    return _db.collection('members').doc(uid).snapshots().map((snapshot) {
      final member = snapshot.data();
      if (member == null || member['deletionDate'] != null) return null;

      final photoUrl = member['photoUrl'];
      if (photoUrl == null) return null;
      if (photoUrl is! String) {
        throw const FormatException('El campo "photoUrl" debe ser texto.');
      }
      return photoUrl;
    });
  }

  /// Query: observa la información del dashboard en `clients/{uid}`.
  @override
  Stream<HomeDashboardData?> watchDashboard(String uid) {
    return _db.collection('clients').doc(uid).snapshots().map((snapshot) {
      final client = snapshot.data();
      if (client == null || client['deletionDate'] != null) return null;
      return HomeDashboardData.fromFirestore(client: client);
    });
  }

  /// Query: observa los documentos oficiales del miembro en `members/{uid}`.
  @override
  Stream<List<OfficialDocument>?> watchMemberDocuments(String uid) {
    return _db.collection('members').doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return OfficialDocument.listFromMemberData(data);
    });
  }

  /// Command: cierra la sesión actual en Firebase Auth.
  @override
  Future<void> signOut() => _resolvedAuth.signOut();
}
