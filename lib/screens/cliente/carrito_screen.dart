import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/carrito_provider.dart';
import '../../providers/pedidos_provider.dart';
import '../../providers/auth_provider.dart';

// ─── Métodos de pago disponibles ───────────────────────────────────────────
class _MetodoPago {
  final String id;
  final String nombre;
  final String emoji;
  final Color color;
  const _MetodoPago(this.id, this.nombre, this.emoji, this.color);
}

const _metodosPago = [
  _MetodoPago('efectivo', 'Efectivo', '💵', Color(0xFF81C784)),
  _MetodoPago('tarjeta', 'Tarjeta', '💳', Color(0xFF64B5F6)),
  _MetodoPago('transferencia', 'Transferencia', '🏦', Color(0xFFC9A8E0)),
  _MetodoPago('paypal', 'PayPal', '🅿️', Color(0xFF0070BA)),
  _MetodoPago('mercado_pago', 'Mercado Pago', '📱', Color(0xFF00AEEF)),
];

// ─── Pantalla del carrito ───────────────────────────────────────────────────
class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final _notasCtrl = TextEditingController();
  String _metodoPago = 'efectivo';

  // Efectivo
  final _montoRecibidoCtrl = TextEditingController();

  // Tarjeta
  final _numTarjetaCtrl = TextEditingController();
  final _fechaExpCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _titularCtrl = TextEditingController();

  // Transferencia
  final _bancoCtrl = TextEditingController();
  final _numCuentaCtrl = TextEditingController();
  final _refTransferenciaCtrl = TextEditingController();

  // PayPal
  final _emailPaypalCtrl = TextEditingController();

  // Mercado Pago
  final _telefonoMPCtrl = TextEditingController();
  final _refMPCtrl = TextEditingController();

  @override
  void dispose() {
    _notasCtrl.dispose();
    _montoRecibidoCtrl.dispose();
    _numTarjetaCtrl.dispose();
    _fechaExpCtrl.dispose();
    _cvvCtrl.dispose();
    _titularCtrl.dispose();
    _bancoCtrl.dispose();
    _numCuentaCtrl.dispose();
    _refTransferenciaCtrl.dispose();
    _emailPaypalCtrl.dispose();
    _telefonoMPCtrl.dispose();
    _refMPCtrl.dispose();
    super.dispose();
  }

  _MetodoPago get _metodoActual =>
      _metodosPago.firstWhere((m) => m.id == _metodoPago);

  Map<String, String> _buildPagoDetalles() {
    switch (_metodoPago) {
      case 'efectivo':
        return {'montoRecibido': _montoRecibidoCtrl.text.trim()};
      case 'tarjeta':
        return {
          'numeroTarjeta': _numTarjetaCtrl.text.trim(),
          'fechaExpiracion': _fechaExpCtrl.text.trim(),
          'cvv': _cvvCtrl.text.trim(),
          'titular': _titularCtrl.text.trim(),
        };
      case 'transferencia':
        return {
          'banco': _bancoCtrl.text.trim(),
          'numeroCuenta': _numCuentaCtrl.text.trim(),
          'referencia': _refTransferenciaCtrl.text.trim(),
        };
      case 'paypal':
        return {'email': _emailPaypalCtrl.text.trim()};
      case 'mercado_pago':
        return {
          'telefono': _telefonoMPCtrl.text.trim(),
          'referencia': _refMPCtrl.text.trim(),
        };
      default:
        return {};
    }
  }

  double _calcularCambio(double total) {
    final monto = double.tryParse(_montoRecibidoCtrl.text.trim()) ?? 0;
    return monto > total ? monto - total : 0;
  }

  // Validación antes de hacer el pedido
  String? _validarPago(double total) {
    switch (_metodoPago) {
      case 'efectivo':
        final monto = double.tryParse(_montoRecibidoCtrl.text.trim()) ?? 0;
        if (_montoRecibidoCtrl.text.trim().isEmpty) {
          return null; // campo opcional
        }
        if (monto < total) {
          return 'El monto recibido (\$${monto.toStringAsFixed(2)}) es menor al total (\$${total.toStringAsFixed(2)})';
        }
        return null;
      case 'tarjeta':
        if (_numTarjetaCtrl.text.trim().length < 13) {
          return 'Ingresa un número de tarjeta válido';
        }
        if (_fechaExpCtrl.text.trim().length < 5) {
          return 'Ingresa la fecha de expiración (MM/AA)';
        }
        if (_cvvCtrl.text.trim().length < 3) {
          return 'Ingresa el CVV de 3 dígitos';
        }
        if (_titularCtrl.text.trim().isEmpty) {
          return 'Ingresa el nombre del titular';
        }
        return null;
      case 'transferencia':
        if (_bancoCtrl.text.trim().isEmpty) return 'Ingresa el banco';
        if (_numCuentaCtrl.text.trim().isEmpty) {
          return 'Ingresa el número de cuenta';
        }
        return null;
      case 'paypal':
        if (!_emailPaypalCtrl.text.trim().contains('@')) {
          return 'Ingresa un email de PayPal válido';
        }
        return null;
      case 'mercado_pago':
        if (_telefonoMPCtrl.text.trim().isEmpty) {
          return 'Ingresa el teléfono asociado a Mercado Pago';
        }
        return null;
      default:
        return null;
    }
  }

  Future<void> _realizarPedido() async {
    final carrito = context.read<CarritoProvider>();
    final auth = context.read<AuthProvider>();
    final pedidos = context.read<PedidosProvider>();

    // Validar pago
    final errorPago = _validarPago(carrito.totalPrecio);
    if (errorPago != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('⚠️ $errorPago', style: GoogleFonts.nunito()),
          backgroundColor: const Color(0xFFFFA726),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
      return;
    }

    try {
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Confirmar Pedido',
            style: GoogleFonts.playfairDisplay(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A2C2A),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¿Confirmas tu pedido por \$${carrito.totalPrecio.toStringAsFixed(2)}?',
                style: GoogleFonts.nunito(
                  color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    _metodoActual.emoji,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Pago con ${_metodoActual.nombre}',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: _metodoActual.color,
                    ),
                  ),
                ],
              ),
              if (_metodoPago == 'efectivo' &&
                  _montoRecibidoCtrl.text.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Cambio estimado: \$${_calcularCambio(carrito.totalPrecio).toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: const Color(0xFF81C784),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancelar',
                style: GoogleFonts.nunito(color: const Color(0xFFBDBDBD)),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF81C784),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                '✅ Confirmar',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );

      if (confirmado != true || !mounted) return;

      final nombreMetodo = _metodoActual.nombre;

      final exito = await pedidos.realizarPedido(
        carrito.items,
        carrito.totalPrecio,
        nombreMetodo,
        _buildPagoDetalles(),
        _notasCtrl.text.trim(),
        auth.usuarioActual?.id ?? '',
        auth.usuarioActual?.nombre ?? '',
      );

      if (!mounted) return;

      if (exito) {
        carrito.limpiarCarrito();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ ¡Pedido realizado con éxito!',
              style: GoogleFonts.nunito(),
            ),
            backgroundColor: const Color(0xFF81C784),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
        Navigator.pushReplacementNamed(context, '/mis_pedidos');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error al realizar el pedido',
              style: GoogleFonts.nunito(),
            ),
            backgroundColor: Colors.red.shade300,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error inesperado: ${e.toString()}',
            style: GoogleFonts.nunito(),
          ),
          backgroundColor: Colors.red.shade300,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CarritoProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF6F0),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF4A2C2A),
            size: 22,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Mi Carrito 🛒',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
      ),
      body: carrito.estaVacio
          ? _buildEmpty(context)
          : _buildCart(context, carrito),
    );
  }

  // ── Carrito vacío ──────────────────────────────────────────────────────────
  Widget _buildEmpty(BuildContext context) {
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
              child: Text('🛒', style: TextStyle(fontSize: 48)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Tu carrito está vacío',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A2C2A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega productos deliciosos 🍰',
            style: GoogleFonts.nunito(
              fontSize: 14,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 220,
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
                  'Seguir Comprando →',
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

  // ── Carrito con productos ──────────────────────────────────────────────────
  Widget _buildCart(BuildContext context, CarritoProvider carrito) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 16;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Lista de items
        ...List.generate(
          carrito.items.length,
          (i) => Padding(
            padding: EdgeInsets.fromLTRB(20, i == 0 ? 8 : 0, 20, 12),
            child: _buildCartItem(context, carrito.items[i], carrito),
          ),
        ),
        // Panel inferior
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(24, 20, 24, bottomPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Notas
              TextField(
                controller: _notasCtrl,
                maxLines: 2,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: const Color(0xFF4A2C2A),
                ),
                decoration: InputDecoration(
                  hintText: '✏️ Notas especiales para el pedido...',
                  hintStyle: GoogleFonts.nunito(
                    fontSize: 13,
                    color: const Color(0xFF4A2C2A).withValues(alpha: 0.4),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFDF6F0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Selector de método de pago ─────────────────────────────
              Text(
                'Método de pago',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4A2C2A),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _metodosPago.map((m) {
                    final seleccionado = _metodoPago == m.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _metodoPago = m.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: seleccionado
                                ? m.color.withValues(alpha: 0.12)
                                : const Color(0xFFFDF6F0),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: seleccionado
                                  ? m.color
                                  : const Color(0xFFF0E6E0),
                              width: seleccionado ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                m.emoji,
                                style: const TextStyle(fontSize: 22),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.nombre,
                                style: GoogleFonts.nunito(
                                  fontSize: 10,
                                  fontWeight: seleccionado
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: seleccionado
                                      ? m.color
                                      : const Color(
                                          0xFF4A2C2A,
                                        ).withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // ── Campos específicos del método ──────────────────────────
              ..._buildPagoFields(carrito.totalPrecio),
              const SizedBox(height: 14),

              // Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total:',
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                  Text(
                    '\$${carrito.totalPrecio.toStringAsFixed(2)}',
                    style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE8A0B4),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botón realizar pedido
              Consumer<PedidosProvider>(
                builder: (_, pedidos, _) => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF81C784), Color(0xFF66BB6A)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: pedidos.cargando ? null : _realizarPedido,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: pedidos.cargando
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              '✅ Realizar Pedido',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Botón seguir comprando
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/home'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFC9A8E0),
                    side: const BorderSide(color: Color(0xFFC9A8E0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: Text(
                    '← Seguir Comprando',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFC9A8E0),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Campos de pago según método seleccionado ────────────────────────────
  List<Widget> _buildPagoFields(double total) {
    final inputDeco = _inputDeco;

    switch (_metodoPago) {
      // ── Efectivo ──────────────────────────────────────────────────────
      case 'efectivo':
        final cambio = _calcularCambio(total);
        return [
          TextField(
            controller: _montoRecibidoCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Monto recibido (opcional)',
              prefixText: '\$ ',
              prefixIcon: const Icon(
                Icons.attach_money_rounded,
                color: Color(0xFF81C784),
                size: 20,
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_montoRecibidoCtrl.text.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: cambio > 0
                    ? const Color(0xFF81C784).withValues(alpha: 0.1)
                    : const Color(0xFFFF7043).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Text(
                    cambio > 0 ? '💚' : '⚠️',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    cambio > 0
                        ? 'Cambio: \$${cambio.toStringAsFixed(2)}'
                        : 'Monto insuficiente',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: cambio > 0
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFBF360C),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ];

      // ── Tarjeta ───────────────────────────────────────────────────────
      case 'tarjeta':
        return [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF64B5F6), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💳 Datos de la tarjeta',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _numTarjetaCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                  decoration: InputDecoration(
                    hintText: '•••• •••• •••• ••••',
                    hintStyle: GoogleFonts.nunito(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 2,
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _fechaExpCtrl,
                        keyboardType: TextInputType.datetime,
                        maxLength: 5,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                        decoration: InputDecoration(
                          hintText: 'MM/AA',
                          hintStyle: GoogleFonts.nunito(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        onChanged: (v) {
                          if (v.length == 2 && !v.contains('/')) {
                            _fechaExpCtrl.text = '$v/';
                            _fechaExpCtrl
                                .selection = TextSelection.fromPosition(
                              TextPosition(offset: _fechaExpCtrl.text.length),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _cvvCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        obscureText: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                        decoration: InputDecoration(
                          hintText: 'CVV',
                          hintStyle: GoogleFonts.nunito(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.15),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titularCtrl,
                  textCapitalization: TextCapitalization.words,
                  style: GoogleFonts.nunito(fontSize: 13, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Nombre del titular',
                    hintStyle: GoogleFonts.nunito(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '🔒 Tus datos están seguros y encriptados',
            style: GoogleFonts.nunito(
              fontSize: 11,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.4),
            ),
          ),
        ];

      // ── Transferencia bancaria ─────────────────────────────────────────
      case 'transferencia':
        return [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFC9A8E0).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFC9A8E0).withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🏦 Datos bancarios para transferir:',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Banco: BBVA  |  CLABE: 1234 5678 9012 3456 78',
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _bancoCtrl,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Tu banco de origen',
              prefixIcon: const Icon(
                Icons.account_balance_rounded,
                color: Color(0xFFC9A8E0),
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _numCuentaCtrl,
            keyboardType: TextInputType.number,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Número de cuenta o CLABE',
              prefixIcon: const Icon(
                Icons.credit_card_rounded,
                color: Color(0xFFC9A8E0),
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _refTransferenciaCtrl,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Número de referencia (opcional)',
              prefixIcon: const Icon(
                Icons.tag_rounded,
                color: Color(0xFFC9A8E0),
                size: 20,
              ),
            ),
          ),
        ];

      // ── PayPal ────────────────────────────────────────────────────────
      case 'paypal':
        return [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0070BA).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF0070BA).withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                const Text('🅿️', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pago por PayPal',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF003087),
                        ),
                      ),
                      Text(
                        'Ingresa el email de tu cuenta PayPal para procesar el pago.',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          color: const Color(0xFF003087).withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _emailPaypalCtrl,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Email de PayPal',
              prefixIcon: const Icon(
                Icons.email_rounded,
                color: Color(0xFF0070BA),
                size: 20,
              ),
            ),
          ),
        ];

      // ── Mercado Pago ──────────────────────────────────────────────────
      case 'mercado_pago':
        return [
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF00AEEF).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00AEEF).withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                const Text('📱', style: TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Paga con tu cuenta de Mercado Pago desde la app.',
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      color: const Color(0xFF006490).withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _telefonoMPCtrl,
            keyboardType: TextInputType.phone,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Teléfono asociado a Mercado Pago',
              prefixIcon: const Icon(
                Icons.phone_android_rounded,
                color: Color(0xFF00AEEF),
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _refMPCtrl,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A),
            ),
            decoration: inputDeco.copyWith(
              hintText: 'Referencia del pago (opcional)',
              prefixIcon: const Icon(
                Icons.confirmation_number_rounded,
                color: Color(0xFF00AEEF),
                size: 20,
              ),
            ),
          ),
        ];

      default:
        return [];
    }
  }

  InputDecoration get _inputDeco => InputDecoration(
    filled: true,
    fillColor: const Color(0xFFFDF6F0),
    hintStyle: GoogleFonts.nunito(
      fontSize: 13,
      color: const Color(0xFF4A2C2A).withValues(alpha: 0.4),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE8A0B4), width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );

  // ── Item del carrito ───────────────────────────────────────────────────────
  Widget _buildCartItem(
    BuildContext context,
    dynamic item,
    CarritoProvider carrito,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Imagen
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 60,
              height: 60,
              child: item.imagenUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: item.imagenUrl,
                      memCacheWidth: 120,
                      memCacheHeight: 120,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => _imagePlaceholder(),
                      errorWidget: (_, _, _) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
          ),
          const SizedBox(width: 14),
          // Info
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${item.precio.toStringAsFixed(2)} c/u',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: const Color(0xFFE8A0B4),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _qtyBtn(
                      icon: Icons.remove,
                      onTap: () => carrito.disminuirCantidad(item.productoId),
                    ),
                    Container(
                      width: 32,
                      height: 28,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF6F0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${item.cantidad}',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4A2C2A),
                        ),
                      ),
                    ),
                    _qtyBtn(
                      icon: Icons.add,
                      onTap: () => carrito.aumentarCantidad(item.productoId),
                    ),
                    const SizedBox(width: 12),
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
              ],
            ),
          ),
          // Eliminar
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFE57373),
              size: 20,
            ),
            onPressed: () => carrito.quitarItem(item.productoId),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFE8A0B4).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFFE8A0B4), size: 16),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE8A0B4).withValues(alpha: 0.2),
            const Color(0xFFC9A8E0).withValues(alpha: 0.15),
          ],
        ),
      ),
      child: const Center(child: Text('🧁', style: TextStyle(fontSize: 24))),
    );
  }
}
