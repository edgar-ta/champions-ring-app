import 'package:flutter/material.dart';

import '../models/profile_data.dart';
import '../repositories/home_repository.dart';
import '../repositories/profile_repository.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/inscription_status_banner.dart';
import '../widgets/profile_form_card.dart';

const Color _red = Color(0xFFEA3A3F);
const Color _background = Color(0xFFF5F5F5);
const Color _grey = Color(0xFF6B6B6B);

class ProfileScreen extends StatefulWidget {
  final ProfileViewModel? viewModel;
  final SessionRepository? sessionRepository;

  const ProfileScreen({super.key, this.viewModel, this.sessionRepository});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _birthDateController = TextEditingController();

  late final ProfileViewModel _viewModel;
  late final bool _ownsViewModel;

  String _phoneValue = '';
  String? _photoUrl;
  bool? _inscriptionPaid;
  ProfileData? _syncedProfile;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    final session = widget.sessionRepository ?? HomeRepository();
    _viewModel =
        widget.viewModel ??
        ProfileViewModel(
          repository: FirebaseProfileRepository(),
          currentUidProvider: () => session.currentUid,
        );
    _viewModel.addListener(_syncFromViewModel);
    _viewModel.loadProfile();
  }

  @override
  void dispose() {
    _viewModel.removeListener(_syncFromViewModel);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    _nameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  void _syncFromViewModel() {
    final profile = _viewModel.profile;
    if (profile == null || identical(profile, _syncedProfile)) return;

    _syncedProfile = profile;
    _nameController.text = profile.name;
    _lastNameController.text = profile.lastName;
    _emailController.text = profile.email;
    _birthDateController.text = _formatDate(profile.birthDate);
    _phoneValue = profile.phone;
    _photoUrl = profile.photoUrl;
    _inscriptionPaid = profile.inscriptionPaid;
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final outcome = await _viewModel.saveChanges(
      ProfileUpdateCommand(
        name: _nameController.text,
        lastName: _lastNameController.text,
        phone: _phoneValue,
      ),
    );
    if (!mounted) return;
    _showMessage(outcome.message, success: outcome.success);
  }

  void _showMessage(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? const Color(0xFF20864B) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        if (_viewModel.loading) {
          return const ColoredBox(
            color: _background,
            child: Center(child: CircularProgressIndicator(color: _red)),
          );
        }

        if (_viewModel.loadError != null || !_viewModel.initialized) {
          return _ProfileErrorState(
            loadError: _viewModel.loadError,
            currentUid: _viewModel.currentUid,
            onRetry: _viewModel.loadProfile,
          );
        }

        return Container(
          color: _background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mi perfil',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Consulta y actualiza tus datos personales.',
                      style: TextStyle(color: _grey, fontSize: 14),
                    ),
                    const SizedBox(height: 20),
                    InscriptionStatusBanner(
                      inscriptionPaid: _inscriptionPaid,
                    ),
                    const SizedBox(height: 24),
                    ProfileFormCard(
                      formKey: _formKey,
                      nameController: _nameController,
                      lastNameController: _lastNameController,
                      emailController: _emailController,
                      birthDateController: _birthDateController,
                      phoneValue: _phoneValue,
                      onPhoneChanged: (value) => _phoneValue = value,
                      photoUrl: _photoUrl,
                      saving: _viewModel.saving,
                      onSave: _saveChanges,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class _ProfileErrorState extends StatelessWidget {
  final String? loadError;
  final String? currentUid;
  final VoidCallback onRetry;

  const _ProfileErrorState({
    required this.loadError,
    required this.currentUid,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_search_outlined,
                  size: 48,
                  color: _red,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No se pudo cargar tu perfil',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  loadError ?? 'No se encontró la información del usuario.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _grey, height: 1.5),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Volver a intentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  'UID de sesión: ${currentUid ?? "No disponible"}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: _grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
