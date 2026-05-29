import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/productos_provider.dart';
import 'providers/carrito_provider.dart';
import 'providers/pedidos_provider.dart';
import 'providers/usuarios_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/registro_screen.dart';
import 'screens/cliente/home_screen.dart';
import 'screens/cliente/producto_detalle_screen.dart';
import 'screens/cliente/carrito_screen.dart';
import 'screens/cliente/mis_pedidos_screen.dart';
import 'screens/cliente/perfil_screen.dart';
import 'screens/admin/admin_home_screen.dart';
import 'screens/admin/admin_usuarios_screen.dart';
import 'screens/admin/admin_productos_screen.dart';
import 'screens/admin/admin_categorias_screen.dart';
import 'screens/admin/admin_pedidos_screen.dart';
import 'utils/datos_iniciales.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Precargar fuentes antes de la primera renderización
  try {
    GoogleFonts.nunito();
    GoogleFonts.playfairDisplay();
    await GoogleFonts.pendingFonts();
  } catch (_) {}

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await crearDatosIniciales();
  } catch (e) {
    // Firebase no configurado - la app funcionará sin backend
  }

  runApp(const PasteleriaProApp());
}

class PasteleriaProApp extends StatelessWidget {
  const PasteleriaProApp({super.key});

  static final ThemeData _theme = _buildTheme();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductosProvider()),
        ChangeNotifierProvider(create: (_) => CarritoProvider()),
        ChangeNotifierProvider(create: (_) => PedidosProvider()),
        ChangeNotifierProvider(create: (_) => UsuariosProvider()),
      ],
      child: _AuthInit(
        child: MaterialApp(
          title: 'Pastelería Pro',
          debugShowCheckedModeBanner: false,
          theme: _theme,
          initialRoute: '/login',
          onGenerateRoute: _onGenerateRoute,
        ),
      ),
    );
  }

  static ThemeData _buildTheme() {
    const primaryColor = Color(0xFFE8A0B4);
    const secondaryColor = Color(0xFFC9A8E0);
    const backgroundColor = Color(0xFFFDF6F0);
    const textColor = Color(0xFF4A2C2A);

    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: backgroundColor,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textColor,
      ),
      textTheme: GoogleFonts.nunitoTextTheme().copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
        titleLarge: GoogleFonts.nunito(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
        bodyLarge: GoogleFonts.nunito(fontSize: 16, color: textColor),
        bodyMedium: GoogleFonts.nunito(fontSize: 14, color: textColor),
        bodySmall: GoogleFonts.nunito(
          fontSize: 12,
          color: textColor.withValues(alpha: 0.7),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: GoogleFonts.nunito(color: textColor.withValues(alpha: 0.7)),
        hintStyle: GoogleFonts.nunito(color: textColor.withValues(alpha: 0.5)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: false,
      ),
      drawerTheme: const DrawerThemeData(backgroundColor: Colors.white),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF0E6E0),
        labelStyle: GoogleFonts.nunito(fontSize: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide.none,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFF0E6E0),
        thickness: 1,
      ),
    );
  }

  static Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/registro':
        return MaterialPageRoute(builder: (_) => const RegistroScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/producto_detalle':
        return MaterialPageRoute(
          builder: (_) => const ProductoDetalleScreen(),
          settings: settings,
        );
      case '/carrito':
        return MaterialPageRoute(builder: (_) => const CarritoScreen());
      case '/mis_pedidos':
        return MaterialPageRoute(builder: (_) => const MisPedidosScreen());
      case '/perfil':
        return MaterialPageRoute(builder: (_) => const PerfilScreen());
      case '/admin':
        return MaterialPageRoute(
          builder: (_) => _AdminGuard(child: const AdminHomeScreen()),
        );
      case '/admin/usuarios':
        return MaterialPageRoute(
          builder: (_) => _AdminGuard(child: const AdminUsuariosScreen()),
        );
      case '/admin/productos':
        return MaterialPageRoute(
          builder: (_) => _AdminGuard(child: const AdminProductosScreen()),
        );
      case '/admin/categorias':
        return MaterialPageRoute(
          builder: (_) => _AdminGuard(child: const AdminCategoriasScreen()),
        );
      case '/admin/pedidos':
        return MaterialPageRoute(
          builder: (_) => _AdminGuard(child: const AdminPedidosScreen()),
        );
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}

class _AdminGuard extends StatelessWidget {
  final Widget child;
  const _AdminGuard({required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.esAdmin) {
      return const _RedirectHome();
    }
    return child;
  }
}

class _RedirectHome extends StatefulWidget {
  const _RedirectHome();
  @override
  State<_RedirectHome> createState() => _RedirectHomeState();
}

class _RedirectHomeState extends State<_RedirectHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _AuthInit extends StatefulWidget {
  final Widget child;
  const _AuthInit({required this.child});

  @override
  State<_AuthInit> createState() => _AuthInitState();
}

class _AuthInitState extends State<_AuthInit> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      context.read<AuthProvider>().inicializar(
        productosProvider: context.read<ProductosProvider>(),
        pedidosProvider: context.read<PedidosProvider>(),
        usuariosProvider: context.read<UsuariosProvider>(),
        carritoProvider: context.read<CarritoProvider>(),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
