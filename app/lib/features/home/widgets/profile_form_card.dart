import 'package:flutter/material.dart';

import '../../../shared/widgets/phone_number_input.dart';
import '../../../shared/widgets/profile_photo_input.dart';

const Color _formRed = Color(0xFFEA3A3F);
const Color _formGrey = Color(0xFF6B6B6B);

/// Formulario de consulta y edición de información personal del perfil.
class ProfileFormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController lastNameController;
  final TextEditingController emailController;
  final TextEditingController birthDateController;
  final String phoneValue;
  final ValueChanged<String> onPhoneChanged;
  final String? photoUrl;
  final bool saving;
  final VoidCallback onSave;

  const ProfileFormCard({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.lastNameController,
    required this.emailController,
    required this.birthDateController,
    required this.phoneValue,
    required this.onPhoneChanged,
    required this.photoUrl,
    required this.saving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.badge_outlined, color: _formRed),
                SizedBox(width: 10),
                Text(
                  'Información personal',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildPhotoField(),
            const SizedBox(height: 18),
            _buildField(
              label: 'Nombre(s)',
              controller: nameController,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 18),
            _buildField(
              label: 'Apellidos',
              controller: lastNameController,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 18),
            _buildField(
              label: 'Correo electrónico',
              controller: emailController,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              enabled: false,
            ),
            const SizedBox(height: 18),
            _buildField(
              label: 'Fecha de nacimiento',
              controller: birthDateController,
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
                onPressed: saving ? null : onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _formRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: saving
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
                  saving ? 'Guardando...' : 'GUARDAR CAMBIOS',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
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
            color: _formGrey,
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
            prefixIcon: Icon(icon, color: _formGrey, size: 20),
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
              borderSide: const BorderSide(color: _formRed, width: 1.5),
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
            color: _formGrey,
          ),
        ),
        const SizedBox(height: 8),
        PhoneNumberInput(
          initialValue: phoneValue,
          onChanged: onPhoneChanged,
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
            color: _formGrey,
          ),
        ),
        const SizedBox(height: 8),
        ProfilePhotoInput(imageUrl: photoUrl, enabled: false),
      ],
    );
  }
}
