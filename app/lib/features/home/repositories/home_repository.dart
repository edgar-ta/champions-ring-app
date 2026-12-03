import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_instance.dart';
import '../models/home_dashboard_data.dart';

class HomeRepository {
  final FirebaseFirestore _db;

  HomeRepository({FirebaseFirestore? db})
    : _db = db ?? FirestoreInstance.instance;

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

  Stream<HomeDashboardData?> watchDashboard(String uid) {
    return _db.collection('clients').doc(uid).snapshots().map((snapshot) {
      final client = snapshot.data();
      if (client == null || client['deletionDate'] != null) return null;
      return HomeDashboardData.fromFirestore(client: client);
    });
  }
}
