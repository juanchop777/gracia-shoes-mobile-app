import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../../database/database_helper.dart';
import '../../models/producto.dart';
import '../../theme/app_theme.dart';
import '../../services/cart_service.dart';
import '../../services/api_service.dart';
import '../../widgets/product_image_widget.dart';
import 'cliente_producto_detail_screen.dart';

class ClienteProductosScreen extends StatefulWidget {
  const ClienteProductosScreen({super.key});

  @override
  State<ClienteProductosScreen> createState() => _ClienteProductosScreenState();
}

class _ClienteProductosScreenState extends State<ClienteProductosScreen> {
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
      final productos = await _dbHelper.getAllProductos(activos: true);
      setState(() {
        _productos = productos;
        _isLoading = false;
      });
    }
  }

  List<Producto> get _filteredProductos {
    if (_categoriaFilter == 'todas') {
      return _productos;
    }
    return _productos
        .where((p) => p.categoria == _categoriaFilter && p.activo)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Filtros compactos
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: AppTheme.pureWhite,
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _categoriaFilter,
                    decoration: const InputDecoration(
                      labelText: 'Categoría',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      filled: true,
                      fillColor: AppTheme.pureWhite,
                      isDense: true,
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
                            Icon(Icons.shopping_bag_outlined,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text(
                              'No hay productos disponibles',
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
                        child: GridView.builder(
                          padding: const EdgeInsets.all(8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.70,
                          ),
                          itemCount: _filteredProductos.length,
                          itemBuilder: (context, index) {
                            final producto = _filteredProductos[index];
                            return _ProductoCard(producto: producto);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ProductoCard extends StatelessWidget {
  final Producto producto;

  const _ProductoCard({required this.producto});

  @override
  Widget build(BuildContext context) {
    final cartService = CartService.instance;

    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ClienteProductoDetailScreen(producto: producto),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Imagen
            AspectRatio(
              aspectRatio: 1.0,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.lightGold.withOpacity(0.3),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  child: ProductImageWidget(
                    imagePath: producto.imagenUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    producto.categoria.toUpperCase(),
                    style: TextStyle(
                      fontSize: 8,
                      color: Colors.grey[600],
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '\$${producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (producto.stock > 0)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              cartService.addProduct(producto, 1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Producto agregado al carrito'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGold.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_shopping_cart,
                                size: 14,
                                color: AppTheme.primaryGold,
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Agotado',
                            style: TextStyle(
                              fontSize: 8,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

