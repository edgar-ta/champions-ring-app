import '../models/official_document.dart';
import '../repositories/home_repository.dart';

/// ViewModel de `DocumentsScreen`: depende únicamente de `DocumentsRepository`
/// y `SessionRepository` (ISP + DIP).
class DocumentsViewModel {
  DocumentsViewModel({
    DocumentsRepository? repository,
    SessionRepository? sessionRepository,
  }) : _repository = repository ?? HomeRepository(),
       _sessionRepository = sessionRepository ?? HomeRepository();

  final DocumentsRepository _repository;
  final SessionRepository _sessionRepository;

  String? get currentUid => _sessionRepository.currentUid;

  Stream<List<OfficialDocument>?> watchDocuments(String uid) =>
      _repository.watchMemberDocuments(uid);
}
