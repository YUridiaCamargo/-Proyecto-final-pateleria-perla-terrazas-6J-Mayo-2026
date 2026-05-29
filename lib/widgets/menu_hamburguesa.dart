import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/carrito_provider.dart';

class MenuHamburguesa extends StatelessWidget {
  const MenuHamburguesa({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final carrito = context.watch<CarritoProvider>();
    final usuario = auth.usuarioActual;

    return Drawer(
      backgroundColor: const Color(0xFF4A2C2A),
      child: Column(
        children: [
          // Header con gradiente y datos del usuario
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              bottom: 28,
              left: 24,
              right: 24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE8A0B4), Color(0xFFC9A8E0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Foto / iniciales
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      (usuario?.nombre.isNotEmpty == true
                              ? usuario!.nombre[0]
                              : '?')
                          .toUpperCase(),
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE8A0B4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  usuario?.nombre ?? 'Invitado',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  usuario?.email ?? '',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          // Opciones de navegación
          const SizedBox(height: 8),
          _buildItem(
            context,
            icon: Icons.home_rounded,
            text: 'Inicio',
            route: '/home',
          ),
          _buildItem(
            context,
            icon: Icons.cake_rounded,
            text: 'Productos',
            route: '/home',
          ),
          _buildItemWithBadge(
            context,
            icon: Icons.shopping_cart_rounded,
            text: 'Mi Carrito',
            route: '/carrito',
            badgeCount: carrito.totalItems,
          ),
          _buildItem(
            context,
            icon: Icons.inventory_2_rounded,
            text: 'Mis Pedidos',
            route: '/mis_pedidos',
          ),
          _buildItem(
            context,
            icon: Icons.person_rounded,
            text: 'Mi Perfil',
            route: '/perfil',
          ),
          // Divisor decorativo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),
          // Panel de Administración (solo admin)
          if (auth.esAdmin)
            _buildItem(
              context,
              icon: Icons.admin_panel_settings_rounded,
              text: 'Panel de Administración',
              route: '/admin',
              isAdmin: true,
            ),
          const Spacer(),
          // Botón cerrar sesión
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFE57373),
                ),
              ),
              title: Text(
                'Cerrar Sesión',
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE57373),
                ),
              ),
              onTap: () {
                final navigator = Navigator.of(context, rootNavigator: true);
                navigator.pop();
                auth.cerrarSesion().then((_) {
                  navigator.pushNamedAndRemoveUntil('/login', (route) => false);
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required String text,
    required String route,
    bool isAdmin = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isAdmin
                ? const Color(0xFFFFD54F).withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isAdmin ? const Color(0xFFFFD54F) : Colors.white,
            size: 22,
          ),
        ),
        title: Text(
          text,
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: isAdmin ? FontWeight.bold : FontWeight.w500,
            color: isAdmin ? const Color(0xFFFFD54F) : Colors.white,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }

  Widget _buildItemWithBadge(
    BuildContext context, {
    required IconData icon,
    required String text,
    required String route,
    required int badgeCount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 9,
                top: 8,
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              if (badgeCount > 0)
                Positioned(
                  right: -4,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B6B),
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      badgeCount > 99 ? '99+' : '$badgeCount',
                      style: GoogleFonts.nunito(
                        fontSize: 10,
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
        title: Text(
          text,
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }
}
