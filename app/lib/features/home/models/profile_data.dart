import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de lectura (Query) con los datos del perfil del miembro.
class ProfileData {
  final String name;
  final String lastName;
  final String email;
  final DateTime? birthDate;
  final String phone;
  final String? photoUrl;
  final bool? inscriptionPaid;

  const ProfileData({
    required this.name,
    required this.lastName,
    required this.email,
    required this.birthDate,
    required this.phone,
    required this.photoUrl,
    required this.inscriptionPaid,
  });

  factory ProfileData.fromFirestore({
    required Map<String, dynamic> clientData,
    required Map<String, dynamic> memberData,
  }) {
    final rawBirthDate = memberData['birthDate'];
    final birthDate = rawBirthDate is Timestamp ? rawBirthDate.toDate() : null;
    final rawPaid =
        memberData['inscriptionPaid'] ?? memberData['inscriptionPayed'];

    return ProfileData(
      name: clientData['name']?.toString() ?? '',
      lastName: clientData['lastName']?.toString() ?? '',
      email: clientData['email']?.toString() ?? '',
      birthDate: birthDate,
      phone: memberData['phone']?.toString() ?? '',
      photoUrl: memberData['photoUrl']?.toString(),
      inscriptionPaid: rawPaid is bool ? rawPaid : null,
    );
  }
}

/// Comando de escritura para actualizar los datos editables del perfil.
class ProfileUpdateCommand {
  final String name;
  final String lastName;
  final String phone;

  const ProfileUpdateCommand({
    required this.name,
    required this.lastName,
    required this.phone,
  });
}
