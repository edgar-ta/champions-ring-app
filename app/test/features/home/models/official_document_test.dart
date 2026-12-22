import 'package:champions_ring_app/features/home/models/official_document.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OfficialDocument.listFromMemberData', () {
    test('deshabilita CURP para mayores de edad', () {
      final documents = OfficialDocument.listFromMemberData({
        'birthDate': Timestamp.fromDate(DateTime(1998, 1, 1)),
        'ineFrontUrl': 'https://example.com/front.png',
        'ineBackUrl': 'https://example.com/back.png',
        'curpUrl': 'https://example.com/curp.png',
        'waiverAgreementUrl': 'https://example.com/waiver.pdf',
      }, now: DateTime(2026, 12, 22));

      final curp = documents.firstWhere((doc) => doc.title == 'CURP');
      expect(curp.disabled, isTrue);
      expect(curp.isAvailable, isFalse);
    });

    test('habilita CURP para menores de edad cuando hay URL', () {
      final documents = OfficialDocument.listFromMemberData({
        'birthDate': Timestamp.fromDate(DateTime(2012, 6, 15)),
        'ineFrontUrl': 'https://example.com/front.png',
        'ineBackUrl': 'https://example.com/back.png',
        'curpUrl': 'https://example.com/curp.png',
        'waiverAgreementUrl': '',
      }, now: DateTime(2026, 12, 22));

      final curp = documents.firstWhere((doc) => doc.title == 'CURP');
      expect(curp.disabled, isFalse);
      expect(curp.isAvailable, isTrue);
    });
  });
}
