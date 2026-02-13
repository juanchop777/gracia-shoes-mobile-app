import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../config/api_config.dart';
import '../../../database/database_helper.dart';
import '../../../services/api_service.dart';
import '../../../models/contabilidad.dart';
import '../../../models/pedido.dart';
import '../../../theme/app_theme.dart';

class AdminContabilidadScreen extends StatefulWidget {
  const AdminContabilidadScreen({super.key});

  @override
  State<AdminContabilidadScreen> createState() =>
      _AdminContabilidadScreenState();
}

class _AdminContabilidadScreenState extends State<AdminContabilidadScreen> {
  final _dbHelper = DatabaseHelper.instance;
  Contabilidad? _contabilidad;
  List<Pedido> _pedidosEntregados = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    if (ApiConfig.useApi) {
      final c = await ApiService.instance.getContabilidad();
      final pedidos = await ApiService.instance.getPedidos();
      setState(() {
        _contabilidad = c;
        _pedidosEntregados = pedidos.where((p) => p.estado == 'entregado').toList();
        _isLoading = false;
      });
    } else {
      final contabilidad = await _dbHelper.getContabilidad();
      final pedidos = await _dbHelper.getAllPedidos();
      setState(() {
        _contabilidad = contabilidad;
        _pedidosEntregados = pedidos.where((p) => p.estado == 'entregado').toList();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_contabilidad != null) ...[
                      // Resumen principal
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const Text(
                                'Resumen Financiero',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 24),
                              _buildMetricRow(
                                'Ingresos Totales',
                                _contabilidad!.ingresos,
                                Icons.arrow_upward,
                                Colors.green,
                              ),
                              const Divider(),
                              _buildMetricRow(
                                'Gastos',
                                _contabilidad!.gastos,
                                Icons.arrow_downward,
                                Colors.red,
                              ),
                              const Divider(),
                              _buildMetricRow(
                                'Balance',
                                _contabilidad!.balance,
                                Icons.account_balance,
                                AppTheme.primaryGold,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Estadísticas de pedidos
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Estadísticas de Pedidos',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatBox(
                                      'Total Pedidos',
                                      '${_contabilidad!.totalPedidos}',
                                      Icons.shopping_cart,
                                      Colors.blue,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildStatBox(
                                      'Pendientes',
                                      '${_contabilidad!.pedidosPendientes}',
                                      Icons.pending,
                                      Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatBox(
                                      'Entregados',
                                      '${_contabilidad!.pedidosEntregados}',
                                      Icons.check_circle,
                                      Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildStatBox(
                                      'Cancelados',
                                      '${_contabilidad!.pedidosCancelados}',
                                      Icons.cancel,
                                      Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Productos
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatBox(
                                  'Productos Activos',
                                  '${_contabilidad!.totalProductos}',
                                  Icons.inventory_2,
                                  AppTheme.primaryGold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Historial de ingresos
                      const Text(
                        'Historial de Ingresos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_pedidosEntregados.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Text('No hay ingresos registrados'),
                            ),
                          ),
                        )
                      else
                        ..._pedidosEntregados.take(10).map((pedido) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.green,
                                child: Icon(Icons.monetization_on,
                                    color: AppTheme.pureWhite),
                              ),
                              title: Text('Pedido #${pedido.id}'),
                              subtitle: Text(
                                DateFormat('dd/MM/yyyy')
                                    .format(pedido.fechaCreacion),
                              ),
                              trailing: Text(
                                '\$${pedido.total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMetricRow(
      String label, double value, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStatBox(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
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
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}






