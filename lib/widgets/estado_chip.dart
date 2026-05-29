import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EstadoChip extends StatelessWidget {
  final String estado;

  const EstadoChip({super.key, required this.estado});

  Color _color() {
    switch (estado) {
      case 'pendiente':
        return const Color(0xFFFFC107);
      case 'en_preparacion':
        return const Color(0xFF64B5F6);
      case 'listo':
        return const Color(0xFF81C784);
      case 'entregado':
        return const Color(0xFF388E3C);
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _label() {
    switch (estado) {
      case 'pendiente':
        return '⏳ Pendiente';
      case 'en_preparacion':
        return '👩‍🍳 Preparación';
      case 'listo':
        return '✅ Listo';
      case 'entregado':
        return '📦 Entregado';
      case 'cancelado':
        return '❌ Cancelado';
      default:
        return estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _color().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _color().withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: _color(), shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            _label(),
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _color(),
            ),
          ),
        ],
      ),
    );
  }
}
