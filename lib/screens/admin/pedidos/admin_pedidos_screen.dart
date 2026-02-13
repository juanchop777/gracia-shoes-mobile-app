import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../config/api_config.dart';
import '../../../database/database_helper.dart';
import '../../../models/pedido.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../models/producto.dart';

class AdminPedidosScreen extends StatefulWidget {
  const AdminPedidosScreen({super.key});

  @override
  State<AdminPedidosScreen> createState() => _AdminPedidosScreenState();
}

class _AdminPedidosScreenState extends State<AdminPedidosScreen> {
  final _dbHelper = DatabaseHelper.instance;
  List<Pedido> _pedidos = [];
  String _estadoFilter = 'todos';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPedidos();
  }

  Future<void> _loadPedidos() async {
    setState(() => _isLoading = true);
    if (ApiConfig.useApi) {
      final pedidos = await ApiService.instance.getPedidos();
      setState(() {
        _pedidos = pedidos;
        _isLoading = false;
      });
    } else {
      final pedidos = await _dbHelper.getAllPedidos();
      setState(() {
        _pedidos = pedidos;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateEstado(Pedido pedido, String nuevoEstado) async {
    if (ApiConfig.useApi) {
      final id = pedido.apiId ?? pedido.id?.toString() ?? '';
      if (id.isEmpty) return;
      final ok = await ApiService.instance.updatePedidoEstado(id, nuevoEstado);
      await _loadPedidos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok ? 'Estado actualizado' : 'Error al actualizar'),
            backgroundColor: ok ? Colors.green : Colors.red,
          ),
        );
      }
    } else {
      await _dbHelper.updatePedidoEstado(pedido.id!, nuevoEstado);
      await _loadPedidos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Estado actualizado')),
        );
      }
    }
  }

  void _showEstadoDialog(Pedido pedido) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar estado del pedido'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Pendiente'),
              leading: Radio<String>(
                value: 'pendiente',
                groupValue: pedido.estado,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateEstado(pedido, value!);
                },
              ),
            ),
            ListTile(
              title: const Text('En proceso'),
              leading: Radio<String>(
                value: 'en_proceso',
                groupValue: pedido.estado,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateEstado(pedido, value!);
                },
              ),
            ),
            ListTile(
              title: const Text('Entregado'),
              leading: Radio<String>(
                value: 'entregado',
                groupValue: pedido.estado,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateEstado(pedido, value!);
                },
              ),
            ),
            ListTile(
              title: const Text('Cancelado'),
              leading: Radio<String>(
                value: 'cancelado',
                groupValue: pedido.estado,
                onChanged: (value) {
                  Navigator.pop(context);
                  _updateEstado(pedido, value!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
      case 'procesado':
      case 'enviado':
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
      case 'procesado':
        return 'En proceso';
      case 'enviado':
        return 'Enviado';
      case 'entregado':
        return 'Entregado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  List<Pedido> get _filteredPedidos {
    if (_estadoFilter == 'todos') {
      return _pedidos;
    }
    if (_estadoFilter == 'en_proceso') {
      return _pedidos.where((p) => p.estado == 'en_proceso' || p.estado == 'procesado' || p.estado == 'enviado').toList();
    }
    return _pedidos.where((p) => p.estado == _estadoFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.pureWhite,
            child: DropdownButtonFormField<String>(
              value: _estadoFilter,
              decoration: const InputDecoration(
                labelText: 'Filtrar por estado',
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
              items: const [
                DropdownMenuItem(value: 'todos', child: Text('Todos')),
                DropdownMenuItem(value: 'pendiente', child: Text('Pendiente')),
                DropdownMenuItem(
                    value: 'en_proceso', child: Text('En proceso')),
                DropdownMenuItem(value: 'entregado', child: Text('Entregado')),
                DropdownMenuItem(value: 'cancelado', child: Text('Cancelado')),
              ],
              onChanged: (value) {
                setState(() => _estadoFilter = value!);
              },
            ),
          ),
          // Lista de pedidos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPedidos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'No hay pedidos',
                              style: TextStyle(
                                fontSize: 18,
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
                          itemCount: _filteredPedidos.length,
                          itemBuilder: (context, index) {
                            final pedido = _filteredPedidos[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ExpansionTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getEstadoColor(pedido.estado),
                                  child: const Icon(Icons.receipt,
                                      color: AppTheme.pureWhite),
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
                                    color: _getEstadoColor(pedido.estado)
                                        .withOpacity(0.2),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                          Text(
                                            'Dirección: ${pedido.direccionEntrega}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                        if (pedido.telefonoContacto != null) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'Teléfono: ${pedido.telefonoContacto}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Productos:',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        ...pedido.detalles.map((detalle) {
                                          final nombreProducto = detalle.productoNombre;
                                          if (nombreProducto != null && nombreProducto.isNotEmpty) {
                                            return ListTile(
                                              dense: true,
                                              contentPadding: EdgeInsets.zero,
                                              title: Text(nombreProducto),
                                              subtitle: Text(
                                                  '${detalle.cantidad} x \$${detalle.precioUnitario.toStringAsFixed(2)}'),
                                              trailing: Text(
                                                '\$${detalle.subtotal.toStringAsFixed(2)}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            );
                                          }
                                          return FutureBuilder<Producto?>(
                                            future: _dbHelper
                                                .getProductoById(detalle.productoId),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasData) {
                                                final producto = snapshot.data!;
                                                return ListTile(
                                                  dense: true,
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  title: Text(producto.nombre),
                                                  subtitle: Text(
                                                      '${detalle.cantidad} x \$${detalle.precioUnitario.toStringAsFixed(2)}'),
                                                  trailing: Text(
                                                    '\$${detalle.subtotal.toStringAsFixed(2)}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                );
                                              }
                                              return const SizedBox.shrink();
                                            },
                                          );
                                        }),
                                        const Divider(),
                                        ElevatedButton(
                                          onPressed: () => _showEstadoDialog(pedido),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                _getEstadoColor(pedido.estado),
                                            minimumSize:
                                                const Size(double.infinity, 40),
                                          ),
                                          child: const Text('Cambiar estado'),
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
          ),
        ],
      ),
    );
  }
}

