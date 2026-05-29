import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pedidos_provider.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});

  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  final Set<String> _expandedIds = {};

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es', null).then((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.usuarioActual != null) {
        context.read<PedidosProvider>().cargarMisPedidos(
          auth.usuarioActual!.id,
        );
      }
    });
  }

  Color _colorEstado(String estado) {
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

  String _labelEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return '⏳ Pendiente';
      case 'en_preparacion':
        return '👩‍🍳 En preparación';
      case 'listo':
        return '✅ Listo para recoger';
      case 'entregado':
        return '📦 Entregado';
      case 'cancelado':
        return '❌ Cancelado';
      default:
        return estado;
    }
  }

  String _formatearFecha(DateTime fecha) {
    final df = DateFormat("d 'de' MMMM, yyyy — h:mm a", 'es');
    return df.format(fecha);
  }

  @override
  Widget build(BuildContext context) {
    final pedidosProv = context.watch<PedidosProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF6F0),
        elevation: 0,
        title: Text(
          'Mis Pedidos 📦',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
      ),
      body: pedidosProv.cargando
          ? _buildShimmer()
          : pedidosProv.misPedidos.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: pedidosProv.misPedidos.length,
              itemBuilder: (_, i) {
                final pedido = pedidosProv.misPedidos[i];
                final isExpanded = _expandedIds.contains(pedido.id);
                return _PedidoCard(
                  pedido: pedido,
                  colorEstado: _colorEstado(pedido.estado),
                  labelEstado: _labelEstado(pedido.estado),
                  fechaFormateada: _formatearFecha(pedido.fechaPedido),
                  isExpanded: isExpanded,
                  onToggle: () {
                    setState(() {
                      if (isExpanded) {
                        _expandedIds.remove(pedido.id);
                      } else {
                        _expandedIds.add(pedido.id);
                      }
                    });
                  },
                );
              },
            ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      itemCount: 3,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer.fromColors(
          baseColor: const Color(0xFFF0E6E0),
          highlightColor: Colors.white,
          child: Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFE8A0B4).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('📦', style: TextStyle(fontSize: 48)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Aún no tienes pedidos',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A2C2A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Haz tu primer pedido y disfruta',
            style: GoogleFonts.nunito(
              fontSize: 14,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFFE8A0B4), Color(0xFFC9A8E0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  'Ver Productos',
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PedidoCard extends StatelessWidget {
  final dynamic pedido;
  final Color colorEstado;
  final String labelEstado;
  final String fechaFormateada;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _PedidoCard({
    required this.pedido,
    required this.colorEstado,
    required this.labelEstado,
    required this.fechaFormateada,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pedido #${pedido.id.length >= 8 ? pedido.id.substring(0, 8).toUpperCase() : pedido.id}',
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorEstado.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    labelEstado,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorEstado,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Fecha
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: const Color(0xFF4A2C2A).withValues(alpha: 0.4),
                ),
                const SizedBox(width: 4),
                Text(
                  fechaFormateada,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Items resumen
            ...pedido.items.take(isExpanded ? pedido.items.length : 2).map<
              Widget
            >((item) {
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.cantidad}x ${item.nombre}',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '\$${(item.precio * item.cantidad).toStringAsFixed(2)}',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (!isExpanded && pedido.items.length > 2)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+${pedido.items.length - 2} más...',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFE8A0B4),
                  ),
                ),
              ),
            if (isExpanded) const SizedBox(height: 4),
            // Total
            Divider(
              color: const Color(0xFFF0E6E0),
              height: isExpanded ? 20 : 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                ),
                Text(
                  '\$${pedido.total.toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE8A0B4),
                  ),
                ),
              ],
            ),
            // Icono expandir
            Center(
              child: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: const Color(0xFF4A2C2A).withValues(alpha: 0.3),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
