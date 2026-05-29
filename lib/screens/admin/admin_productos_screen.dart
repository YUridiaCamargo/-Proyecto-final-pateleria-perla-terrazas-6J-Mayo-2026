import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/productos_provider.dart';
import '../../models/producto_model.dart';
import '../../services/storage_service.dart';

class AdminProductosScreen extends StatefulWidget {
  const AdminProductosScreen({super.key});

  @override
  State<AdminProductosScreen> createState() => _AdminProductosScreenState();
}

class _AdminProductosScreenState extends State<AdminProductosScreen> {
  final _busquedaCtrl = TextEditingController();
  String _filtro = '';
  String _categoriaFiltro = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductosProvider>().inicializar();
    });
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<ProductoModel> _filtrar(List<ProductoModel> productos) {
    var lista = productos;
    if (_filtro.isNotEmpty) {
      final q = _filtro.toLowerCase();
      lista = lista.where((p) => p.nombre.toLowerCase().contains(q)).toList();
    }
    if (_categoriaFiltro.isNotEmpty) {
      lista = lista.where((p) => p.categoriaId == _categoriaFiltro).toList();
    }
    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProductosProvider>();
    final productos = _filtrar(prov.productos);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC97B9B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '🍰 Gestión de Productos',
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarProductoDialog(context),
        backgroundColor: const Color(0xFFE8A0B4),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Agregar Producto',
          style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      body: Column(
        children: [
          // Barra búsqueda
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            color: const Color(0xFFC97B9B),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _busquedaCtrl,
                onChanged: (v) => setState(() => _filtro = v),
                style: GoogleFonts.nunito(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar producto...',
                  hintStyle: GoogleFonts.nunito(
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          // Chips categorías
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: const Color(0xFFC97B9B),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: prov.categorias.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final selected = i == 0
                      ? _categoriaFiltro.isEmpty
                      : _categoriaFiltro == prov.categorias[i - 1].id;
                  final label = i == 0
                      ? 'Todas'
                      : prov.categorias[i - 1].nombre;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _categoriaFiltro = i == 0
                          ? ''
                          : prov.categorias[i - 1].id;
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withValues(alpha: 0.95)
                            : Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: selected
                                ? const Color(0xFF4A2C2A)
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Lista
          Expanded(
            child: prov.cargando
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFE8A0B4)),
                  )
                : productos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🍰', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 12),
                        Text(
                          _filtro.isNotEmpty
                              ? 'Sin resultados para "$_filtro"'
                              : 'No hay productos',
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            color: const Color(
                              0xFF4A2C2A,
                            ).withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                    itemCount: productos.length,
                    itemBuilder: (_, i) => _buildProductoCard(productos[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductoCard(ProductoModel producto) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              width: 80,
              height: 80,
              child: producto.imagenUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: producto.imagenUrl,
                      memCacheWidth: 160,
                      memCacheHeight: 160,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => _imgPlaceholder(),
                      errorWidget: (_, _, _) => _imgPlaceholder(),
                    )
                  : _imgPlaceholder(),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${producto.precio.toStringAsFixed(2)}',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE8A0B4),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (producto.categoriaNombre.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFC9A8E0,
                          ).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          producto.categoriaNombre,
                          style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFC9A8E0),
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: producto.stock < 5
                            ? Colors.red.withValues(alpha: 0.1)
                            : const Color(0xFF81C784).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Stock: ${producto.stock}',
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: producto.stock < 5
                              ? Colors.red
                              : const Color(0xFF4CAF50),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Acciones
          Column(
            children: [
              Switch(
                value: producto.estaDisponible,
                activeTrackColor: const Color(0xFF81C784),
                onChanged: (v) async {
                  final actualizado = producto.copyWith(estaDisponible: v);
                  try {
                    await context.read<ProductosProvider>().editarProducto(
                      actualizado,
                    );
                  } catch (_) {
                    if (mounted) {
                      _snack('Error al actualizar', Colors.red.shade300);
                    }
                  }
                },
              ),
              Row(
                children: [
                  _btnAccion(
                    Icons.edit_outlined,
                    const Color(0xFFE8A0B4),
                    () => _mostrarProductoDialog(context, producto: producto),
                  ),
                  const SizedBox(width: 4),
                  _btnAccion(
                    Icons.delete_outline_rounded,
                    Colors.red,
                    () => _mostrarEliminarDialog(context, producto),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE8A0B4).withValues(alpha: 0.2),
            const Color(0xFFC9A8E0).withValues(alpha: 0.15),
          ],
        ),
      ),
      child: const Center(child: Text('🎂', style: TextStyle(fontSize: 28))),
    );
  }

  Widget _btnAccion(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }

  // ==================== DIÁLOGO PRODUCTO (AGREGAR / EDITAR) ====================

  void _mostrarProductoDialog(BuildContext context, {ProductoModel? producto}) {
    final esEdicion = producto != null;
    final nombreCtrl = TextEditingController(text: producto?.nombre ?? '');
    final descripcionCtrl = TextEditingController(
      text: producto?.descripcion ?? '',
    );
    final precioCtrl = TextEditingController(
      text: producto?.precio.toStringAsFixed(2) ?? '',
    );
    final stockCtrl = TextEditingController(
      text: producto?.stock.toString() ?? '',
    );
    String? categoriaId = producto?.categoriaId;
    String? categoriaNombre = producto?.categoriaNombre;
    bool disponible = producto?.estaDisponible ?? true;
    Uint8List? imagenBytes;
    XFile? imagenXFile;
    String? imagenUrlExistente = producto?.imagenUrl;
    bool subiendo = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setDialogState) {
          final phone = MediaQuery.of(ctx).size.width < 600;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            insetPadding: EdgeInsets.symmetric(
              horizontal: phone ? 8 : 40,
              vertical: phone ? 12 : 24,
            ),
            contentPadding: EdgeInsets.fromLTRB(
              phone ? 16 : 24,
              8,
              phone ? 16 : 24,
              0,
            ),
            title: Text(
              esEdicion ? '✏️ Editar Producto' : '➕ Agregar Producto',
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4A2C2A),
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Imagen
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 800,
                          maxHeight: 800,
                          imageQuality: 85,
                        );
                        if (picked != null) {
                          final bytes = await picked.readAsBytes();
                          setDialogState(() {
                            imagenBytes = bytes;
                            imagenXFile = picked;
                            imagenUrlExistente = null;
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF6F0),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color:
                                imagenBytes != null ||
                                    (imagenUrlExistente?.isNotEmpty == true)
                                ? const Color(0xFFE8A0B4)
                                : const Color(
                                    0xFFE8A0B4,
                                  ).withValues(alpha: 0.3),
                            width: imagenBytes != null ? 2 : 1,
                          ),
                        ),
                        child: imagenBytes != null
                            ? Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.memory(
                                      imagenBytes!,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                  // Badge de cambiar
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.55,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.edit,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Cambiar',
                                            style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : (imagenUrlExistente?.isNotEmpty == true)
                            ? Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: CachedNetworkImage(
                                      imageUrl: imagenUrlExistente!,
                                      memCacheWidth: 400,
                                      memCacheHeight: 400,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                      placeholder: (_, _) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      errorWidget: (_, _, _) =>
                                          _imgPickerPlaceholder(),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.55,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.edit,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Cambiar',
                                            style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : _imgPickerPlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Nombre
                    TextField(
                      controller: nombreCtrl,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _input('Nombre *', Icons.label_outline),
                    ),
                    const SizedBox(height: 12),
                    // Descripción
                    TextField(
                      controller: descripcionCtrl,
                      maxLines: 3,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _input(
                        'Descripción *',
                        Icons.description_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Precio
                    TextField(
                      controller: precioCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _input('Precio *', Icons.attach_money),
                    ),
                    const SizedBox(height: 12),
                    // Stock
                    TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _input('Stock *', Icons.inventory_2_outlined),
                    ),
                    const SizedBox(height: 12),
                    // Categoría
                    DropdownButtonFormField<String>(
                      initialValue: categoriaId,
                      items: context
                          .read<ProductosProvider>()
                          .categorias
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(
                                c.nombre,
                                style: GoogleFonts.nunito(
                                  color: const Color(0xFF4A2C2A),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        final cat = context
                            .read<ProductosProvider>()
                            .categorias
                            .firstWhere((c) => c.id == v);
                        setDialogState(() {
                          categoriaId = v;
                          categoriaNombre = cat.nombre;
                        });
                      },
                      decoration: _input('Categoría', Icons.category_outlined),
                      hint: Text(
                        'Seleccionar categoría',
                        style: GoogleFonts.nunito(
                          color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Disponible
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Disponible',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                        Switch(
                          value: disponible,
                          activeTrackColor: const Color(0xFF81C784),
                          onChanged: (v) =>
                              setDialogState(() => disponible = v),
                        ),
                      ],
                    ),
                    if (subiendo) ...[
                      const SizedBox(height: 16),
                      const LinearProgressIndicator(color: Color(0xFFE8A0B4)),
                    ],
                  ],
                ),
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
                onPressed: subiendo
                    ? null
                    : () async {
                        if (nombreCtrl.text.trim().isEmpty ||
                            descripcionCtrl.text.trim().isEmpty ||
                            precioCtrl.text.trim().isEmpty ||
                            stockCtrl.text.trim().isEmpty) {
                          return;
                        }
                        setDialogState(() => subiendo = true);
                        final prov = context.read<ProductosProvider>();
                        final navigator = Navigator.of(ctx);
                        try {
                          String imagenUrl = imagenUrlExistente ?? '';
                          if (imagenBytes != null && imagenXFile != null) {
                            final url = await StorageService().subirImagenBytes(
                              imagenBytes!,
                              imagenXFile!.name,
                            );
                            if (url != null) imagenUrl = url;
                          }
                          if (esEdicion) {
                            final actualizado = producto.copyWith(
                              nombre: nombreCtrl.text.trim(),
                              descripcion: descripcionCtrl.text.trim(),
                              precio:
                                  double.tryParse(precioCtrl.text.trim()) ?? 0,
                              stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                              categoriaId: categoriaId ?? '',
                              categoriaNombre: categoriaNombre ?? '',
                              imagenUrl: imagenUrl,
                              estaDisponible: disponible,
                            );
                            await prov.editarProducto(actualizado);
                          } else {
                            final id = DateTime.now().millisecondsSinceEpoch
                                .toString();
                            final nuevo = ProductoModel(
                              id: id,
                              nombre: nombreCtrl.text.trim(),
                              descripcion: descripcionCtrl.text.trim(),
                              precio:
                                  double.tryParse(precioCtrl.text.trim()) ?? 0,
                              stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
                              categoriaId: categoriaId ?? '',
                              categoriaNombre: categoriaNombre ?? '',
                              imagenUrl: imagenUrl,
                              estaDisponible: disponible,
                            );
                            await prov.agregarProducto(nuevo);
                          }
                          if (!mounted) return;
                          navigator.pop();
                          _snack(
                            esEdicion
                                ? '✅ Producto actualizado'
                                : '✅ Producto creado',
                            const Color(0xFF81C784),
                          );
                        } catch (_) {
                          setDialogState(() => subiendo = false);
                          if (!mounted) return;
                          _snack(
                            'Error al guardar producto',
                            Colors.red.shade300,
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8A0B4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  esEdicion ? 'Guardar' : 'Crear',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _imgPickerPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE8A0B4).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_photo_alternate_outlined,
              color: Color(0xFFE8A0B4),
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Toca para agregar imagen',
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE8A0B4),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'JPG, PNG — máx. 800×800',
            style: GoogleFonts.nunito(
              fontSize: 10,
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== ELIMINAR ====================

  void _mostrarEliminarDialog(BuildContext context, ProductoModel producto) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🗑️ Eliminar Producto',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        content: Text(
          '¿Eliminar ${producto.nombre}? Esta acción no se puede deshacer.',
          style: GoogleFonts.nunito(
            color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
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
                await context.read<ProductosProvider>().eliminarProducto(
                  producto.id,
                );
                if (!mounted) return;
                _snack('✅ Producto eliminado', const Color(0xFF81C784));
              } catch (_) {
                if (!mounted) return;
                _snack('Error al eliminar', Colors.red.shade300);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade300,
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

  // ==================== HELPERS ====================

  InputDecoration _input(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.nunito(
        color: const Color(0xFF4A2C2A).withValues(alpha: 0.6),
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFFE8A0B4), size: 20),
      filled: true,
      fillColor: const Color(0xFFFDF6F0),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE8A0B4), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.nunito()),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
