import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../providers/auth_provider.dart';
import '../../providers/productos_provider.dart';
import '../../providers/carrito_provider.dart';
import '../../models/producto_model.dart';
import '../../widgets/menu_hamburguesa.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductosProvider>().inicializar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final productosProv = context.watch<ProductosProvider>();
    final carrito = context.watch<CarritoProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDF6F0),
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF4A2C2A)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          '🎀 Dulce Tentación',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Color(0xFF4A2C2A),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/carrito'),
                ),
                if (carrito.totalItems > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8A0B4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFDF6F0),
                          width: 2,
                        ),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        '${carrito.totalItems}',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      drawer: const MenuHamburguesa(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección bienvenida
            if (auth.estaAutenticado && auth.usuarioActual != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFE8A0B4).withValues(alpha: 0.15),
                      const Color(0xFFC9A8E0).withValues(alpha: 0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE8A0B4), Color(0xFFC9A8E0)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (auth.usuarioActual!.nombre.isNotEmpty
                                  ? auth.usuarioActual!.nombre[0]
                                  : '?')
                              .toUpperCase(),
                          style: GoogleFonts.nunito(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, ${auth.usuarioActual!.nombre}! 👋',
                            style: GoogleFonts.nunito(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF4A2C2A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '¿Qué se te antoja hoy?',
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: const Color(
                                0xFF4A2C2A,
                              ).withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (auth.estaAutenticado && auth.usuarioActual != null)
              const SizedBox(height: 24),

            // Sección categorías
            if (productosProv.categorias.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categorías',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A2C2A),
                    ),
                  ),
                  Text(
                    '${productosProv.categorias.length} disponibles',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: productosProv.categorias.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    if (i == 0) {
                      final selected =
                          productosProv.categoriaSeleccionada == 'todas';
                      return _CategoriaChip(
                        label: 'Todas',
                        icon: '🌟',
                        selected: selected,
                        onTap: () =>
                            productosProv.seleccionarCategoria('todas'),
                      );
                    }
                    final cat = productosProv.categorias[i - 1];
                    final selected =
                        productosProv.categoriaSeleccionada == cat.id;
                    return _CategoriaChip(
                      label: cat.nombre,
                      icon: '🍰',
                      selected: selected,
                      onTap: () => productosProv.seleccionarCategoria(cat.id),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Sección productos
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Nuestros Productos',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                ),
                if (productosProv.productosFiltrados.isNotEmpty)
                  Text(
                    '${productosProv.productosFiltrados.length} items',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            if (productosProv.cargando)
              _buildShimmerGrid()
            else if (productosProv.productosFiltrados.isEmpty)
              _buildEmptyState()
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: productosProv.productosFiltrados.length,
                itemBuilder: (_, i) => _ProductoCard(
                  producto: productosProv.productosFiltrados[i],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 4,
      itemBuilder: (_, _) => Shimmer.fromColors(
        baseColor: const Color(0xFFF0E6E0),
        highlightColor: Colors.white,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0E6E0),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Text('🧁', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'No hay productos disponibles',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pronto tendremos delicias para ti',
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriaChip extends StatelessWidget {
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoriaChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8A0B4) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? const Color(0xFFE8A0B4) : const Color(0xFFF0E6E0),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFFE8A0B4).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF4A2C2A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductoCard extends StatelessWidget {
  final ProductoModel producto;

  const _ProductoCard({required this.producto});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        '/producto_detalle',
        arguments: producto,
      ),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Expanded(
              child: producto.imagenUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: producto.imagenUrl,
                      memCacheWidth: 300,
                      memCacheHeight: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => _imagePlaceholder(),
                      errorWidget: (_, _, _) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),
            // Información
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF4A2C2A),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${producto.precio.toStringAsFixed(2)}',
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE8A0B4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () => context
                            .read<CarritoProvider>()
                            .agregarItem(producto),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFE8A0B4,
                            ).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add,
                                size: 14,
                                color: const Color(0xFFE8A0B4),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Agregar',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFE8A0B4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE8A0B4).withValues(alpha: 0.2),
            const Color(0xFFC9A8E0).withValues(alpha: 0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(child: Text('🎂', style: TextStyle(fontSize: 40))),
    );
  }
}
