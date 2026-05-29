import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/productos_provider.dart';
import '../../providers/pedidos_provider.dart';
import '../../providers/usuarios_provider.dart';
import '../../models/pedido_model.dart';
import '../../widgets/menu_hamburguesa.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (!auth.esAdmin) {
        Navigator.pushReplacementNamed(context, '/home');
        return;
      }
      // Inicialización manejada por AuthProvider
    });
  }

  bool _esHoy(DateTime fecha) {
    final ahora = DateTime.now();
    return fecha.year == ahora.year &&
        fecha.month == ahora.month &&
        fecha.day == ahora.day;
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
    final auth = context.watch<AuthProvider>();
    if (!auth.esAdmin) return const SizedBox();

    final productosProv = context.watch<ProductosProvider>();
    final pedidosProv = context.watch<PedidosProvider>();
    final usuariosProv = context.watch<UsuariosProvider>();

    final productosActivos = productosProv.productos
        .where((p) => p.estaDisponible)
        .length;
    final pedidosHoy = pedidosProv.todosPedidos
        .where((p) => _esHoy(p.fechaPedido))
        .toList();
    final ventasHoy = pedidosHoy.fold<double>(0.0, (sum, p) => sum + p.total);
    final pedidosRecientes = pedidosProv.todosPedidos
      ..sort((a, b) => b.fechaPedido.compareTo(a.fechaPedido));
    final ultimos5 = pedidosRecientes.take(5).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC97B9B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'Panel de Administración ⚙️',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      drawer: const MenuHamburguesa(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjetas de resumen
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildResumenCard(
                  icon: '👥',
                  cantidad: '${usuariosProv.usuarios.length}',
                  label: 'Total Usuarios',
                ),
                _buildResumenCard(
                  icon: '🍰',
                  cantidad: '$productosActivos',
                  label: 'Productos Activos',
                ),
                _buildResumenCard(
                  icon: '📦',
                  cantidad: '${pedidosHoy.length}',
                  label: 'Pedidos Hoy',
                ),
                _buildResumenCard(
                  icon: '💰',
                  cantidad: '\$${ventasHoy.toStringAsFixed(0)}',
                  label: 'Ventas del Día',
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Navegación a módulos
            Text(
              'Módulos de Gestión',
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4A2C2A),
              ),
            ),
            const SizedBox(height: 14),
            _buildModuloItem(
              context,
              icon: '👥',
              titulo: 'Gestión de Usuarios',
              subtitulo: 'Administra clientes y permisos',
              route: '/admin/usuarios',
            ),
            _buildModuloItem(
              context,
              icon: '🍰',
              titulo: 'Gestión de Productos',
              subtitulo: 'Agrega y edita productos',
              route: '/admin/productos',
            ),
            _buildModuloItem(
              context,
              icon: '🗂️',
              titulo: 'Gestión de Categorías',
              subtitulo: 'Organiza tus categorías',
              route: '/admin/categorias',
            ),
            _buildModuloItem(
              context,
              icon: '📦',
              titulo: 'Gestión de Pedidos',
              subtitulo: 'Revisa y actualiza pedidos',
              route: '/admin/pedidos',
            ),
            _buildModuloItem(
              context,
              icon: '🛒',
              titulo: 'Ver Tienda',
              subtitulo: 'Vista de cliente',
              route: '/home',
              isShop: true,
            ),
            const SizedBox(height: 24),

            // Pedidos recientes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pedidos Recientes',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                ),
                if (pedidosProv.todosPedidos.length > 5)
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/admin/pedidos'),
                    child: Text(
                      'Ver todos →',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFE8A0B4),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (ultimos5.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    const Text('📦', style: TextStyle(fontSize: 40)),
                    const SizedBox(height: 8),
                    Text(
                      'No hay pedidos aún',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...ultimos5.map((pedido) => _buildPedidoReciente(pedido)),
          ],
        ),
      ),
    );
  }

  Widget _buildResumenCard({
    required String icon,
    required String cantidad,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8A0B4).withValues(alpha: 0.2),
        ),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(
            cantidad,
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFE8A0B4),
            ),
          ),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 12,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuloItem(
    BuildContext context, {
    required String icon,
    required String titulo,
    required String subtitulo,
    required String route,
    bool isShop = false,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isShop
                ? const Color(0xFFC9A8E0).withValues(alpha: 0.3)
                : const Color(0xFFE8A0B4).withValues(alpha: 0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isShop
                    ? const Color(0xFFC9A8E0).withValues(alpha: 0.15)
                    : const Color(0xFFE8A0B4).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                  Text(
                    subtitulo,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPedidoReciente(PedidoModel pedido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0E6E0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '#${pedido.id.length >= 6 ? pedido.id.substring(0, 6).toUpperCase() : pedido.id}',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A2C2A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      pedido.usuarioNombre,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${pedido.items.length} items — \$${pedido.total.toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: const Color(0xFFE8A0B4),
                  ),
                ),
              ],
            ),
          ),
          // Selector de estado
          GestureDetector(
            onTap: () => _cambiarEstado(pedido),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _colorEstado(pedido.estado).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _labelEstado(pedido.estado),
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _colorEstado(pedido.estado),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _cambiarEstado(PedidoModel pedido) {
    final estados = [
      'pendiente',
      'en_preparacion',
      'listo',
      'entregado',
      'cancelado',
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cambiar estado',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4A2C2A),
                ),
              ),
              const SizedBox(height: 16),
              ...estados.map((e) {
                final selected = e == pedido.estado;
                return GestureDetector(
                  onTap: selected
                      ? null
                      : () async {
                          Navigator.pop(context);
                          await context
                              .read<PedidosProvider>()
                              .actualizarEstado(pedido.id, e);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pedido #${pedido.id.substring(0, 6).toUpperCase()} → $_labelEstado',
                                  style: GoogleFonts.nunito(),
                                ),
                                backgroundColor: _colorEstado(e),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            );
                          }
                        },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? _colorEstado(e).withValues(alpha: 0.12)
                          : const Color(0xFFFDF6F0),
                      borderRadius: BorderRadius.circular(14),
                      border: selected
                          ? Border.all(
                              color: _colorEstado(e).withValues(alpha: 0.4),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _colorEstado(e),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _labelEstado(e),
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                        if (selected) const Spacer() else const Spacer(),
                        if (selected)
                          Icon(
                            Icons.check_circle,
                            color: _colorEstado(e),
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
