import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Modelo de vista para un documento oficial del miembro.
class OfficialDocument {
  final String title;
  final String description;
  final String url;
  final IconData icon;
  final bool disabled;

  const OfficialDocument({
    required this.title,
    required this.description,
    required this.url,
    required this.icon,
    this.disabled = false,
  });

  bool get isAvailable => !disabled && url.trim().isNotEmpty;

  static List<OfficialDocument> listFromMemberData(
    Map<String, dynamic> data, {
    DateTime? now,
  }) {
    final birthDate = data['birthDate'];
    final isAdult =
        birthDate is Timestamp && isOfLegalAge(birthDate.toDate(), now: now);

    return [
      OfficialDocument(
        title: 'INE — Parte frontal',
        description: 'Parte delantera de tu identificación.',
        url: data['ineFrontUrl']?.toString() ?? '',
        icon: Icons.badge_outlined,
      ),
      OfficialDocument(
        title: 'INE — Parte trasera',
        description: 'Parte trasera de tu identificación.',
        url: data['ineBackUrl']?.toString() ?? '',
        icon: Icons.badge_outlined,
      ),
      OfficialDocument(
        title: 'CURP',
        description: 'Documento de identificación CURP.',
        url: data['curpUrl']?.toString() ?? '',
        icon: Icons.description_outlined,
        disabled: isAdult,
      ),
      OfficialDocument(
        title: 'Responsiva firmada',
        description: 'Firma registrada durante tu inscripción.',
        url: data['waiverAgreementUrl']?.toString() ?? '',
        icon: Icons.draw_outlined,
      ),
    ];
  }

  static bool isOfLegalAge(DateTime birthDate, {DateTime? now}) {
    final today = now ?? DateTime.now();
    var age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age >= 18;
  }
}
