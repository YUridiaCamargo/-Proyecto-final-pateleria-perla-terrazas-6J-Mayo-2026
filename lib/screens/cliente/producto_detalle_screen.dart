import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/producto_model.dart';
import '../../providers/carrito_provider.dart';

class ProductoDetalleScreen extends StatefulWidget {
  const ProductoDetalleScreen({super.key});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  int _cantidad = 1;

  @override
  Widget build(BuildContext context) {
    final producto =
        ModalRoute.of(context)!.settings.arguments as ProductoModel;
    final carrito = context.watch<CarritoProvider>();
    final enCarrito = carrito.estaEnCarrito(producto.id);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      body: Column(
        children: [
          // Imagen + botón volver
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Imagen
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(28),
                          bottomRight: Radius.circular(28),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: 280,
                          child: producto.imagenUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: producto.imagenUrl,
                                  memCacheWidth: 600,
                                  memCacheHeight: 560,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) => _imagePlaceholder(),
                                  errorWidget: (_, _, _) => _imagePlaceholder(),
                                )
                              : _imagePlaceholder(),
                        ),
                      ),
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 16,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Color(0xFF4A2C2A),
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nombre
                        Text(
                          producto.nombre,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Precio
                        Text(
                          '\$${producto.precio.toStringAsFixed(2)}',
                          style: GoogleFonts.nunito(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE8A0B4),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Disponibilidad
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: producto.estaDisponible
                                    ? const Color(
                                        0xFFE8A0B4,
                                      ).withValues(alpha: 0.12)
                                    : Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: producto.estaDisponible
                                          ? const Color(0xFF4CAF50)
                                          : Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    producto.estaDisponible
                                        ? 'Disponible'
                                        : 'No disponible',
                                    style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: producto.estaDisponible
                                          ? const Color(0xFF4CAF50)
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (producto.categoriaNombre.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFC9A8E0,
                                  ).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  producto.categoriaNombre,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFC9A8E0),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Descripción
                        if (producto.descripcion.isNotEmpty) ...[
                          Text(
                            'Descripción',
                            style: GoogleFonts.nunito(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF4A2C2A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            producto.descripcion,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              color: const Color(
                                0xFF4A2C2A,
                              ).withValues(alpha: 0.7),
                              height: 1.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        // Control de cantidad
                        if (producto.estaDisponible) ...[
                          Text(
                            'Cantidad',
                            style: GoogleFonts.nunito(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF4A2C2A),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _buildCantidadBtn(
                                icon: Icons.remove,
                                onTap: () {
                                  if (_cantidad > 1) {
                                    setState(() => _cantidad--);
                                  }
                                },
                              ),
                              Container(
                                width: 48,
                                height: 48,
                                alignment: Alignment.center,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFF0E6E0),
                                  ),
                                ),
                                child: Text(
                                  '$_cantidad',
                                  style: GoogleFonts.nunito(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF4A2C2A),
                                  ),
                                ),
                              ),
                              _buildCantidadBtn(
                                icon: Icons.add,
                                onTap: () => setState(() => _cantidad++),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Botones inferiores
          if (producto.estaDisponible)
            Container(
              padding: EdgeInsets.fromLTRB(
                24,
                12,
                24,
                MediaQuery.of(context).padding.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF6F0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE8A0B4), Color(0xFFC9A8E0)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFE8A0B4,
                            ).withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          for (var i = 0; i < _cantidad; i++) {
                            context.read<CarritoProvider>().agregarItem(
                              producto,
                            );
                          }
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '$_cantidad x ${producto.nombre} agregado al carrito',
                                style: GoogleFonts.nunito(),
                              ),
                              backgroundColor: const Color(0xFFE8A0B4),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          );
                          setState(() => _cantidad = 1);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: Text(
                          '🛒 Agregar al Carrito',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (enCarrito) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/carrito'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFC9A8E0),
                          side: const BorderSide(color: Color(0xFFC9A8E0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: Text(
                          'Ver Carrito →',
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFC9A8E0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCantidadBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFE8A0B4).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFFE8A0B4), size: 22),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE8A0B4).withValues(alpha: 0.25),
            const Color(0xFFC9A8E0).withValues(alpha: 0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(child: Text('🎂', style: TextStyle(fontSize: 72))),
    );
  }
}
