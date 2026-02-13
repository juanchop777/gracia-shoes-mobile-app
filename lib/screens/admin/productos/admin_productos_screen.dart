import 'package:flutter/material.dart';
import '../../../config/api_config.dart';
import '../../../database/database_helper.dart';
import '../../../services/api_service.dart';
import '../../../models/producto.dart';
import '../../../theme/app_theme.dart';
import 'admin_producto_form_screen.dart';

class AdminProductosScreen extends StatefulWidget {
  const AdminProductosScreen({super.key});

  @override
  State<AdminProductosScreen> createState() => _AdminProductosScreenState();
}

class _AdminProductosScreenState extends State<AdminProductosScreen> {
  final _dbHelper = DatabaseHelper.instance;
  List<Producto> _productos = [];
  String _categoriaFilter = 'todas';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProductos();
  }

  Future<void> _loadProductos() async {
    setState(() => _isLoading = true);
    if (ApiConfig.useApi) {
      final list = await ApiService.instance.getProductos();
      setState(() {
        _productos = list;
        _isLoading = false;
      });
    } else {
      final productos = await _dbHelper.getAllProductos();
      setState(() {
        _productos = productos;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteProducto(Producto producto) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: const Text('¿Estás seguro de eliminar este producto?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    if (ApiConfig.useApi && producto.apiId != null) {
      final ok = await ApiService.instance.deleteProducto(producto.apiId!);
      await _loadProductos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ok ? 'Producto eliminado' : 'Error al eliminar. Verifica que seas administrador.'),
            backgroundColor: ok ? null : Colors.red,
          ),
        );
      }
      return;
    }

    final id = producto.id;
    if (id == null) return;
    await _dbHelper.deleteProducto(id);
    await _loadProductos();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto eliminado')),
      );
    }
  }

  List<Producto> get _filteredProductos {
    if (_categoriaFilter == 'todas') {
      return _productos;
    }
    return _productos.where((p) => p.categoria == _categoriaFilter).toList();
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
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _categoriaFilter,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'todas', child: Text('Todas')),
                      DropdownMenuItem(value: 'calzado', child: Text('Calzado')),
                      DropdownMenuItem(
                          value: 'accesorios', child: Text('Accesorios')),
                      DropdownMenuItem(value: 'bolsos', child: Text('Bolsos')),
                    ],
                    onChanged: (value) {
                      setState(() => _categoriaFilter = value!);
                    },
                  ),
                ),
              ],
            ),
          ),
          // Lista de productos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredProductos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'No hay productos',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadProductos,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredProductos.length,
                          itemBuilder: (context, index) {
                            final producto = _filteredProductos[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppTheme.primaryGold,
                                  child: const Icon(Icons.shopping_bag,
                                      color: AppTheme.pureWhite),
                                ),
                                title: Text(
                                  producto.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(producto.categoria.toUpperCase()),
                                    Text(
                                      '\$${producto.precio.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: AppTheme.primaryGold,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text('Stock: ${producto.stock}'),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      color: AppTheme.primaryGold,
                                      onPressed: () async {
                                        await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AdminProductoFormScreen(
                                              producto: producto,
                                            ),
                                          ),
                                        );
                                        _loadProductos();
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      color: Colors.red,
                                      onPressed: () =>
                                          _deleteProducto(producto),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AdminProductoFormScreen(),
            ),
          );
          _loadProductos();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}






