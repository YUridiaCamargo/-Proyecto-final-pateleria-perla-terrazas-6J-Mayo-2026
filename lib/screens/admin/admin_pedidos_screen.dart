import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/pedidos_provider.dart';
import '../../models/pedido_model.dart';
import '../../models/carrito_item_model.dart';
import '../../widgets/menu_hamburguesa.dart';

class AdminPedidosScreen extends StatefulWidget {
  const AdminPedidosScreen({super.key});

  @override
  State<AdminPedidosScreen> createState() => _AdminPedidosScreenState();
}

class _AdminPedidosScreenState extends State<AdminPedidosScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _tabs = [
    'Todos',
    'Pendientes',
    'En Preparación',
    'Listos',
    'Entregados',
    'Cancelados',
  ];
  static const _estados = <String?>[
    null,
    'pendiente',
    'en_preparacion',
    'listo',
    'entregado',
    'cancelado',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
    initializeDateFormatting('es', null).then((_) {
      if (!mounted) return;
      context.read<PedidosProvider>().cargarTodosPedidos();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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

  List<String> _opcionesSiguientes(String estado) {
    switch (estado) {
      case 'pendiente':
        return ['en_preparacion', 'cancelado'];
      case 'en_preparacion':
        return ['listo', 'cancelado'];
      case 'listo':
        return ['entregado'];
      default:
        return [];
    }
  }

  String _idCorto(PedidoModel p) => p.id.length >= 8
      ? p.id.substring(0, 8).toUpperCase()
      : p.id.toUpperCase();

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.nunito()),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC97B9B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pushReplacementNamed(context, '/admin'),
        ),
        title: Text(
          '📦 Gestión de Pedidos',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      drawer: const MenuHamburguesa(),
      body: Consumer<PedidosProvider>(
        builder: (ctx, prov, _) {
          final todos = List<PedidoModel>.from(prov.todosPedidos)
            ..sort((a, b) => b.fechaPedido.compareTo(a.fechaPedido));

          final pendientesHoy = todos
              .where((p) => p.estado == 'pendiente' && _esHoy(p.fechaPedido))
              .length;
          final preparacionAhora = todos
              .where((p) => p.estado == 'en_preparacion')
              .length;
          final entregadosHoy = todos
              .where((p) => p.estado == 'entregado' && _esHoy(p.fechaPedido))
              .length;

          final filtrados = _estados[_tabController.index] == null
              ? todos
              : todos
                    .where((p) => p.estado == _estados[_tabController.index])
                    .toList();

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                color: const Color(0xFFC97B9B),
                child: Row(
                  children: [
                    _statCard('⏳', '$pendientesHoy', 'Pendientes hoy'),
                    const SizedBox(width: 10),
                    _statCard('👩‍🍳', '$preparacionAhora', 'En preparación'),
                    const SizedBox(width: 10),
                    _statCard('📦', '$entregadosHoy', 'Entregados hoy'),
                  ],
                ),
              ),
              Container(
                color: const Color(0xFFC97B9B),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelStyle: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  tabs: List.generate(_tabs.length, (i) {
                    final count = _estados[i] == null
                        ? todos.length
                        : todos.where((p) => p.estado == _estados[i]).length;
                    return Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_tabs[i]),
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              Expanded(
                child: prov.cargando
                    ? const Center(child: CircularProgressIndicator())
                    : filtrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('📦', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 8),
                            Text(
                              'No hay pedidos',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: const Color(
                                  0xFF4A2C2A,
                                ).withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                        itemCount: filtrados.length,
                        itemBuilder: (_, i) => _buildPedidoCard(filtrados[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard(String emoji, String count, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              count,
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.nunito(fontSize: 10, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPedidoCard(PedidoModel pedido) {
    final df = DateFormat("d 'de' MMMM, yyyy — h:mm a", 'es');
    final idCorto = _idCorto(pedido);

    return GestureDetector(
      onTap: () => _mostrarDetalle(pedido),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF0E6E0)),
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
            Row(
              children: [
                Text(
                  '#$idCorto',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    color: Color(0xFF4A2C2A),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _colorEstado(pedido.estado).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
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
              ],
            ),
            const SizedBox(height: 8),
            Text(
              pedido.usuarioNombre,
              style: GoogleFonts.nunito(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4A2C2A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              df.format(pedido.fechaPedido),
              style: GoogleFonts.nunito(
                fontSize: 11,
                color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 8),
            ...pedido.items.map(
              (item) => Text(
                '${item.nombre}: ${item.cantidad}',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: const Color(0xFF4A2C2A).withValues(alpha: 0.55),
                ),
              ),
            ),
            if (pedido.notas.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '📝 ${pedido.notas}',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '\$${pedido.total.toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE8A0B4),
                  ),
                ),
                const Spacer(),
                if (_opcionesSiguientes(pedido.estado).isNotEmpty)
                  _buildStatusDropdown(pedido),
                if (pedido.estado == 'entregado' ||
                    pedido.estado == 'cancelado')
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.red,
                    ),
                    onPressed: () => _confirmarEliminar(pedido),
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.only(left: 8),
                    splashRadius: 18,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDropdown(PedidoModel pedido) {
    final opciones = _opcionesSiguientes(pedido.estado);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: _colorEstado(pedido.estado).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: null,
          hint: Text(
            'Cambiar a...',
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4A2C2A),
            ),
          ),
          isDense: true,
          items: opciones.map((estado) {
            return DropdownMenuItem(
              value: estado,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _colorEstado(estado),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _labelEstado(estado),
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (estado) async {
            if (estado == null) return;
            final corto = _idCorto(pedido);
            try {
              await context.read<PedidosProvider>().actualizarEstado(
                pedido.id,
                estado,
              );
              _snack(
                '✅ Pedido #$corto → ${_labelEstado(estado)}',
                _colorEstado(estado),
              );
            } catch (_) {
              _snack('Error al actualizar estado', Colors.red);
            }
          },
        ),
      ),
    );
  }

  void _confirmarEliminar(PedidoModel pedido) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🗑️ Eliminar pedido',
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        content: Text(
          '¿Eliminar pedido #${_idCorto(pedido)} de ${pedido.usuarioNombre}?',
          style: GoogleFonts.nunito(
            fontSize: 14,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.nunito(color: const Color(0xFFBDBDBD)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<PedidosProvider>().eliminarPedido(pedido.id);
                _snack(
                  '✅ Pedido #${_idCorto(pedido)} eliminado',
                  const Color(0xFF81C784),
                );
              } catch (_) {
                _snack('Error al eliminar pedido', Colors.red);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Eliminar',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDetalle(PedidoModel pedido) {
    final df = DateFormat("d 'de' MMMM, yyyy — h:mm a", 'es');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final opciones = _opcionesSiguientes(pedido.estado);
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: ListView(
                controller: scrollController,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pedido #${_idCorto(pedido)}',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _colorEstado(
                            pedido.estado,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _labelEstado(pedido.estado),
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _colorEstado(pedido.estado),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    df.format(pedido.fechaPedido),
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Info del cliente
                  Text(
                    '👤 Cliente',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    pedido.usuarioNombre,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                  if (pedido.metodoPago.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '💳 ${pedido.metodoPago}',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: const Color(0xFF4A2C2A).withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  if (pedido.notas.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '📝 Notas: ${pedido.notas}',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: const Color(0xFF4A2C2A).withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  const Divider(height: 28),
                  // Items
                  Text(
                    '🛒 Items (${pedido.items.length})',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...pedido.items.map((item) => _buildDetalleItem(item)),
                  const Divider(height: 28),
                  // Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4A2C2A),
                        ),
                      ),
                      Text(
                        '\$${pedido.total.toStringAsFixed(2)}',
                        style: GoogleFonts.nunito(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFE8A0B4),
                        ),
                      ),
                    ],
                  ),
                  if (opciones.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Cambiar estado',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A2C2A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...opciones.map(
                      (estado) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              try {
                                await context
                                    .read<PedidosProvider>()
                                    .actualizarEstado(pedido.id, estado);
                                _snack(
                                  '✅ Pedido #${_idCorto(pedido)} → ${_labelEstado(estado)}',
                                  _colorEstado(estado),
                                );
                              } catch (_) {
                                _snack(
                                  'Error al actualizar estado',
                                  Colors.red,
                                );
                              }
                            },
                            icon: Icon(
                              estado == 'cancelado'
                                  ? Icons.cancel_outlined
                                  : Icons.check_circle_outline,
                              color: Colors.white,
                            ),
                            label: Text(
                              _labelEstado(estado),
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: estado == 'cancelado'
                                  ? Colors.red
                                  : _colorEstado(estado),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetalleItem(CarritoItemModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF6F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: item.imagenUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: item.imagenUrl,
                    memCacheWidth: 96,
                    memCacheHeight: 96,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(
                      width: 48,
                      height: 48,
                      color: const Color(0xFFF0E6E0),
                      child: const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    errorWidget: (_, _, _) => Container(
                      width: 48,
                      height: 48,
                      color: const Color(0xFFF0E6E0),
                      child: const Icon(
                        Icons.image,
                        size: 24,
                        color: Color(0xFFC9A8E0),
                      ),
                    ),
                  )
                : Container(
                    width: 48,
                    height: 48,
                    color: const Color(0xFFF0E6E0),
                    child: const Icon(
                      Icons.image,
                      size: 24,
                      color: Color(0xFFC9A8E0),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.nombre,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.cantidad} x \$${item.precio.toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${item.subtotal.toStringAsFixed(2)}',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFE8A0B4),
            ),
          ),
        ],
      ),
    );
  }
}
