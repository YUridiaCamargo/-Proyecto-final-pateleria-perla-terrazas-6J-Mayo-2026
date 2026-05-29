import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/productos_provider.dart';
import '../../models/categoria_model.dart';
import '../../services/storage_service.dart';

class AdminCategoriasScreen extends StatefulWidget {
  const AdminCategoriasScreen({super.key});

  @override
  State<AdminCategoriasScreen> createState() => _AdminCategoriasScreenState();
}

class _AdminCategoriasScreenState extends State<AdminCategoriasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductosProvider>().inicializar();
    });
  }

  int _productosEnCategoria(String categoriaId) {
    return context
        .read<ProductosProvider>()
        .productos
        .where((p) => p.categoriaId == categoriaId)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProductosProvider>();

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
          '🗂️ Gestión de Categorías',
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarCategoriaDialog(context),
        backgroundColor: const Color(0xFFE8A0B4),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Agregar Categoría',
          style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      body: prov.categorias.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🗂️', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  Text(
                    'No hay categorías',
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: prov.categorias.length,
              itemBuilder: (_, i) => _buildCategoriaCard(prov.categorias[i]),
            ),
    );
  }

  Widget _buildCategoriaCard(CategoriaModel categoria) {
    final cantProductos = _productosEnCategoria(categoria.id);

    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: SizedBox(
                width: double.infinity,
                child: categoria.imagenUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: categoria.imagenUrl,
                        memCacheWidth: 400,
                        memCacheHeight: 300,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _catPlaceholder(),
                        errorWidget: (_, _, _) => _catPlaceholder(),
                      )
                    : _catPlaceholder(),
              ),
            ),
          ),
          // Info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoria.nombre,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A2C2A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                if (categoria.descripcion.isNotEmpty)
                  Text(
                    categoria.descripcion,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '$cantProductos productos',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        color: const Color(0xFFE8A0B4),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (categoria.estaActiva)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF81C784),
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Acciones
          Container(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _btnAccion(
                  Icons.edit_outlined,
                  const Color(0xFFE8A0B4),
                  () => _mostrarCategoriaDialog(context, categoria: categoria),
                ),
                const SizedBox(width: 4),
                _btnAccion(
                  Icons.delete_outline_rounded,
                  Colors.red,
                  () => _mostrarEliminarDialog(context, categoria),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _catPlaceholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFE8A0B4).withValues(alpha: 0.2),
            const Color(0xFFC9A8E0).withValues(alpha: 0.15),
          ],
        ),
      ),
      child: const Center(child: Text('🗂️', style: TextStyle(fontSize: 36))),
    );
  }

  Widget _btnAccion(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }

  // ==================== DIÁLOGO CATEGORÍA ====================

  void _mostrarCategoriaDialog(
    BuildContext context, {
    CategoriaModel? categoria,
  }) {
    final esEdicion = categoria != null;
    final nombreCtrl = TextEditingController(text: categoria?.nombre ?? '');
    final descripcionCtrl = TextEditingController(
      text: categoria?.descripcion ?? '',
    );
    bool activa = categoria?.estaActiva ?? true;
    Uint8List? imagenBytes;
    XFile? imagenXFile;
    String? imagenUrlExistente = categoria?.imagenUrl;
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
              esEdicion ? '✏️ Editar Categoría' : '➕ Agregar Categoría',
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
                        try {
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 80,
                          );
                          if (picked != null) {
                            final bytes = await picked.readAsBytes();
                            setDialogState(() {
                              imagenBytes = bytes;
                              imagenXFile = picked;
                              imagenUrlExistente = null;
                            });
                          }
                        } catch (_) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'No se pudo seleccionar la imagen',
                                  style: GoogleFonts.nunito(),
                                ),
                                backgroundColor: Colors.red.shade300,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF6F0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(
                              0xFFE8A0B4,
                            ).withValues(alpha: 0.3),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: imagenBytes != null
                            ? Image.memory(
                                imagenBytes!,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: 180,
                                errorBuilder: (_, _, _) =>
                                    _imgPickerPlaceholder(),
                              )
                            : (imagenUrlExistente?.isNotEmpty == true)
                            ? CachedNetworkImage(
                                imageUrl: imagenUrlExistente!,
                                memCacheWidth: 400,
                                memCacheHeight: 360,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: 180,
                                placeholder: (_, _) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (_, _, _) =>
                                    _imgPickerPlaceholder(),
                              )
                            : _imgPickerPlaceholder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nombreCtrl,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _input('Nombre *', Icons.label_outline),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descripcionCtrl,
                      maxLines: 3,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _input(
                        'Descripción',
                        Icons.description_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Categoría Activa',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                        Switch(
                          value: activa,
                          activeTrackColor: const Color(0xFF81C784),
                          onChanged: (v) => setDialogState(() => activa = v),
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
                        if (nombreCtrl.text.trim().isEmpty) return;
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
                            final actualizada = categoria.copyWith(
                              nombre: nombreCtrl.text.trim(),
                              descripcion: descripcionCtrl.text.trim(),
                              imagenUrl: imagenUrl,
                              estaActiva: activa,
                            );
                            await prov.editarCategoria(actualizada);
                          } else {
                            final id = DateTime.now().millisecondsSinceEpoch
                                .toString();
                            final nueva = CategoriaModel(
                              id: id,
                              nombre: nombreCtrl.text.trim(),
                              descripcion: descripcionCtrl.text.trim(),
                              imagenUrl: imagenUrl,
                              estaActiva: activa,
                            );
                            await prov.agregarCategoria(nueva);
                          }
                          if (!mounted) return;
                          navigator.pop();
                          _snack(
                            esEdicion
                                ? '✅ Categoría actualizada'
                                : '✅ Categoría creada',
                            const Color(0xFF81C784),
                          );
                        } catch (_) {
                          setDialogState(() => subiendo = false);
                          if (!mounted) return;
                          _snack('Error al guardar', Colors.red.shade300);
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
          Icon(
            Icons.add_photo_alternate_outlined,
            color: const Color(0xFFE8A0B4),
            size: 32,
          ),
          const SizedBox(height: 4),
          Text(
            'Toca para agregar imagen',
            style: GoogleFonts.nunito(
              fontSize: 11,
              color: const Color(0xFFE8A0B4),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== ELIMINAR ====================

  void _mostrarEliminarDialog(BuildContext context, CategoriaModel categoria) {
    final cantProductos = _productosEnCategoria(categoria.id);

    if (cantProductos > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            '⚠️ No se puede eliminar',
            style: GoogleFonts.playfairDisplay(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A2C2A),
            ),
          ),
          content: Text(
            'No puedes eliminar la categoría "${categoria.nombre}" porque tiene $cantProductos producto(s) asignado(s).',
            style: GoogleFonts.nunito(
              color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8A0B4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Entendido',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🗑️ Eliminar Categoría',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        content: Text(
          '¿Eliminar "${categoria.nombre}"? Esta acción no se puede deshacer.',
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
                await context.read<ProductosProvider>().eliminarCategoria(
                  categoria.id,
                );
                if (!mounted) return;
                _snack('✅ Categoría eliminada', const Color(0xFF81C784));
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
