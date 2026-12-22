import 'package:flutter/material.dart';

const Color _bannerRed = Color(0xFFEA3A3F);
const Color _bannerGrey = Color(0xFF6B6B6B);

/// Tarjeta que muestra el estado del pago de inscripción del miembro.
class InscriptionStatusBanner extends StatelessWidget {
  final bool? inscriptionPaid;

  const InscriptionStatusBanner({super.key, required this.inscriptionPaid});

  @override
  Widget build(BuildContext context) {
    final paid = inscriptionPaid;
    final color = paid == null
        ? _bannerGrey
        : paid
        ? const Color(0xFF20864B)
        : _bannerRed;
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
                  style: const TextStyle(fontSize: 13, color: _bannerGrey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
