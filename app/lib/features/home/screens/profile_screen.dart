import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/firebase/firestore_instance.dart';
import '../../../shared/widgets/phone_number_input.dart';
import '../../../shared/widgets/profile_photo_input.dart';

const Color _red = Color(0xFFEA3A3F);
const Color _background = Color(0xFFF5F5F5);
const Color _grey = Color(0xFF6B6B6B);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _birthDateController = TextEditingController();

  final _db = FirestoreInstance.instance;
  String _phoneValue = '';
  String? _photoUrl;
  bool? _inscriptionPaid;

  bool _loading = true;
  bool _saving = false;
  bool _initialized = false;

  String? _loadError;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final uid = _uid;

    if (uid == null) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadError = 'No hay una sesión iniciada.';
      });
      return;
    }

    try {
      final snapshots = await Future.wait([
        _db.collection('clients').doc(uid).get(),
        _db.collection('members').doc(uid).get(),
      ]);
      final clientData = snapshots[0].data();
      final memberData = snapshots[1].data();

      if (clientData != null && memberData != null) {
        _setProfile(clientData, memberData);
        return;
      }

      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadError =
            'No se encontraron los documentos clients/$uid y members/$uid '
            'necesarios para el perfil.';
      });
    } on FirebaseException catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadError = error.code == 'permission-denied'
            ? 'No tienes permisos para consultar el perfil en Firebase.'
            : 'No se pudo consultar el perfil. Error: ${error.code}';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _loadError = 'Ocurrió un error al cargar el perfil: $error';
      });
    }
  }

  void _setProfile(
    Map<String, dynamic> clientData,
    Map<String, dynamic> memberData,
  ) {
    if (!mounted) return;

    setState(() {
      _nameController.text = clientData['name']?.toString() ?? '';
      _lastNameController.text = clientData['lastName']?.toString() ?? '';
      _emailController.text = clientData['email']?.toString() ?? '';
      _birthDateController.text = _formatDate(memberData['birthDate']);
      _phoneValue = memberData['phone']?.toString() ?? '';
      _photoUrl = memberData['photoUrl']?.toString();
      final inscriptionPaid =
          memberData['inscriptionPaid'] ?? memberData['inscriptionPayed'];
      _inscriptionPaid = inscriptionPaid is bool ? inscriptionPaid : null;

      _initialized = true;
      _loading = false;
      _loadError = null;
    });
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = _uid;

    if (uid == null) {
      _showMessage('No hay una sesión iniciada.');
      return;
    }

    setState(() => _saving = true);

    try {
      final batch = _db.batch()
        ..update(_db.collection('clients').doc(uid), {
          'name': _nameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
        })
        ..update(_db.collection('members').doc(uid), {
          'phone': _phoneValue.trim(),
        });
      await batch.commit();

      if (!mounted) return;

      _showMessage('Tus datos se actualizaron correctamente.', success: true);
    } on FirebaseException catch (error) {
      if (!mounted) return;

      _showMessage(
        error.code == 'permission-denied'
            ? 'No tienes permiso para actualizar tus datos.'
            : 'No se pudieron guardar los cambios. Error: ${error.code}',
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage('Ocurrió un error al guardar los cambios: $error');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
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
    if (_loading) {
      return const ColoredBox(
        color: _background,
        child: Center(child: CircularProgressIndicator(color: _red)),
      );
    }

    if (_loadError != null || !_initialized) {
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
                    _loadError ?? 'No se encontró la información del usuario.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _grey, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _loading = true;
                        _loadError = null;
                      });
                      _loadProfile();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Volver a intentar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    'UID de sesión: ${_uid ?? "No disponible"}',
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
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Consulta y actualiza tus datos personales.',
                  style: TextStyle(color: _grey, fontSize: 14),
                ),
                const SizedBox(height: 20),
                _buildInscriptionStatus(),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.person_outline, color: _red, size: 26),
                            SizedBox(width: 10),
                            Text(
                              'Información personal',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildPhotoField(),
                        const SizedBox(height: 18),
                        _buildField(
                          label: 'Nombre(s)',
                          controller: _nameController,
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 18),
                        _buildField(
                          label: 'Apellidos',
                          controller: _lastNameController,
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 18),
                        _buildField(
                          label: 'Correo electrónico',
                          controller: _emailController,
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          enabled: false,
                        ),
                        const SizedBox(height: 18),
                        _buildField(
                          label: 'Fecha de nacimiento',
                          controller: _birthDateController,
                          icon: Icons.calendar_today_outlined,
                          enabled: false,
                        ),
                        const SizedBox(height: 18),
                        _buildPhoneField(),
                        const SizedBox(height: 26),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _saveChanges,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _red,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: _saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              _saving ? 'Guardando...' : 'GUARDAR CAMBIOS',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _grey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          textCapitalization: keyboardType == TextInputType.text
              ? TextCapitalization.words
              : TextCapitalization.none,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: _grey, size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE3E3E3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE3E3E3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _red, width: 1.5),
            ),
          ),
          validator: enabled
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Este campo es obligatorio.';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Teléfono',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _grey,
          ),
        ),
        const SizedBox(height: 8),
        PhoneNumberInput(
          initialValue: _phoneValue,
          onChanged: (value) => _phoneValue = value,
        ),
      ],
    );
  }

  Widget _buildPhotoField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fotografía',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _grey,
          ),
        ),
        const SizedBox(height: 8),
        ProfilePhotoInput(imageUrl: _photoUrl, enabled: false),
      ],
    );
  }

  Widget _buildInscriptionStatus() {
    final paid = _inscriptionPaid;
    final color = paid == null
        ? _grey
        : paid
        ? const Color(0xFF20864B)
        : _red;
    final title = switch (paid) {
      true => 'Inscripción pagada',
      false => 'Inscripción pendiente de pago',
      null => 'Estado de inscripción no disponible',
    };
    final description = switch (paid) {
      true => 'Tu inscripción aparece como pagada.',
      false =>
        'Consulta con recepción el estado de tu pago para confirmar tu acceso.',
      null => 'No se encontró el estado de pago de tu inscripción.',
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            paid == true
                ? Icons.check_circle_outline
                : paid == false
                ? Icons.info_outline
                : Icons.person_off_outlined,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13, color: _grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic value) {
    final date = switch (value) {
      Timestamp timestamp => timestamp.toDate(),
      DateTime dateTime => dateTime,
      _ => null,
    };

    if (date == null) return '';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
