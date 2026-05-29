import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/categoria_model.dart';
import '../models/producto_model.dart';
import '../models/usuario_model.dart';

Future<void> crearDatosIniciales() async {
  final db = FirebaseFirestore.instance;

  final categoriasSnap = await db.collection('categorias').limit(1).get();
  if (categoriasSnap.docs.isNotEmpty) return;

  // ======== CATEGORÍAS ========
  final categorias = [
    CategoriaModel(
      id: 'cat_pasteles',
      nombre: 'Pasteles',
      descripcion: 'Pasteles artesanales para toda ocasión',
      imagenUrl: '',
      estaActiva: true,
    ),
    CategoriaModel(
      id: 'cat_cupcakes',
      nombre: 'Cupcakes',
      descripcion: 'Cupcakes decorados con diseño único',
      imagenUrl: '',
      estaActiva: true,
    ),
    CategoriaModel(
      id: 'cat_galletas',
      nombre: 'Galletas',
      descripcion: 'Galletas caseras de mantequilla y más',
      imagenUrl: '',
      estaActiva: true,
    ),
  ];

  for (final c in categorias) {
    await db.collection('categorias').doc(c.id).set(c.toMap());
  }

  // ======== PRODUCTOS ========
  final productos = [
    ProductoModel(
      id: 'prod_001',
      nombre: 'Pastel de Chocolate',
      descripcion:
          'Suave pastel de chocolate semiamargo con relleno de ganache y cubierta de frosting de chocolate belga.',
      precio: 450.00,
      categoriaId: 'cat_pasteles',
      categoriaNombre: 'Pasteles',
      imagenUrl: '',
      estaDisponible: true,
      stock: 10,
    ),
    ProductoModel(
      id: 'prod_002',
      nombre: 'Pastel de Fresa',
      descripcion:
          'Bizcocho de vainilla relleno de crema pastelera y fresas frescas, decorado con crema chantilly.',
      precio: 420.00,
      categoriaId: 'cat_pasteles',
      categoriaNombre: 'Pasteles',
      imagenUrl: '',
      estaDisponible: true,
      stock: 8,
    ),
    ProductoModel(
      id: 'prod_003',
      nombre: 'Cupcake Red Velvet',
      descripcion:
          'Esponjoso cupcake de red velvet con cobertura de queso crema y decoración de migas.',
      precio: 65.00,
      categoriaId: 'cat_cupcakes',
      categoriaNombre: 'Cupcakes',
      imagenUrl: '',
      estaDisponible: true,
      stock: 24,
    ),
    ProductoModel(
      id: 'prod_004',
      nombre: 'Cupcake de Vainilla',
      descripcion:
          'Clásico cupcake de vainilla con buttercream de colores pastel y sprinkles.',
      precio: 55.00,
      categoriaId: 'cat_cupcakes',
      categoriaNombre: 'Cupcakes',
      imagenUrl: '',
      estaDisponible: true,
      stock: 30,
    ),
    ProductoModel(
      id: 'prod_005',
      nombre: 'Galletas de Mantequilla',
      descripcion:
          'Galletas crujientes de mantequilla con chispas de chocolate, receta tradicional.',
      precio: 35.00,
      categoriaId: 'cat_galletas',
      categoriaNombre: 'Galletas',
      imagenUrl: '',
      estaDisponible: true,
      stock: 50,
    ),
    ProductoModel(
      id: 'prod_006',
      nombre: 'Galletas Decoradas',
      descripcion:
          'Galletas de azúcar decoradas a mano con glasa real en diseños florales pastel.',
      precio: 45.00,
      categoriaId: 'cat_galletas',
      categoriaNombre: 'Galletas',
      imagenUrl: '',
      estaDisponible: true,
      stock: 20,
    ),
  ];

  for (final p in productos) {
    await db.collection('productos').doc(p.id).set(p.toMap());
  }

  // ======== USUARIO ADMIN (Firestore) ========
  // Nota: primero debes crear el usuario en Firebase Authentication
  // con email: admin@pasteleria.com y contraseña: Admin123!
  // Luego ejecuta esta función para crear su documento en Firestore.
  final adminUid = 'admin_default';
  final adminDoc = await db.collection('usuarios').doc(adminUid).get();
  if (!adminDoc.exists) {
    final admin = UsuarioModel(
      id: adminUid,
      nombre: 'Admin Pastelería',
      email: 'admin@pasteleria.com',
      telefono: '555-0100',
      esAdmin: true,
      esActivo: true,
      direccion: 'Calle Principal 123, Centro',
    );
    await db.collection('usuarios').doc(adminUid).set(admin.toMap());
  }
}
