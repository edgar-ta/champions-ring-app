import '../models/home_dashboard_data.dart';
import '../repositories/home_repository.dart';

/// ViewModel de la shell principal (`HomeScreen`): gestiona streams de lectura
/// (Queries) y cierre de sesión (Command) sobre interfaces segregadas.
class HomeViewModel {
  HomeViewModel({
    HomeDashboardRepository? dashboardRepository,
    SessionRepository? sessionRepository,
    HomeRepository? repository,
  }) : _dashboardRepository =
           dashboardRepository ?? repository ?? HomeRepository(),
       _sessionRepository =
           sessionRepository ?? repository ?? HomeRepository();

  final HomeDashboardRepository _dashboardRepository;
  final SessionRepository _sessionRepository;

  String? _dashboardUid;
  Stream<HomeDashboardData?>? _dashboardStream;
  String? _photoStreamUid;
  Stream<String?>? _profilePhotoStream;

  String? get currentUid => _sessionRepository.currentUid;
  String? get currentEmail => _sessionRepository.currentEmail;

  Stream<HomeDashboardData?> dashboardFor(String uid) {
    if (_dashboardUid != uid) {
      _dashboardUid = uid;
      _dashboardStream = _dashboardRepository.watchDashboard(uid);
    }
    return _dashboardStream!;
  }

  Stream<String?> profilePhotoFor(String uid) {
    if (_photoStreamUid != uid) {
      _photoStreamUid = uid;
      _profilePhotoStream = _dashboardRepository.watchProfilePhotoUrl(uid);
    }
    return _profilePhotoStream!;
  }

  Future<void> signOut() => _sessionRepository.signOut();
}
