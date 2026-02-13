import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import 'cliente_productos_screen.dart';
import 'cliente_carrito_screen.dart';
import 'cliente_pedidos_screen.dart';
import '../login_screen.dart';

class ClienteHomeScreen extends StatefulWidget {
  const ClienteHomeScreen({super.key});

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  int _selectedIndex = 0;
  final _authService = AuthService.instance;
  final _cartService = CartService.instance;

  @override
  void initState() {
    super.initState();
    // Verificar autenticación al iniciar
    _authService.checkAuth().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = _authService.currentUser != null;
    final screens = [
      const ClienteProductosScreen(),
      ClienteCarritoScreen(
        onOrderPlaced: () {
          setState(() {
            _selectedIndex = 2; // Cambiar a pedidos
          });
        },
      ),
      const ClientePedidosScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGold,
        foregroundColor: AppTheme.pureWhite,
        title: const Text(
          'Gracia',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          if (isAuthenticated)
            IconButton(
              icon: const Icon(Icons.logout, color: AppTheme.pureWhite),
              onPressed: _logout,
              tooltip: 'Cerrar sesión',
            )
          else
            TextButton.icon(
              onPressed: _navigateToLogin,
              icon: const Icon(Icons.login, color: AppTheme.pureWhite),
              label: const Text(
                'Iniciar Sesión',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          // Si intenta acceder a pedidos sin estar autenticado, redirigir a login
          if (index == 2 && !isAuthenticated) {
            _navigateToLogin();
            return;
          }
          setState(() => _selectedIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store),
            label: 'Productos',
          ),
          NavigationDestination(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart_outlined),
                if (_cartService.itemCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${_cartService.itemCount}',
                        style: const TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            selectedIcon: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                if (_cartService.itemCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${_cartService.itemCount}',
                        style: const TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Carrito',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Mis Pedidos',
          ),
        ],
      ),
    );
  }

  void _navigateToLogin() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    
    // Si el login fue exitoso, actualizar el estado
    if (mounted && result == true) {
      setState(() {});
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    _cartService.clear();
    if (mounted) {
      setState(() {});
    }
  }
}

