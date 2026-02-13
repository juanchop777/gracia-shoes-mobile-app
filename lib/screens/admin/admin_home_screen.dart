import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../database/database_helper.dart';
import '../../models/contabilidad.dart';
import 'productos/admin_productos_screen.dart';
import 'pedidos/admin_pedidos_screen.dart';
import 'contabilidad/admin_contabilidad_screen.dart';
import '../cliente/cliente_home_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _selectedIndex = 0;
  final _dbHelper = DatabaseHelper.instance;
  final _authService = AuthService.instance;
  Contabilidad? _contabilidad;

  @override
  void initState() {
    super.initState();
    _loadContabilidad();
  }

  Future<void> _loadContabilidad() async {
    if (ApiConfig.useApi) {
      final c = await ApiService.instance.getContabilidad();
      setState(() => _contabilidad = c);
    } else {
      final contabilidad = await _dbHelper.getContabilidad();
      setState(() => _contabilidad = contabilidad);
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      // Regresar a la pantalla principal del cliente
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ClienteHomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildDashboard(),
      const AdminProductosScreen(),
      const AdminPedidosScreen(),
      const AdminContabilidadScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Productos',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Contabilidad',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return RefreshIndicator(
      onRefresh: _loadContabilidad,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 24),
            if (_contabilidad != null) ...[
              // Resumen de ingresos
              _buildStatCard(
                'Ingresos Totales',
                '\$${_contabilidad!.ingresos.toStringAsFixed(2)}',
                Icons.attach_money,
                AppTheme.primaryGold,
              ),
              const SizedBox(height: 16),
              // Balance
              _buildStatCard(
                'Balance',
                '\$${_contabilidad!.balance.toStringAsFixed(2)}',
                Icons.account_balance,
                AppTheme.darkGold,
              ),
              const SizedBox(height: 16),
              // Grid de estadísticas
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Productos',
                      '${_contabilidad!.totalProductos}',
                      Icons.inventory_2,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Pedidos',
                      '${_contabilidad!.totalPedidos}',
                      Icons.shopping_cart,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Pendientes',
                      '${_contabilidad!.pedidosPendientes}',
                      Icons.pending,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Entregados',
                      '${_contabilidad!.pedidosEntregados}',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 32),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


