import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/api_config.dart';
import '../../database/database_helper.dart';
import '../../models/pedido.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../models/producto.dart';

class ClientePedidosScreen extends StatefulWidget {
  const ClientePedidosScreen({super.key});

  @override
  State<ClientePedidosScreen> createState() => _ClientePedidosScreenState();
}

class _ClientePedidosScreenState extends State<ClientePedidosScreen> {
  final _dbHelper = DatabaseHelper.instance;
  final _authService = AuthService.instance;
  List<Pedido> _pedidos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPedidos();
  }

  Future<void> _loadPedidos() async {
    setState(() => _isLoading = true);
    if (ApiConfig.useApi) {
      final restored = await _authService.checkAuth();
      if (!restored) {
        setState(() {
          _pedidos = [];
          _isLoading = false;
        });
        return;
      }
    }
    final usuario = _authService.currentUser;
    if (usuario != null) {
      if (ApiConfig.useApi) {
        final pedidos = await ApiService.instance.getPedidos();
        setState(() {
          _pedidos = pedidos;
          _isLoading = false;
        });
      } else {
        final pedidos = await _dbHelper.getPedidosByUsuarioId(usuario.id ?? 0);
        setState(() {
          _pedidos = pedidos;
          _isLoading = false;
        });
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
        return Colors.blue;
      case 'entregado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getEstadoLabel(String estado) {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_proceso':
        return 'En proceso';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  IconData _getEstadoIcon(String estado) {
    switch (estado) {
      case 'pendiente':
        return Icons.pending;
      case 'en_proceso':
        return Icons.local_shipping;
      case 'entregado':
        return Icons.check_circle;
      case 'cancelado':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = _authService.currentUser;
    
    // Si no está autenticado, mostrar mensaje
    if (!_isLoading && usuario == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.login, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Inicia sesión para ver tus pedidos',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Usa el botón "Iniciar Sesión" en la parte superior',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pedidos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        'No tienes pedidos',
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Realiza tu primer pedido',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPedidos,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pedidos.length,
                    itemBuilder: (context, index) {
                      final pedido = _pedidos[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: _getEstadoColor(pedido.estado),
                            child: Icon(
                              _getEstadoIcon(pedido.estado),
                              color: AppTheme.pureWhite,
                            ),
                          ),
                          title: Text(
                            'Pedido #${pedido.apiId ?? pedido.id}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm')
                                    .format(pedido.fechaCreacion),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${pedido.total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: AppTheme.primaryGold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  _getEstadoColor(pedido.estado).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _getEstadoLabel(pedido.estado),
                              style: TextStyle(
                                color: _getEstadoColor(pedido.estado),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Información de entrega y pago
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Tipo de entrega:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              pedido.tipoEntregaLabel,
                                              style: const TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Método de pago:',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              pedido.metodoPagoLabel,
                                              style: const TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (pedido.direccionEntrega != null) ...[
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Dirección de entrega:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(pedido.direccionEntrega!),
                                  ],
                                  if (pedido.telefonoContacto != null) ...[
                                    const SizedBox(height: 12),
                                    const Text(
                                      'Teléfono:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(pedido.telefonoContacto!),
                                  ],
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Productos:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...pedido.detalles.map((detalle) {
                                    final nombreProducto = detalle.productoNombre;
                                    if (nombreProducto != null && nombreProducto.isNotEmpty) {
                                      return Card(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        child: ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                AppTheme.primaryGold.withOpacity(0.2),
                                            child: const Icon(
                                              Icons.shopping_bag,
                                              color: AppTheme.primaryGold,
                                            ),
                                          ),
                                          title: Text(nombreProducto),
                                          subtitle: Text(
                                              '${detalle.cantidad} x \$${detalle.precioUnitario.toStringAsFixed(2)}'),
                                          trailing: Text(
                                            '\$${detalle.subtotal.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                    return FutureBuilder<Producto?>(
                                      future: _dbHelper
                                          .getProductoById(detalle.productoId),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData) {
                                          final producto = snapshot.data!;
                                          return Card(
                                            margin: const EdgeInsets.only(bottom: 8),
                                            child: ListTile(
                                              leading: CircleAvatar(
                                                backgroundColor:
                                                    AppTheme.primaryGold
                                                        .withOpacity(0.2),
                                                child: const Icon(
                                                  Icons.shopping_bag,
                                                  color: AppTheme.primaryGold,
                                                ),
                                              ),
                                              title: Text(producto.nombre),
                                              subtitle: Text(
                                                  '${detalle.cantidad} x \$${detalle.precioUnitario.toStringAsFixed(2)}'),
                                              trailing: Text(
                                                '\$${detalle.subtotal.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    );
                                  }),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total:',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '\$${pedido.total.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

